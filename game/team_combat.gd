extends RefCounted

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
const TIMERS := ["reload","cooldown","shield","blind","armor","recovery","hidden",
	"freeze","emp","stall_immunity","emp_immunity","influence","redirect"]
var players: Dictionary
var settings: Dictionary
var clouds := []
var orbs := []
var live := []

func register(p: Dictionary):
	p.merge({"hit_seq":0,"incoming_seq":0,"pulse_seq":0,"redirect_seq":0,
		"hit":"","amount":0,"received":"","loss":0,"incoming":Vector3.ZERO,
		"cd1":0,"cd2":0,"charges":3,"recharge":0,"recovery":0})
	spawn(p)

func spawn(p: Dictionary):
	for timer in TIMERS:
		if timer != "recovery":
			p[timer] = 0
	p.merge({"slot":0,"ammo":[KITS[p.role][0].capacity,KITS[p.role][1].capacity],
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
		p.recovery = 0
		p.recharge = 0
		p.charges = 3

func public_state(p: Dictionary) -> Dictionary:
	return {"armor":p.armor/60.0,"recovery":p.recovery/60.0,"freeze":p.freeze/60.0,
		"emp":p.emp/60.0,"hidden":p.hidden/60.0,"shield":p.shield/60.0,
		"casting":p.casting,"windup":p.windup/60.0,"target":p.target,
		"pulse_seq":p.pulse_seq,"redirect_seq":p.redirect_seq}

func private_state(p: Dictionary) -> Dictionary:
	var kit: Dictionary = KITS[p.role][p.slot]
	return {"weapon":kit.name,"slot":p.slot,"ammo":p.ammo[p.slot],"capacity":kit.capacity,
		"reload":p.reload/60.0,"cooldown":p.cooldown/60.0,"cd1":p.cd1/60.0,"cd2":p.cd2/60.0,
		"charges":p.charges,"recharge":p.recharge/60.0,"lightning":p.lightning,
		"blind":p.blind/60.0,"warning":p.warning,"obscured":p.obscured.duplicate(),
		"hit":p.hit,"hit_seq":p.hit_seq,"amount":p.amount,"incoming":p.incoming,
		"incoming_seq":p.incoming_seq,"received":p.received,"loss":p.loss,
		"stall_immunity":p.stall_immunity/60.0,"emp_immunity":p.emp_immunity/60.0}

func queue(p: Dictionary, command: String) -> String:
	if command not in ["fire","reload","swap","practice","ability1","ability2","lightning"]:
		return "Unknown action"
	if command in ["ability1","ability2","lightning"] and not settings.abilities:
		return "Abilities off"
	p.commands[command] = true
	return ""

func before():
	live.clear()
	for p in players.values():
		for key in TIMERS:
			p[key] = maxi(0,p[key]-1)
		if p.body and p.alive:
			live.append(p)
			p.start = p.body.position
			p.warning = ""
	_projectiles()
	for p in live:
		_equipment(p)
		p.commands.clear()

func after():
	for p in live:
		if p.body.hp <= 0:
			var source = players.get(p.attacker)
			if source and source.team != p.team:
				source.kills += 1
				source.hit_seq += 1
				source.hit = "ELIMINATION"

func _equipment(p: Dictionary):
	var kit: Dictionary = KITS[p.role][p.slot]
	if p.reload == 1:
		p.ammo[p.slot] = kit.capacity
	if "practice" in p.commands:
		_damage(p,p,99)
	if "swap" in p.commands:
		p.slot = 1-p.slot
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
		var end: Vector3 = eye + p.look*kit.reach
		var wall: Dictionary = p.body.ray(eye,end)
		if wall:
			end = wall.position
		var hit := _trace(p,eye,end)
		if kit.name == "Grenade pistol":
			_launch(p,"Grenade",eye,p.look*42 + p.body.velocity,90)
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
		var end: Vector3 = orb.position + orb.velocity*Pilot.DT
		var wall: Dictionary = p.body.ray(orb.position,end)
		if wall:
			end = wall.position - orb.velocity.normalized()*0.04
		var hit := _trace(p,orb.position,end)
		orb.position = hit.point if hit else end
		if hit or wall or orb.time == 0:
			orbs.erase(orb)
			for q in live:
				if p != q and (p.team != q.team or settings.friendly):
					if orb.position.distance_to(q.start) <= 4 and p.body.ray(orb.position,q.start).is_empty():
						_damage(p,q,48)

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
