extends SceneTree
const Pilot = preload("res://pilot.gd")
var game
var teams
var failures := 0
var waves := 0
var returns := 0
var instant := 0
var departures := 0
var survivors := 0
var counterfire := "--counterfire" in OS.get_cmdline_user_args()
var answers := 0
var attackers_lost := 0

func check(ok: bool,label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

# Four reserves return simultaneously. Match standing sniper pairs on
# opposite faces of the launch wall, then vary their numbers and spacing.
func wave(side: int, front: int, tactic: int, centered: bool):
	check(teams.action(1,"sandbox",{}) == "", "sandbox")
	check(teams.action(1,"settings",{"mode":"ctf"}) == "", "settings")
	for p in teams.players.values(): check(teams.action(p.id,"class",{"role":"Hacker"}) == "", "class")
	check(teams.action(1,"start",{}) == "", "start")
	var victims := []
	var snipers := []
	var axis := 1 if side==0 else -1
	var shots := 0
	var attempts := 0
	for p in teams.players.values():
		if p.team == side:
			victims.append(p)
			teams._death(p)
			p.respawn = 1
		else:
			var n := snipers.size()
			var x: float = [-7,7,0][n] if n < front else [-13,13,16][n-front]
			var z := 88.5 if n < front else 95.
			if centered:
				x = [0,12,-12][n] if n < front else [3,-3,-7][n-front]
				z = 88.35 if n < front else 99.
			p.body.position = Vector3(x*axis,12.903,axis*z)
			shots -= p.shot_seq
			snipers.append(p)
	teams.before_tick()
	teams.after_tick()
	var positions := []
	var escaped := {}
	var deaths := 0
	var alive := 0
	var visible := 0
	# Fixed volleys every 48 ticks, hold until visible, then hold until
	# visible against one returning Hacker using smoke after six ticks.
	var reactive := tactic > 0
	for q in victims:
		check(q.alive and not q.body.disabled and q.body.position not in positions,"reserve")
		positions.append(q.body.position)
		for p in snipers:
			if p.body.ray(p.body.position+p.body.eye_offset,q.body.position+Vector3.UP*.75).is_empty():
				visible += 1
	for tick in 150:
		var commands := {}
		var picked := [] # Spread fire across visible targets first.
		if tactic == 2 and tick == 5:
			teams.action(victims[0].id,"slot_2",{})
		if tactic == 2 and tick == 6:
			for q in victims:
				if q.alive:
					check(teams.action(q.id,"ability2",{}) == "","smoke")
					break
		for p in snipers:
			commands[p.id] = [0.,0.,Vector2.ZERO,0]
			if not p.alive or p.cooldown > 1 or (not reactive and tick%48): continue
			var best := INF
			var selected := 0
			var eye: Vector3 = p.body.position+p.body.eye_offset
			for q in victims:
				if not q.alive or q.id in p.smoked or p.blind: continue
				var head: Vector3 = q.body.position+Vector3.UP*.75
				var hidden: bool = not p.body.ray(eye,head).is_empty()
				if hidden and reactive: continue
				var score := eye.distance_to(head)
				if hidden: score += 1000.
				if q.id in picked: score += 100.
				if score < best:
					best = score
					selected = q.id
			if not selected: continue
			picked.append(selected)
			var aim := eye.direction_to(teams.players[selected].body.position+Vector3.UP*.75)
			var yaw := atan2(-aim.x,-aim.z)
			var pitch := asin(aim.y)
			commands[p.id] = [yaw,pitch,Vector2.ZERO,0]
			teams.aim(p.id,yaw,pitch)
			check(teams.action(p.id,"fire",{}) == "","shoot")
			attempts += 1
		for q in victims:
			var flags := Pilot.SPRINT
			var z: float = q.body.position.z*axis
			if q.body.ground and q.body.position.y > 10 and z > 91 and z < 94.5:
				flags |= Pilot.JUMP | Pilot.PRESS
			commands[q.id] = [0. if axis==1 else PI,0.,Vector2.UP,flags]
		# After a 200 ms reaction, keep sprinting down the same lane
		# while matching the attackers' ideal aim and sight constraints.
		if counterfire and tick >= 12:
			picked.clear()
			for q in victims:
				if not q.alive or q.blind or q.cooldown > 1: continue
				var eye: Vector3 = q.body.position+q.body.eye_offset
				var best := INF
				var selected := 0
				for p in snipers:
					if not p.alive or p.id in q.smoked: continue
					var head: Vector3 = p.body.position+Vector3.UP*.75
					if q.body.ray(eye,head): continue
					var score := eye.distance_to(head) + (100. if p.id in picked else 0.)
					if score < best:
						best = score
						selected = p.id
				if not selected: continue
				picked.append(selected)
				var aim := eye.direction_to(teams.players[selected].body.position+Vector3.UP*.75)
				var yaw := atan2(-aim.x,-aim.z)
				var pitch := asin(aim.y)
				var local := Vector3(0,0,-axis).rotated(Vector3.UP,-yaw)
				commands[q.id] = [yaw,pitch,Vector2(local.x,local.z),commands[q.id][3]]
				teams.aim(q.id,yaw,pitch)
				check(teams.action(q.id,"fire",{}) == "","counterfire")
				answers += 1
		game.step_roster(commands[1],commands)
		for q in victims:
			if tick == 0 and not q.alive: deaths += 1
			if tick == 80 and q.alive:
				check(q.body.ground and q.body.position.z*axis < 75,"clear ground route")
			if q.alive and q.body.position.z*axis < 85: escaped[q.id] = true
			if q.alive and tick == 149: alive += 1
	for p in snipers:
		shots += p.shot_seq
		if not p.alive: attackers_lost += 1
	var label := str([game.arena_id,side,front,tactic,centered])
	# Reactive snipers hold fire behind solid cover. Fixed volleys always
	# shoot, including when the whole returning wave stays out of sight.
	check(shots > 0 or (reactive and attempts == 0),"no shots "+label)
	check(visible == 0,"exposed opening "+label)
	check(deaths == 0,"lethal opening "+label)
	check(escaped.size() == victims.size(),"blocked exit "+label)
	returns += victims.size()
	instant += deaths
	departures += escaped.size()
	survivors += alive
	print("SPLIT ",label," rays=",visible," shots=",shots," deaths=",deaths," escaped=",escaped.size()," survivors=",alive)
	waves += 1

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	teams = game.teams
	for i in range(1,8): check(game.add_bot(i%2) == "","add")
	for map in game.Catalog.NAMES.size():
		game.load_arena(map)
		for body in game.roster.values(): game.configure_pilot(body)
		await physics_frame
		await physics_frame
		for side in 2:
			for front in [1,2,3]:
				for tactic in 3:
					wave(side,front,tactic,false)
					if map in [0,2,6,8]: wave(side,front,tactic,true)
	game.queue_free()
	await process_frame
	if counterfire:
		check(answers > 0 and attackers_lost > 0,"return fire hit attackers")
		print("COUNTERFIRE attempts=",answers," attackers_lost=",attackers_lost)
	print("SPLIT COMPLETE waves=",waves," returns=",returns," instant=",instant,
		" exits=",departures," survivors=",survivors," failures=",failures)
	quit(1 if failures or waves != 252 or returns != 1008 else 0)
