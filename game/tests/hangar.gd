extends SceneTree
# Run with isolated user data.

func capture(page: String):
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+page+".png")

func tap(code: Key):
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func session():
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var game = preload("res://main.tscn").instantiate()
	branch.add_child(game)
	game.go_home()
	return game

func _initialize():
	await process_frame
	var game = session()
	var ui = game.hangar
	await process_frame
	assert(root.gui_get_focus_owner() == ui.modes.solo)
	await capture("home")
	tap(KEY_DOWN)
	tap(KEY_ENTER)
	assert(ui.mode == "pursuit")
	ui.controls()
	assert(game.bindings.visible)
	tap(KEY_ESCAPE)
	assert(ui.choices.visible and not game.bindings.visible)
	ui.classes.Operator.pressed.emit()
	ui.slots[1].pressed.emit()
	ui.tools[1].pressed.emit()
	ui.classes.Rogue.pressed.emit()
	ui.slots[2].pressed.emit()
	ui.tools[0].pressed.emit()
	ui.modes.lts.pressed.emit()
	await capture("rogue")
	ui.classes.Operator.pressed.emit()
	game.inventory.restore(false)
	assert(game.inventory.role == "Operator" and game.inventory.slots.Rogue == 3)
	ui.launch.pressed.emit()
	for tick in 4: await process_frame
	for tick in 6: await physics_frame
	assert(game.connected and game.teams.active and game.teams.settings.mode == "lts")
	assert(game.team_state.players[1].role == "Operator")
	assert(game.team_state.me.slot == 1 and game.bindings.grapple)
	await capture("brief")
	ui.enter.pressed.emit()
	assert(not game.menu and not ui.visible)
	var guest = session()
	var join = guest.hangar
	join.modes.join.pressed.emit()
	join.classes.Rogue.pressed.emit()
	join.slots[1].pressed.emit()
	join.ip.text = "127.0.0.1"
	join.code.text = "wrong"
	join.launch.pressed.emit()
	for i in 150:
		await physics_frame
		if join.choices.visible: break
	assert(join.choices.visible and join.host_note.text == "Incorrect room code")
	join.code.clear()
	join.launch.pressed.emit()
	for i in 150:
		await physics_frame
		if guest.team_state.get("me",{}).get("slot") == 1: break
	assert(guest.connected and not join.enter.disabled)
	assert(guest.team_state.players[guest.multiplayer.get_unique_id()].role == "Rogue")
	assert(guest.team_state.me.slot == 1 and not guest.bindings.grapple)
	game.team_action("start")
	for tick in 25: await physics_frame
	assert(game.team_state.phase == "live" and game.team_state.me.slot == 1)
	assert(guest.team_state.phase == "live" and guest.team_state.me.slot == 1)
	guest.go_home()
	game.show_menu(true)
	game.go_home()
	assert(game.solo and game.menu and ui.visible)
	ui.modes.solo.pressed.emit()
	ui.launch.pressed.emit()
	for tick in 4: await process_frame
	tap(KEY_ESCAPE)
	assert(ui.choices.visible)
	for id in ["pursuit","sandbox","elimination"]:
		ui.modes[id].pressed.emit()
		ui.launch.pressed.emit()
		for tick in 4: await process_frame
		assert(game.connected)
		if id == "pursuit": assert(game.tag and not game.teams.active)
		else: assert(game.teams.active and (id == "sandbox" or game.teams.settings.mode == id))
		ui.cancel()
	ui.invites()
	assert(game.panel.visible and game.host_mode == "elimination")
	game.go_home()
	print("HANGAR OK")
	quit()
