extends RefCounted

const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const Tactics = preload("res://bot_tactics.gd")
const Operator = preload("res://bot_operator.gd")
const Hacker = preload("res://bot_hacker.gd")
const Rogue = preload("res://bot_rogue.gd")
var operator: Operator
var hacker: Hacker
var rogue: Rogue
var skill := {}
var _role := ""
var _kit := -1
var _switch_seq := 0
var mine_hit := false
var facing_us := false
var flight := preload("res://bot_flight.gd").new()
var positions := preload("res://bot_position.gd").new()
var tactics := Tactics.new()
var intent := {}
var contact := Vector3.ZERO
var visible_count := 0
var wounded_target := false
var target_spawn := -1
var trail := []
const CENTER := Vector3(0,0.903,28)

const LEVELS := ["Easy","Normal","Hard"]
const REACTION := [80,52,25]
const SAMPLE := [12,6,3]
const DRIFT := [1.65,1.0,0.48]
const ESTIMATE_ERROR := [1.5,1.,.82]
const STEADY_DRIFT := [.59,.375,.31]
const REACTION_VARIATION := [17,13,7]
const EQUIPMENT_DRIFT := [1.3,.84,.61]
const TURN := [0.055,0.085,0.13]
var difficulty := 1
var seed_value := 0
var life := -1
var lives := 0
var side := 1
var last_thief := Vector3.ZERO
var thief_until := 0
var known_thief := 0
var active: bool
var tick := 0
var target := 0
var image := {} # Cloud of the tracked visual double, empty for a pilot.
var core := {} # Selected equipment, separate from the last visible pilot.
var core_ticks := 0
var core_pitch := 0.
var core_point := Vector3.ZERO
var seen := 0
var goal := CENTER
var yaw := PI
var pitch := 0.
var sampled_at := 0
var observed_velocity := Vector3.ZERO
var aim_error := Vector3.ZERO
var react_at := 0
var aim_phase := 0.
var incoming_seq := 0
var investigate_until := 0
var commit_until := 0
var regrouping := false
var lane := 1.
var flank_until := 0
var hammer_contact := 0
var hammer_ready := 0
var last_contact := 0
var previous := CENTER
var sidestep := 0
var _detour := Vector3.INF
var _back_out := Vector3.INF
var _progress_goal := Vector3.INF
var _best_distance := INF
var _progress_tick := 0
var stats := {}
var next_swap := 0
var next_boost := 0
var grapple_until := 0

func _init(fight: bool):
	active = fight

func refresh_kit(p: Dictionary):
	if _role == p.role and _kit == p.get("kit_revision",0): return
	_role = p.role
	_kit = p.get("kit_revision",0)
	next_swap = 0
	skill = {}
	operator = Operator.new() if p.role=="Operator" else null
	hacker = Hacker.new() if p.role=="Hacker" else null
	rogue = Rogue.new() if p.role=="Rogue" else null

func reset_life(p: Dictionary, retain_habits := false):
	_kit = -1
	refresh_kit(p)
	_switch_seq = p.switch_seq
	mine_hit = false
	facing_us = false
	positions.reset(retain_habits)
	tactics = Tactics.new()
	intent = {}
	contact = Vector3.ZERO
	visible_count = 0
	wounded_target = false
	target_spawn = -1
	trail.clear()
	life = p.get("spawn_id",0)
	lives += 1
	next_swap = 0
	next_boost = 0
	grapple_until = 0
	thief_until = 0
	known_thief = 0
	side = 1 if p.team == 0 else -1
	tick = 0
	seen = 0
	target = 0
	image = {}
	sampled_at = 0
	last_contact = 0
	observed_velocity = Vector3.ZERO
	aim_error = Vector3.ZERO
	react_at = REACTION[difficulty]
	aim_phase = 0.
	incoming_seq = p.incoming_seq
	investigate_until = 0
	commit_until = 0
	regrouping = false
	flank_until = 0
	hammer_contact = 0
	hammer_ready = 0
	pitch = 0.
	core = {}
	core_ticks = 0
	sidestep = 0
	_detour = Vector3.INF
	_back_out = Vector3.INF
	_progress_goal = Vector3.INF
	_progress_tick = 0
	yaw = 0. if side == 1 else PI
	flight.reset(yaw,pitch)
	previous = p.body.position
	goal = Vector3(0,CENTER.y,-side*CENTER.z)

# The coordinator sees last tick's observations and readiness. Neither a
# pending turn nor a shot queued later this tick counts as covering fire.
func report(teams, p: Dictionary, frame: int, allies: Array, order: Dictionary) -> Dictionary:
	positions.set_clouds(teams.combat.clouds)
	positions.set_allies(allies)
	var body: Pilot = p.body
	var at := body.position
	var gap: Vector3 = order.get("point",at)-at
	var ready: bool = not (flight.recovering or p.freeze or p.blind or p.reload or body.disabled or body.frozen or body.controlling_rocket())
	var distance := maxf(0.,Vector2(at.x,at.z).length()-teams.HILL_RADIUS)
	var speed := clampf(body.velocity.dot(at.direction_to(Vector3.ZERO)),20.,40.)
	var abilities: bool = teams.settings.abilities and not body.hammer
	var mine: bool = p.role=="Operator" and p.loadout.get("launcher")=="Demolisher" and not p.mine_cd
	var vault: bool = p.role=="Rogue" and p.loadout.get("katana")=="Twin Fang" and p.charges > 0 and not p.body.vault_ticks
	var result := {"id":p.id,"slot":p.slot_id,"spawn":p.spawn_id,"role":p.role,"human":false,
		"kit":_kit,"control":abilities and (mine or vault),
		"dome":abilities and p.role=="Operator" and p.loadout.get("minigun")=="Autocannon" and not p.barrier_cd,
		"marksman":p.role=="Hacker" and p.loadout.get("sniper")=="Marksman rifle",
		"contact_spawn":target_spawn,"mine_hit":mine_hit and target!=0 and teams.settings.abilities and tick-sampled_at<=SAMPLE[difficulty],
		"position":at,"velocity":body.velocity,"ground":body.ground,"carrying":body.hammer,
		"ready":ready,"recovering":flight.recovering,"blocked":p.freeze>0 or sidestep>0,
		"hurt":body.hp<35 and not p.armor,"contact":target,"tick":frame,
		"cover":ready and not skill.get("busy",false) and order.has("focus") and positions.can_cover(p,order.focus) \
			and not teams.combat._panel_hit(p,at+body.eye_offset,order.focus),
		"arrived":absf(gap.y)<3. and Vector2(gap.x,gap.z).length()<3.,
		"duration":ceili(distance*60./speed),"revision":order.get("revision",-1)}
	if body.ground and not flight.recovering and tick%15==0:
		trail.push_front({"at":at,"tick":tick})
		if trail.size()>12: trail.pop_back()
	if order.get("job","")=="withdraw" and not order.wait and not result.arrived and not flight.recovering:
		var landing: Vector3 = order.point+Vector3.UP
		if body.ray(at,landing) or not body.ray(landing,landing+Vector3.DOWN*5.):
			result.blocked = true
	if result.hurt and not order.has("point"):
		for mark in trail:
			if tick-mark.tick>180: break
			var range_to_mark := at.distance_to(mark.at)
			if range_to_mark>6. and range_to_mark<25. and not body.ray(at,mark.at):
				result.retreat = mark.at
				break
	return result

