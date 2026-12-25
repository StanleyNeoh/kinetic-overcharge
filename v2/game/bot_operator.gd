extends RefCounted

# One planner per life. A reservation denotes an intended lane only. The
# coordinator still checks the pilot's own weapon before counting cover.
const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const Teams = preload("res://team_match.gd")
const Grenade = Combat.Demolisher
const Cannon = Combat.Autocannon
enum State { READY, LOAD, LAUNCH, TRACK, DEPLOY, RECALL }
var state := State.READY
var _web_target := 0
var _web_spawn := -1
var _deadline := 0
var _retry := 0
var _dome_retry := 0
var _site := {}
var _next_search := 0
var _issued := false
var _release := false
var _watch_until := 0
var _watch := Vector3.INF
var _post := Vector3.INF
var _claims := []
var _lock_until := 0
var _tracking := 0
var _guarding := 0

func _claimed(p: Dictionary, kind: String, at: Vector3, focus: Vector3, target := 0) -> bool:
	for claim in _claims:
		if claim.get("owner",0) == p.id: continue
		if claim.kind == "smoke":
			var near := Geometry3D.get_closest_point_to_segment(claim.at,at,focus)
			if near.distance_to(claim.at)<15. and not p.body.ray(near,claim.at): return true
		if claim.kind != kind: continue
		if kind in ["missile","web"]:
			if target == claim.target: return true
		elif claim.at.distance_to(at)<9. or claim.focus.distance_to(focus)<9.: return true
	return false

# Solve the low arc against the sampled velocity. The host adds two
# degrees on launch and applies gravity before each displacement.
static func grenade_offset(delta: Vector3, velocity: Vector3, age: float) -> Vector3:
	var aim := delta
	for i in 5:
		var t := minf(1.8,aim.length()/Grenade.SPEED)
		aim = delta+velocity*(age+t)+Vector3.UP*(.5*Grenade.GRAVITY*t*(t+Pilot.DT))
	var right := aim.cross(Vector3.UP).normalized()
	if not right.is_zero_approx(): aim = aim.rotated(right,deg_to_rad(-2.))
	return aim-delta

func safe_shot(teams, p: Dictionary, at: Vector3, distance: float) -> bool:
	var radius := Cannon.SPLASH if p.slot else Grenade.SPLASH
	if not p.slot and distance<radius and not p.mine_loaded: return false
	if not teams.settings.friendly: return true
	var eye: Vector3 = p.body.position+p.body.eye_offset
	for ally in teams.players.values():
		if ally.team!=p.team or ally.id==p.id or not ally.alive or not ally.body: continue
		var next: Vector3 = ally.body.position+ally.body.velocity*minf(.5,distance/(Cannon.SPEED if p.slot else Grenade.SPEED))
		if next.distance_to(at)<radius or Geometry3D.get_closest_point_to_segment(next,eye,at).distance_to(next)<1.: return false
	return true

