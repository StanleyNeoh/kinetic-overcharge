extends SceneTree

func press(title: String):
	for button in root.find_children("*", "Button", true, false):
		if button.is_visible_in_tree() and button.text == title:
			button.pressed.emit()
			return
	push_error("Missing button " + title)
	quit(1)

func key(code: Key, down := true):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func bind_key(action: String, code: Key):
	press(action)
	key(code)
	key(code, false)

func _initialize():
	await physics_frame
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	for i in 10: await physics_frame
	if "--configure" in OS.get_cmdline_user_args():
		session.show_menu(true)
		press("Controls")
		press("Defaults")
		press("Save")
		session.show_menu(false)
		key(KEY_D)
		key(KEY_SHIFT)
		for i in 3: await physics_frame
		assert(session.pilot.velocity.z < -10 and session.pilot.velocity.x > 0)
		key(KEY_SHIFT, false)
		key(KEY_D, false)
		key(KEY_SPACE)
		for i in 3: await physics_frame
		key(KEY_SPACE, false)
		key(KEY_V)
		key(KEY_V, false)
		for i in 4: await physics_frame
		assert(session.pilot.deployed)
		assert(session.input_frame()[3] & session.Pilot.LOCK)
		key(KEY_C)
		key(KEY_C, false)
		assert(not session.input_frame()[3] & session.Pilot.LOCK)
		session.show_menu(true)
		press("Controls")
		bind_key("Jump", KEY_J)
		bind_key("Menu", KEY_M)
		bind_key("Boost", KEY_K)
		bind_key("Fire", KEY_I)
		bind_key("Aim", KEY_O)
		bind_key("Steer / free look", KEY_U)
		bind_key("Steer / free look", KEY_J)
		press("Save")
		assert(InputMap.action_get_events("jump")[0].keycode == KEY_J)
		assert(InputMap.action_get_events("wing_lock")[0].keycode == KEY_U)
		assert("J" in session.bindings.help_keys()[1])
		press("Controls")
		press("Defaults")
		press("Cancel")
		assert(InputMap.action_get_events("jump")[0].keycode == KEY_J)
		session.show_menu(false)
		key(KEY_ESCAPE)
		assert(session.menu)
		print("CONTROLS saved")
	else:
		key(KEY_I)
		assert(Input.is_action_pressed("fire"))
		key(KEY_I, false)
		key(KEY_O)
		assert(Input.is_action_pressed("aim"))
		key(KEY_O, false)
		var pilot = session.pilot
		key(KEY_J)
		for i in 3: await physics_frame
		assert(pilot.velocity.y > 4)
		key(KEY_K)
		for i in 3: await physics_frame
		assert(pilot.velocity.z < -10)
		key(KEY_V)
		key(KEY_V, false)
		for i in 3: await physics_frame
		session.yaw = 0.8
		key(KEY_U)
		key(KEY_U, false)
		assert(not session.input_frame()[3] & session.Pilot.LOCK)
		key(KEY_U)
		key(KEY_U, false)
		for i in 6: await physics_frame
		assert(pilot.deployed and pilot.axis.x < -0.3)
		print("CONTROLS flight ", pilot.velocity, " axis ", pilot.axis)
		session.show_menu(true)
		press("Controls")
		press("Defaults")
		press("Save")
		assert(InputMap.action_get_events("jump")[0].keycode == KEY_SPACE)
		session.show_menu(false)
		for blast in [KEY_E, KEY_Q, KEY_SHIFT]:
			key(KEY_R)
			for i in 4: await physics_frame
			key(KEY_R, false)
			if blast == KEY_SHIFT: key(KEY_ALT)
			key(blast)
			for i in 3: await physics_frame
			assert(pilot.velocity.z < -10 if blast == KEY_Q else pilot.velocity.z > 10)
			assert(not pilot.forward_blast)
			key(blast, false)
	quit()