func visible_enemy(p: Dictionary, q: Dictionary) -> bool:
	return not p.blind and not q.is_empty() and q.body != null and q.alive and q.team != p.team and q.id not in p.smoked

func visible_image(teams, p: Dictionary, cloud: Dictionary, context: Dictionary) -> bool:
	if p.blind or not cloud.has("decoy") or cloud.team==p.team or not teams.players.has(cloud.owner): return false
	var at: Vector3 = cloud.decoy.position
	# A live scan can contradict the apparent position. An old radar
	# sample cannot. Never look up the hidden owner's body to decide.
	if context.get("scanned",{}).has(cloud.owner) and at.distance_to(context.contacts[cloud.owner].at)>6.: return false
	return not teams.combat._smoke(p,p.body.position+p.body.eye_offset,at)

func _still_tracking(teams, p: Dictionary, context: Dictionary) -> bool:
	if image: return visible_image(teams,p,image,context)
	var enemy: Dictionary = teams.players.get(target,{})
	return visible_enemy(p,enemy) and enemy.spawn_id==target_spawn

func perceive(p: Dictionary, teams, context: Dictionary, priority := 0, finish := false):
	var players: Dictionary = teams.players
	var sample_at := Vector3.ZERO
	var next_image := {}
	mine_hit = false
	facing_us = false
	visible_count = 0
	wounded_target = false
	var nearest := INF
	var next := 0
	var origin: Vector3 = p.body.position
	var eye: Vector3 = origin+p.body.eye_offset
	var facing := -Basis.from_euler(Vector3(pitch,yaw,0)).z
	var thief: bool = priority!=0 and priority==teams.carriers[p.team]
	for q in players.values():
		if not visible_enemy(p,q):
			continue
		var delta: Vector3 = q.body.position-origin
		var distance := delta.length()
		if distance >= 90. or facing.dot(delta) < distance*.35: continue
		if p.body.ray(eye,q.body.position): continue
		visible_count += 1
		# Small range differences shouldn't restart the reaction timer.
		var score := distance * (.85 if q.id == target and not image else 1.)
		# Use the same temporary health readout the shooter earns on a hit.
		var wounded: bool = q.id in p.focus and q.id not in p.obscured and p.focus[q.id].spawn == q.spawn_id and q.body.hp <= 35
		if finish and wounded:
			score *= .65
		# A point-blank threat outranks a focus call. Only the Hammer
		# thief has unconditional priority.
		if q.id==priority: score = 0. if thief else score*.32
		if score>nearest or (score==nearest and next and q.slot_id>=players[next].slot_id): continue
		next = q.id
		nearest = score
		wounded_target = wounded
		sample_at = q.body.position
		mine_hit = wounded and q.get("last_damage_kind","") == "Proximity Mine"
		facing_us = q.look.dot(sample_at.direction_to(origin))>=.5
	# A visible smoke double competes at the same range and reaction delay.
	# It cannot carry the Hammer or supply a damage readout.
	var doubles: Array = teams.combat.clouds
	for pilot in teams.players.values():
		if pilot.get("mirage"):
			if is_same(doubles,teams.combat.clouds): doubles = doubles.duplicate()
			doubles.append(pilot.mirage.image)
	for cloud in doubles:
		if not visible_image(teams,p,cloud,context): continue
		var at: Vector3 = cloud.decoy.position
		var delta := at-origin
		var distance := delta.length()
		if distance>=90. or facing.dot(delta)<distance*.35 or p.body.ray(eye,at): continue
		visible_count += 1
		var score := distance*(.85 if target and is_same(image,cloud) else 1.)
		if score>=nearest: continue
		next = cloud.owner
		nearest = score
		next_image = cloud
		sample_at = at
		wounded_target = false
		mine_hit = false
		facing_us = false
	var changed: bool = (image or next_image) and not is_same(image,next_image)
	image = next_image
	if next != target or changed or (next and players[next].spawn_id != target_spawn):
		target_spawn = players[next].spawn_id if next else -1
		seen = 0
		observed_velocity = Vector3.ZERO
		target = next
		aim_error = Vector3.ZERO
		if target:
			# A brief, reproducible variation in recognition and aim. Never
			# react sooner than the difficulty's minimum contact time.
			var roll := hash([seed_value,tick,lives])
			react_at = REACTION[difficulty]+roll%REACTION_VARIATION[difficulty]
			aim_phase = (roll%997)*TAU/997.
	if target:
		if seen and tick > sampled_at:
			observed_velocity = ((sample_at-contact)*60./(tick-sampled_at)).limit_length(35.)
		contact = sample_at
		sampled_at = tick
		last_contact = tick
		goal = contact
		# Estimate a point on the target, with correlated error on both axes.
		# Sight checks use this estimate too, so waiting for alignment cannot
		# secretly cancel all of the error. Keep navigation and velocity clean.
		var phase := aim_phase + seen*.043
		var lateral := (goal-eye).cross(Vector3.UP).normalized()
		# Faster recognition and less sway already improve the harder bot.
		# Preserve a spatial error floor even on Hard, especially at range.
		var radius: float = (.07 + eye.distance_to(goal)*.006)*ESTIMATE_ERROR[difficulty]
		aim_error = (lateral*sin(phase) + Vector3.UP*cos(phase*1.31)*.72)*radius
	elif tick >= investigate_until and (origin.distance_to(goal) < 3 or tick % 120 < 6):
		var phase := tick*0.01+seed_value
		goal = Vector3(side*8*sin(phase),CENTER.y,side*(7*cos(phase)-CENTER.z))

	positions.observe(tick,target,contact,observed_velocity,origin)

func lead(p: Dictionary, distance: float) -> Vector3:
	var delay := (tick-sampled_at)/60.
	var kit := Combat.weapon_kit(p)
	if kit.name=="Rocket launcher":
		delay += distance/Pilot.Utility.PULSE_SPEED
	elif kit.name=="Shotgun":
		delay += distance/lerpf(82.,140.,clampf(p.charging/48.,0.,1.))
	elif kit.name=="Autocannon":
		delay += distance/Combat.Autocannon.SPEED
	elif kit.name=="Demolisher":
		return Operator.grenade_offset(contact+aim_error-p.body.position-p.body.eye_offset,observed_velocity*[.45,.75,.92][difficulty],delay)
	return observed_velocity*minf(delay,.28)*[.45,.75,.92][difficulty]

