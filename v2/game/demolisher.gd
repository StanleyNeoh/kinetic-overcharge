extends RefCounted

# The host sweeps grenades on the same clock as missiles and pellets.
const Pilot = preload("res://pilot.gd")
const GUN := {"name":"Demolisher","reach":160,"power":55,"delay":42,"capacity":4,"reload":114}
const SPEED := 55.
const GRAVITY := 26.
const SPLASH := 18.
const FUSE := 90
const MINE_COOLDOWN := 8*60
const WEB_TIME := 5*60
const WEB_REACH := 25.
const WEB_SLACK := .5
const CAPTURE := 10.

static func fire(combat, p: Dictionary, eye: Vector3, aim: Vector3):
	var web: bool = p.mine_loaded and combat.settings.abilities
	var right := aim.cross(Vector3.UP).normalized()
	if not right.is_zero_approx(): aim = aim.rotated(right,deg_to_rad(2.))
	combat._launch(p,"Web" if web else "Grenade",eye,aim*SPEED,240)
	var orb: Dictionary = combat.orbs.back()
	orb.landed = false
	orb.spin = 0.
	if web:
		p.mine_loaded = false
		p.mine_cd = MINE_COOLDOWN
	elif p.has("range_stats"): p.range_stats.shots += 1
	combat._burst(p,eye,"Launch")

static func detonate(combat,p: Dictionary,orb: Dictionary):
	combat.orbs.erase(orb)
	var at: Vector3 = orb.position
	var anchors := PackedVector3Array()
	# A rotated spherical sample stays well spread, even inside tight rooms.
	var phase := float(combat.combat_tick % 37)*TAU/37.
	for i in 20:
		var y := 1.-(i+.5)/10.
		var r := sqrt(1.-y*y)
		var angle := i*2.399963+phase
		var direction := Vector3(r*cos(angle),y,r*sin(angle))
		var hit: Dictionary = p.body.ray(at,at+direction*WEB_REACH)
		if hit: anchors.append(hit.position+hit.normal*.06)
	for q in combat.live:
		if q.team == p.team or q.shield or q.body.hp <= 0 or q.start.distance_to(at)>CAPTURE: continue
		if combat.covered(p,at,q.start) or q.body.web_lines: continue
		for j in anchors.size():
			var anchor := anchors[posmod(j+q.id,anchors.size())]
			if q.body.ray(q.start,anchor): continue
			q.body.web_lines.append({"at":anchor,"length":q.start.distance_to(anchor)+WEB_SLACK,"ticks":WEB_TIME})
			if q.body.web_lines.size() == 5: break
	combat._burst(p,at,"Grapple")

static func step(combat, p: Dictionary, orb: Dictionary):
	var web: bool = orb.kind == "Web"
	if orb.time <= 0:
		if web: detonate(combat,p,orb)
		else:
			explode(combat,p,orb,{})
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
	var hit: Dictionary = combat._trace(p,orb.position,end,.16)
	if hit:
		orb.position = hit.point
		if web:
			orb.position -= orb.velocity.normalized()*.04
			detonate(combat,p,orb)
			return
		if hit.has("player") and not orb.landed:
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
	if web:
		detonate(combat,p,orb)
		return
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
