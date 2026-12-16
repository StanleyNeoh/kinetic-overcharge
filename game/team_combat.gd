extends RefCounted

# Compact public event arrays, ordered by per-player sequence number.
enum Shot { SEQ, ORIGIN, END, KIND, HIT }
enum Burst { SEQ, POSITION, KIND }
const MAX_BURSTS := 4
var combat_tick := 0

const Pilot = preload("res://pilot.gd")
# Trial values in metres, HP and host ticks. Air and ground use the same profile.
const KITS := {
	"Hacker":[
		{"name":"Repeater","reach":130,"power":40,"delay":24,"capacity":8,"reload":66},
		{"name":"SMG","reach":36,"power":10,"delay":5,"capacity":28,"reload":54}],
	"Operator":[
		{"name":"Autocannon","reach":95,"power":19,"delay":10,"capacity":22,"reload":96},
		{"name":"Grenade pistol","reach":65,"power":48,"delay":45,"capacity":3,"reload":90}],
	"Rogue":[
		{"name":"Sniper","reach":245,"power":72,"delay":65,"capacity":4,"reload":108},
		{"name":"Shotgun","reach":18,"power":62,"delay":33,"capacity":5,"reload":72}],
}
const MELEE_TICKS := 36
const MELEE_REACH := 2.5
const TIMERS := ["reload","cooldown","melee_cd","melee_buffer","shield","blind","armor","recovery","hidden",
	"freeze","emp","stall_immunity","emp_immunity","influence","redirect"]
var players: Dictionary
var settings: Dictionary
var clouds := []
var orbs := []
var live := []

func register(p: Dictionary):
	p.merge({"hit_seq":0,"incoming_seq":0,"pulse_seq":0,"redirect_seq":0,
		"shot_seq":0,"burst_seq":0,"hit":"","amount":0,"received":"","loss":0,"incoming":Vector3.ZERO,
		"cd1":0,"cd2":0,"overcharge":0,"missile":0,"charges":3,"recharge":0,"recovery":0})
	spawn(p)

func full_ammo(role: String) -> Array:
	return [KITS[role][0].capacity,KITS[role][1].capacity]

# Sandbox only. Switching cancels the previous kit's actions without granting
# a spawn, healing, clearing hostile effects or refilling spent magazines.
func switch_role(p: Dictionary):
	p.magazines[p.role] = p.ammo
	p.role = p.next
	p.ammo = p.magazines.get(p.role,full_ammo(p.role))
	p.slot = 0
	p.reload = 0
	p.casting = ""
	p.windup = 0
	p.target = 0
	p.hidden = 0
	p.armor = 0
	p.lightning = 0
	p.body.armored = false
	p.commands.clear()
	p.melee_buffer = 0

func spawn(p: Dictionary):
	for timer in TIMERS:
		if timer != "recovery":
			p[timer] = 0
	p.merge({"slot":0,"ammo":full_ammo(p.role),"magazines":{},"shot_ticks":0,"bursts":[],
		"casting":"","target":0,"windup":0,"lightning":0,"warning":"",
		"buffer":false,"attacker":0,"cause":0,"commands":{},"obscured":[]},true)
	if p.body:
		p.body.frozen = false
		p.body.emp = false
		p.body.armored = false
		p.body.healing_blocked = p.recovery > 0

func reset():
	clouds.clear()
	orbs.clear()
	live.clear()
	for p in players.values():
		p.cd1 = 0
		p.cd2 = 0
		p.overcharge = 0
		p.missile = 0
		p.recovery = 0
		p.recharge = 0
		p.charges = 3

func public_state(p: Dictionary) -> Dictionary:
	var state := {"armor":p.armor/60.0,"recovery":p.recovery/60.0,"freeze":p.freeze/60.0,
		"emp":p.emp/60.0,"hidden":p.hidden/60.0,"shield":p.shield/60.0,
		"casting":p.casting,"windup":p.windup/60.0,"target":p.target,
		"pulse_seq":p.pulse_seq,"pulse_origin":p.body.pulse_origin if p.body else Vector3.ZERO,"redirect_seq":p.redirect_seq}
	# Repeat recent events over a few unreliable snapshots. Never transmit idle traces.
	if p.shot_ticks: state.shot = p.shot
	if p.bursts:
		state.bursts = []
		for entry in p.bursts: state.bursts.append(entry.event)
	return state