func _web(teams, p: Dictionary, bot, order: Dictionary, visible: bool) -> Dictionary:
	var body: Pilot = p.body
	var at: Vector3 = bot.contact
	var distance := body.position.distance_to(at)
	var flying: Dictionary = teams.combat._owned(p,"Web")
	var same: bool = _web_target==bot.target and _web_spawn==bot.target_spawn
	if flying:
		if state==State.LAUNCH: _deadline = bot.tick+75
		if not same or not visible or p.slot or bot.tick>_deadline:
			state = State.READY
			return {}
		state = State.TRACK
		var follow := {"slot":0,"claim":{"kind":"web","target":bot.target,"at":body.position,"focus":at}}
		var gap: float = flying.position.distance_to(at)
		if gap<Grenade.CAPTURE*.65 and not body.ray(flying.position,at):
			follow.action = "ability1"
			follow.label = "burst_web"
		return follow
	if state==State.TRACK:
		# Wait for one observation of the impact before switching weapons.
		if visible and same and bot.sampled_at<bot.tick and bot.tick<_deadline: return {"slot":0}
		state = State.READY
	var abort: bool = not visible or bot.webbed or p.mine_cd or p.reload or not p.ammo[0] or distance<11. or distance>55. \
		or (order.get("job","")=="steal" and order.get("supported",false)) \
		or order.get("wait",false) or order.get("job","") in ["cover","withdraw"] or _claimed(p,"web",body.position,at,bot.target)
	if state in [State.LOAD,State.LAUNCH] and (not same or bot.tick>_deadline or abort):
		state = State.READY
		_retry = bot.tick+24
	if abort or bot.tick<_retry:
		if p.mine_loaded and not p.slot: return {"action":"ability1","label":"unload_web"}
		return {}
	if state not in [State.LOAD,State.LAUNCH]:
		if p.cooldown>12 or (p.slot and bot.tick<bot.next_swap) or not safe_shot(teams,p,at,distance): return {}
		if not body.ray(at,at+Vector3.DOWN*Grenade.WEB_REACH) and not body.ray(at,at+body.position.direction_to(at)*Grenade.WEB_REACH): return {}
		_web_target = bot.target
		_web_spawn = bot.target_spawn
		_deadline = bot.tick+48
		state = State.LOAD
	var plan := {"slot":0,"busy":true,"claim":{"kind":"web","target":bot.target,"at":body.position,"focus":at}}
	if p.slot: return plan
	if not p.mine_loaded:
		plan.action = "ability1"
		plan.label = "load_web"
	else:
		state = State.LAUNCH
		if p.cooldown<=1 and safe_shot(teams,p,at,distance):
			plan.action = "fire"
			plan.direct = true
			plan.label = "web"
	return plan

func _dome(teams, p: Dictionary, bot, order: Dictionary, visible: bool) -> Dictionary:
	var body: Pilot = p.body
	if state in [State.DEPLOY,State.RECALL]: state = State.READY
	if p.barrier_cd or p.casting or p.salvo or bot.tick<_dome_retry or order.get("wait",false): return {}
	var job: String = order.get("job","")
	if job in ["cover","withdraw"] or (p.reload and not p.slot): return {}
	var dome: Dictionary = teams.combat._owned(p,"Barrier")
	if dome:
		if body.position.distance_to(dome.position)<Cannon.RADIUS*2. or (visible and not p.slot): return {}
		for ally in teams.players.values():
			if ally.team==p.team and ally.alive and ally.body and ally.body.position.distance_to(dome.position)<Cannon.RADIUS+2.: return {}
		state = State.RECALL
		return {"slot":1,"action":"ability2","label":"recall_dome"}
	if not body.ground or not visible or body.position.distance_to(bot.contact)<6.: return {}
	var protect: bool = job in ["anchor","escort","defend","support"] or body.hp<60 or bot.visible_count>1
	if not protect and body.position.distance_to(bot.contact)>30.: return {}
	if body.velocity.length()>15. or body.position.direction_to(bot.contact).dot(p.look)<.85: return {}
	var ahead: Vector3 = body.position+p.look.slide(Vector3.UP).normalized()*2.5
	if body.ray(body.position,ahead): return {}
	var floor_hit := body.ray(ahead,ahead+Vector3.DOWN*4.)
	if not floor_hit or floor_hit.normal.y<.7: return {}
	var center: Vector3 = floor_hit.position
	for other in teams.combat.barriers:
		if other.team==p.team and other.position.distance_to(center)<Cannon.RADIUS*2.: return {}
	for claim in _claims:
		if claim.kind=="dome" and claim.owner!=p.id and claim.at.distance_to(center)<Cannon.RADIUS*2.: return {}
	state = State.DEPLOY
	if p.slot: _dome_retry = bot.tick+24
	return {"slot":1,"action":"ability2","label":"dome","claim":{"kind":"dome","at":center,"focus":bot.contact,"target":0}}

