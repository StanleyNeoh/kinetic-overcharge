extends SceneTree


func activate(title: String):
	for control in root.find_children("*","Button",true,false):
		if control.is_visible_in_tree() and control.text == title:
			control.grab_focus()
			tap(JOY_BUTTON_A)
			return
	push_error("Missing " + title)

func button(code: JoyButton, down := true):
	var event := InputEventJoypadButton.new()
	event.button_index = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: JoyButton):
	button(code)
	button(code, false)

func axis(code: JoyAxis, value: float):
	var event := InputEventJoypadMotion.new()
	event.axis = code
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _initialize():
	await physics_frame
	var corrupt := ConfigFile.new()
	corrupt.set_value("pad", "forward", 7)
	corrupt.set_value("pad", "jump", 999)
	corrupt.set_value("options", "turn", -90)
	corrupt.set_value("options", "zone", 105)
	corrupt.set_value("keys", "jump", KEY_W)
	corrupt.save("user://controls.cfg")
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	for i in 10: await physics_frame
	assert(InputMap.action_get_events("jump")[0].keycode == KEY_SPACE)
	tap(JOY_BUTTON_START)
	assert(session.menu)
	assert(root.gui_get_focus_owner().text == "Resume")
	await process_frame
	tap(JOY_BUTTON_DPAD_DOWN)
	assert(root.gui_get_focus_owner().text == "Restart training")
	activate("Quit to Home")
	activate(session.hangar.modes.join.text)
	await process_frame
	assert(root.gui_get_focus_owner() is LineEdit)
	tap(JOY_BUTTON_A)
	await process_frame
	assert(root.gui_get_focus_owner().text == "Clear")
	tap(JOY_BUTTON_A)
	tap(JOY_BUTTON_DPAD_DOWN)
	assert(root.gui_get_focus_owner().text == "1")
	tap(JOY_BUTTON_A)
	activate("Clear")
	activate("K")
	activate("Aa")
	activate("o")
	activate("7")
	activate("Done")
	assert(root.gui_get_focus_owner().text == "Ko7")
	tap(JOY_BUTTON_A)
	activate("Clear")
	tap(JOY_BUTTON_B)
	assert(root.gui_get_focus_owner().text == "Ko7")
	tap(JOY_BUTTON_DPAD_DOWN)
	assert(root.gui_get_focus_owner().text == "JOIN LOBBY   >")
	print("GAMEPAD join fields")
	tap(JOY_BUTTON_DPAD_UP)
	var field: LineEdit = root.gui_get_focus_owner()
	field.edit()
	field.caret_column = field.text.length()
	var typed := InputEventKey.new()
	typed.keycode = KEY_J
	typed.unicode = 106
	typed.pressed = true
	Input.parse_input_event(typed)
	Input.flush_buffered_events()
	assert(field.text == "Ko7j")
	typed = typed.duplicate()
	typed.pressed = false
	Input.parse_input_event(typed)
	Input.flush_buffered_events()
	field.unedit()
	activate(session.hangar.modes.solo.text)
	activate("OPEN PRACTICE   >")
	activate("Start training")
	for i in 4: await process_frame
	await process_frame
	assert(not session.menu)
	for i in 3: await physics_frame
	assert(session.pilot.velocity.y < 1)
	# Slots and abilities use the D-pad. Triggers always boost.
	assert(session.practice_mode == "solo")
	session.team_action("ability1")
	await physics_frame
	tap(JOY_BUTTON_DPAD_UP)
	for i in 3: await physics_frame
	assert(session.equipped_slot == 2)
	session.pitch = 0.
	tap(JOY_BUTTON_DPAD_DOWN)
	for i in 40: await physics_frame
	assert(session.teams.players[2].slow > 0)
	axis(JOY_AXIS_TRIGGER_RIGHT,1)
	for i in 4: await physics_frame
	assert(session.pilot.hp == 84 and session.pilot.velocity.length() > 10)
	axis(JOY_AXIS_TRIGGER_RIGHT,0)
	tap(JOY_BUTTON_START)
	activate("Quit to Home")
	activate(session.hangar.modes.create.text)
	activate("CREATE LOBBY   >")
	session.team_action("select_room",{"mode":"trial","map":0,"course":1})
	activate("Launch game")
	for i in 3: await physics_frame
	assert(session.trial_index == 1)
	print("GAMEPAD menu")
	axis(JOY_AXIS_LEFT_Y, -1)
	axis(JOY_AXIS_RIGHT_X, 0.1)
	for i in 10: await physics_frame
	assert(session.pilot.velocity.z < -1 and session.yaw == 0)
	axis(JOY_AXIS_RIGHT_X, 1)
	for i in 30: await physics_frame
	assert(absf(session.yaw) > 2.8)
	axis(JOY_AXIS_RIGHT_X, -1)
	for i in 30: await physics_frame
	assert(absf(session.yaw) < 0.1)
	Input.joy_connection_changed.emit(0,false)
	Input.joy_connection_changed.emit(0,true)
	for i in 10: await physics_frame
	assert(absf(session.yaw) < 0.1 and not Input.is_action_pressed("forward"))
	button(JOY_BUTTON_A)
	for i in 3: await physics_frame
	assert(session.pilot.velocity.y > 4)
	assert(session.pilot.deployed)
	axis(JOY_AXIS_TRIGGER_RIGHT,1)
	for i in 3: await physics_frame
	assert(session.pilot.deployed and session.pilot.velocity.z < -10)
	button(JOY_BUTTON_A,false)
	for i in 2: await physics_frame
	assert(not session.pilot.deployed)
	print("GAMEPAD flight ",session.pilot.velocity, " yaw ",session.yaw)
	tap(JOY_BUTTON_START)
	await process_frame
	activate("Settings")
	activate("Controls")
	assert(root.gui_get_focus_owner().text == "Gamepad")
	tap(JOY_BUTTON_A)
	await process_frame
	activate("Jump / hold wings")
	tap(JOY_BUTTON_MISC1)
	activate("Turn 360°/s")
	activate("Dead zone 20%")
	activate("Save")
	activate("Done")
	assert(root.gui_get_focus_owner().text == "Resume")
	tap(JOY_BUTTON_A)
	await physics_frame
	tap(JOY_BUTTON_Y)
	for i in 10: await physics_frame
	button(JOY_BUTTON_MISC1)
	axis(JOY_AXIS_RIGHT_X,0.23)
	for i in 3: await physics_frame
	assert(session.pilot.velocity.y > 4 and absf(session.yaw) < 0.01)
	axis(JOY_AXIS_RIGHT_X,1)
	for i in 12: await physics_frame
	assert(absf(session.yaw + PI/2) < 0.01)
	tap(JOY_BUTTON_B)
	assert(not session.menu)
	tap(JOY_BUTTON_START)
	await process_frame
	activate("Quit to Home")
	activate(session.hangar.modes.join.text)
	await process_frame
	tap(JOY_BUTTON_A)
	assert(root.gui_get_focus_owner().text == "Clear")
	tap(JOY_BUTTON_B)
	assert(root.gui_get_focus_owner() == session.hangar.code)
	print("GAMEPAD remapped jump and turn ", session.yaw)
	quit()
