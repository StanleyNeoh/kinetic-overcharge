extends RefCounted

const Pilot = preload("res://pilot.gd")
const CENTER := Vector3(0,0.903,28)

const LEVELS := ["Easy","Normal","Hard"]
const REACTION := [80,52,25]
const SAMPLE := [12,6,3]
const DRIFT := [1.65,1.0,0.48]
const TURN := [0.055,0.085,0.13]
var difficulty := 1
var seed_value := 0
var life := -1
var side := 1
var last_thief := Vector3.ZERO
var thief_until := 0
var known_thief := 0
var active: bool
var tick := 0
var target := 0
var seen := 0
var goal := CENTER
var yaw := PI
var previous := CENTER
var sidestep := 0
var tunnel_exit := 0
var stats := {}
var next_beacon := 0
var next_dash := 0
var next_swap := 0
var next_boost := 0
var grapple_until := 0

func _init(fight: bool):
	active = fight

func reset_life(p: Dictionary):
	life = p.get("spawn_id",0)
	next_beacon = 0
	next_dash = 0
	next_swap = 0
	next_boost = 0
	grapple_until = 0
	thief_until = 0
	known_thief = 0
	side = 1 if p.team == 0 else -1
	tick = 0
	seen = 0
	target = 0
	sidestep = 0
	tunnel_exit = 0
	yaw = 0. if side == 1 else PI
	previous = p.body.position
	goal = Vector3(0,CENTER.y,-side*CENTER.z)

func visible_enemy(p: Dictionary, q: Dictionary) -> bool:
	return not p.blind and not q.is_empty() and q.body != null and q.alive and q.team != p.team and q.id not in p.smoked

func perceive(p: Dictionary, players: Dictionary, priority := 0):
	var nearest := 90.0
	var next := 0
	var origin: Vector3 = p.body.position
	for q in players.values():
		if not visible_enemy(p,q):
			continue
		var distance := origin.distance_to(q.body.position)
		if distance >= 90.: continue
		if q.id != priority and (distance > nearest or (distance == nearest and next and q.slot_id >= players[next].slot_id)):
			continue
		if p.body.ray(origin,q.body.position):
			continue
		next = q.id
		goal = q.body.position
		nearest = distance
		if next == priority: break
	if next != target:
		seen = 0
		target = next
	if not target and (origin.distance_to(goal) < 3 or tick % 120 < 6):
		var phase := tick*0.01+seed_value
		goal = Vector3(side*8*sin(phase),CENTER.y,side*(7*cos(phase)-CENTER.z))

# Count requested actions separately from outcomes. Only the host combat
# simulation can determine authoritative hits, casts and resource use.
func count(key: String):
	stats[key] = stats.get(key,0)+1

func request(teams, p: Dictionary, command: String, label: String):
	count(label+"_eligible")
	if teams.action(p.id,command,{}) == "":
		count(label+"_issued")
	else:
		count("blocked_"+label)

func engage(teams, p: Dictionary, distance: float):
	var abilities: bool = teams.settings.abilities
	var secondary := false
	# Separate entry and exit ranges to avoid oscillating at a boundary.
	match p.role:
		"Hacker":
			secondary = distance < (35. if p.slot else 30.)
			if abilities and p.slot and not p.smoke_cd and p.body.hp < 35:
				request(teams,p,"ability2","smoke")
			if abilities and not p.slot and not p.beacon_cd and tick >= next_beacon and not p.reload and not p.cooldown:
				request(teams,p,"ability1","beacon")
				if not teams.combat._owned(p,"Beacon"):
					teams.aim(p.id,atan2(-p.look.x,-p.look.z),-.35)
					request(teams,p,"fire","fire")
					next_beacon = tick+960
				return
		"Operator":
			var can_armor: bool = abilities and not p.armor_cd and p.body.hp >= Pilot.ARMOR_MIN_HP
			secondary = distance < (24. if p.armor else (20. if can_armor else (12. if p.slot else 10.)))
			if p.armor and (not secondary or p.ammo[1] == 0):
				request(teams,p,"ability2","vent")
				return
			if p.slot and secondary and not p.armor and can_armor:
				request(teams,p,"ability2","armor")
				return
		"Rogue":
			var can_dash: bool = abilities and p.charges > 0 and not p.redirect and tick >= next_dash
			secondary = not (distance <= 4.2 or p.dash > 0 or (distance < 11 and can_dash) or (not p.slot and distance < 7))
			if not p.slot and can_dash and distance > 4.2 and distance < 11:
				request(teams,p,"ability1","dash")
				next_dash = tick+90
				return
			if abilities and p.slot and distance > 20 and not p.blink_cd and not p.blink_loaded and not teams.combat._owned(p,"Blink"):
				request(teams,p,"ability2","blink")
	if secondary != bool(p.slot) and tick >= next_swap:
		request(teams,p,"slot_2" if secondary else "slot_1","swap")
		next_swap = tick+24
		return
	if not p.slot and p.role == "Rogue":
		if p.cooldown > 1 or distance > 4.2:
			if not p.freeze and not p.guard_held and not p.swing and not p.dash:
				request(teams,p,"guard","guard")
			return
		if p.guard_held: teams.action(p.id,"unguard",{})
	if abilities and p.ready_target == target and not p.casting:
		if p.role == "Operator" and not p.slot and not p.missile:
			request(teams,p,"ability1","missile")
			return
	# At range, wait for a charged body shot instead of repeatedly
	# sending a wounded enemy into smoke before the follow-up.
	if p.role == "Hacker" and not p.slot and not p.reload and p.ammo[0]:
		if distance >= 14 or (p.scoped and distance >= 11):
			if not p.scoped: request(teams,p,"scope","scope")
			if p.charging < teams.combat.SCOPE_TICKS: return
			# Hold a charged shot while lateral drift is high. Track the last
			# sampled position, preserving reaction delay and movement error.
			var sight: Vector3 = goal - p.body.position - p.body.eye_offset
			if sight.cross(p.look).length() > .35: return
		elif p.scoped: teams.action(p.id,"unscope",{})
	if p.windup or p.reload:
		count("blocked_windup" if p.windup else "blocked_reload")
	elif not p.ammo[p.slot]:
		request(teams,p,"reload","reload")
	elif p.role in ["Hacker","Rogue"] and p.slot:
		if not p.charging: request(teams,p,"charge","charge")
		elif p.charging >= (12 if distance < 10 else 48) and p.cooldown <= 1:
			request(teams,p,"release_charge","release")
	elif p.cooldown <= 1:
		request(teams,p,"fire","fire")
	else:
		count("blocked_cooldown")

