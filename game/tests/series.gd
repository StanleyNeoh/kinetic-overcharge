extends SceneTree
const Pilot = preload("res://pilot.gd")
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.team_action("select_room",{"mode":"ctf","map":0})
	game.add_bot(1,"Operator")
	game.add_bot(0,"Hacker")
	game.add_bot(1,"Rogue")
	game.teams.settings.mode = "ctf"
	game.teams.settings.duration = 10
	game.publish_lobby()
	game.panel.launch.pressed.emit()
	var teams = game.teams
	check(teams.phase == "live","launched")
	# Play six full short clocks. Do not force deaths or adjust a live score.
	for round_index in 6:
		if round_index:
			game.team_view.toggle()
			game.team_view.sheet.start.pressed.emit()
			check(not game.team_view.open and teams.timer == 600,"fresh short clock")
		check(teams.wins == [0,0] and teams.carriers == [0,0],"fresh objectives")
		var remaining: int = teams.timer
		var steps := 0
		while teams.phase == "live" and steps < remaining:
			if steps == 40:
				game.show_menu(true)
				game._physics_process(Pilot.DT)
				check(teams.timer == remaining-steps,"local pause")
				game.show_menu(false)
			game._physics_process(Pilot.DT)
			steps += 1
			if steps%300 == 0: await process_frame
		check(teams.phase == "result" and game.team_state.phase == "result","clock finished")
		check(steps == remaining or teams.wins.max() == 3,"legal end")
		check(teams.players.size() == 4 and game.bots.size() == 3,"membership retained")
		var recap: String = " ".join(game.hud.recap_lines(game.team_state,game.team_view))
		check("Time expired" in recap and "captures" in recap and ("Draw" in recap or "Victory" in recap or "Defeat" in recap),"viewer outcome")
		print("SERIES ",round_index," steps=",steps," captures=",teams.wins," result=",teams.result)
		if teams.phase != "result": break
	game.queue_free()
	await process_frame
	print("SERIES COMPLETE failures=",failures)
	quit(1 if failures else 0)
