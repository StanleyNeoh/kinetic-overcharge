extends RefCounted

# The host sweeps grenades on the same clock as missiles and pellets.
const Pilot = preload("res://pilot.gd")
const GUN := {"name":"Demolisher","reach":160,"power":55,"delay":42,"capacity":4,"reload":114}
const SPEED := 55.
const GRAVITY := 26.
const SPLASH := 18.
const FUSE := 90
const MINE_COOLDOWN := 2*60
const MINE_LIMIT := 5
const MINE_HOLD := 24
const MINE_ARM := 30
const MINE_HP := 20
const MINE_TRIGGER := 3.5
const MINE_SPLASH := 7.
const MINE_POWER := 70.

static func mine_count(combat, p: Dictionary) -> int:
	var count := 0
	for orb in combat.orbs:
		if orb.kind == "Mine" and orb.owner == p.id: count += 1
	return count

# A quick press and release can arrive in the same host tick. Consume the
# hold once at the threshold, so its eventual release never fires a round.
static func ability(combat, p: Dictionary):
	if p.body.tool_equipped or p.commands.get("slot",p.slot) or p.armor or "cancel_charge" in p.commands:
		p.mine_hold = 0
		return
	if "charge" in p.commands and not p.mine_hold: p.mine_hold = 1
	elif p.mine_hold: p.mine_hold += 1
	if p.mine_hold >= MINE_HOLD:
		p.mine_hold = 0
		for orb in combat.orbs.duplicate():
			if orb.kind == "Mine" and orb.owner == p.id: detonate(combat,p,orb)
		return
	var aim: Vector3
	if p.mine_hold and "release_charge" in p.commands:
		p.mine_hold = 0
		aim = p.commands.release_charge
	elif "ability1" in p.commands and not p.mine_hold:
		aim = p.commands.ability1
	else:
		return
	if p.mine_cd: return
	# The projectile list preserves launch order, including rounds in flight.
	if mine_count(combat,p) >= MINE_LIMIT:
		detonate(combat,p,combat._owned(p,"Mine"))
	p.mine_cd = MINE_COOLDOWN
	_launch(combat,p,p.start+p.body.eye_offset,aim,"Mine")

static func fire(combat, p: Dictionary, eye: Vector3, aim: Vector3):
	_launch(combat,p,eye,aim,"Grenade")
	if p.has("range_stats"): p.range_stats.shots += 1

static func _launch(combat, p: Dictionary, eye: Vector3, aim: Vector3, kind: String):
	var right := aim.cross(Vector3.UP).normalized()
	if not right.is_zero_approx(): aim = aim.rotated(right,deg_to_rad(2.))
	combat._launch(p,kind,eye,aim*SPEED,240)
	var orb: Dictionary = combat.orbs.back()
	orb.landed = false
	orb.spin = 0.
	if kind == "Mine": orb.hp = MINE_HP
	combat._burst(p,eye,"Launch")

static func watch(combat, p: Dictionary, orb: Dictionary):
	if orb.arm > 0:
		orb.arm -= 1
		if orb.arm: return
		combat._burst(p,orb.position,"Mine armed")
	var at: Vector3 = orb.position
	for q: Dictionary in combat.live:
		if at.distance_squared_to(q.start) > MINE_TRIGGER*MINE_TRIGGER: continue
		if q.team == p.team or q.body.hp <= 0 or combat.covered(p,at,q.start): continue
		detonate(combat,p,orb)
		return

static func detonate(combat, p: Dictionary, orb: Dictionary):
	if orb.hp <= 0: return
	orb.hp = 0
	combat.orbs.erase(orb)
	var at: Vector3 = orb.position
	combat._burst(p,at,"Mine")
	for q in combat.live:
		if q.body.hp <= 0 or (q != p and q.team == p.team and not combat.settings.friendly): continue
		var delta: Vector3 = q.start-at
		var power := mine_damage(delta.length())
		if power <= 0 or combat.covered(p,at,q.start): continue
		if combat.settings.knockback and not q.shield:
			combat._push(p,q,delta.normalized()*power*.3)
		if q == p: power = roundf(power*Pilot.Utility.SELF_DAMAGE_SCALE)
		combat._damage(p,q,power,false,q.shield>0,false,"Proximity Mine")
		q.incoming = -delta.normalized()
	for core in combat._cores():
		if core.team == p.team: continue
		var point: Vector3 = combat.core_point(core,at)
		var power := mine_damage(at.distance_to(point))
		if power > 0 and not combat.covered(p,at,point):
			combat._damage_beacon(p,core,power)

static func mine_damage(distance: float) -> float:
	return roundf(MINE_POWER*clampf((MINE_SPLASH-distance)/(MINE_SPLASH-MINE_TRIGGER),0.,1.))