func think(teams, id: int) -> Array:
	var p: Dictionary = teams.players[id]
	if p.body and life != p.get("spawn_id",0): reset_life(p)
	if not active or not p.alive or not p.body or teams.phase in ["break","result"]:
		seen = 0
		return [yaw,0.0,Vector2.ZERO,0]
	tick += 1
	if target and not visible_enemy(p,teams.players.get(target,{})):
		target = 0
		seen = 0
	var capture: bool = teams.settings.mode == "ctf" and teams.phase == "live"
	var holder: int = teams.carriers[p.team] if capture else 0
	if (tick+seed_value)%SAMPLE[difficulty] == 0:
		perceive(p,teams.players,holder)
	var origin: Vector3 = p.body.position
	var crossing := false
	if capture:
		# The HUD identifies the stolen flag. Use only sampled contacts for
		# pursuit, and expire the last sighting just like the team radar.
		if holder != known_thief:
			known_thief = holder
			thief_until = 0
		if holder and holder == target:
			last_thief = goal
			thief_until = tick + teams.MEMORY_TICKS
	var close_threat := target != 0 and (target == holder or origin.distance_to(goal) <= 24)
	var carrying: bool = capture and teams.carriers[1-p.team] == id
	if capture and (not close_threat or (carrying and not holder)):
		# In a standoff, only the carrier waits at home. Teammates search
		# the opposing base until they spot the thief or recover our flag.
		var return_home: bool = carrying or (teams.carriers[1-p.team] != 0 and not holder)
		goal = teams.BASES[p.team if return_home else 1-p.team]
		# Cross Overcharge beside the hub ring, then line up with the ramp.
		if p.body.arena_id == 0 and absf(origin.z) < 62 and origin.z*goal.z < 2200:
			crossing = true
			goal = Vector3(side*(29 if seed_value%2 else -29),1,signf(goal.z)*30)
		elif p.body.arena_id == 0 and absf(origin.z) < 52 and absf(origin.x) > 10:
			goal = Vector3(0,1,signf(goal.z)*40)
		if holder and tick < thief_until and (not carrying or origin.distance_to(goal) < 8):
			goal = last_thief
		target = 0
	var waypoint := goal
	# Below the launch deck, the flag lies through a solid wall. Go around
	# its back corner and between the ramp shoulder and the tunnel.
	if capture and not target and p.body.arena_id == 0:
		var depth := absf(origin.z)
		var flank := signf(origin.z)
		if depth > 81 and origin.y < 9:
			if depth >= 134 and origin.x*flank < 22:
				waypoint = Vector3(flank*26,1,flank*135)
			elif depth > 90:
				# Clear the pillar at (20, 93) before turning toward the ramp.
				waypoint = Vector3(flank*26,1,flank*86)
			else:
				waypoint = Vector3(flank*20,1,flank*(85 if origin.x*flank < 17 else 44))
		elif depth > 46 and origin.x*flank > 15 and origin.y < 9:
			waypoint = Vector3(flank*20,1,flank*42)
	if absf(origin.z) >= 6 or absf(origin.x) >= 36:
		tunnel_exit = 0
	# Approach the hub from a flank before crossing. A straight line runs
	# into the central ring and keeps both teams out of view.
	if not capture and not target and p.body.arena_id == 0 and absf(origin.z) < 65:
		var flank := side*(29 if seed_value%2 else -29)
		# The tunnel runs east-west below the hub. Commit to the far
		# ramp so crossing the midpoint cannot reverse the route.
		if absf(origin.z) < 6 and absf(origin.x) < 36 and origin.y < .85:
			if not tunnel_exit:
				tunnel_exit = -1 if origin.x > 0 else (1 if origin.x < 0 else side)
			waypoint = Vector3(tunnel_exit*40,1,0)
		elif origin.z*side > 0:
			waypoint = Vector3(flank,1,side*(24 if origin.z*side > 25 else -2))
	var offset := waypoint-origin
	var distance := offset.length()
	var wave := tick*0.052 + seed_value*2.3
	# Track a sampled position with limited turn speed and lateral aim drift.
	var aim := offset - Vector3.UP*0.6
	aim += aim.cross(Vector3.UP).normalized() * sin(wave) * (0.48 + distance*0.018)*DRIFT[difficulty]
	yaw = rotate_toward(yaw,atan2(-aim.x,-aim.z),TURN[difficulty])
	var pitch := asin(aim.normalized().y)
	teams.aim(id,yaw,pitch)
	count("slot_2_ticks" if p.slot else "slot_1_ticks")
	var move := Vector2.UP
	var escaping := false
	if target:
		seen += 1
		count("contact_ticks")
		if not stats.has("first_contact"): stats.first_contact = tick
		stats.distance_sum = stats.get("distance_sum",0.) + distance
		var spacing := 3. if p.role == "Rogue" and not p.slot else (8. if p.role == "Operator" and p.slot else 13.)
		move = Vector2(0.55*sin(wave*0.65),clampf((spacing-distance)/8,-1,0.6)).limit_length()
		if seen < REACTION[difficulty]: count("blocked_reaction")
		elif p.blind or p.body.utility_only: count("blocked_status")
		elif p.look.dot(aim.normalized()) <= 0.999: count("blocked_turn")
		else:
			escaping = not p.armor and p.body.hp < 30 and distance < 24
			if escaping: move = Vector2.DOWN
			engage(teams,p,distance)
	else:
		if p.guard_held: teams.action(id,"unguard",{})
		if p.scoped: teams.action(id,"unscope",{})
	# Jump low obstacles, and strafe free of taller walls before resuming pursuit.
	var flags := 0
	if tick%60 == 0:
		if origin.distance_to(previous) < 0.75 and not p.freeze:
			sidestep = 36
			# Pull toward a reachable obstacle before trying a lateral escape.
			var eye: Vector3 = origin+p.body.eye_offset
			if not target and not p.blind and p.body.ray(eye,eye+p.look*12.):
				grapple_until = tick+8
				flags |= Pilot.UTILITY | Pilot.USE_TOOL
				count("grapple_attempts")
		previous = origin
	if sidestep > 0 and not escaping:
		count("sidestep_ticks")
		move = Vector2.RIGHT if seed_value%2 else Vector2.LEFT
		sidestep -= 1
	if p.body.ground and (sidestep == 35 or (target and (tick+seed_value*71)%216 == 0)):
		flags |= Pilot.JUMP | Pilot.PRESS
	# Vault the lip from either side, including a flag return up the ramp.
	var lip := signf(origin.z)*Pilot.Arena.COVER_Z-origin.z
	if p.body.ground and absf(lip) < 4.5 and absf(origin.x) < 12 and origin.y < 14 and lip*offset.z > 0:
		flags |= Pilot.JUMP | Pilot.PRESS
	if crossing and p.body.ground and absf(origin.z) < 9 and origin.z*goal.z <= 0:
		flags |= Pilot.JUMP | Pilot.PRESS
	if capture and p.body.ground and offset.y > 4 and absf(origin.z) < 45 and tick%45 == 0:
		flags |= Pilot.JUMP | Pilot.PRESS
	if escaping or (capture and not target and waypoint != goal and distance > 10) or (crossing and absf(origin.z) < 19) or (distance > 30 and not target and absf(lip) > 8):
		if p.body.stamina >= 60 and not p.freeze:
			flags |= Pilot.SPRINT
			count("sprint_ticks")
	if target and seen >= REACTION[difficulty] and not p.blind and not p.freeze and tick >= next_boost:
		if escaping or (offset.y > 6 and pitch > .32 and p.body.hp > 60):
			count("boost_eligible")
			if p.body.boost_lethal:
				count("blocked_lethal")
			else:
				flags |= Pilot.BOOST | (Pilot.FORWARD if escaping else Pilot.REAR)
				next_boost = tick+180
				count("boost_issued")
	if grapple_until:
		if target or tick >= grapple_until:
			flags |= Pilot.UTILITY | Pilot.RELEASE_TOOL
			grapple_until = 0
		else:
			flags |= Pilot.UTILITY | Pilot.REEL
	elif not target and not p.body.ground and p.body.velocity.y < -2 and distance > 35 and origin.y > 15:
		flags |= Pilot.WING | Pilot.JUMP
		count("wing_requests")
	if p.role == "Rogue" and p.slot and p.blink_cd <= 1185 and teams.combat._owned(p,"Blink"):
		flags = (flags & ~(Pilot.UTILITY | Pilot.USE_TOOL | Pilot.REEL)) | Pilot.BLINK_HOLD
	return [yaw,pitch,move,flags]
