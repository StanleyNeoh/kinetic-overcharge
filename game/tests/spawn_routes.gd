extends SceneTree

const Pilot = preload("res://pilot.gd")
var game
var teams
var failed := 0
var routes := 0
var waves := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",game.arena_id," ",label)
		failed += 1

func start(defenders := -1):
	check(teams.action(1,"sandbox",{}) == "", "sandbox")
	check(teams.action(1,"settings",{"mode":"ctf"}) == "", "set CTF")
	for p in teams.players.values():
		var role := "Hacker" if defenders >= 0 and p.team != defenders else "Rogue"
		check(teams.action(p.id,"class",{"role":role}) == "", "class")
	check(teams.action(1,"start",{}) == "", "start")

func route(grapple: bool):
	start()
	var timing := [[0,0,0],[0,0,0]]
	for tick in 1500:
		var commands := {}
		for p in teams.players.values():
			var side := 1 if p.team == 0 else -1
			var body: Pilot = p.body
			var pos := body.position*side
			var yaw := 0. if side > 0 else PI
			var flags := 0
			if tick <= 36:
				if grapple:
					flags |= Pilot.UTILITY
					if tick == 1: flags |= Pilot.USE_TOOL
					if tick == 2: check(body.tethered,"hook attached")
					if tick >= 2 and tick < 20: flags |= Pilot.REEL
					if tick == 20: flags |= Pilot.RELEASE_TOOL
				if tick == 20: flags |= Pilot.JUMP | Pilot.PRESS
				if not grapple and tick == 36: flags |= Pilot.BOOST | Pilot.REAR
			else:
				var goal := Vector3(0,0,-96)
				if game.arena_id == 0:
					if pos.z > 45: goal = Vector3(0,0,38)
					elif pos.z > 24: goal = Vector3(30,0,20)
					elif pos.z > -15: goal = Vector3(30,0,-20)
					elif pos.z > -42: goal = Vector3(0,0,-43)
				var offset := (goal-pos)*side
				yaw = atan2(-offset.x,-offset.z)
				if pos.z > -74: flags |= Pilot.SPRINT
				if body.ground and (absf(pos.z+90) < 4.5 or (game.arena_id == 0 and absf(pos.z-8)<.5)):
					flags |= Pilot.JUMP | Pilot.PRESS
			commands[p.id] = [yaw,0.,Vector2.UP,flags]
		game.step_roster(commands[1],commands)
		for p in teams.players.values():
			var side := 1 if p.team == 0 else -1
			var z: float = p.body.position.z*side
			var t: Array = timing[p.team]
			if z <= 91 and not t[0]: t[0] = tick+1
			if z <= 0 and not t[1]: t[1] = tick+1
			if teams.carriers[1-p.team] == p.id and not t[2]: t[2] = tick+1
			if tick==1499: print("STUCK ",game.arena_id," ",p.team," ",p.body.position)
		if timing[0][2] and timing[1][2]: break
	print("ROUTE map=",game.arena_id," grapple=",grapple," times=",timing)
	for t in timing:
		check(t[0] and t[1] > t[0] and t[2] > t[1],"reach cover, midline and flag")
		routes += 1
	for i in 3: check(absi(timing[0][i]-timing[1][i]) < 6,"side timing")