func _pressure(teams, p: Dictionary, bot, order: Dictionary, at: Vector3) -> bool:
	if order.get("stage","") in ["commit","engage"]: return true
	var contacts: Dictionary = order.get("context",{}).get("contacts",{})
	for id in contacts:
		if id==bot.target or teams.sight_tick-contacts[id].tick>12: continue
		if contacts[id].at.distance_to(at)<Combat.BLAST_RADIUS.Missile and not p.body.ray(at,contacts[id].at):
			return true
	for ally in teams.players.values():
		if ally.team!=p.team or ally.id==p.id or not ally.alive or not ally.body: continue
		if (ally.body.hammer or ally.body.hp<35) and at.distance_to(ally.body.position)<18.: return true
	return false

# Keep the launcher free for a guideable crossing. The lookahead uses only
# the measured contact velocity, not the opponent's live body or its inputs.
func _lock(teams, p: Dictionary, bot, order: Dictionary) -> Dictionary:
	var casting: bool = p.casting == "Lock"
	if not bot.target or bot.seen<bot.react_at or p.armor or p.missile or not p.ammo[0] or p.reload or p.charging: return {}
	if casting and p.target != bot.target: return {}
	var body: Pilot = p.body
	var origin := body.position
	var v: Vector3 = bot.observed_velocity
	var at: Vector3 = bot.contact+v*clampf((bot.tick-bot.sampled_at)/60.,0.,.2)
	var distance := origin.distance_to(at)
	var aim := origin.direction_to(at+bot.aim_error)
	var turn: float = p.look.angle_to(aim)/bot.TURN[bot.difficulty]
	var delay: float = p.windup if casting else Combat.LOCK_TICKS+turn
	var lead := v*(delay/60.)
	var future := at+lead
	var launch := origin+body.velocity*(delay/60.)
	var impact := future+v*minf(.5,launch.distance_to(future)/Combat.MISSILE_SPEED)
	var eta := delay+launch.distance_to(impact)*60./Combat.MISSILE_SPEED
	if distance<9. or distance>90. or future.distance_to(launch)>90.: return {}
	var combat: Combat = teams.combat
	if not casting:
		var mobile := v.slide(origin.direction_to(at)).length()>6. or absf(at.y-origin.y)>4.
		var priority: bool = bot.image.is_empty() and (bot.wounded_target or teams.carriers[p.team]==bot.target)
		if _guarding==bot.target or (not priority and (distance<13. or order.get("wait",false))): return {}
		var overlap := _pressure(teams,p,bot,order,at)
		if not (mobile or priority or overlap or p.cooldown>Combat.LOCK_TICKS or distance>32.): return {}
		if p.ammo[0]==1 and not (priority or mobile or overlap): return {}
		if teams.phase=="live" and teams.timer>0 and teams.timer<eta: return {}
		if _claimed(p,"missile",impact,launch,bot.target): return {}
		if p.ready_target and p.ready_target!=bot.target and turn<1.: return {}
		if p.slot==1 and distance<24. and not (priority or overlap): return {}
	if body.ray(origin,at) or body.ray(launch,future) or body.ray(launch,impact): return {}
	if combat._smoke(p,origin,at) or combat._smoke(p,launch,impact): return {}
	for beacon in combat.beacons:
		if beacon.team==p.team: continue
		# A hidden emitter has no effect on the decision. It can still spoil
		# an actual launch, as it can for a human.
		if beacon.discovery.get(p.id,0)<Combat.BEACON_REVEAL and not is_same(bot.core,beacon): continue
		var near := Geometry3D.get_closest_point_to_segment(beacon.position,launch,impact)
		if near.distance_to(beacon.position)<=Combat.BEACON_RADIUS: return {}
	if teams.settings.friendly:
		for ally in teams.players.values():
			if ally.team!=p.team or ally.id==p.id or not ally.alive or not ally.body: continue
			var next: Vector3 = ally.body.position+ally.body.velocity*minf(eta/60.,.55)
			if next.distance_to(impact)<Combat.BLAST_RADIUS.Missile and not body.ray(next,impact): return {}
			if Geometry3D.get_closest_point_to_segment(next,launch,impact).distance_to(next)<1.: return {}
	var plan := {"aim":aim,"busy":true,"slot":0,"claim":{"kind":"missile","target":bot.target,"at":impact,"focus":launch}}
	if casting: return plan
	if _tracking!=bot.target or bot.tick>_lock_until+75:
		_tracking = bot.target
		_lock_until = bot.tick+36
	if bot.tick>_lock_until: return {}
	if p.ready_target==bot.target and combat._missile_ready(p):
		plan.action = "ability1"
		plan.label = "missile"
		plan.aligned = .985
	return plan

