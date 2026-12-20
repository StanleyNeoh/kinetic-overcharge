extends SceneTree
# Run with an isolated user data directory. This test saves comfort settings.

func key(code: Key):
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func zoom():
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_RIGHT
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func press(title: String):
	for button in root.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and not button.disabled and button.text == title:
			button.pressed.emit()
			return
	push_error("No visible button "+title)
	quit(1)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if "--configure" in OS.get_cmdline_user_args():
		key(KEY_TAB)
		await process_frame
		assert(game.team_view.open and root.gui_get_focus_owner() != null)
		key(KEY_TAB)
		key(KEY_ESCAPE)
		press("Settings")
		press("Comfort")
		for option in ["minimal","dim","numbers"]:
			game.settings.choices[option].item_selected.emit(1)
		game.settings.close(true)
		key(KEY_ESCAPE)
		assert(not game.team_view.open and not game.menu)
		key(KEY_F9)
		assert(game.camera.fov == 95)
		print("FEEDBACK configured")
	else:
		assert(game.camera.fov == 78 and game.team_view.options.minimal)
		assert(game.team_view.options.dim and game.team_view.options.numbers)
		game.begin_host()
		await physics_frame
		await physics_frame
		key(KEY_TAB)
		await process_frame
		key(KEY_TAB)
		key(KEY_ESCAPE)
		press("Match rules")
		press("Team sandbox")
		for tick in 12:
			await physics_frame
			if game.team_view.sheet.switch_class.is_visible_in_tree(): break
		await process_frame
		press("Switch characters")
		press("Rogue")
		await physics_frame
		await physics_frame
		assert(game.team_state.players[1].role == "Rogue")
		press("Hacker")
		press("Last team standing")
		key(KEY_TAB)
		await physics_frame
		await physics_frame
		await process_frame
		assert(game.team_state.settings.mode == "elimination")
		assert(game.team_state.players[1].role == "Hacker")
		zoom()
		for i in 4: await process_frame
		var zoomed: float = game.camera.fov
		assert(zoomed < 78 and game.team_view.scoped)
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_UP
		wheel.pressed = true
		Input.parse_input_event(wheel)
		Input.flush_buffered_events()
		assert(game.equipped_slot == 1 and game.team_view.options.scope == 5)
		zoom()
		for i in 4: await process_frame
		assert(not game.team_view.scoped and game.camera.fov > zoomed)
		key(KEY_2)
		await physics_frame
		await physics_frame
		key(KEY_E)
		await physics_frame
		await physics_frame
		assert(game.team_state.me.cd2 > 0 and game.team_state.clouds[0].own)
		key(KEY_3)
		key(KEY_E)
		for i in 4: await physics_frame
		assert(game.team_state.me.melee_cd > 0 and game.team_state.me.cd2 > 0)
		assert(game.team_view.melee_cooldown() >= game.team_state.me.melee_cd)
		key(KEY_1)
		key(KEY_P)
		await physics_frame
		await physics_frame
		await process_frame
		await process_frame
		assert(game.team_view.injury>0 and game.team_view.marker>0)
		assert(game.pilot.hp == 1)
		print("FEEDBACK restored, class, rules and hit confirmed")
	quit()