# Force a simultaneous reserve wave with rifle pairs covering both ends.
# Attackers retain perfect aim through cover and fire at legal cadence.
func crossfire(side: int, behind: bool):
	start(side)
	var victims := []
	var snipers := []
	var sign_z := 1 if side == 0 else -1
	for p in teams.players.values():
		if p.team == side:
			victims.append(p)
			teams._death(p)
			p.respawn = 1
		else:
			var x: float = ([-16,-13,13,16] if behind else [-10,-7,7,10])[snipers.size()]
			p.body.position = Vector3(x,12.903,sign_z*(95 if behind else 88.5))
			snipers.append(p)
	teams.before_tick()
	teams.after_tick()
	var occupied := []
	var escaped := {}
	var shots := 0
	for p in snipers: shots -= p.shot_seq
	for p in victims:
		check(p.alive and not p.body.disabled and p.body.position not in occupied,"distinct reserve spots")
		occupied.append(p.body.position)
	for tick in 120:
		var commands := {}
		for i in snipers.size():
			var p: Dictionary = snipers[i]
			var q: Dictionary = victims[i]
			var aim: Vector3 = (p.body.position+p.body.eye_offset).direction_to(q.body.position+Vector3.UP*.75)
			var yaw := atan2(-aim.x,-aim.z)
			var pitch := asin(aim.y)
			commands[p.id] = [yaw,pitch,Vector2.ZERO,0]
			teams.aim(p.id,yaw,pitch)
			if tick%48 == 0:
				check(teams.action(p.id,"fire",{}) == "","accepted sniper volley")
			var flags := Pilot.SPRINT
			if not behind and tick == 10: flags |= Pilot.JUMP | Pilot.PRESS
			commands[q.id] = [0. if sign_z == 1 else PI,0.,Vector2.UP,flags]
		game.step_roster(commands[1],commands)
		if tick == 0:
			for p in victims:
				check(p.alive and p.body.hp == 100.,"exposed reserve behind="+str(behind))
		for p in victims:
			if p.alive and p.body.position.z*sign_z < 85: escaped[p.id] = true
	for p in snipers: shots += p.shot_seq
	print("CROSSFIRE map=",game.arena_id," side=",side," behind=",behind," escaped=",escaped.size()," shots=",shots," positions=",occupied)
	check(shots == 12,"three volleys")
	check(escaped.size() == 4,"all can leave under fire")
	waves += 1

func repeated_returns(side: int):
	start()
	var pilots := []
	var snipers := []
	var axis := 1 if side == 0 else -1
	for p in teams.players.values():
		if p.team == side:
			pilots.append(p)
		else:
			var i := snipers.size()
			p.body.position = Vector3((-7 if i%2 == 0 else 7)*axis,12.903,(88.5 if i < 2 else 95.)*axis)
			snipers.append(p)
	for attempt in 2:
		for p in pilots:
			teams._death(p)
			p.respawn = 1
		teams.before_tick()
		teams.after_tick()
		var occupied := []
		for p in pilots:
			var at: Vector3 = p.body.position
			check(at.y < 1. and at not in occupied,"four sheltered lanes on repeat")
			occupied.append(at)
			for enemy in snipers:
				check(not enemy.body.ray(enemy.body.position+enemy.body.eye_offset,at+Vector3.UP*.75).is_empty(),"covered return")
			var floor_hit: Dictionary = p.body.ray(at,at-Vector3.UP)
			check(not floor_hit.is_empty() and floor_hit.normal.y > .99,"supported return")
	# One camper on the ground closes that flank. A free lane on the
	# opposite side must win, even if it was the last death site.
	var victim: Dictionary = pilots[0]
	var original: Vector3 = victim.body.position
	for p in pilots:
		p.body.position = Vector3(0,120,0)
	snipers[0].body.position = original
	victim.death_site = Vector3(-original.x,original.y,original.z)
	var alternative: Vector3 = teams._deck_spawn(victim)
	check(alternative.y < 1 and alternative != victim.death_site,"avoid prior death when another lane is free")
	pilots[1].body.position = alternative
	var chosen: Vector3 = teams._deck_spawn(victim)
	check(chosen == victim.death_site,"reuse only covered free lane")
	snipers[2].body.position = chosen
	check(teams._deck_spawn(victim).y > 12,"no sheltered ground when both sides watched")

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	teams = game.teams
	game.add_bot(1)
	teams.players[1].slot_id = 4
	teams.players[game.bots.keys()[0]].slot_id = 5
	for map in game.Catalog.NAMES.size():
		game.load_arena(map)
		for body in game.roster.values(): game.configure_pilot(body)
		await physics_frame
		await physics_frame
		route(false)
		route(true)
	teams.action(1,"sandbox",{})
	teams.players[1].slot_id = 1
	teams.players[game.bots.keys()[0]].slot_id = 2
	for i in range(2,8):
		check(game.add_bot(i%2) == "","add bot")
	for map in game.Catalog.NAMES.size():
		game.load_arena(map)
		for body in game.roster.values(): game.configure_pilot(body)
		await physics_frame
		await physics_frame
		for side in 2:
			crossfire(side,false)
			crossfire(side,true)
			repeated_returns(side)
	game.queue_free()
	await process_frame
	print("SPAWN ROUTES COMPLETE routes=",routes," waves=",waves," failures=",failed)
	quit(1 if failed or routes != 40 or waves != 40 else 0)