# Count requested actions separately from outcomes. Only the host combat
# simulation can determine authoritative hits, casts and resource use.
func count(key: String):
	stats[key] = stats.get(key,0)+1

func request(teams, p: Dictionary, command: String, label: String, data := {}) -> bool:
	count(label+"_eligible")
	if teams.action(p.id,command,data) == "":
		count(label+"_issued")
		return true
	count("blocked_"+label)
	return false

# A class plan may ask for a stance, facing or weapon before it can act.
# The ordinary turn, navigation and emergency-flight checks still run.
func choose_skill(teams, p: Dictionary, order: Dictionary) -> Dictionary:
	if not teams.settings.abilities or p.body.hammer or p.body.tool_equipped or p.body.disabled \
			or p.body.frozen or p.body.controlling_rocket() or p.blind or p.freeze or flight.recovering or grapple_until:
		return {}
	match p.role:
		"Operator": return operator.plan(teams,p,self,order)
		"Hacker": return hacker.plan(teams,p,self,order)
		"Rogue": return rogue.plan(teams,p,self,order)
	return {}

# Return true when a plan owns this tick's weapon input, including a turn
# or weapon change in progress. A queued action is not proof of a hit.
func use_skill(teams, p: Dictionary, can_fire: bool) -> bool:
	if skill.is_empty(): return false
	var slot: int = skill.get("slot",p.slot)
	if slot!=p.slot:
		if tick>=next_swap:
			request(teams,p,"slot_2" if slot else "slot_1","swap")
			next_swap = tick+12
		return true
	var action: String = skill.get("action","")
	if not action: return skill.get("busy",false)
	if action=="guard" and p.guard_held: return true
	if skill.has("aim") and p.look.dot(skill.aim)<skill.get("aligned",.999): return true
	if skill.get("direct",false) and not can_fire: return true
	var label: String = skill.get("label",action)
	if action=="beacon":
		if p.cooldown or p.reload or p.beacon_cd or not p.ammo[0] or teams.combat._owned(p,"Beacon"): return true
		if not p.beacon_loaded and not request(teams,p,"ability1",label): return true
		request(teams,p,"fire","fire")
	else:
		request(teams,p,action,label,skill.get("data",{}))
	return true

func engage(teams, p: Dictionary, distance: float):
	var kit := Combat.weapon_kit(p)
	var secondary := false
	match p.role:
		"Hacker":
			if Combat.has_mirage(p):
				secondary = distance < (Combat.Mirage.GUN.reach if p.slot else 20.)
			else:
				secondary = distance < (35. if p.slot else 30.)
		"Operator":
			if p.casting: return
			var cannon: bool = p.loadout.get("minigun")=="Autocannon"
			if p.loadout.get("launcher")=="Demolisher":
				secondary = distance < (24. if p.slot else 19.) or distance > (47. if p.slot else 55.)
				var mine_ready: bool = teams.settings.abilities and not p.mine_cd
				if cannon and not mine_ready and not mine_hit and absf(observed_velocity.y)<5.: secondary = true
			else:
				secondary = distance < (36. if cannon else 27.)
			if not cannon and (p.sentry_cd or teams.combat._owned(p,"Sentry")): secondary = false
		"Rogue":
			if p.loadout.get("katana") == "Twin Fang":
				secondary = distance > Combat.TWIN_FANG.reach
			else:
				secondary = not (distance<=4.2 or p.dash>0 or (not p.slot and distance<7.))
			if p.slot and distance>teams.combat.DISC_RANGE and p.ammo[1] and not lined_up(p): return
	if skill.has("slot"): secondary = bool(skill.slot)
	if secondary != bool(p.slot) and tick >= next_swap and not p.reload:
		request(teams,p,"slot_2" if secondary else "slot_1","swap")
		next_swap = tick+24
		return
	if p.body.fang_drawn:
		if not p.body.vault_ticks and not p.blocking and distance<=Combat.TWIN_FANG.reach and p.cooldown<=1:
			request(teams,p,"fire","strike")
		return
	if not p.slot and p.role == "Rogue":
		if p.cooldown > 1 or distance > 4.2:
			if not p.freeze and not p.guard_held and not p.swing and not p.dash:
				request(teams,p,"guard","guard")
			return
		if p.guard_held: teams.action(p.id,"unguard",{})
	# Take the uncharged follow-up while the hit indicator is still fresh.
	if kit.name=="Sniper" and not p.reload and p.ammo[0]:
		if distance >= 14 or (p.scoped and distance >= 11):
			if not p.scoped: request(teams,p,"scope","scope")
			# Don't spend three seconds charging in a midrange duel.
			if distance > 60. and p.charging < teams.combat.SCOPE_TICKS and target not in p.focus: return
			if not lined_up(p): return
		elif p.scoped: teams.action(p.id,"unscope",{})
	if p.windup or p.reload:
		count("blocked_windup" if p.windup else "blocked_reload")
	elif not p.ammo[p.slot]:
		request(teams,p,"reload","reload")
	elif kit.name=="Shotgun":
		if not p.charging: request(teams,p,"charge","charge")
		elif p.charging >= (12 if distance < 10 else 48) and p.cooldown <= 1:
			request(teams,p,"release_charge","release")
	elif kit.name=="Mirage" and (distance>kit.reach or (distance>12. and p.spray>=5)):
		return
	elif kit.name=="Marksman rifle" and distance>30. and not lined_up(p):
		return
	elif kit.name in ["Demolisher","Autocannon"] and not operator.safe_shot(teams,p,contact,distance):
		return
	elif p.cooldown <= 1 or kit.name=="Minigun":
		request(teams,p,"fire","fire")
	else:
		count("blocked_cooldown")

func lined_up(p: Dictionary) -> bool:
	var sight: Vector3 = contact + aim_error - p.body.position - p.body.eye_offset
	return sight.dot(p.look) > 0 and sight.cross(p.look).length() <= .35

func consider_equipment(teams, p: Dictionary, holder: int):
	var eye: Vector3 = p.body.position + p.body.eye_offset
	var next := {}
	var pilot_range := eye.distance_to(contact) if target else INF
	# Defend against a close rush or intercept a hammer thief first.
	var urgent_pilot := pilot_range <= 10. or (holder != 0 and target == holder)
	if not urgent_pilot and not p.blind and not p.body.hammer:
		next = teams.combat.select_core(p,eye,75.,true,core)
		if next and target:
			var kind: String = next.get("kind","Beacon")
			var urgent: bool = (kind == "Sentry" and next.ammo > 0) or kind == "Disc"
			if (kind == "Sentry" and not next.ammo) or (not urgent and pilot_range < 23.):
				next = {}
	if not is_same(core,next):
		core_ticks = 0
		core_pitch = asin(clampf(p.look.y,-1.,1.))
	core = next
	if core: core_point = teams.combat.core_point(core,eye)

