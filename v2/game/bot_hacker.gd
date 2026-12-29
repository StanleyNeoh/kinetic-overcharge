extends RefCounted
# Each life owns a short-lived placement attempt. Team radar may suggest a
# route, but a direct round requires the pilot's own recognized target.
const Combat = preload("res://team_combat.gd")
const CLOUD := 15.
const BEACON_SETTLE := [0,5,3]
const RADIUS := Combat.BEACON_RADIUS
const HILL := Vector3(0,1,0)
var _site := {}
var _search := 0
var _exit := Vector3.ZERO
var _leave_until := 0
var _last_screen := -100
var _screen_since := 0
var _retry_screen := 0

enum State { READY, ACQUIRE, TRACK, SPLIT, SWITCH }
var state := State.READY
var _mark_target := 0
var _deadline := 0
var _retry_mark := 0

func _mark(p: Dictionary, bot, c: Dictionary, visible: bool) -> Dictionary:
	var at: Vector3 = p.body.position
	if not visible or p.slot or p.mark_cd or bot.image or bot.tick<_retry_mark or c.get("scanned",{}).has(bot.target):
		state = State.READY
		return {}
	for claim in c.get("claims",[]):
		if claim.kind=="mark" and claim.target==bot.target and claim.owner!=p.id:
			state = State.READY
			return {}
	if state not in [State.ACQUIRE,State.TRACK] or _mark_target!=bot.target:
		if p.ready_target!=bot.target or at.distance_to(bot.contact)<(20. if Combat.has_mirage(p) else 30.): return {}
		state = State.ACQUIRE
		_mark_target = bot.target
		_deadline = bot.tick+Combat.Marksman.LOCK+12
	if bot.tick>_deadline or (state==State.TRACK and not p.lock_ticks):
		state = State.READY
		_retry_mark = bot.tick+18
		return {}
	var plan := {"slot":0,"claim":_claim("mark",at,bot.contact,bot.target)}
	if p.lock_ticks:
		state = State.TRACK
		# The trigger is free while the sight holds the lock.
		return plan
	if p.ready_target==bot.target:
		plan.action = "ability1"
		plan.label = "mark"
		plan.direct = true
	return plan

func _mirage(p: Dictionary, bot, visible: bool, job: String) -> Dictionary:
	if not p.slot or not visible or p.body.position.distance_to(bot.contact)>Combat.Mirage.GUN.reach:
		state = State.READY
		return {}
	if not p.mirage:
		if p.mirage_cd or p.reload or p.ammo[1]<5: return {}
		state = State.SPLIT
		return {"slot":1,"action":"ability2","label":"mirage"}
	state = State.SPLIT
	if p.mirage.wait or job in ["anchor","escort","defend"] or bot.intent.get("assigned",false): return {}
	var spare: Dictionary = p.mirage.actor
	var healthier: bool = p.body.hp<45 and spare.body.hp>=p.body.hp+25
	var loaded: bool = (p.reload>30 or not p.ammo[1]) and spare.ammo[1]>=8 and spare.body.hp>=p.body.hp
	if not (healthier or loaded) or spare.blind or spare.freeze or spare.reload: return {}
	if not spare.body.ground or spare.body.position.distance_to(bot.contact)>Combat.Mirage.GUN.reach: return {}
	if bot.intent.mode=="hill" and _in_hill(p.body.position) and not _in_hill(spare.body.position): return {}
	state = State.SWITCH
	return {"slot":1,"action":"body_switch","label":"switch","busy":true}

