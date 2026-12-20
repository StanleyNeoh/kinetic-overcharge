extends SceneTree

var failures := 0
var checks := 0
var game

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func compare():
	var rows: Dictionary = game.public_roster()
	var before := var_to_bytes(rows)
	var viewers: Array = game.roster.keys()
	viewers.append(78)
	for pass_index in 2:
		viewers.reverse()
		for id in viewers:
			var cached: Dictionary = game.view_for(id,rows)
			check(cached == game.view_for(id),"same data as isolated view")
			check(var_to_bytes(rows) == before,"shared rows immutable across recipients")
			check(cached.spectating == (id == 78),"spectator flag")
			if id == 78:
				check(cached.me.is_empty(),"no private state for spectator")
			else:
				check(cached.me.has("death") == (not game.teams.players[id].alive),"private death")
				check(cached.me.has("vision") == (not game.teams.players[id].alive),"ally vision")
			for key in game.roster:
				var entry: Dictionary = cached.players[key]
				var body = game.roster[key]
				check(entry.has("anchor") == (key != id and body.tethered and not body.disabled),"remote anchor")
				check(entry.has("pulses") == (key != id and not body.rockets.is_empty() and not body.disabled),"remote rocket")
				check(not entry.has("vision") and not entry.has("ammo"),"private fields absent")

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	for i in range(1,8): game.add_bot(i%2,game.teams.ROLES[i%3])
	game.teams.action(1,"sandbox",{})
	game.spectators[78] = {}
	check(game.roster.size() == 8,"full roster")
	game.pilot.tethered = true
	game.pilot.anchor = Vector3(10,20,30)
	var other = game.roster[game.bots.keys()[0]]
	other.rockets.append([Vector3.ONE,Vector3.FORWARD])
	other.rocket_ticks.append(3)
	compare()
	if "--bench" in OS.get_cmdline_user_args(): batches()
	var old: Dictionary = game.public_roster()
	game.teams._death(game.teams.players[1])
	game.pilot.position.x += 2
	compare()
	check(old[1].alive and old[1].position != game.public_roster()[1].position,"no stale positions or lives")
	game.teams._spawn(game.teams.players[1])
	compare()
	game.spectators.erase(78)
	game.queue_free()
	await process_frame
	print("SNAPSHOT VIEWS checks=",checks," failures=",failures)
	quit(int(failures>0))

func bench(shared: bool) -> int:
	var begin := Time.get_ticks_usec()
	for tick in 10:
		var rows: Dictionary = game.public_roster() if shared else {}
		for id in game.roster:
			game.view_for(id,rows)
	return Time.get_ticks_usec()-begin

func batches():
	for i in 21:
		for shared in [i%2==0,i%2==1]:
			var elapsed := bench(shared)
			if i: print("BATCH ",int(shared)," ",elapsed)
