extends SceneTree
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
	game.add_bot(1)
	var peer: int = game.bots.keys()[0]
	var other = game.roster[peer]
	game.tag = true
	game.hunter = 1
	game.have_other = true
	game.pilot.position = Vector3(0,150,0)
	for separation in [1.,1.,6.,1.]:
		other.position = Vector3(0,150,separation)
		game.check_tag({1:game.pilot.position,peer:other.position})
	check(game.count == 2 and game.hunter == 1,"catches require separation and keep roles")
	check(game.hud.has_method("chase_label"),"chase label")
	if game.hud.has_method("chase_label"):
		check("CHASE" in game.hud.chase_label() and "02" in game.hud.chase_label(),"show role and catches")
	game.change_mode(true)
	check(game.hunter == peer and game.count == 0,"swap resets catches")
	if game.hud.has_method("chase_label"):
		check("EVADE" in game.hud.chase_label(),"evade after swap")
		game.have_other = false
		check("WARM-UP" in game.hud.chase_label(),"solo warm-up")
	game.add_bot(0,"Rogue")
	game.add_bot(0,"Operator")
	game.teams.action(1,"sandbox",{})
	var state: Dictionary = game.view_for(1)
	var mine: Dictionary = state.players[1]
	mine.alive = false
	mine.respawn = 1.5
	var view = game.team_view
	for role in ["Rogue","Operator"]:
		view.observe(state.players,mine)
		var lines := " ".join(game.hud.recap_lines(state,view))
		check("RETURN" in lines and role in lines and "Bot" in lines,"follow "+role+" during return")
		for player in state.players.values():
			if player.slot_id == view.follow_slot: player.online = false
	view.observe(state.players,mine)
	check(not view.follow_slot,"no enemy fallback")
	mine.alive = true
	view.observe(state.players,mine)
	check(game.hud.recap_lines(state,view).is_empty(),"return clears follow info")
	game.queue_free()
	await process_frame
	print("ROLES COMPLETE failures=",failures)
	quit(1 if failures else 0)