func plan(teams, p: Dictionary, bot, order: Dictionary) -> Dictionary:
	if not teams.settings.abilities or p.role!="Hacker" or not p.alive or not p.body: return {}
	var body = p.body
	if body.hammer or body.tool_equipped or body.frozen or body.disabled or body.controlling_rocket(): return {}
	if p.blind or p.freeze or bot.flight.recovering or order.get("wait",false): return {}
	var job: String = order.get("job","")
	if job in ["cover","recover","withdraw"] or order.get("stage","")=="commit": return {}
	var c: Dictionary = order.get("context",{})
	var mode: String = c.get("mode","sandbox" if teams.phase=="sandbox" else teams.settings.mode)
	var visible: bool = bot.target!=0 and bot.seen>=bot.react_at and bot.tick-bot.sampled_at<=12
	var mirage := Combat.has_mirage(p)
	var marksman: bool = p.loadout.get("sniper")=="Marksman rifle"
	if mirage and p.slot:
		var split := _mirage(p,bot,visible,job)
		if split: return split
	elif marksman:
		var mark := _mark(p,bot,c,visible)
		if mark: return mark
	if marksman and mirage: return {}
	var threat: Vector3 = bot.contact if visible else c.get("threat",Vector3.ZERO)
	# Historical radar is useful for sensor placement longer than it is
	# useful for predicting which line an immediate crossing will expose.
	var current: bool = visible or c.get("contacts",{}).is_empty()
	if not current:
		for sample in c.contacts.values():
			if sample.at==threat and teams.sight_tick-sample.get("tick",teams.sight_tick)<45:
				current = true
				break
	if bot.target and not visible and not p.warning: return {}
	var allies := []
	for ally in teams.players.values():
		if ally.team==p.team and ally.id!=p.id and ally.alive and ally.body: allies.append(ally)
	if p.smoke_cd and bot.tick-_last_screen<=1 and not _exit.is_zero_approx():
		_leave_until = bot.tick+20
	if _leave_until>bot.tick and p.smoke_cd and job!="anchor":
		return {"move":_exit,"label":"escape"}
	if not mirage and bot.tick>=_retry_screen and not p.smoke_cd and not p.beacon_loaded and (not p.charging or p.warning):
		var screen := _smoke(teams,p,bot,c,mode,job,allies,threat if current else Vector3.ZERO)
		if screen: return screen
	if marksman or p.beacon_cd or p.reload or (p.slot and p.charging) or not p.ammo[0] or p.cooldown: return {}
	var own: Dictionary = teams.combat._owned(p,"Beacon")
	if bot.target:
		_site.clear()
		if visible and not own: return _direct(p,bot,c,allies)
		return {}
	if not body.ground or p.ammo[0]<2 or body.hp<35 or bot.tick<15: return {}
	if teams.phase=="live" and teams.timer<=120: return {}
	if job in ["entry","steal","intercept","relief"] and not order.get("hold",false): return {}
	return _plant(teams,p,bot,c,mode,job,allies,threat,own)

func _claim(kind: String, at: Vector3, focus: Vector3, target := 0) -> Dictionary:
	return {"kind":kind,"at":at,"focus":focus,"target":target}

func _reserved(c: Dictionary, id: int, kind: String, at: Vector3, radius: float) -> bool:
	for claim in c.get("claims",[]):
		if claim.owner!=id and claim.kind==kind and claim.at.distance_to(at)<radius: return true
	return false

func _in_hill(at: Vector3) -> bool:
	return at.y>=0 and at.y<=8 and Vector2(at.x,at.z).length()<=24.

# Same sphere and wall clipping as TeamCombat._smoke. Predict a short
# crossing too, so a carrier moving into the cloud can veto the cast.
func _cuts(body, center: Vector3, start: Vector3, end: Vector3) -> bool:
	var near := Geometry3D.get_closest_point_to_segment(center,start,end)
	return center.distance_to(near)<CLOUD and not body.ray(center,near)