func still_visible(teams, p: Dictionary) -> bool:
	if p.blind or p.body.hammer or not core.hp: return false
	if core.get("kind") == "Barrier":
		return core in teams.combat.barriers and teams.combat.core_visible(p,p.body.position+p.body.eye_offset,core)
	# A newly placed replacement must be spotted and aimed at from scratch.
	var owner: Dictionary = teams.players.get(core.owner,{})
	if not owner or not is_same(teams.combat._owned(owner,core.get("kind","Beacon")),core): return false
	return teams.combat.core_visible(p,p.body.position+p.body.eye_offset,core)

func shoot_equipment(teams, p: Dictionary, distance: float):
	if p.reload or p.casting or p.freeze or p.salvo: return
	var slot := 0
	if p.role == "Rogue": slot = 1
	if p.role=="Operator":
		var cannon: bool = p.loadout.get("minigun")=="Autocannon"
		var prefer_gun: bool = distance<10. or p.loadout.get("launcher")=="Demolisher"
		if cannon or (prefer_gun and not p.sentry_cd and not teams.combat._owned(p,"Sentry")): slot = 1
	if p.slot != slot:
		if tick >= next_swap:
			request(teams,p,"slot_2" if slot else "slot_1","swap")
			next_swap = tick+24
		return
	if p.guard_held: teams.action(p.id,"unguard",{})
	if p.scoped: teams.action(p.id,"unscope",{})
	if p.beacon_loaded:
		teams.action(p.id,"ability1",{})
		return
	if p.role=="Operator" and Combat.weapon_kit(p).name in ["Demolisher","Autocannon"] and not operator.safe_shot(teams,p,core_point,distance): return
	if not p.ammo[slot]:
		request(teams,p,"reload","reload")
	elif p.cooldown <= 1 or slot:
		request(teams,p,"fire","core_shot")

func track_equipment(teams, p: Dictionary, destination: Vector3) -> Array:
	core_ticks += 1
	seen = 0
	grapple_until = 0
	var disc: bool = core.get("kind") == "Disc"
	var aim: Vector3 = (core.position if disc else core_point) - p.body.position - p.body.eye_offset
	var distance := aim.length()
	if Combat.weapon_kit(p).name=="Demolisher":
		aim += Operator.grenade_offset(aim,Vector3.ZERO,0.)
	# Continuous aim error, larger at range and while moving. Different pilots
	# settle at different rates and fire without waiting for a perfect sight.
	var phase: float = tick*.071 + seed_value*2.37 + p.slot_id
	var settling := .72 + .9*maxf(0.,1.-core_ticks/float(REACTION[difficulty]+65))
	var spread: float = (.46 + distance*.036 + minf(p.body.velocity.length(),20.)*.025)*EQUIPMENT_DRIFT[difficulty]*settling
	if disc: spread *= teams.combat.DISC_RADIUS/2.5
	aim += aim.cross(Vector3.UP).normalized()*sin(phase)*spread
	aim.y += cos(phase*.73)*spread*.72
	yaw = rotate_toward(yaw,atan2(-aim.x,-aim.z),TURN[difficulty])
	core_pitch = move_toward(core_pitch,asin(aim.normalized().y),TURN[difficulty])
	pitch = core_pitch
	var move := Vector2(.72*sin(phase*.45),clampf((18.-distance)/12.,-.65,.7)).limit_length()
	var cmd := guide(teams,p,move,0,core_point,destination,true)
	if not flight.guiding and core_ticks >= REACTION[difficulty] and p.look.dot(aim.normalized()) > .998:
		shoot_equipment(teams,p,distance)
	return cmd

func guide(teams, p: Dictionary, move: Vector2, flags: int, waypoint: Vector3, destination: Vector3, tracking: bool) -> Array:
	var cmd := flight.steer(p,yaw,pitch,move,flags,waypoint,destination,intent,TURN[difficulty],tracking)
	yaw = cmd[0]
	pitch = cmd[1]
	teams.aim(p.id,yaw,pitch)
	if cmd[3] & Pilot.WING: count("wing_requests")
	if flight.recovering:
		skill = {}
		if p.role=="Rogue" and teams.settings.abilities: rogue.recover(teams,p,self,cmd)
		count("recovery_ticks")
		if p.scoped: teams.action(p.id,"unscope",{})
		if p.guard_held: teams.action(p.id,"unguard",{})
	return cmd

func regroup(teams, p: Dictionary):
	# Ally positions are always available on the minimap. Do not expose
	# another life for a chase while hurt or waiting for reinforcements.
	var closest := 45.
	for ally in teams.players.values():
		if ally.team != p.team or ally.id == p.id or not ally.alive or not ally.body: continue
		var range_to_ally: float = p.body.position.distance_to(ally.body.position)
		if range_to_ally < closest:
			closest = range_to_ally
			goal = ally.body.position
			regrouping = true

func hill_position(teams, p: Dictionary) -> Vector3:
	# Approach the scoring circle beside the ring. When the far side is
	# hidden, peek around the edge rather than staring into the column.
	if tick == 1 or tick%60 == 0:
		lane = 1.
		for ally in teams.players.values():
			if ally.team == p.team and ally.slot_id < p.slot_id: lane *= -1.
	if teams.hill_owner == -2: flank_until = tick+90
	if p.body.arena_id == 0:
		return Vector3(lane*18,1,side*(8 if tick >= flank_until else 2))
	return Vector3(lane*10,1,side*12)

# Two lanes span the open keel, slipways and containment cut. Stay on
# the nearer ramp until level with the deck, then pass behind the guard.
func ramp_approach(origin: Vector3, destination: Vector3) -> Vector3:
	var direction := signf(destination.z-origin.z)
	var x := 13.5 * (signf(origin.x) if absf(origin.x)>.5 else lane)
	var progress := origin.z*direction
	if progress < -89. and absf(origin.x)<12.5:
		return Vector3(x,13.,-95.*direction)
	if progress > 92.: return destination
	var ahead := minf(96.,progress+18.)
	return Vector3(x,1.+12.*clampf((absf(ahead)-31.)/51.,0.,1.),ahead*direction)

func steer_to(offset: Vector3) -> Vector2:
	var local := offset.rotated(Vector3.UP,-yaw)
	return Vector2(local.x,local.z).normalized()

# A jump or a lap around the same prop can travel several metres without
# getting any closer. Only compare attempts at the same travel objective.
func _stalled(at: Vector3, destination: Vector3, travelling: bool) -> bool:
	if not travelling or at.distance_to(destination)<4.:
		_progress_goal = Vector3.INF
		return false
	if _progress_goal.distance_to(destination)>6. or at.distance_to(_progress_goal)<_best_distance-1.:
		_progress_goal = destination
		_best_distance = at.distance_to(destination)
		_progress_tick = tick
	return tick-_progress_tick >= 120