func _inside(at: Vector3) -> bool:
	return at.y>=0. and at.y<=8. and Vector2(at.x,at.z).length()<=Teams.HILL_RADIUS

func _floor(body: Pilot, wish: Vector3, hill: bool) -> Vector3:
	var hit := body.ray(wish+Vector3.UP*.35,wish+Vector3.DOWN*1.4)
	if not hit or hit.normal.y<.86: return Vector3.INF
	var at: Vector3 = hit.position+Vector3.UP*.904
	if body.out_of_bounds(at) or (hill and not _inside(at)): return Vector3.INF
	if body.test_move(body.global_transform.translated(Vector3.UP*.03),at-body.position): return Vector3.INF
	var mid := body.position.lerp(at,.5)
	if not body.ray(mid,mid+Vector3.DOWN*1.25): return Vector3.INF
	for pad in body.channels:
		if Pilot.Arena.in_channel(at,pad,body.lower_limit==-1.): return Vector3.INF
	return at

func _lane_open(combat: Combat, p: Dictionary, gun: Vector3, lane: Vector3) -> bool:
	if gun.distance_to(lane)>Combat.SENTRY_RANGE or gun.distance_to(lane)<3.: return false
	if _claimed(p,"sentry",gun,lane): return false
	if combat.settings.friendly:
		for ally in combat.players.values():
			if ally.team!=p.team or ally.id==p.id or not ally.alive or not ally.body: continue
			var near := Geometry3D.get_closest_point_to_segment(ally.body.position,gun,lane)
			if near.distance_to(ally.body.position)<1.: return false
	for other in combat.sentries:
		if other.team!=p.team or not other.ammo: continue
		if gun.distance_to(other.position)<9.: return false
		if other.position.distance_to(lane)<Combat.SENTRY_RANGE and other.aim.dot(other.position.direction_to(lane))>.85 and not p.body.ray(other.position,lane):
			return false
	return not combat._smoke(p,gun,lane) and not combat._bullet_wall(p.body,gun,lane-gun)

# An enemy approaching the lane may see over a low lip or along the flank.
# Favor sites discovered only after the approach is committed. The bullet
# sweep also rejects a small rail touching the round but missing a thin ray.
func _score(teams, p: Dictionary, bot, stand: Vector3, lane: Vector3, entry: Vector3, priority: bool, center: Vector3):
	var body: Pilot = p.body
	var heading := stand.direction_to(lane)
	var at := Combat.sentry_position(body,stand,heading)
	if not at.is_finite() or not _lane_open(teams.combat,p,at,lane): return
	var mode: String = bot.intent.get("mode",teams.settings.mode)
	if mode=="ctf" and at.distance_to(center)<4.: return
	var cost: float = stand.distance_to(body.position)*4.+p.look.angle_to(heading)/bot.TURN[bot.difficulty]
	var spin := maxf(Combat.SPIN_START,heading.angle_to(at.direction_to(lane))*60./Combat.SENTRY_TURN_RATE)
	var first := cost+spin+at.distance_to(lane)*60./Combat.BULLET_SPEED
	if teams.phase=="live" and teams.timer>0 and first>=teams.timer: return
	var hidden := 0.
	for eye: Vector3 in [entry+Vector3.UP*.6,entry+Vector3.UP*8.,entry.lerp(lane,.5)+Vector3.UP*.6]:
		if body.ray(eye,at): hidden += 1.
	var value := hidden*1.3-first*.018
	if priority: value += 1.65
	if body.ray(entry,stand): value += .45
	if mode=="hill" and Vector2(stand.x,stand.z).length()>Teams.HILL_RADIUS-1.: value -= 2.
	if value>_site.get("score",-INF):
		_site = {"stand":stand,"lane":lane,"gun":at,"score":value,"until":bot.tick+105}

