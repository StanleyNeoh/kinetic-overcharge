extends SceneTree

func press(title: String):
	for button in root.find_children("*", "Button", true, false):
		if button.is_visible_in_tree() and button.text == title:
			if button is CheckBox: button.button_pressed = not button.button_pressed
			button.pressed.emit()
			return
	push_error("Missing button " + title)
	quit(1)

func key(code: Key, down := true, shifted := false):
	var event := InputEventKey.new()
	event.keycode = code
	event.shift_pressed = shifted
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func bind_key(action: String, code: Key):
	press(action)
	key(code)
	key(code, false)

func _initialize():
	await physics_frame
	var configure := "--configure" in OS.get_cmdline_user_args()
	if configure:
		var legacy := ConfigFile.new()
		var keys := {"boost": KEY_V, "wings": KEY_SHIFT, "wing_lock": KEY_ALT,
			"hold_invert": KEY_C, "field_of_view": KEY_F, "invert_alt": -MOUSE_BUTTON_XBUTTON2,
			"jump": KEY_L, "training": -MOUSE_BUTTON_LEFT}
		for action in keys: legacy.set_value("keys", action, keys[action])
		legacy.save("user://controls.cfg")
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	for i in 10: await physics_frame
	if configure:
		assert(not session.bindings.toggle_steering)
		key(KEY_L)
		assert(Input.is_action_pressed("jump") and not Input.is_action_pressed("lightning_alt"))
		key(KEY_L, false)
		assert(session.bindings.layout.training == -MOUSE_BUTTON_LEFT)
		assert(session.bindings.layout.fire != -MOUSE_BUTTON_LEFT)
		assert(session.bindings.layout.wings_alt != -MOUSE_BUTTON_XBUTTON2)
		session.show_menu(true)
		press("Controls")
		press("Defaults")
		press("Save")
		session.show_menu(false)
		key(KEY_D)
		key(KEY_SHIFT, true, true)
		key(KEY_1, true, true)
		assert(Input.is_action_pressed("slot_1"))
		key(KEY_1, false, true)
		assert(not Input.is_action_pressed("slot_1"))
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
		press("Mouse speed 100%")
		press("Invert mouse Y")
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
		var look := InputEventMouseMotion.new()
		look.relative = Vector2(10,10)
		var previous := Vector2(session.yaw,session.pitch)
		root.push_input(look, true)
		Input.flush_buffered_events()
		assert(Vector2(session.yaw,session.pitch).is_equal_approx(previous + Vector2(-0.025,0.025)))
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