# Probe along the wall in both directions. Prefer the first supported
# corner with a clear onward step, even when it initially leads away.
func _bypass(body: Pilot, offset: Vector3) -> Vector3:
	_back_out = Vector3.INF
	var forward := offset.slide(Vector3.UP).normalized()
	var at := body.position
	if not body.ground and not body.ray(at,at+Vector3.DOWN*1.2): return Vector3.INF
	var head := at+body.eye_offset
	var wall := body.ray(at,at+Vector3.UP*1.05)
	if not wall: wall = body.ray(head,head+forward*4.)
	var away: Vector3
	if wall:
		away = wall.normal
	else:
		var hit := body.move_and_collide(forward*4.,true)
		if not hit or hit.get_normal().y>.65: return Vector3.INF
		away = hit.get_normal()
	var slope := away.y < -.1
	away = away.slide(Vector3.UP).normalized()
	if away.is_zero_approx(): away = -forward
	var tangent := away.cross(Vector3.UP)
	if tangent.dot(forward)<0.: tangent = -tangent
	var from := body.global_transform.translated(away*.25+Vector3.UP*.02)
	var point := _corner(body,from,offset,tangent,away*3. if slope else Vector3.ZERO)
	if point.is_finite(): return point
	# A door post can block the sideways step. Back up far enough
	# to clear it, then commit to the turn before resuming the route.
	var back := -forward*3.
	if body.ray(at,at+back) or not body.ray(at+back,at+back+Vector3.DOWN*2.): return Vector3.INF
	point = _corner(body,from.translated(back),offset-back,tangent,Vector3.ZERO)
	if point.is_finite(): _back_out = at+back
	return point

func _corner(body: Pilot, from: Transform3D, offset: Vector3, tangent: Vector3, clearance: Vector3) -> Vector3:
	for reach: float in [5.,10.,16.,24.,30.,36.,44.]:
		for side_step: Vector3 in [tangent,-tangent]:
			var travel := side_step*reach+clearance
			if body.test_move(from,travel): continue
			var point := from.origin+travel
			var floor_hit := body.ray(point,point+Vector3.DOWN*2.)
			if not floor_hit or floor_hit.normal.y<.7: continue
			if not body.ray(from.origin+travel*.5,from.origin+travel*.5+Vector3.DOWN*2.): continue
			var next := (offset-travel).slide(Vector3.UP).limit_length(8.)
			if not body.test_move(from.translated(travel),next): return point
	return Vector3.INF

func flight_input(p: Dictionary, offset: Vector3) -> int:
	var body: Pilot = p.body
	if p.blind or p.freeze or body.hammer or body.tethered or body.wall_running or sidestep:
		return 0
	var flat := Vector3(offset.x,0,offset.z)
	var direction := flat.normalized()
	var speed := body.velocity.dot(direction)
	# Leave room to land before a turn or a close fight. The wider entry
	# threshold prevents repeated takeoffs near the edge of weapon range.
	var approach := maxf(18.,speed*.8)
	if flat.length() < approach or p.look.dot(direction) < .75:
		return 0
	if body.ground:
		if flat.length() < 42. or (target and (seen < react_at or offset.y < 5.)):
			return 0
		if speed < 16.:
			return Pilot.SPRINT if target and body.stamina >= 60 else 0
		# A sprint jump climbs about five metres. Check the headroom and
		# the lane over the obstacle before committing to the jump.
		var eye := body.position+body.eye_offset
		var crest := eye+Vector3.UP*5.
		if body.ray(eye,crest) or body.ray(crest,crest+direction*20.):
			return 0
		return Pilot.JUMP | Pilot.PRESS
	# Let the jump clear the lip before steering the wings forward.
	if speed < 10. or (not body.deployed and (body.velocity.y > 11. or flat.length() < 30.)):
		return 0
	if body.ray(body.position,body.position+body.velocity.normalized()*8.):
		return 0
	return Pilot.JUMP | Pilot.WING

func defend_carrier(teams, p: Dictionary):
	# The route overrides the combat target between samples. Remember when
	# this threat was first spotted to keep the full reaction delay.
	if hammer_contact != target:
		hammer_contact = target
		hammer_ready = tick+react_at
	if not target or p.cooldown or tick < hammer_ready: return
	var delta: Vector3 = contact-p.body.position
	if delta.length() > teams.combat.HAMMER_REACH: return
	if p.look.dot(delta.normalized()) > .7:
		request(teams,p,"fire","hammer")
	elif p.body.ground:
		request(teams,p,"super_jump","vault")

# A pass must land close enough for the intended ally to touch it. For a
# score, check the swept path against the actual capture cylinder.
func throw_direction(teams, p: Dictionary, order: Dictionary) -> Vector3:
	if not intent.has("throw") or p.cooldown or p.blind or p.freeze: return Vector3.ZERO
	var body: Pilot = p.body
	var start := body.position+body.eye_offset
	var mark: Vector3 = intent.throw
	var scoring: bool = intent.state=="C10"
	if scoring:
		if teams.carriers[p.team] or teams.combat.loose_hammers.has(p.team): return Vector3.ZERO
		mark.y += 1.
	else:
		var ally: Dictionary = teams.players.get(order.get("partner",0),{})
		if not ally or not ally.alive or not ally.body or ally.team!=p.team or not ally.body.ground: return Vector3.ZERO
		var travel: float = start.distance_to(ally.body.position)/teams.combat.THROW_SPEED
		if travel>.45: return Vector3.ZERO
		mark = ally.body.position+ally.body.velocity*travel-Vector3.UP*.9
		if mark.distance_to(teams.BASES[p.team])+6.>=start.distance_to(teams.BASES[p.team]): return Vector3.ZERO
	var seconds: float = start.distance_to(mark)/teams.combat.THROW_SPEED
	var aim := mark-start+Vector3.UP*.5*body.gravity*seconds*(seconds+Pilot.DT)
	var velocity: Vector3 = aim.normalized()*teams.combat.THROW_SPEED
	var at := start
	for i in ceili(seconds*60.)+3:
		velocity.y -= body.gravity*Pilot.DT
		var end := at+velocity*Pilot.DT
		var wall := body.ray(at,end)
		if wall: end = wall.position
		if scoring and teams.touches_capture_zone(p.team,at,end): return aim
		if wall:
			if not scoring and wall.normal.y>.65 and end.distance_to(mark)<1.5: return aim
			break
		at = end
	return Vector3.ZERO