func _burst(p: Dictionary, at: Vector3, kind: String):
	p.burst_seq += 1
	if p.bursts.size() >= MAX_BURSTS: p.bursts.pop_front()
	p.bursts.append({"expires":combat_tick+10,"event":[p.burst_seq,at,kind]})

func private_state(p: Dictionary) -> Dictionary:
	var kit: Dictionary = KITS[p.role][p.slot]
	return {"weapon":kit.name,"slot":p.slot,"ammo":p.ammo[p.slot],"capacity":kit.capacity,
		"melee_cd":p.melee_cd/60.0,
		"reload":p.reload/60.0,"cooldown":p.cooldown/60.0,"cd1":(p.overcharge if p.role == "Operator" else (p.redirect if p.role == "Rogue" else p.cd1))/60.0,
		"cd2":(p.missile if p.role == "Operator" else (0 if p.role == "Rogue" else p.cd2))/60.0,
		"charges":p.charges,"recharge":p.recharge/60.0,"lightning":p.lightning,
		"blind":p.blind/60.0,"warning":p.warning,"obscured":p.obscured.duplicate(),
		"hit":p.hit,"hit_seq":p.hit_seq,"amount":p.amount,"incoming":p.incoming,
		"incoming_seq":p.incoming_seq,"received":p.received,"loss":p.loss,
		"stall_immunity":p.stall_immunity/60.0,"emp_immunity":p.emp_immunity/60.0}

func queue(p: Dictionary, command: String) -> String:
	if p.body and p.body.utility_only and command not in ["melee","practice"]:
		return "Utility only"
	if command == "melee":
		# Reliable presses can precede the matching slot flag in the movement stream.
		# Timers decrement before the next step, including the initial buffer tick.
		if p.melee_cd <= 1 and not p.melee_buffer:
			p.melee_buffer = 12 + 1
			p.melee_look = p.look
		return ""
	if command in ["slot_1","slot_2","swap"]:
		p.melee_buffer = 0
		var current: int = p.commands.get("slot",p.slot)
		p.commands.slot = 1-current if command == "swap" else int(command == "slot_2")
		return ""
	if command == "ability":
		var primary: bool = p.commands.get("slot",p.slot) == 0
		command = "ability1" if primary else "ability2"
		if primary and p.role == "Operator" and p.armor:
			command = "lightning"
	if command not in ["fire","reload","practice","ability1","ability2","lightning"]:
		return "Unknown action"
	if command in ["ability1","ability2","lightning"] and not settings.abilities:
		return "Abilities off"
	# Reliable actions can arrive ahead of the movement stream.
	p.commands[command] = p.look
	return ""

func before():
	combat_tick += 1
	live.clear()
	for cloud in clouds.duplicate():
		cloud.time -= 1
		if cloud.time <= 0:
			clouds.erase(cloud)
	for p in players.values():
		while p.bursts and p.bursts.front().expires <= combat_tick:
			p.bursts.pop_front()
		for key in ["cd1","cd2","overcharge","missile","recharge","shot_ticks"]:
			p[key] = maxi(0,p[key]-1)
		if p.charges < 3 and not p.recharge:
			p.charges += 1
			if p.charges < 3:
				p.recharge = 240
		for key in TIMERS:
			p[key] = maxi(0,p[key]-1)
		if p.body and p.alive:
			live.append(p)
			p.start = p.body.position
			p.warning = ""
			if p.body.frozen and not p.freeze:
				p.body.velocity = p.saved_velocity*0.5
			if not p.armor:
				p.lightning = 0
	for p in live:
		if p.casting == "EMP":
			_cast(p)
	for p in live:
		if settings.abilities and not p.emp:
			_abilities(p)
	for p in live:
		if p.casting != "" and p.casting != "EMP":
			_cast(p)
	for p in live:
		_visibility(p)
		p.body.emp = p.emp > 0
		p.body.frozen = p.freeze > 0
		p.body.armored = p.armor > 0
		p.body.healing_blocked = p.recovery > 0
	_projectiles()
	for p in live:
		_equipment(p)
		p.commands.clear()

func after():
	for p in live:
		if p.body.boosted:
			p.pulse_seq += 1
			if settings.protection:
				p.shield = 21
	for p in live:
		if p.melee_buffer and p.body.tool_equipped and p.body.hp > 0:
			_melee(p)
		if p.body.boosted:
			_pulse(p)
		if settings.knockback:
			for origin in p.body.tool_blasts:
				_tool_blast(p,origin)
	if settings.contact:
		for i in live.size():
			for j in range(i+1,live.size()):
				_contact(live[i],live[j])
	for p in live:
		if p.body.hp <= 0:
			var source = players.get(p.attacker)
			p.received = "ELIMINATION"
			p.incoming_seq += 1
			if source and source.team != p.team:
				source.kills += 1
				source.hit_seq += 1
				source.hit = "ELIMINATION"

