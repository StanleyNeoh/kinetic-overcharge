extends SceneTree

const Pilot = preload("res://pilot.gd")
var failed := 0
var lanes := 0
var shots := 0
var exits := 0
var game

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",game.Catalog.title(game.arena_id)," ",label)
		failed += 1

func opening_shot(actor: int, victim: int):
	var teams = game.teams
	check(teams.action(1,"sandbox",{}) == "", "sandbox")
	check(teams.action(actor,"class",{"role":"Hacker"}) == "", "choose sniper")
	check(teams.action(1,"start",{}) == "", "start")
	var p: Dictionary = teams.players[actor]
	var q: Dictionary = teams.players[victim]
	p.look = (p.body.position+p.body.eye_offset).direction_to(q.body.position+Vector3.UP*.75)
	var seq: int = p.shot_seq
	check(teams.action(actor,"fire",{}) == "", "fire accepted")
	teams.before_tick()
	teams.after_tick()
	check(p.shot_seq > seq and q.alive and q.body.hp == 100., "safe from opening sniper")
	shots += 1

func routes(body: Pilot):
	var side := signf(body.spawn.z)
	for flank in [-1,0,1]:
		body.reset()
		if flank:
			# Walk to either end of cover before heading down the ramp.
			for tick in 210:
				if body.position.x*flank >= 13: break
				body.step([0.,0.,Vector2(flank,0),0])
		for tick in 86:
			var jump := Pilot.JUMP | Pilot.PRESS if flank == 0 and tick == 20 else 0
			body.step([0.,0.,Vector2(0,-side),jump])
		check(body.position.z*side < 87 and body.hp > 0,"exit %d from %s" % [flank,body.spawn])
		exits += 1
	body.reset()

# Test both deployment tools with the same jump timing, from real deck slots.
func launch(body: Pilot, grapple: bool) -> int:
	body.reset()
	var side := signf(body.spawn.z)
	var yaw := 0. if side > 0 else PI
	for tick in 100:
		var flags := Pilot.UTILITY if grapple else 0
		if grapple and tick == 1: flags |= Pilot.USE_TOOL
		if grapple and tick == 2:
			check(body.tethered,"grapple caught the wall")
			flags |= Pilot.REEL
		if tick == 20:
			flags |= Pilot.JUMP | Pilot.PRESS
			if grapple: flags |= Pilot.RELEASE_TOOL
		if not grapple and tick == 36: flags |= Pilot.BOOST | Pilot.REAR
		body.step([yaw,0.,Vector2.UP,flags])
		if body.position.z*side < 85:
			check(not body.tethered and body.hp > 0,"live exit")
			return tick+1
	check(false,"launch blocked")
	return -1

# Isolate the last approach to the enemy flag from the rest of the route.
func approach_flag(id: int) -> int:
	var teams = game.teams
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	var p: Dictionary = teams.players[id]
	var body: Pilot = p.body
	var enemy: int = 1-p.team
	var base: Vector3 = teams.BASES[enemy]
	var side := signf(base.z)
	body.position = base - Vector3.BACK*side*11.
	for tick in 240:
		var flags := Pilot.JUMP | Pilot.PRESS if tick == 20 else 0
		var move := clampf((base.z-body.position.z)*.6,-1.,1.)
		body.step([PI/2,0.,Vector2(-move,0),flags])
		teams._flags()
		if teams.carriers[enemy] == id: return tick+1
	check(false,"flag blocked at "+str(body.position))
	return -1

func camped_respawn(id: int, enemy: int):
	var teams = game.teams
	teams.action(1,"sandbox",{})
	teams.action(1,"start",{})
	var p: Dictionary = teams.players[id]
	var death_site: Vector3 = p.body.position
	var camper: Pilot = teams.players[enemy].body
	camper.position = death_site
	teams._death(p)
	p.respawn = 1
	teams.before_tick()
	check(p.alive and p.body.position.distance_to(death_site) >= 10.,"avoid occupied death site")
	teams.after_tick()

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	var teams = game.teams
	for count in [2,8]:
		while game.roster.size() < count:
			if game.add_bot(game.roster.size()%2) != "":
				printerr("Failed to fill roster")
				quit(1)
				return
		for map in game.Catalog.NAMES.size():
			game.load_arena(map)
			for body in game.roster.values(): game.configure_pilot(body)
			await physics_frame
			await physics_frame
			if count == 2:
				var other: int = game.bots.keys()[0]
				opening_shot(1,other)
				opening_shot(other,1)
			else:
				check(teams.action(1,"sandbox",{}) == "", "full sandbox")
				check(teams.action(1,"start",{}) == "", "4v4")
				for a in teams.players.values():
					if a.team: continue
					for b in teams.players.values():
						if not b.team: continue
						var ray: Dictionary = a.body.ray(a.body.position+a.body.eye_offset,b.body.position+b.body.eye_offset)
						check(not ray.is_empty(),"exposed opposing starts")
						lanes += 1
			for body in game.roster.values(): routes(body)
			if count == 2:
				for id in game.roster:
					var body: Pilot = game.roster[id]
					var boosted := launch(body,false)
					var hooked := launch(body,true)
					var flag := approach_flag(id)
					print("DECK ",map," team=",teams.players[id].team," boost=",boosted," grapple=",hooked," flag=",flag)
				camped_respawn(1,game.bots.keys()[0])
				camped_respawn(game.bots.keys()[0],1)
				check(teams.action(1,"pursuit",{}) == "", "return to Pursuit")
				await physics_frame
				check(game.pilot.ray(Vector3(0,13.5,96),Vector3(0,13.5,-96)).is_empty(),"Pursuit lane restored")
				teams.action(1,"sandbox",{})
	game.queue_free()
	await process_frame
	print("TEAM SPAWN shots=",shots," lanes=",lanes," exits=",exits," failures=",failed)
	quit(1 if failed or shots != 20 or lanes != 160 or exits != 300 else 0)
