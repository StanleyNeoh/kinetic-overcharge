extends RefCounted

const Pilot = preload("res://pilot.gd")
const CENTER := Vector3(0,0.903,28)

const LEVELS := ["Easy","Normal","Hard"]
const REACTION := [80,52,25]
const SAMPLE := [12,6,3]
const DRIFT := [1.65,1.0,0.48]
const TURN := [0.055,0.085,0.13]
var difficulty := 1
var active: bool
var tick := 0
var target := 0
var seen := 0
var goal := CENTER
var yaw := PI
var previous := CENTER
var sidestep := 0

func _init(fight: bool):
	active = fight

func perceive(p: Dictionary, players: Dictionary):
	var nearest := 90.0
	var next := 0
	var origin: Vector3 = p.body.position
	for q in players.values():
		if not q.body or q.team == p.team or not q.alive or q.id in p.obscured or q.hidden:
			continue
		var distance := origin.distance_to(q.body.position)
		if distance >= nearest or p.body.ray(origin,q.body.position):
			continue
		next = q.id
		goal = q.body.position
		nearest = distance
	if next != target:
		seen = 0
		target = next
	if not target and (origin.distance_to(goal) < 3 or tick % 120 < 6):
		goal = CENTER + Vector3(8*sin(tick*0.01+p.id),0,7*cos(tick*0.01+p.id))

func think(teams, id: int) -> Array:
	var p: Dictionary = teams.players[id]
	if not active or not p.alive:
		seen = 0
		return [PI,0.0,Vector2.ZERO,0]
	tick += 1
	if (tick+id)%SAMPLE[difficulty] == 0:
		perceive(p,teams.players)
	var origin: Vector3 = p.body.position
	var capture: bool = teams.settings.mode == "ctf" and teams.phase == "live"
	if capture and (not target or origin.distance_to(goal) > 24 or (teams.carriers[1-p.team] == id and not teams.carriers[p.team])):
		var thief: int = teams.carriers[p.team]
		var carrying: bool = teams.carriers[1-p.team] == id
		goal = teams.BASES[p.team if carrying else 1-p.team]
		# Cross Overcharge beside the hub ring, then line up with the ramp.
		if p.body.arena_id == 0 and absf(origin.z) < 62 and origin.z*goal.z < 2200:
			goal = Vector3(27 if id%2 else -27,1,signf(goal.z)*30)
		if thief and (not carrying or origin.distance_to(goal) < 8):
			goal = teams.players[thief].body.position
		target = 0
	var offset := goal-origin
	var distance := offset.length()
	var wave := tick*0.052 + id*2.3
	# Track a sampled position with limited turn speed and lateral aim drift.
	var aim := offset - Vector3.UP*0.6
	aim += aim.cross(Vector3.UP).normalized() * sin(wave) * (0.48 + distance*0.018)*DRIFT[difficulty]
	yaw = rotate_toward(yaw,atan2(-aim.x,-aim.z),TURN[difficulty])
	var pitch := asin(aim.normalized().y)
	teams.aim(id,yaw,pitch)
	var move := Vector2.UP
	if target:
		seen += 1
		move = Vector2(0.55*sin(wave*0.65),clampf((13-distance)/8,-1,0.6)).limit_length()
		if seen >= REACTION[difficulty] and not p.blind and not p.freeze and p.look.dot(aim.normalized()) > 0.999:
			if not p.ammo[p.slot] and not p.reload:
				teams.action(id,"reload",{})
			elif p.role == "Hacker" and p.slot == 0:
				if not p.charging and p.ammo[0]:
					teams.action(id,"charge",{})
				elif p.charging == teams.combat.charge_ticks("Autocannon") and not p.cooldown:
					teams.action(id,"release_charge",{})
			elif not p.cooldown and tick%19 == 0:
				teams.action(id,"fire",{})
			if seen%480 == 180:
				teams.action(id,"ability",{})
	# Jump low obstacles, and strafe free of taller walls before resuming pursuit.
	var flags := 0
	if tick%60 == 0:
		if origin.distance_to(previous) < 0.75 and not p.freeze:
			sidestep = 36
		previous = origin
	if sidestep > 0:
		move = Vector2.RIGHT if id%2 else Vector2.LEFT
		sidestep -= 1
	if p.body.ground and (sidestep == 35 or (target and (tick+id*71)%216 == 0)):
		flags = Pilot.JUMP | Pilot.PRESS
	if capture and p.body.ground and offset.y > 4 and tick%45 == 0:
		flags |= Pilot.JUMP | Pilot.PRESS
	if target and offset.y > 6 and pitch > 0.32 and p.body.hp > 60 and tick%180 == 0:
		flags |= Pilot.BOOST | Pilot.REAR
	return [yaw,pitch,move,flags]