func _safe(teams, p: Dictionary, c: Dictionary, allies: Array, center: Vector3, threat: Vector3) -> bool:
	if _reserved(c,p.id,"smoke",center,CLOUD*1.5): return false
	for claim in c.get("claims",[]):
		if claim.owner==p.id or claim.kind not in ["missile","sentry","beacon","coin","dash","mark","mine","vault","flash"]: continue
		if _cuts(p.body,center,claim.at,claim.focus): return false
	for cloud in teams.combat.clouds:
		if cloud.position.distance_to(center)<CLOUD: return false
	for ally in allies:
		var spot: Vector3 = ally.body.position
		if _cuts(p.body,center,spot,spot+ally.body.velocity*.55): return false
		var duty: String = c.get("jobs",{}).get(ally.id,"")
		var watching: bool = duty=="cover" or (ally.body.hp>=35 and not ally.body.hammer and ally.look.dot(spot.direction_to(threat))>.87)
		if watching and _cuts(p.body,center,spot,threat) and not p.body.ray(spot,threat): return false
	for gun in teams.combat.sentries:
		if gun.team!=p.team or not gun.ammo: continue
		var muzzle: Vector3 = gun.position
		if _cuts(p.body,center,muzzle,muzzle+gun.aim*Combat.SENTRY_RANGE): return false
		if muzzle.distance_to(threat)<=Combat.SENTRY_RANGE and _cuts(p.body,center,muzzle,threat) and not p.body.ray(muzzle,threat): return false
	for id in c.get("scanned",{}):
		var sample: Dictionary = c.get("contacts",{}).get(id,{})
		if sample and _cuts(p.body,center,sample.at,sample.at): return false
	return true

func _smoke(teams, p: Dictionary, bot, c: Dictionary, mode: String, job: String, allies: Array, threat: Vector3) -> Dictionary:
	var at: Vector3 = p.body.position
	var urgent: bool = p.warning!="" or p.tracked
	var exposed: bool = p.body.hp<35 and not p.armor
	var last: bool = mode=="hill" and teams.phase=="live" and teams.timer<=180 and _in_hill(at) and teams.wins[p.team]>=teams.wins[1-p.team]
	if threat==Vector3.ZERO:
		# Only a spotted hostile turret is public. Never query unseen targets.
		for gun in teams.combat.sentries:
			if gun.team!=p.team and gun.spotted.has(p.team) and at.distance_to(gun.position)<Combat.SENTRY_RANGE:
				threat = gun.position
				break
		if threat==Vector3.ZERO:
			if not urgent: return {}
			# A lock warning alone gives no bearing. Continue the present heading.
			threat = at
	var screen := Vector3.INF
	var best := 0.
	if urgent or ((exposed or last or bot.visible_count>=2) and at.distance_to(threat)<62. and not p.body.ray(at,threat)):
		if _safe(teams,p,c,allies,at,threat):
			screen = at
			best = 4.
	if not urgent:
		for ally in allies:
			var spot: Vector3 = ally.body.position
			if at.distance_to(spot)>52. or threat.distance_to(spot)<18.: continue
			var duty: String = c.get("jobs",{}).get(ally.id,"")
			var priority := 0.
			if ally.body.hammer or ally.body.hp<35 or duty=="withdraw": priority = 3.
			elif mode=="hill" and _in_hill(spot): priority = 2.5
			elif duty in ["entry","steal","relief"] or ally.tracked: priority = 2.
			if not priority or priority<=best or p.body.ray(spot,threat): continue
			if _cuts(p.body,at,spot,threat) and _safe(teams,p,c,allies,at,threat):
				screen = at
				best = priority
				continue
			var candidates := []
			if p.body.ground and job!="anchor" and (teams.phase!="live" or teams.timer>90):
				var midpoint := spot.move_toward(threat,clampf(spot.distance_to(threat)*.5,18.,36.))
				var near := Geometry3D.get_closest_point_to_segment(at,spot,threat)
				for point in [midpoint,near]:
					var delta: Vector3 = point-at
					delta.y = 0.
					if delta.length()>1.: candidates.append(bot.positions._step(p.body,delta.limit_length(9.)))
			for center: Vector3 in candidates:
				if not center.is_finite() or not _cuts(p.body,center,spot,threat): continue
				var value := priority-at.distance_to(center)*.08
				if value>best and _safe(teams,p,c,allies,center,threat):
					screen = center
					best = value
	if not screen.is_finite(): return {}
	# Bound both an approach that never gets there and a failed cast.
	if bot.tick-_last_screen>1: _screen_since = bot.tick
	_last_screen = bot.tick
	if bot.tick-_screen_since>60:
		_retry_screen = bot.tick+60
		return {}
	var claim := _claim("smoke",screen,threat)
	if screen.distance_to(at)>1.:
		return {"point":screen,"slot":1,"label":"screen","busy":true,"claim":claim}
	var heading: Vector3 = p.look if threat==at else threat.direction_to(at)
	heading.y = 0.
	if not p.body.ground:
		heading = p.body.velocity.normalized() if p.body.velocity.length()>5. else p.look
	if heading.is_zero_approx(): heading = Vector3.FORWARD
	heading = heading.normalized()
	var side := heading.cross(Vector3.UP).normalized()*float(bot.lane)
	for fake in [heading,side,-side]:
		if p.body.ray(at,at+fake*6.): continue
		for exit: Vector3 in [side,-side,heading]:
			if exit.dot(fake)>.4 or exit.is_zero_approx(): continue
			if p.body.ground and not bot.positions._step(p.body,exit*5.).is_finite(): continue
			if not p.body.ground and p.body.ray(at,at+exit*6.): continue
			if (last or job=="anchor") and not _in_hill(at+exit*6.): continue
			_exit = exit
			var result := {"aim":fake,"slot":1,"action":"ability2","label":"smoke",
				"busy":true,"aligned":.94,"claim":claim}
			if p.body.ground and p.look.dot(fake)<.94: result.hold = true
			else: result.move = exit
			return result
	return {}