func _melee(p: Dictionary):
	p.melee_buffer = 0
	p.melee_cd = MELEE_TICKS
	# Use pre-step positions like fire so a boost through the target still connects.
	var nearest := MELEE_REACH
	var target := {}
	for q in live:
		if q.id == p.id or q.body.hp <= 0 or (q.team == p.team and not settings.friendly):
			continue
		var offset: Vector3 = q.start - p.start
		var distance := offset.length()
		if distance > nearest or offset.normalized().dot(p.melee_look) < cos(PI/4):
			continue
		if not p.body.ray(p.start,q.start):
			nearest = distance
			target = q
	if target:
		_burst(p,target.start,"Strike")
		_damage(p,target,target.body.hp,false,target.shield > 0)

func _equipment(p: Dictionary):
	var kit: Dictionary = KITS[p.role][p.slot]
	if p.reload == 1:
		p.ammo[p.slot] = kit.capacity
	if "practice" in p.commands:
		_damage(p,p,99)
	if p.commands.get("slot",p.slot) != p.slot:
		p.slot = p.commands.slot
		p.reload = 0
		p.cooldown = maxi(12,p.cooldown)
		return
	if p.reload > 0:
		return
	if "reload" in p.commands and p.ammo[p.slot] < kit.capacity:
		p.reload = kit.reload
	elif "fire" in p.commands and p.cooldown == 0:
		if not p.ammo[p.slot]:
			p.reload = kit.reload
			return
		p.ammo[p.slot] -= 1
		p.cooldown = kit.delay
		var eye: Vector3 = p.start + Vector3.UP*(0.15 if p.body.slide else 0.6)
		var end: Vector3 = eye + p.commands.fire*kit.reach
		var wall: Dictionary = p.body.ray(eye,end)
		if wall:
			end = wall.position
		var hit := _trace(p,eye,end)
		p.shot_seq += 1
		p.shot_ticks = 10
		p.shot = [p.shot_seq,eye,hit.get("point",end),kit.name,not hit.is_empty() or not wall.is_empty()]
		if kit.name == "Grenade pistol":
			_launch(p,"Grenade",eye,p.commands.fire*42 + p.body.velocity,90)
		elif hit:
			var amount: float = kit.power
			if kit.name == "Shotgun":
				amount *= clampf(1.3-eye.distance_to(hit.point)/20,0.35,1)
			var critical: bool = hit.point.y > hit.player.start.y + 0.64
			_damage(p,hit.player,amount*1.5 if critical else amount,critical)

func _trace(p: Dictionary, start: Vector3, end: Vector3) -> Dictionary:
	var hit := {}
	for q in live:
		if p == q or (p.team == q.team and not settings.friendly):
			continue
		var up := Vector3.UP*0.52
		var closest := Geometry3D.get_closest_points_between_segments(start,end,q.start-up,q.start+up)
		if closest[0].distance_to(closest[1]) <= 0.38 and p.body.ray(start,q.start).is_empty():
			end = closest[0]
			hit = {"player":q,"point":end}
	return hit

func _launch(p: Dictionary, kind: String, origin: Vector3, velocity: Vector3, lifetime: int):
	orbs.append({"position":origin,"velocity":velocity,"team":p.team,"owner":p.id,
		"kind":kind,"time":lifetime,"target":p.target})

func _projectiles():
	for orb in orbs.duplicate():
		var p = players.get(orb.owner)
		if not p or not p.body:
			orbs.erase(orb)
			continue
		orb.time -= 1
		if orb.kind == "Missile":
			var q = players.get(orb.target)
			if not q or not q.body or not q.alive or not _visible(p,q,orb.position):
				orbs.erase(orb)
				continue
			q.warning = "Missile"
			var turn: Vector3 = orb.position.direction_to(q.start)*34
			orb.velocity = orb.velocity.move_toward(turn,1.25)
		var end: Vector3 = orb.position + orb.velocity*Pilot.DT
		var wall: Dictionary = p.body.ray(orb.position,end)
		if wall:
			end = wall.position - orb.velocity.normalized()*0.04
		var hit := _trace(p,orb.position,end)
		orb.position = hit.point if hit else end
		if hit or wall or orb.time == 0:
			_burst(p,orb.position,orb.kind)
			orbs.erase(orb)
			for q in live:
				if p != q and (p.team != q.team or settings.friendly):
					if orb.position.distance_to(q.start) <= 4 and p.body.ray(orb.position,q.start).is_empty():
						_damage(p,q,30 if orb.kind == "Lightning" else 48)