# A reachable touch takes precedence over setting up. Defend a loose
# hammer when someone else is already closer, or screen a partner's steal.
func _hammer(teams, p: Dictionary, order: Dictionary) -> Vector3:
	var job: String = order.get("job","solo")
	if job not in ["defend","watch","support"] or teams.carriers[p.team]: return Vector3.INF
	var origin: Vector3 = p.body.position
	if teams.combat.loose_hammers:
		for drop in teams.combat.loose_hammers.values():
			var distance := origin.distance_to(drop.position)
			if not drop.landed or distance<7. or distance>22.: continue
			for q in teams.players.values():
				if q.team==p.team and q.alive and q.body and q.body.position.distance_to(drop.position)+2.<distance:
					return drop.position
		return Vector3.INF
	var home: Vector3 = Teams.BASES[p.team]
	if job=="defend" and origin.distance_to(home)<20.: return home
	var away: Vector3 = Teams.BASES[1-p.team]
	if job=="support" and not teams.carriers[1-p.team] and origin.distance_to(away)<22. and origin.distance_to(away)>7.:
		if "steal" in order.get("context",{}).get("jobs",{}).values(): return away
	return Vector3.INF

func _search(teams, p: Dictionary, bot, order: Dictionary, mode: String):
	var body: Pilot = p.body
	var origin := body.position
	var hill := mode=="hill"
	var front := Vector3.FORWARD*float(bot.side)
	var right := front.cross(Vector3.UP)*float(order.get("lane",bot.lane))
	var center := origin
	var context: Dictionary = order.get("context",{})
	var threat: Vector3 = context.get("threat",Vector3.ZERO)
	var habit: Dictionary = bot.positions.read(bot.tick)
	var repeated: bool = habit.count>=2 and habit.confidence>=.60
	if repeated: threat = habit.approach
	if hill:
		center = Vector3(0,1,0)
	elif mode=="ctf":
		center = _hammer(teams,p,order)
		if center==Teams.BASES[1-p.team]: front = -front
		center.y = maxf(center.y,origin.y)
	else:
		# Without a fixed objective, a distant radar blip or an old fight
		# isn't enough reason to leave the minigun behind. Only set up on
		# the threatened lane, never on an unrelated empty alternative.
		if not repeated:
			threat = Vector3.ZERO
			for hit in context.get("contacts",{}).values():
				if teams.sight_tick-hit.tick>24: continue
				if threat==Vector3.ZERO or origin.distance_to(hit.at)<origin.distance_to(threat): threat = hit.at
			if threat==Vector3.ZERO and bot.last_contact and bot.tick-bot.last_contact<42: threat = bot.contact
		if threat==Vector3.ZERO or origin.distance_to(threat)>40. or origin.distance_to(threat)<10.: return
		if teams.phase=="live" and teams.timer<240 and teams.wins[p.team]<teams.wins[1-p.team]: return
	var span := 6. if mode=="ctf" else 14.
	var lanes := [center+(front+right)*span,center+(front-right)*span]
	if threat!=Vector3.ZERO and center.distance_to(threat)>5.:
		var toward := (threat-center).slide(Vector3.UP).normalized()
		var index := 0 if toward.dot(right)>0. else 1
		lanes[index] = center+toward*minf(center.distance_to(threat),span*1.4)
		if index: lanes.reverse()
	var stands := [origin]
	for offset: Vector3 in [right*4.,-right*4.,front*4.,-front*4.]:
		var stand := _floor(body,origin+offset,hill)
		if stand.is_finite(): stands.append(stand)
		if stands.size()>=3+bot.difficulty: break
	var fixed := hill or mode=="ctf"
	if not fixed: lanes[0] = threat
	for i in (2 if fixed else 1):
		var lane: Vector3 = lanes[i]
		var approach := lane+center.direction_to(lane)*20.
		for stand: Vector3 in stands:
			_score(teams,p,bot,stand,lane,approach,i==0 and threat!=Vector3.ZERO,center)
	if _site:
		_site.center = center
		_watch = lanes[1] if _site.lane==lanes[0] else lanes[0]
		_post = Vector3.INF
		var far := _floor(body,origin+(_watch-origin).slide(Vector3.UP).normalized()*8.,hill)
		if far.is_finite(): stands.append(far)
		for stand: Vector3 in stands:
			if stand.distance_to(_site.gun)>4. and (not _post.is_finite() or stand.distance_to(_site.gun)>_post.distance_to(_site.gun)) and not body.ray(stand+body.eye_offset,_watch):
				_post = stand

