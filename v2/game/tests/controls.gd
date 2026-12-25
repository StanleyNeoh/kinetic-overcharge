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

func mouse(button: MouseButton, down := true, ctrl := false):
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = down
	event.ctrl_pressed = ctrl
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
		assert(session.bindings.layout.match_voice == KEY_B)
		key(KEY_F11)
		key(KEY_F11,false)
		assert(session.settings.choices.fullscreen.selected == 1)
		key(KEY_F11)
		key(KEY_F11,false)
		assert(session.settings.choices.fullscreen.selected == 0)
		assert(session.bindings.layout.boost == KEY_Q)
		assert(not session.bindings.layout.has("wings") and session.bindings.layout.sprint == KEY_SHIFT)
		key(KEY_L)
		assert(Input.is_action_pressed("jump"))
		key(KEY_L, false)
		assert(not session.bindings.layout.has("training"))
		assert(session.bindings.layout.fire == -MOUSE_BUTTON_LEFT)
		assert(not session.bindings.layout.has("wing_lock"))
		session.show_menu(true)
		press("Settings")
		press("Controls")
		press("Defaults")
		press("Save")
		press("Done")
		session.show_menu(false)
		var pilot = session.pilot
		assert(pilot.ground)
		key(KEY_H)
		key(KEY_H, false)
		assert(session.menu and session.bindings.visible)
		press("Cancel")
		press("Done")
		session.show_menu(false)
		key(KEY_S)
		assert(session.input_frame()[2].y > 0)
		key(KEY_S, false)
		key(KEY_D)
		key(KEY_SHIFT, true, true)
		assert(session.input_frame()[3] & session.Pilot.SPRINT)
		key(KEY_1, true, true)
		assert(Input.is_action_pressed("slot_1"))
		key(KEY_1, false, true)
		assert(not Input.is_action_pressed("slot_1"))
		key(KEY_SPACE)
		for i in 4: await physics_frame
		assert(not pilot.ground and pilot.deployed)
		key(KEY_SPACE, false)
		key(KEY_SHIFT, false)
		key(KEY_Q)
		for i in 3: await physics_frame
		assert(pilot.velocity.z < -10 and pilot.velocity.x > 0)
		key(KEY_Q, false)
		key(KEY_D, false)
		key(KEY_SHIFT)
		for i in 2: await physics_frame
		assert(not pilot.deployed)
		key(KEY_SHIFT, false)
		key(KEY_CTRL)
		key(KEY_CTRL, false)
		for i in 4: await physics_frame
		assert(not pilot.deployed)
		key(KEY_SPACE)
		for i in 3: await physics_frame
		assert(pilot.deployed and session.input_frame()[3] & session.Pilot.WING)
		key(KEY_S)
		assert(session.input_frame()[2].y == 0)
		assert(session.input_frame()[3] & session.Pilot.BRAKE)
		key(KEY_S, false)
		session.pitch = 0.5
		key(KEY_SHIFT)
		assert(not session.input_frame()[3] & session.Pilot.BRAKE)
		assert(not session.bindings.layout.has("slide"))
		key(KEY_Q)
		key(KEY_Q,false)
		key(KEY_SHIFT, false)
		for i in 3: await physics_frame
		assert(pilot.velocity.z < 0 and not pilot.forward_blast)
		var before_clicks: float = pilot.hp
		for i in 2:
			key(KEY_Q)
			key(KEY_Q,false)
		for i in 3: await physics_frame
		assert(pilot.hp == before_clicks - 2*session.Pilot.BOOST_COST)
		for i in 2:
			key(KEY_SPACE,false)
			for j in 2: await physics_frame
			assert(not pilot.deployed)
			key(KEY_SPACE)
			for j in 2: await physics_frame
			assert(pilot.deployed)
		key(KEY_SPACE,false)
		session.show_menu(true)
		press("Settings")
		press("Controls")
		bind_key("Jump / hold wings", KEY_J)
		bind_key("Menu", KEY_M)
		bind_key("Boost", KEY_K)
		bind_key("Ability / melee", KEY_U)
		press("Mouse speed 100%")
		press("Invert mouse Y")
		bind_key("Fire", KEY_I)
		bind_key("Aim / alt fire", KEY_O)
		press("Save")
		press("Done")
		assert(InputMap.action_get_events("jump")[0].keycode == KEY_J)
		assert(not InputMap.has_action("wing_lock"))
		assert("J" in session.bindings.prompt("jump"))
		press("Settings")
		press("Controls")
		press("Defaults")
		press("Cancel")
		press("Done")
		assert(InputMap.action_get_events("jump")[0].keycode == KEY_J)
		session.show_menu(false)
		key(KEY_ESCAPE)
		assert(session.menu)
		print("CONTROLS saved")
	else:
		session.team_action("class",{"role":"Hacker","mobility":"Grapple"})
		await physics_frame
		key(KEY_3)
		key(KEY_3,false)
		session.pitch = -1.5
		key(KEY_I)
		for i in 4: await physics_frame
		assert(session.pilot.tethered)
		key(KEY_O)
		key(KEY_E)
		key(KEY_E,false)
		assert(session.team_view.melee_cooldown() == 0)
		assert(session.hud.key("ability") == "U")
		key(KEY_U)
		key(KEY_U,false)
		assert(session.team_view.melee_cooldown() > 0)
		var reel: int = session.input_frame()[3]
		assert(reel & session.Pilot.REEL)
		assert(not reel & session.Pilot.RELEASE_TOOL)
		assert(session.pilot.tethered and Input.is_action_pressed("fire"))
		key(KEY_O,false)
		key(KEY_1)
		key(KEY_1,false)
		key(KEY_I,false)
		for i in 2: await physics_frame
		assert(session.pilot.tethered)
		key(KEY_3)
		key(KEY_3,false)
		key(KEY_I)
		key(KEY_I,false)
		for i in 2: await physics_frame
		assert(not session.pilot.tethered)
		key(KEY_1)
		key(KEY_1,false)
		session.pitch = -0.16
		var look := InputEventMouseMotion.new()
		look.relative = Vector2(10,10)
		look.screen_relative = look.relative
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
		session.team_action("class",{"role":"Hacker","mobility":"Wings"})
		await physics_frame
		var pilot = session.pilot
		key(KEY_J)
		for i in 3: await physics_frame
		assert(pilot.velocity.y > 4)
		key(KEY_J, false)
		key(KEY_K)
		for i in 3: await physics_frame
		assert(pilot.velocity.z < -10)
		key(KEY_J)
		for i in 3: await physics_frame
		session.yaw = 0.8
		assert(session.input_frame()[3] & session.Pilot.WING)
		for i in 6: await physics_frame
		assert(pilot.deployed and pilot.axis.x < -0.3)
		key(KEY_J,false)
		print("CONTROLS flight ", pilot.velocity, " axis ", pilot.axis)
		session.show_menu(true)
		session.team_action("class",{"role":"Hacker","mobility":"Grapple"})
		await physics_frame
		assert(not session.pilot.wings_enabled)
		press("Settings")
		press("Controls")
		press("Defaults")
		press("Save")
		press("Done")
		assert(InputMap.action_get_events("jump")[0].keycode == KEY_SPACE)
		session.show_menu(false)
		key(KEY_BACKSPACE)
		for i in 4: await physics_frame
		key(KEY_BACKSPACE, false)
		while session.team_view.melee_cooldown() > 0: await process_frame
		key(KEY_E)
		key(KEY_E,false)
		assert(session.team_view.melee_cooldown() == 0)
		assert(not session.input_frame()[3] & session.Pilot.BOOST)
		mouse(MOUSE_BUTTON_WHEEL_UP)
		assert(session.equipped_slot == 3)
		mouse(MOUSE_BUTTON_LEFT)
		mouse(MOUSE_BUTTON_RIGHT)
		key(KEY_Q)
		key(KEY_E)
		key(KEY_E,false)
		key(KEY_Q,false)
		assert(session.team_view.melee_cooldown() > 0)
		session.team_view._process(0.08)
		assert(session.team_view.emitter.position.z < -0.14)
		session.team_view._process(0.28)
		assert(session.team_view.emitter.position.z > -0.12)
		key(KEY_E)
		key(KEY_E,false)
		assert(session.team_view.melee_cooldown() < 0.3)
		var flags: int = session.input_frame()[3]
		for flag in [session.Pilot.BOOST,session.Pilot.REAR,session.Pilot.UTILITY,session.Pilot.USE_TOOL,session.Pilot.REEL]:
			assert(flags & flag)
		assert(not session.team_view.aim_latched)
		assert(not session.input_frame()[3] & session.Pilot.USE_TOOL)
		mouse(MOUSE_BUTTON_RIGHT,false)
		key(KEY_R)
		key(KEY_R,false)
		assert(not session.input_frame()[3] & session.Pilot.USE_TOOL)
		mouse(MOUSE_BUTTON_WHEEL_DOWN)
		mouse(MOUSE_BUTTON_LEFT,false)
		assert(session.equipped_slot == 1)
		assert(not session.input_frame()[3] & session.Pilot.RELEASE_TOOL)
		key(KEY_2)
		assert(session.equipped_slot == 2)
		key(KEY_3)
		mouse(MOUSE_BUTTON_LEFT)
		mouse(MOUSE_BUTTON_LEFT,false)
		assert(session.input_frame()[3] & session.Pilot.RELEASE_TOOL)
		session.team_view._process(0.4)
		session.solo = false
		key(KEY_E)
		key(KEY_E,false)
		assert(session.team_view.melee_cooldown() == 0)
		print("CONTROLS tools and wheel")
	quit()