func _damage(p: Dictionary, q: Dictionary, amount: float, critical := false, blocked := false):
	if q.body.hp <= 0:
		return
	var kind := "CRITICAL" if critical else "HIT"
	if blocked or q.armor > 0:
		kind = "PROTECTED"
		amount = 0
	else:
		q.body.hp -= amount
		q.body.heal = Pilot.HEAL_DELAY
		if q.body.hp <= 0:
			q.attacker = p.id
	q.incoming = q.start.direction_to(p.start)
	q.incoming_seq += 1
	q.received = kind
	q.loss = amount
	p.hit_seq += 1
	p.amount = amount
	p.hit = kind

func _abilities(p: Dictionary):
	var first: bool = p.commands.has("ability1")
	var second: bool = p.commands.has("ability2")
	match p.role:
		"Rogue":
			if not p.charges:
				return
			if second:
				clouds.append({"team":p.team,"position":p.start,"radius":3+p.charges*3,
					"time":60*(1+p.charges*2)})
				p.charges = 0
				p.recharge = 240
			elif first and not p.freeze and not p.redirect:
				p.charges -= 1
				if not p.recharge:
					p.recharge = 240
				p.redirect = 12
				p.redirect_seq += 1
				p.hidden = 180
				p.body.velocity = p.commands.ability1*clampf(p.body.velocity.length()+16.0,35.0,p.body.MAX_SPEED)
				if p.body.deployed:
					p.body.axis = p.commands.ability1
		"Operator":
			if first and not p.overcharge:
				p.armor = 180
				p.recovery = 420
				p.overcharge = 1200
				p.lightning = 3
			if "lightning" in p.commands and p.lightning > 0:
				p.lightning -= 1
				_launch(p,"Lightning",p.start,p.commands.lightning*38,45)
			if second and not p.missile and not p.windup:
				_acquire(p,"Lock",48,p.commands.ability2)
		"Hacker":
			if first and not p.cd1 and not p.windup:
				_acquire(p,"Stall",36,p.commands.ability1)
			elif second and not p.cd2 and not p.windup:
				p.windup = 24
				p.casting = "EMP"
				p.cd2 = 1080
				_warn_emp(p)

func _warn_emp(p: Dictionary):
	for q in live:
		if p.team != q.team and p.start.distance_to(q.start) <= 24:
			q.warning = "EMP"

func _acquire(p: Dictionary, kind: String, ticks: int, look: Vector3):
	var best := 0.975
	for q in live:
		if q.team == p.team or not _visible(p,q,p.start):
			continue
		if kind == "Stall" and q.stall_immunity:
			continue
		var alignment: float = p.start.direction_to(q.start).dot(look)
		if alignment > best:
			p.target = q.id
			p.casting = kind
			p.windup = ticks+1
			p.acquisition = look
			best = alignment

func _cast(p: Dictionary):
	p.windup -= 1
	if p.casting == "EMP":
		if p.windup:
			_warn_emp(p)
			return
		_burst(p,p.start,"EMP")
		for q in live:
			if p.team == q.team or q.emp_immunity or p.start.distance_to(q.start)>18:
				continue
			if p.body.ray(p.start,q.start).is_empty():
				q.emp = 180
				q.emp_immunity = 360
				q.body.deployed = false
	else:
		var q = players.get(p.target)
		var stall: bool = p.casting == "Stall"
		var look: Vector3 = p.get("acquisition",p.look)
		p.erase("acquisition")
		if not q or not q.body or not q.alive or p.emp or (stall and q.stall_immunity) or not _visible(p,q,p.start) or p.start.direction_to(q.start).dot(look) < 0.975:
			if stall:
				p.cd1 = 120
			else:
				p.missile = 120
		elif p.windup:
			q.warning = p.casting
			return
		elif stall:
			_burst(p,q.start,"Stall")
			q.saved_velocity = q.body.velocity
			q.body.velocity = Vector3.ZERO
			q.freeze = 90
			q.stall_immunity = 270
			p.cd1 = 720
		else:
			p.missile = 900
			_launch(p,"Missile",p.start,p.look*34,150)
	p.casting = ""
	p.windup = 0
	p.target = 0