func _clear(p: Dictionary, allies: Array, eye: Vector3, end: Vector3) -> bool:
	for ally in allies:
		var spot: Vector3 = ally.body.position
		var hit := Geometry3D.get_closest_point_to_segment(spot,eye,end)
		if absf(hit.y-spot.y)<1.1 and Vector2(hit.x-spot.x,hit.z-spot.z).length()<.75: return false
	return not p.body.ray(eye,end)

func _direct(p: Dictionary, bot, c: Dictionary, allies: Array) -> Dictionary:
	var eye: Vector3 = p.body.position+p.body.eye_offset
	var range_to_target := eye.distance_to(bot.contact)
	if p.slot and range_to_target<15.: return {}
	if bot.wounded_target and bot.target!=c.get("holder",0): return {}
	if not _clear(p,allies,eye,bot.contact): return {}
	for claim in c.get("claims",[]):
		if claim.owner==p.id: continue
		if claim.kind in ["beacon","missile"] and claim.target==bot.target: return {}
		if claim.kind=="smoke" and _cuts(p.body,claim.at,eye,bot.contact): return {}
	if bot.seen<bot.react_at+BEACON_SETTLE[bot.difficulty]:
		return {"slot":0,"label":"settle","busy":true}
	# Leave aim to the normal target estimate, including drift and reaction.
	return {"slot":0,"action":"beacon","direct":true,"busy":true,"label":"beacon",
		"claim":_claim("beacon",bot.contact,bot.contact,bot.target)}

func _covered(teams, p: Dictionary, c: Dictionary, point: Vector3) -> bool:
	if _reserved(c,p.id,"beacon",point,RADIUS) or _reserved(c,p.id,"smoke",point,CLOUD): return true
	for core in teams.combat.beacons:
		if core.team==p.team and point.distance_to(core.position)<RADIUS: return true
	for cloud in teams.combat.clouds:
		if point.distance_to(cloud.position)<cloud.radius and not p.body.ray(cloud.position,point): return true
	return false