func think(teams, id: int, order := {}) -> Array:
	var p: Dictionary = teams.players[id]
	if p.body and life != p.get("spawn_id",0): reset_life(p)
	else: refresh_kit(p)
	if p.switch_seq!=_switch_seq:
		_switch_seq = p.switch_seq
		yaw = p.switch_view.x
		pitch = p.switch_view.y
		seen = 0
		target = 0
		image = {}
		core = {}
		positions.reset(true)
	skill = {}
	if not active or not p.alive or not p.body or teams.phase in ["break","result"]:
		seen = 0
		return [yaw,0.0,Vector2.ZERO,0]
	tick += 1
	if not order: positions.set_clouds(teams.combat.clouds)
	if p.incoming_seq != incoming_seq:
		incoming_seq = p.incoming_seq
		# The hit indicator gives a direction, never a hidden attacker's range.
		if not target and not p.incoming.is_zero_approx():
			goal = p.body.position+p.incoming*18.
			investigate_until = tick+60
	var context: Dictionary = order.get("context",{})
	if target and not _still_tracking(teams,p,context):
		image = {}
		wounded_target = false
		visible_count = 0
		target = 0
		seen = 0
	var capture: bool = teams.settings.mode == "ctf" and teams.phase == "live"
	var hill: bool = teams.settings.mode == "hill" and teams.phase == "live"
	var survival: bool = teams.phase in ["live","sudden"] and teams.settings.mode in ["elimination","lts"]
	var deathmatch: bool = teams.settings.mode == "deathmatch" and teams.phase == "live"
	var holder: int = teams.carriers[p.team] if capture else 0
	var escort: int = teams.carriers[1-p.team] if capture else 0
	var carrying: bool = escort == id
	# With both hammers home, one runner keeps advancing when a defender
	# enters view. The other pilots can stop to win the duel.
	var raiding: bool = capture and not holder and not escort and order.get("supported",false) and not teams.combat.loose_hammers
	if (tick+seed_value)%SAMPLE[difficulty] == 0:
		var priority := holder
		var focus: Dictionary = teams.players.get(order.get("focus_id",0),{})
		if not priority and focus and focus.spawn_id==order.focus_spawn:
			priority = focus.id
		perceive(p,teams,context,priority,deathmatch)
		regrouping = false
		if not target and survival and p.body.hp < 45 and tick >= investigate_until:
			regroup(teams,p)
		if carrying:
			defend_carrier(teams,p)
		else:
			hammer_contact = 0
		if (capture and (holder or escort or tick < commit_until)) or (hill and teams.timer<240 and teams.hill_owner != p.team):
			core = {}
			core_ticks = 0
		else:
			consider_equipment(teams,p,holder)
	if core and not still_visible(teams,p):
		core = {}
		core_ticks = 0
	var origin: Vector3 = p.body.position
	var crossing := false
	var return_goal := Vector3.INF
	if capture:
		# The HUD identifies the stolen flag. Use only sampled contacts for
		# pursuit, and expire the last sighting just like the team radar.
		if holder != known_thief:
			known_thief = holder
			thief_until = 0
		if holder and holder == target and not image:
			last_thief = contact
			thief_until = tick + teams.MEMORY_TICKS
	var close_threat := target != 0 and (target == holder or origin.distance_to(contact) <= (40. if escort else 24.))
	if capture and not holder and not escort and seen > 180:
		commit_until = tick+90
	if capture and (carrying or raiding or (target != holder and tick < commit_until) or not close_threat):
		# In a standoff, only the carrier waits at home. Teammates search
		# the opposing base until they spot the thief or recover our flag.
		var return_home: bool = carrying or (escort != 0 and not holder)
		goal = teams.BASES[p.team if return_home else 1-p.team]
		if escort and not carrying and not holder:
			var ally: Dictionary = teams.players.get(escort,{})
			if ally and ally.body and ally.body.position.distance_to(goal) > 12:
				# Screen the carrier's route a few metres ahead, avoiding body contact.
				goal = ally.body.position.move_toward(goal,8.)
		return_goal = goal
		# Cross Overcharge beside the hub ring, then line up with the ramp.
		if p.body.arena_id == 0 and absf(origin.z) < 62 and origin.z*goal.z < 2200:
			crossing = true
			goal = Vector3(side*(29 if seed_value%2 else -29),1,signf(goal.z)*30)
		elif p.body.arena_id == 0 and absf(origin.z) < 52 and absf(origin.x) > 10:
			goal = Vector3(0,1,signf(goal.z)*40)
		if holder and tick < thief_until and not carrying:
			goal = last_thief
			return_goal = last_thief
		if not raiding: target = 0
	var hill_goal := hill_position(teams,p) if hill else Vector3.ZERO
	if hill and order.has("lane"): hill_goal.x = absf(hill_goal.x)*order.lane
	if hill and not target: goal = hill_goal
	if capture and not carrying:
		var loose: Dictionary = teams.combat.loose_hammers.get(p.team,teams.combat.loose_hammers.get(1-p.team,{}))
		if loose and loose.landed:
			goal = loose.position
			return_goal = goal
			target = 0
			crossing = false
	intent = tactics.choose(teams,p,self,order,hill_goal)
	var destination: Vector3 = hill_goal if hill else goal
	if core and not raiding and not p.casting and not intent.get("assigned",false) and (intent.get("equipment",false) or (not target and not hill and not intent.get("press",false))):
		return track_equipment(teams,p,destination)
	skill = choose_skill(teams,p,order)
	if p.body.fang_drawn and p.guard_held and skill.get("action") != "guard":
		teams.action(id,"unguard",{})
	if intent.has("point"):
		destination = intent.point
	elif not target and not hill and not capture and not regrouping and tick>=investigate_until:
		var shared: Vector3 = order.get("context",{}).get("threat",Vector3.ZERO)
		if shared != Vector3.ZERO: destination = shared
	var waypoint := destination
	var split_ramp: bool = (hill or capture) and p.body.arena_id in [Pilot.Arena.Catalog.REACTOR,Pilot.Arena.Catalog.UNDERTOW,Pilot.Arena.Catalog.ORBIT]
	if split_ramp and (hill or ((raiding or not target) and absf(destination.z)>94.)) and (not hill or absf(origin.z)>24.):
		waypoint = ramp_approach(origin,destination)
	# A last survivor can get pinned behind a launch deck buttress. Follow
	# the outside lane back to the hub once the last sighting expires.
	if survival and not target and not regrouping and tick >= investigate_until and not intent.has("point") and p.body.arena_id == 0:
		if origin.y < 9 and 81 < absf(origin.z) and absf(origin.z) < 118 and 25.5 < absf(origin.x) and absf(origin.x) < 31:
			waypoint = Vector3(signf(origin.x)*31,1,signf(origin.z)*42)
	# Below the launch deck, the flag lies through a solid wall. Go around
	# its back corner and between the ramp shoulder and the tunnel.
	if capture and (raiding or not target) and p.body.arena_id == 0 and not intent.has("point"):
		var depth := absf(origin.z)
		var flank := signf(origin.z)
		if depth > 81 and origin.y < 9:
			if depth >= 118 and origin.x*flank < 28:
				waypoint = Vector3(flank*31,1,flank*121)
			elif depth > 84 or origin.x*flank > 25.5:
				# Clear the apron buttresses and follow the outside of the freight.
				waypoint = Vector3(flank*31,1,flank*42)
			else:
				waypoint = Vector3(flank*20,1,flank*(82 if origin.x*flank < 17 else 44))
		elif depth > 46 and origin.x*flank > 15 and origin.y < 9:
			waypoint = Vector3(flank*(31 if origin.x*flank>25.5 else 20),1,flank*42)
	# Approach the hub from a flank before crossing. A straight line runs
	# into the central ring and keeps both teams out of view.
	if not hill and not capture and not target and tick >= investigate_until and p.body.arena_id == 0 and absf(origin.z) < 65 and not regrouping:
		var flank := side*(29 if seed_value%2 else -29)
		if not intent.has("point") and survival and tick-last_contact>480 and not context.get("contacts",{}) and context.get("effective",[])==[1,1]:
			# With both teams down to their last pilot, sweep both sides of
			# the ring instead of waiting forever at opposite empty exits.
			var end := 30. if (tick-last_contact)%480>=240 else -30.
			waypoint = Vector3(flank,1.,end*side)
		elif origin.z*side > 0 and not intent.has("point") and absf(destination.z-origin.z)>20.:
			waypoint = Vector3(flank,1,side*(24 if origin.z*side > 25 else -2))
	var assigned: bool = intent.get("assigned",false)
	if assigned: waypoint = destination
	if return_goal.is_finite() and not intent.has("point"): destination = return_goal
	var adjust := {}
	var setting_up := skill.has("point") and not assigned
	if setting_up:
		waypoint = skill.point
		destination = waypoint
	elif not assigned and not regrouping and not carrying and not skill.get("busy",false):
		adjust = positions.choose(p,tick,intent,destination,waypoint,contact,target,difficulty)
		if adjust.has("waypoint"): waypoint = adjust.waypoint
		if adjust.has("ground"): intent.ground = adjust.ground
	# A knockback can leave any role under the apron. Steer between the
	# freight stacks before the sloping ceiling pins the pilot to the floor.
	var under_apron: bool = p.body.arena_id == Pilot.Arena.Catalog.OVERCHARGE and not target and not setting_up \
		and absf(origin.z)>55. and absf(origin.z)<84. and absf(origin.x)<19. and origin.y<3. \
		and not p.body.ray(origin,origin+Vector3.UP*12.).is_empty()
	if under_apron:
		var flank := signf(origin.x) if absf(origin.x)>1. else lane
		waypoint = Vector3(30.*flank,1.,signf(origin.z)*63.)
		intent.ground = true
	var offset := waypoint-origin
	var arrived := offset.length()< (0.9 if adjust.has("waypoint") else 2.5)
	var holding: bool = adjust.get("hold",false) or (arrived and (intent.get("hold",false) or intent.has("point") or (not target and (hill or carrying or regrouping))))
	var routing: bool = under_apron or raiding or intent.has("point") or adjust.has("waypoint") or setting_up
	var locked: bool = intent.get("wait",false) or (assigned and intent.get("hold",false))
	if setting_up: holding = offset.slide(Vector3.UP).length()<.6
	if skill.get("hold",false) and not assigned: holding = true
	if skill.has("move") and not locked: holding = false
	if setting_up or (skill.get("hold",false) and p.body.ground): intent.ground = true
	var watch: Vector3 = adjust.get("watch",intent.get("focus",Vector3.INF))
	var tracking := target!=0
	var distance := origin.distance_to(contact) if tracking else offset.length()
	var wave := tick*0.052 + seed_value*2.3
	var throw_aim := throw_direction(teams,p,order) if carrying else Vector3.ZERO
	var defending: bool = carrying and intent.get("fight",false) and hammer_contact!=0 and tick>=hammer_ready and not p.blind
	# Aim and movement may face different directions throughout a crossing.
	var aim: Vector3 = offset-p.body.eye_offset
	if tracking:
		aim = contact-origin-p.body.eye_offset+lead(p,distance)+aim_error
		if intent.get("landing",false) and observed_velocity.y<0.:
			aim += observed_velocity*minf(.12,maxf(0.,contact.y-origin.y)/-observed_velocity.y)
	elif defending:
		aim = contact-origin-p.body.eye_offset+aim_error
	elif throw_aim!=Vector3.ZERO:
		aim = throw_aim
	elif watch.is_finite() and (assigned or holding or arrived):
		aim = watch-origin-p.body.eye_offset
	elif hill and arrived:
		aim = Vector3(0,1,-side*32)-origin
	elif p.body.deployed and distance > 22.:
		aim.y = maxf(aim.y,-distance*.06)
	var sway: float = DRIFT[difficulty]
	if p.role == "Rogue" and p.slot and p.body.ground and distance > teams.combat.DISC_RANGE and p.body.velocity.length() < .8:
		# A planted revolver has less horizontal sway. The sampled estimate
		# remains imperfect even when the weapon is steady.
		sway = STEADY_DRIFT[difficulty]
	aim += aim.cross(Vector3.UP).normalized() * sin(wave) * (.48 + distance*.018) * sway
	if skill.has("aim"):
		aim = skill.aim
		if not tracking: routing = true
	yaw = rotate_toward(yaw,atan2(-aim.x,-aim.z),TURN[difficulty])
	pitch = move_toward(pitch,asin(aim.normalized().y),TURN[difficulty])
	teams.aim(id,yaw,pitch)
	count("slot_2_ticks" if p.slot else "slot_1_ticks")
	var move := Vector2.UP
	var can_fire := false
	var escaping := false
	var settling := false
	if target:
		seen += 1
		count("contact_ticks")
		if not stats.has("first_contact"): stats.first_contact = tick
		stats.distance_sum = stats.get("distance_sum",0.) + distance
		var spacing := 3. if p.role == "Rogue" and not p.slot else (8. if p.role == "Operator" and p.slot else 13.)
		spacing = intent.get("spacing",spacing)
		if intent.get("press",false): spacing = minf(spacing,7.)
		move = Vector2(0.55*sin(wave*0.65),clampf((spacing-distance)/8,-1,0.6)).limit_length()
		# Settle briefly before precision shots.
		if distance > 12 and p.body.ground and not p.reload and seen >= react_at-8:
			if p.role == "Hacker" and not p.slot:
				settling = p.cooldown < 8 and (distance <= 60. or not p.scoped or p.charging > 164 or target in p.focus)
			elif p.role == "Rogue" and p.slot:
				settling = p.cooldown < 12
			if settling: move = Vector2.ZERO
		if seen < react_at: count("blocked_reaction")
		elif p.blind: count("blocked_status")
		elif p.look.dot(aim.normalized()) <= 0.999: count("blocked_turn")
		else:
			escaping = not p.armor and p.body.hp < 30 and distance < 24 and not (p.role == "Hacker" and p.slot and distance <= 20 and p.body.boost_lethal)
			if escaping: move = Vector2.DOWN
			can_fire = not carrying
	else:
		if p.guard_held: teams.action(id,"unguard",{})
		if p.scoped: teams.action(id,"unscope",{})
		var cover_slot := int(p.role=="Rogue" or (p.role=="Operator" and p.loadout.get("minigun")=="Autocannon"))
		if not skill and intent.job in ["cover","withdraw"] and tick>=next_swap and p.slot!=cover_slot and not p.reload:
			request(teams,p,"slot_2" if cover_slot else "slot_1","swap")
			next_swap = tick+24
		if not skill and last_contact and tick-last_contact == 30 and not carrying and not p.reload:
			var kit: Dictionary = teams.combat.weapon_kit(p)
			if p.ammo[p.slot]*2 <= kit.capacity and kit.reload:
				request(teams,p,"reload","reload")
	if tracking and intent.get("evade",false) and not routing:
		move = Vector2.DOWN
		escaping = true
	if routing or defending or throw_aim!=Vector3.ZERO:
		move = steer_to(offset)
		settling = false
		escaping = false
	if skill.has("move") and not locked:
		move = steer_to(skill.move)
		routing = true
		settling = false
		escaping = false
	if holding:
		move = Vector2.ZERO
		sidestep = 0
		settling = true
		escaping = false
	# Jump low obstacles, and strafe free of taller walls before resuming pursuit.
	var flags := 0
	var lip := signf(origin.z)*Pilot.Arena.COVER_Z-origin.z
	var vault_lip: bool = p.body.ground and absf(lip) < 4.5 and absf(origin.x) < 12 and origin.y < 14 and lip*offset.z > 0
	var travelling: bool = not (p.freeze or settling or escaping or flight.recovering) and move != Vector2.ZERO
	var stalled := _stalled(origin,waypoint,travelling and not tracking and not (sidestep and _detour.is_finite()))
	var pinned := tick%60 == 0 and not sidestep and origin.distance_to(previous) < .75
	if tick%60 == 0: previous = origin
	if travelling and (stalled or pinned):
		# A long turn can cost progress without an obstruction. Only
		# interrupt it for a verified detour or if actually pinned.
		if stalled: _progress_goal = Vector3.INF
		_detour = _bypass(p.body,offset) if not tracking and not vault_lip and (stalled or intent.get("air",false)) else Vector3.INF
		if _detour.is_finite():
			sidestep = 30+ceili(origin.distance_to(_detour)/(Pilot.WALK_SPEED*Pilot.DT))
		elif pinned:
			sidestep = 36
			# Pull toward a reachable obstacle before trying a lateral escape.
			var eye: Vector3 = origin+p.body.eye_offset
			if not skill and not target and not carrying and not p.blind and p.body.ray(eye,eye+p.look*12.):
				grapple_until = tick+8
				flags |= Pilot.UTILITY | Pilot.USE_TOOL
				count("grapple_attempts")
	if sidestep and _detour.is_finite() and (tracking or origin.distance_to(_detour)<1.2):
		sidestep = 0
	var bypassing := sidestep>0 and _detour.is_finite()
	if sidestep > 0 and not escaping:
		count("sidestep_ticks")
		if bypassing:
			if origin.distance_to(_back_out)<.75: _back_out = Vector3.INF
			move = steer_to((_back_out if _back_out.is_finite() else _detour)-origin)
		else:
			move = Vector2.RIGHT if seed_value%2 else Vector2.LEFT
		if bypassing: intent.ground = true
		sidestep -= 1
	if (bypassing or under_apron) and p.body.ground and p.body.ray(origin,origin+Vector3.UP*1.05):
		flags |= Pilot.CROUCH
	# Keep aiming at a visible enemy while entering or defending the zone.
	if hill and target and not escaping and not sidestep and not routing and not holding:
		var radial := Vector2(origin.x,origin.z).length()
		if radial > teams.HILL_RADIUS-3. or origin.y > 8. or origin.y < 0.:
			var path := ramp_approach(origin,hill_goal) if split_ramp and absf(origin.z)>24. else hill_goal
			move = steer_to(path-origin)
			settling = false
	if p.body.ground and ((sidestep == 35 and not bypassing) or (target and not settling and (tick+seed_value*71)%216 == 0)):
		flags |= Pilot.JUMP | Pilot.PRESS
	# Vault the lip from either side, including a flag return up the ramp.
	if vault_lip:
		flags |= Pilot.JUMP | Pilot.PRESS
	if crossing and p.body.ground and absf(origin.z) < 9 and origin.z*goal.z <= 0:
		flags |= Pilot.JUMP | Pilot.PRESS
	if capture and p.body.ground and offset.y > 4 and absf(origin.z) < 45 and tick%45 == 0:
		flags |= Pilot.JUMP | Pilot.PRESS
	var running_route: bool = not holding and (raiding or (not tracking and origin.distance_to(destination)>24. and (intent.get("ground",false) or intent.get("press",false))))
	if bypassing or escaping or running_route or (capture and not target and waypoint != goal and distance > 10) or (crossing and absf(origin.z) < 19) or (distance > 30 and not target and absf(lip) > 8):
		if p.body.stamina >= 60 and not p.freeze:
			flags |= Pilot.SPRINT
			count("sprint_ticks")
	if target and seen >= react_at and not carrying and not p.blind and not p.freeze and tick >= next_boost and not holding and not assigned and not flight.recovering and not skill.get("busy",false):
		# Make space for spin-up, but don't back into cover or sacrifice the last hit.
		var make_space: bool = p.role == "Operator" and distance < 6. and p.body.hp > 65. and p.look.dot(origin.direction_to(contact)) > .9 and not p.body.ray(origin,origin-p.look*5.)
		if escaping or make_space or (contact.y-origin.y > 6 and pitch > .32 and p.body.hp > 60):
			count("boost_eligible")
			if p.body.boost_lethal:
				count("blocked_lethal")
			else:
				flags |= Pilot.BOOST | (Pilot.FORWARD if escaping or make_space else Pilot.REAR)
				next_boost = tick+180
				count("boost_issued")
	if grapple_until:
		if target or tick >= grapple_until:
			flags |= Pilot.UTILITY | Pilot.RELEASE_TOOL
			grapple_until = 0
		else:
			flags |= Pilot.UTILITY | Pilot.REEL
	elif not carrying and not escaping and not settling and not regrouping and not (hill and target) and not intent.get("ground",false):
		flags |= flight_input(p,offset)
	if holding: flags &= Pilot.UTILITY | Pilot.RELEASE_TOOL
	var cmd := guide(teams,p,move,flags,waypoint,destination,tracking or skill.has("aim"))
	if not flight.guiding and not flight.recovering:
		if use_skill(teams,p,can_fire): return cmd
		if can_fire: engage(teams,p,distance)
		elif throw_aim!=Vector3.ZERO and p.look.dot(throw_aim.normalized())>.999:
			request(teams,p,"throw_hammer","throw")
		elif intent.get("vault",false) and p.body.ground and not p.freeze:
			request(teams,p,"super_jump","vault")
	return cmd