func _visible(p: Dictionary, q: Dictionary, origin: Vector3) -> bool:
	return origin.distance_to(q.start) <= 90 and p.body.ray(origin,q.start).is_empty() and not _smoke(p,origin,q.start)

func _smoke(p: Dictionary, origin: Vector3, dest: Vector3) -> bool:
	for cloud in clouds:
		if p.team != cloud.team:
			var near := Geometry3D.get_closest_point_to_segment(cloud.position,origin,dest)
			if near.distance_to(cloud.position) < cloud.radius and p.body.ray(cloud.position,near).is_empty():
				return true
	return false

func _visibility(p: Dictionary):
	p.obscured.clear()
	for cloud in clouds:
		if p.team != cloud.team and p.start.distance_to(cloud.position)<cloud.radius and p.body.ray(p.start,cloud.position).is_empty():
			p.blind = 60
	for q in live:
		if p.team != q.team and (p.emp or q.hidden or _smoke(p,p.start,q.start)):
			p.obscured.append(q.id)

func _pulse(p: Dictionary):
	var origin: Vector3 = p.body.pulse_origin
	for q in live:
		if p.id == q.id or (p.team == q.team and not settings.friendly):
			continue
		var distance: float = origin.distance_to(q.start)
		if distance > 5 or not p.body.ray(origin,q.start).is_empty() or not p.body.ray(p.start,origin).is_empty():
			continue
		_damage(p,q,12,false,q.shield>0)
		if not q.shield and settings.knockback:
			var direction := origin.direction_to(q.start) if distance > 0.001 else Vector3(p.start).direction_to(origin)
			_push(p,q,direction*(9-distance))

# Resolve each pair on the swept relative path, so a fast crossing cannot
# tunnel through another body. The vertical spine belongs to the capsule.
func _contact(a: Dictionary, b: Dictionary):
	if a.team == b.team or (a.freeze and b.freeze):
		return
	var from: Vector3 = b.start-a.start
	var to: Vector3 = b.body.position-a.body.position
	var axis := Vector3.UP*1.04
	var pair := Geometry3D.get_closest_points_between_segments(from,to,-axis,axis)
	if pair[0].distance_to(pair[1]) > 0.76 or not a.body.ray(a.start,b.start).is_empty():
		return
	var normal := (from-Vector3.UP*clampf(from.y,-1.04,1.04)).normalized()
	var approach: float = (a.body.velocity-b.body.velocity).dot(normal)
	if approach <= 0:
		return
	var impulse := normal*approach*(1.5 if a.freeze or b.freeze else 0.75)
	_push(a,b,impulse)
	_push(b,a,-impulse)
	# Back up to contact along each pilot's already traversed segment.
	var depth := maxf(0,0.76-to.dot(normal))
	var fraction := clampf(depth/maxf(0.001,(from-to).dot(normal)),0,1)
	for p in [a,b]:
		if not p.freeze:
			p.body.position = p.body.position.lerp(p.start,fraction)
	if approach > 20 and settings.impact:
		var amount := Pilot.impact(approach*0.5)
		if b.body.hp > 1:
			_damage(a,b,minf(amount,b.body.hp-1))
		if a.body.hp > 1:
			_damage(b,a,minf(amount,a.body.hp-1))

func _tool_blast(p: Dictionary, origin: Vector3):
	for q in live:
		if p.id == q.id or (p.team == q.team and not settings.friendly):
			continue
		if q.shield or q.freeze or q.body.hp <= 0:
			continue
		var before: Vector3 = q.body.velocity
		q.body.apply_tool_blast(origin)
		if before != q.body.velocity:
			_attribute(p,q,q.body.velocity-before)

func _push(p: Dictionary, q: Dictionary, impulse: Vector3):
	if q.freeze or q.body.hp <= 0:
		return
	q.body.velocity += impulse
	_attribute(p,q,impulse)

func _attribute(p: Dictionary, q: Dictionary, impulse: Vector3):
	# Last tick wins. For simultaneous pushes prefer larger, then lower slot.
	if q.influence == 45:
		if q.impulse.length_squared() > impulse.length_squared():
			return
		if q.impulse.length_squared() == impulse.length_squared() and q.source_slot < p.slot_id:
			return
	q.influence = 45
	q.impulse = impulse
	q.cause = p.id
	q.source_slot = p.slot_id