static func step(combat, p: Dictionary, orb: Dictionary, targets := []):
	var mine: bool = orb.kind == "Mine"
	if mine and orb.landed:
		watch(combat,p,orb)
		return
	if orb.time <= 0:
		if mine: orb.hp = 0
		else: explode(combat,p,orb,{})
		combat.orbs.erase(orb)
		return
	if orb.time%3 == 0 and orb.trail[-1] != orb.position:
		orb.trail.append(orb.position)
		if orb.trail.size() > 5: orb.trail.remove_at(0)
	orb.spin += minf(19.,orb.velocity.length()*2.)*Pilot.DT
	orb.velocity.y -= GRAVITY*Pilot.DT
	var end: Vector3 = orb.position+orb.velocity*Pilot.DT
	var wall: Dictionary = p.body.ray(orb.position,end)
	if wall: end = wall.position
	var hit: Dictionary = combat._panel_hit(p,orb.position,end) if orb.get("dropping",false) else combat._trace(p,orb.position,end,.16,true,targets)
	if hit:
		orb.position = hit.point
		if mine:
			# A dome stops the round. A body hit drops it at the pilot's feet.
			if hit.get("beacon",{}).get("kind") == "Barrier":
				orb.hp = 0
				combat.orbs.erase(orb)
				return
			orb.position -= orb.velocity.normalized()*.04
			orb.dropping = true
			orb.velocity = Vector3.DOWN
			return
		if hit.has("player") and not orb.landed:
			if combat.TwinFang.catch_shot(combat,p,hit.player,orb.velocity.normalized()):
				combat.orbs.erase(orb)
				return
			var scale: float = combat._guard(hit.player,orb.velocity.normalized(),orb.get("reflected",false))
			if not scale:
				combat._reflect(orb,hit.player)
				return
			hit.scale = scale
		explode(combat,p,orb,hit)
		combat.orbs.erase(orb)
		return
	orb.position = end
	if not wall: return
	var normal: Vector3 = wall.normal
	if mine:
		if normal.y > .65:
			orb.position += normal*.15
			orb.normal = normal
			orb.landed = true
			orb.arm = MINE_ARM
			orb.velocity = Vector3.ZERO
			orb.trail.clear()
		else:
			orb.position += normal*.04
			orb.velocity = Vector3.DOWN.slide(normal)*maxf(1.,-orb.velocity.y)
		return
	orb.position += normal*.025
	if not orb.landed and normal.y > .45:
		orb.time = FUSE
		orb.landed = true
	var speed: float = -orb.velocity.dot(normal)
	orb.velocity = orb.velocity.slide(normal)*(.72 if speed>2. else .93)
	if speed>3.:
		orb.velocity = orb.velocity.rotated(normal,.105*sin(orb.spin))
		orb.velocity += normal*minf(8.,speed*(.32+.085*cos(orb.spin)))
	if orb.velocity.length() < .15: orb.velocity = Vector3.ZERO

static func explode(combat, p: Dictionary, orb: Dictionary, hit: Dictionary):
	var at: Vector3 = orb.position
	var power := 25. if orb.landed else 48.
	combat._burst(p,at,"Grenade")
	var victim: Dictionary = hit.get("player",{})
	# Resolve the impact last so splash never replaces direct-hit feedback.
	var targets: Array = combat.live
	if victim:
		targets = targets.duplicate()
		targets.erase(victim)
		targets.append(victim)
	var counted := false
	for q in targets:
		if q.body.hp <= 0 or (p != q and p.team == q.team and not combat.settings.friendly): continue
		var direct: bool = victim == q
		var delta: Vector3 = q.start-at
		var distance := delta.length()
		if not direct and (distance >= SPLASH or combat.covered(p,at,q.start)): continue
		var falloff := maxf(0.,1.-distance/SPLASH)
		var amount: float = GUN.power*hit.get("scale",1.) if direct and not orb.landed else roundf(power*falloff)
		if p == q: amount = roundf(amount*Pilot.Utility.SELF_DAMAGE_SCALE)
		if amount <= 0: continue
		var air: bool = direct and not orb.landed and not q.body.ground and not q.shield
		if air: p.airshot_until = combat.combat_tick+24
		if p.team != q.team and not q.shield and p.has("range_stats"):
			if not counted: p.range_stats.hits += 1
			if air: p.range_stats.airshots += 1
			counted = true
		if combat.settings.knockback and not q.shield:
			var impulse: Vector3 = orb.velocity.normalized()*28. if direct else delta.normalized()*falloff*22.
			if delta.y > .4 and distance < 2.5 and q.body.ground: impulse.y = maxf(impulse.y,22.)
			combat._push(p,q,impulse*(.55 if orb.landed else 1.))
		combat._damage(p,q,amount,air,q.shield>0,false,"Demolisher")
		if direct: q.last_damage_kind = "Roller" if orb.landed else "Direct grenade"
	for core in combat._cores():
		var point: Vector3 = combat.core_point(core,at)
		var distance := at.distance_to(point)
		var struck := is_same(hit.get("beacon"),core)
		if distance < SPLASH and (struck or not p.body.ray(at,point)):
			combat._damage_beacon(p,core,GUN.power if struck and not orb.landed else power*(1.-distance/SPLASH))
