extends SceneTree

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1,"Hacker")
	game.add_bot(0,"Hacker")
	game.add_bot(0,"Operator")
	game.teams.action(1,"sandbox",{})
	game.in_lobby = false
	game.show_menu(false)
	var ids: Array = game.bots.keys()
	var enemy: int = ids[0]
	var owner: int = ids[1]
	var ally: int = ids[2]
	var players: Dictionary = game.teams.players
	var view = game.team_view
	game.yaw = .83
	game.teams._death(players[1])
	for id in ids:
		players[id].body.position = Vector3(ids.find(id)*3,90,0)
	game.teams.action(owner,"slot_2",{})
	game.teams.before_tick()
	game.teams.after_tick()
	game.teams.action(owner,"ability2",{})
	game.teams.before_tick()
	game.teams.after_tick()
	var state: Dictionary = game.view_for(1)
	if not state.me.has("vision"):
		printerr("Missing followed ally visibility")
		quit(1)
		return
	assert(not game.view_for(enemy).me.has("vision"))
	assert(state.me.vision.size() == 2)
	game.apply_team_state(state)
	view.refresh(.016)
	assert(view.follow_slot == players[owner].slot_id and not view.haze.visible and view.suits[enemy].visible)
	view.cycle = true
	view.refresh(.016)
	assert(view.follow_slot == players[ally].slot_id and view.haze.visible and not view.suits[enemy].visible)
	assert(view.haze.material_override.get_shader_parameter("field") != null)
	assert(not view.scoped and not view.emitter.visible)
	game.teams._spawn(players[1])
	game.apply_team_state(game.view_for(1))
	view.refresh(.016)
	assert(view.follow_slot == 0 and not view.haze.visible and game.yaw == 0 and is_equal_approx(game.camera.rotation.y,game.yaw))
	game.queue_free()
	await process_frame
	print("FOLLOW VISION COMPLETE")
	quit()
