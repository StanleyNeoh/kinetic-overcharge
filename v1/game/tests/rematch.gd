extends SceneTree

const Pilot = preload("res://pilot.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1,"Rogue",2)
	game.teams.settings.respawns = 0
	game.publish_lobby()
	game.panel.launch.pressed.emit()
	var view = game.team_view
	var bot: int = game.bots.keys()[0]
	var duration: int = game.teams.settings.duration * 60
	for round_index in 5:
		# Force an elimination without depending on spawn exposure or weapon tuning.
		game.pilot.hp = 0
		game._physics_process(Pilot.DT)
		check(game.team_state.phase == "result","elimination ends round")
		view.toggle()
		check(view.open and not view.sheet.start.disabled,"rematch available")
		if round_index == 0:
			game.teams.players[bot].team = 0
			view.sheet.start.pressed.emit()
			view.sheet.refresh()
			check(view.open and not view.sheet.start.disabled and view.sheet.hint.text == "Choose two valid teams","denied start stays open for retry")
			game.teams.players[bot].team = 1
		Input.action_press("ui_accept")
		Input.action_press("jump")
		Input.action_press("fire")
		view.sheet.pilot_buttons[round_index % 3].pressed.emit()
		check(game.team_state.players[1].next == game.inventory.ROLES[round_index % 3],"paused class preview")
		if round_index == 0:
			view.sheet.change("duration",-1)
			view.sheet.change("duration",-1)
			duration -= 3600
			check(game.team_state.settings.duration*60 == duration,"two paused timer edits")
		game.bots[bot].target = 1
		game.bots[bot].seen = 80
		view.fire_held = true
		view.injury = 1.
		game.pending_boosts.append(Pilot.REAR)
		view.sheet.start.pressed.emit()
		check(not view.open and not view.sheet.visible and not game.menu,"results close on acceptance")
		check(game.team_state.phase == "live" and game.team_state.result == "" and game.team_state.players[1].deaths == 0,"live state published immediately")
		check(game.team_state.players[1].role == game.inventory.ROLES[round_index % 3],"selected class survives rematch")
		check(game.bots[bot].target == 0 and game.bots[bot].seen == 0 and game.bots[bot].tick == 0 and game.bots[bot].difficulty == 2,"reset bot perception while keeping difficulty")
		check(not view.fire_held and view.injury == 0 and game.pending_boosts.is_empty(),"stale inputs and cues cleared")
		check(not (game.input_frame()[3] & (Pilot.PRESS | Pilot.JUMP | Pilot.WING | Pilot.AUTO_FIRE)),"held confirm does not enter play")
		Input.action_release("jump")
		Input.action_release("ui_accept")
		Input.action_release("fire")
		if view.open: break
		for tick in 6: game._physics_process(Pilot.DT)
		check(game.teams.timer < duration,"clock advances without Tab")
		await process_frame
		Input.action_press("jump")
		check(game.input_frame()[3] & Pilot.JUMP != 0,"fresh gameplay input accepted")
		Input.action_release("jump")
		await process_frame
	game.pilot.hp = 0
	game._physics_process(Pilot.DT)
	var outcome: String = game.hud.recap_lines(game.team_state,view)[0]
	view.toggle()
	game.team_action("settings",{"mode":"ctf"})
	check(game.team_state.settings.mode == "ctf" and game.hud.recap_lines(game.team_state,view)[0] == outcome,"editing next mode preserves last score")
	game.spectating = true
	view.sheet.refresh()
	check(view.sheet.host.all(func(control): return control.disabled),"spectators cannot edit participant settings")
	game.go_home()
	check(not game.connected and not view.open and game.roster.is_empty(),"host exit")
	game.queue_free()
	await process_frame
	print("REMATCH COMPLETE %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