func _service(teams, p: Dictionary, bot, gun: Dictionary, hill: bool) -> Dictionary:
	var body: Pilot = p.body
	if _issued:
		_issued = false
		_watch_until = bot.tick+150
		_site = {}
	if not gun.ammo:
		if teams.combat._can_pickup(p,gun): return {"slot":1,"busy":true,"hold":true}
		if body.position.distance_to(gun.position)>10.: return {}
		var stand := _floor(body,gun.position,hill)
		if stand.is_finite(): return {"point":stand,"busy":true}
	elif bot.tick<_watch_until and _watch.is_finite():
		var plan := {"aim":(body.position+body.eye_offset).direction_to(_watch)}
		if _post.is_finite() and _post.distance_to(body.position)<9. and not body.ray(body.position,_post):
			plan.point = _post
		return plan
	return {}

func _place(teams, p: Dictionary, bot, order: Dictionary, mode: String) -> Dictionary:
	var body: Pilot = p.body
	if _issued:
		# The engine rejected the request. Reconsider after the action settles.
		_issued = false
		_site = {}
		_next_search = bot.tick+60
	if not _site and bot.tick>=_next_search:
		_next_search = bot.tick+50
		_search(teams,p,bot,order,mode)
	if not _site: return {}
	if bot.tick>_site.until or _claimed(p,"sentry",_site.gun,_site.lane):
		_site = {}
		_next_search = bot.tick+35
		return {}
	var claim := {"kind":"sentry","target":0,"at":_site.gun,"focus":_site.lane}
	var plan := {"slot":1,"busy":true,"claim":claim,"point":_site.stand}
	if not p.ammo[1]:
		if p.slot==1 and not p.reload:
			plan.action = "reload"
			plan.label = "sentry_reload"
		_site.until = bot.tick+75
		return plan
	if body.position.distance_to(_site.stand)>.65: return plan
	var heading := body.position.direction_to(_site.lane)
	plan.hold = true
	plan.aim = heading
	if not p.slot or p.reload or body.velocity.length()>2. or p.look.dot(heading)<.999: return plan
	var actual := Combat.sentry_position(body,body.position,p.look)
	if not actual.is_finite() or not _lane_open(teams.combat,p,actual,_site.lane):
		_site = {}
		_next_search = bot.tick+35
		return {}
	_issued = true
	plan.action = "ability2"
	plan.label = "sentry"
	return plan