func _routes(bot, c: Dictionary, mode: String, job: String, threat: Vector3) -> Array:
	var focus := threat
	if mode=="hill": focus = HILL
	if mode=="ctf":
		focus = c.get("home",bot.goal) if job in ["defend","intercept","escort"] else c.get("away",bot.goal)
	var habit: Dictionary = bot.positions.read(bot.tick)
	if habit.count>=2 and habit.confidence>=.6: focus = habit.approach
	if focus==Vector3.ZERO: focus = bot.goal
	var front := Vector3.FORWARD*float(bot.side)
	# Approach before the fork, both sides, and the high route.
	var routes := [focus,focus+front*22.,focus+front*28.+Vector3.RIGHT*16.,
		focus+front*28.+Vector3.LEFT*16.,focus+front*20.+Vector3.UP*15.]
	if threat!=Vector3.ZERO and threat!=focus: routes.push_front(threat)
	return routes

func _find_site(teams, p: Dictionary, bot, c: Dictionary, allies: Array, routes: Array) -> Dictionary:
	var eye: Vector3 = p.body.position+p.body.eye_offset
	var blind := []
	var samples := []
	var faces := []
	for spot: Vector3 in routes:
		if spot.distance_to(eye)>120. or _covered(teams,p,c,spot): continue
		samples.append(spot)
		var wall: Dictionary = p.body.ray(eye,spot)
		if wall:
			blind.append(spot)
			faces.append(wall)
		if bot.difficulty>0:
			var floor_hit: Dictionary = p.body.ray(eye,spot+Vector3.DOWN*6.)
			if floor_hit: faces.append(floor_hit)
	if blind.is_empty() and not p.warning: return {}
	var best := {}
	var high := 0.
	for face in faces:
		var at: Vector3 = face.position+face.normal*.18
		if eye.distance_to(at)<3. or not _clear(p,allies,eye,at): continue
		if _reserved(c,p.id,"beacon",at,20.): continue
		var points := 0.
		var hidden := false
		for spot: Vector3 in samples:
			var distance := at.distance_to(spot)
			if distance>=RADIUS: continue
			points += 1.-distance/RADIUS
			if spot in blind:
				hidden = true
				points += 1.5
				# Prefer the reverse face. The scan crosses the wall, return fire cannot.
				if p.body.ray(spot,at): points += 1.
		if not hidden and not p.warning: continue
		points += .4*p.look.dot(eye.direction_to(at))
		if points>high:
			high = points
			best = {"at":at,"impact":face.position,"focus":samples[0],"born":bot.tick}
	return best

func _plant(teams, p: Dictionary, bot, c: Dictionary, mode: String, job: String, allies: Array, threat: Vector3, own: Dictionary) -> Dictionary:
	# Retain existing coverage while it actually supplies a live contact.
	if own:
		for id in c.get("scanned",{}):
			var contact: Dictionary = c.get("contacts",{}).get(id,{})
			if contact and own.position.distance_to(contact.at)<RADIUS: return {}
	if _site and bot.tick-_site.born>52:
		_site.clear()
		_search = bot.tick+90
	if not _site:
		if bot.tick<_search: return {}
		_search = bot.tick+36
		var routes := _routes(bot,c,mode,job,threat)
		if own and own.position.distance_to(routes[0])<RADIUS: return {}
		_site = _find_site(teams,p,bot,c,allies,routes)
		if not _site: return {}
	var eye: Vector3 = p.body.position+p.body.eye_offset
	var aim := eye.direction_to(_site.impact)
	var hit: Dictionary = p.body.ray(eye,_site.impact+aim)
	if not hit or hit.position.distance_to(_site.impact)>.5 or not _clear(p,allies,eye,_site.at) \
		or _covered(teams,p,c,_site.focus) or _reserved(c,p.id,"beacon",_site.at,20.):
		_site.clear()
		return {}
	var claim := _claim("beacon",_site.at,_site.focus)
	if own:
		return {"slot":0,"action":"ability1","label":"recall","busy":true,"claim":claim}
	return {"aim":aim,"slot":0,"action":"beacon","label":"beacon","hold":true,
		"aligned":.99997,"busy":true,"claim":claim}
