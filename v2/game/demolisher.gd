extends RefCounted

# The host sweeps grenades on the same clock as missiles and pellets.
const Pilot = preload("res://pilot.gd")
const GUN := {"name":"Demolisher","reach":160,"power":55,"delay":42,"capacity":4,"reload":114}
const SPEED := 55.
const GRAVITY := 26.
const SPLASH := 18.
const FUSE := 90
const MINE_COOLDOWN := 1200
const MINE_LIFE := 900
const ARM := 30
const TRIGGER := 6.
const GRAPPLE_SPEED := 65.
const HOLD := 150

static func fire(combat, p: Dictionary, eye: Vector3, aim: Vector3):
	var sticky: bool = p.mine_loaded and combat.settings.abilities
	var kind := "Mine" if sticky else "Grenade"
	combat._launch(p,kind,eye,aim*SPEED,240)
	var orb: Dictionary = combat.orbs.back()
	orb.target = 0
	orb.landed = false
	if sticky:
		p.mine_loaded = false
		p.mine_cd = MINE_COOLDOWN
		orb.hook = eye
		orb.attached = false
	elif p.has("range_stats"): p.range_stats.shots += 1
	combat._burst(p,eye,"Launch")

static func step(combat, p: Dictionary, orb: Dictionary):
	var sticky: bool = orb.kind == "Mine"
	if orb.time <= 0:
		if not sticky: explode(combat,p,orb,{})
		combat.orbs.erase(orb)
		return
	if sticky and orb.landed:
		mine_step(combat,p,orb)
		return
	if orb.time%3 == 0 and orb.trail[-1] != orb.position:
		orb.trail.append(orb.position)
		if orb.trail.size() > 5: orb.trail.remove_at(0)
	orb.velocity.y -= GRAVITY*Pilot.DT
	var end: Vector3 = orb.position+orb.velocity*Pilot.DT
	var wall: Dictionary = p.body.ray(orb.position,end)
	if wall: end = wall.position
	if sticky or orb.landed:
		var panel: Dictionary = combat._panel_hit(p,orb.position,end)
		if panel:
			orb.position = panel.point
			if not sticky: explode(combat,p,orb,panel)
			combat.orbs.erase(orb)
			return
	if not sticky and not orb.landed:
		var hit: Dictionary = combat._trace(p,orb.position,end,.16)
		if hit:
			orb.position = hit.point
			if hit.has("player"):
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
	orb.position += normal*.025
	if sticky:
		orb.landed = true
		orb.position += normal*.15
		orb.hook = orb.position
		orb.hp = 30
		orb.time = MINE_LIFE
		orb.velocity = Vector3.ZERO
		orb.trail.clear()
		return
	if not orb.landed and normal.y > .45:
		orb.time = FUSE
		orb.landed = true
	var speed: float = -orb.velocity.dot(normal)
	orb.velocity = orb.velocity.slide(normal)*(.72 if speed>2. else .93)
	if speed>3.: orb.velocity += normal*minf(8.,speed*.32)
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
		var amount: float = GUN.power*hit.get("scale",1.) if direct else roundf(power*falloff)
		if p == q: amount = roundf(amount*Pilot.Utility.SELF_DAMAGE_SCALE)
		if amount <= 0: continue
		var air: bool = direct and not q.body.ground and not q.shield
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
		if direct: q.last_damage_kind = "Direct grenade"
	for core in combat._cores():
		var point: Vector3 = combat.core_point(core,at)
		var distance := at.distance_to(point)
		var struck := is_same(hit.get("beacon"),core)
		if distance < SPLASH and (struck or not p.body.ray(at,point)):
			combat._damage_beacon(p,core,GUN.power if struck and not orb.landed else power*(1.-distance/SPLASH))

static func mine_step(combat, p: Dictionary, mine: Dictionary):
	if mine.time > MINE_LIFE-ARM: return
	if not mine.target:
		var nearest := TRIGGER
		for q in combat.live:
			if q.team == mine.team or q.body.hp <= 0 or q.shield: continue
			var distance: float = mine.position.distance_to(q.start)
			if distance > nearest or p.body.ray(mine.position,q.start): continue
			mine.target = q.id
			mine.life = q.spawn_id
			nearest = distance
		if not mine.target: return
		combat._burst(p,mine.position,"Grapple")
	var victim: Dictionary = combat._combatant(mine.target)
	if not victim or not victim.body or not victim.alive or victim.spawn_id != mine.life or victim.team == mine.team or victim.body.hp <= 0 or p.body.ray(mine.position,victim.start):
		combat.orbs.erase(mine)
		return
	if not mine.attached:
		if mine.position.distance_to(victim.start) > TRIGGER+2.:
			combat.orbs.erase(mine)
			return
		mine.hook = mine.hook.move_toward(victim.start,GRAPPLE_SPEED*Pilot.DT)
		if mine.hook.distance_to(victim.start) > .4: return
		mine.attached = true
		mine.time = HOLD
	mine.hook = victim.start
	victim.body.snare = mine.position
	victim.snared = mine.time