# During a mobile fight only commit the minigun from the current stance,
# already facing a sustained shot. Save it for close rushes and fly-bys.
func _live_angle(teams, p: Dictionary, bot) -> Dictionary:
	var body: Pilot = p.body
	if not p.slot or p.ammo[1]<20 or p.sentry_cd or p.reload or _issued or bot.seen<bot.react_at: return {}
	if not body.ground or body.hp<55. or body.velocity.length()>17. or bot.intent.get("assigned",false): return {}
	if teams.combat._owned(p,"Sentry"): return {}
	var distance := body.position.distance_to(bot.contact)
	var window := Combat.SPIN_START/60.+distance/Combat.BULLET_SPEED
	var lane: Vector3 = bot.contact+bot.observed_velocity*window
	if distance<14. or distance>38. or body.position.distance_to(lane)<12.: return {}
	if p.look.dot(body.position.direction_to(lane))<.94 or body.ray(body.position,bot.contact): return {}
	var at := Combat.sentry_position(body,body.position,p.look)
	if not at.is_finite() or not _lane_open(teams.combat,p,at,lane): return {}
	_issued = true
	_watch = Vector3.INF
	return {"busy":true,"action":"ability2","label":"sentry","claim":{"kind":"sentry","target":0,"at":at,"focus":lane}}

func plan(teams, p: Dictionary, bot, order: Dictionary) -> Dictionary:
	var body: Pilot = p.body
	if not p.alive or not body or p.role!="Operator" or not teams.settings.abilities or p.freeze or p.blind or body.hammer or body.tool_equipped or body.disabled or body.frozen: return {}
	_claims = order.get("context",{}).get("claims",[])
	if _release:
		_release = false
		if p.charging: return {"busy":true,"action":"cancel_charge","label":"abort_lock"}
	if p.missile or not bot.target: _tracking = 0
	# Guard pose and facing are public and sampled only at a direct sighting.
	if not bot.target or not bot.image.is_empty():
		_guarding = 0
	elif bot.sampled_at==bot.tick:
		var seen: Dictionary = teams.players.get(bot.target,{})
		_guarding = bot.target if seen and seen.blocking and seen.look.dot(bot.contact.direction_to(body.position))>=.5 else 0
	var cannon: bool = p.loadout.get("minigun")=="Autocannon"
	var visible: bool = bot.target and bot.seen>=bot.react_at
	if p.loadout.get("launcher")=="Demolisher":
		var web := _web(teams,p,bot,order,visible)
		if web: return web
	elif p.casting=="Lock" or (bot.target and not p.salvo):
		var lock := _lock(teams,p,bot,order)
		if lock: return lock
		if p.casting=="Lock":
			_release = true
			return {"busy":true,"action":"charge","label":"break_lock"}
	if cannon: return _dome(teams,p,bot,order,visible)
	var mode: String = bot.intent.get("mode",teams.settings.mode)
	if bot.target:
		_site = {}
		if mode=="hill" and not _inside(body.position): return {}
		if mode=="ctf" and order.get("job","solo") in ["steal","intercept"]: return {}
		return _live_angle(teams,p,bot)
	if bot.core or not body.ground or body.tethered or body.hp<35 or p.charging or p.salvo or p.sentry_cd or bot.intent.get("assigned",false):
		_site = {}
		return {}
	if mode=="hill" and (not _inside(body.position) or teams.hill_owner==-2):
		_site = {}
		return {}
	if mode=="ctf":
		var center := _hammer(teams,p,order)
		if _site and center.distance_to(_site.center)>3.: _site = {}
		if not center.is_finite(): return {}
	if mode=="sandbox" and body.position.distance_to(Teams.BASES[1-p.team])<24.: return {}
	if mode not in ["hill","ctf"] and (bot.intent.get("press",false) or bot.intent.get("evade",false) or bot.intent.get("air",false)): return {}
	var gun: Dictionary = teams.combat._owned(p,"Sentry")
	if gun: return _service(teams,p,bot,gun,mode=="hill")
	if p.reload and p.slot==0: return {}
	return _place(teams,p,bot,order,mode)
