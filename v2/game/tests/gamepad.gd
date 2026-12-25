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
	assert(root.gui_get_focus_owner().text == "Character select")
	tap(JOY_BUTTON_A)
	var picker = session.panel.selector
	assert(picker.visible and session.menu)
	tap(JOY_BUTTON_B)
	assert(not picker.visible and session.menu and session.panel.change_class.has_focus())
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
	# Smoke requires the pump shotgun even if the last session saved Mirage.
	session.inventory.loadout.shotgun = "Pump shotgun"
	session.hangar.select_role("Hacker")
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
	assert(session.teams.players[1].smoke_cd > 0 and session.teams.combat.clouds.size() == 1)
	axis(JOY_AXIS_TRIGGER_RIGHT,1)
	for i in 4: await physics_frame
	assert(session.pilot.hp == 90 and session.pilot.velocity.length() > 10)
	axis(JOY_AXIS_TRIGGER_RIGHT,0)
	tap(JOY_BUTTON_START)
	activate("Quit to Practice")
	assert(session.hangar.practice.visible)
	activate("Hangar")
	activate(session.hangar.modes.create.text)
	activate("CREATE LOBBY   >")
	session.team_action("select_room",{"mode":"trial","map":0,"course":1})
	activate("Launch game")
	for i in 3: await physics_frame
	assert(session.trial_index == 1)
	print("GAMEPAD menu")
	# Hub Circuit faces the test ring from the eastern lab roof.
	var heading: float = session.yaw
	var ahead := Vector3.FORWARD.rotated(Vector3.UP,heading)
	axis(JOY_AXIS_LEFT_Y, -1)
	axis(JOY_AXIS_RIGHT_X, 0.1)
	for i in 10: await physics_frame
	assert(session.pilot.velocity.dot(ahead) > 1 and session.yaw == heading)
	axis(JOY_AXIS_RIGHT_X, 1)
	for i in 30: await physics_frame
	assert(absf(angle_difference(heading,session.yaw)) > 2.8)
	axis(JOY_AXIS_RIGHT_X, -1)
	for i in 30: await physics_frame
	assert(absf(angle_difference(heading,session.yaw)) < 0.1)
	Input.joy_connection_changed.emit(0,false)
	Input.joy_connection_changed.emit(0,true)
	for i in 10: await physics_frame
	assert(absf(angle_difference(heading,session.yaw)) < 0.1 and not Input.is_action_pressed("forward"))
	button(JOY_BUTTON_A)
	for i in 3: await physics_frame
	assert(session.pilot.velocity.y > 4)
	assert(session.pilot.deployed)
	tap(JOY_BUTTON_DPAD_RIGHT)
	button(JOY_BUTTON_X)
	button(JOY_BUTTON_RIGHT_STICK)
	for i in 2: await physics_frame
	assert(session.pilot.tool_equipped and session.pilot.deployed)
	assert(session.pilot.motion_flags & session.Pilot.REEL)
	assert(session.pilot.hook_flying or session.pilot.tethered)
	button(JOY_BUTTON_X,false)
	button(JOY_BUTTON_RIGHT_STICK,false)
	axis(JOY_AXIS_TRIGGER_RIGHT,1)
	for i in 3: await physics_frame
	assert(not session.pilot.hook_flying and not session.pilot.tethered)
	assert(session.pilot.deployed and session.pilot.velocity.dot(ahead) > 10)
	button(JOY_BUTTON_A,false)
	for i in 2: await physics_frame
	assert(not session.pilot.deployed)
	print("GAMEPAD flight ",session.pilot.velocity, " yaw ",session.yaw)
	tap(JOY_BUTTON_START)
	await process_frame
	activate("Settings")
	await process_frame
	var name_field: LineEdit = session.settings.callsign
	tap(JOY_BUTTON_DPAD_RIGHT)
	assert(name_field.has_focus(),str(root.gui_get_focus_owner()))
	tap(JOY_BUTTON_A)
	await process_frame
	if not session.pad_keyboard.visible:
		printerr("FAIL callsign pad keyboard")
		quit(1)
		return
	activate("Clear")
	activate("7")
	activate("Done")
	assert(name_field.has_focus() and name_field.text == "7")
	tap(JOY_BUTTON_A)
	activate("Clear")
	Input.joy_connection_changed.emit(0,false)
	assert(not session.bindings.using_pad and name_field.has_focus() and name_field.text == "7")
	Input.joy_connection_changed.emit(0,true)
	tap(JOY_BUTTON_A)
	tap(JOY_BUTTON_B)
	assert(name_field.has_focus() and session.settings.visible)
	activate("Audio")
	assert(session.settings.choices.master.has_focus())
	tap(JOY_BUTTON_B)
	assert(session.settings.tabs.Audio.has_focus())
	activate("Controls")
	assert(root.gui_get_focus_owner().text == "Gamepad")
	tap(JOY_BUTTON_A)
	await process_frame
	var pad_size: Vector2 = session.bindings.get_combined_minimum_size()
	assert(pad_size.x <= 1280 and pad_size.y <= 720,str(pad_size))
	activate("Roster")
	Input.joy_connection_changed.emit(0,false)
	assert(session.bindings.switcher.has_focus() and session.bindings.listening.is_empty())
	Input.joy_connection_changed.emit(0,true)
	activate("Jump / hold wings")
	tap(JOY_BUTTON_MISC1)
	activate("Turn 360°/s")
	activate("Dead zone 20%")
	activate("Save")
	activate("Done")
	assert(root.gui_get_focus_owner() == session.panel.controls)
	activate("Resume")
	await physics_frame
	tap(JOY_BUTTON_Y)
	for i in 10: await physics_frame
	button(JOY_BUTTON_MISC1)
	axis(JOY_AXIS_RIGHT_X,0.23)
	for i in 3: await physics_frame
	assert(session.pilot.velocity.y > 4 and absf(angle_difference(heading,session.yaw)) < 0.01)
	axis(JOY_AXIS_RIGHT_X,1)
	for i in 12: await physics_frame
	assert(absf(angle_difference(heading-PI/2,session.yaw)) < 0.01)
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
	var saved := ConfigFile.new()
	assert(saved.load("user://graphics.cfg") == OK and saved.get_value("pilot","name") == "7")
	var old := ConfigFile.new()
	old.set_value("pad","jump",100+JOY_BUTTON_LEFT_SHOULDER)
	var migrated: Dictionary = session.bindings.load_bindings(old,"pad",session.bindings.PAD)
	assert(migrated.jump == 100+JOY_BUTTON_LEFT_SHOULDER and migrated.roster == 100+JOY_BUTTON_A)
	session.set_physics_process(false)
	session.create_lobby()
	session.add_bot(1,"Rogue",2)
	session.teams.settings.respawns = 1
	session.publish_lobby()
	activate("Launch game")
	session.pilot.hp = 0
	session._physics_process(session.Pilot.DT)
	var view = session.team_view
	assert(session.team_state.players[1].respawn > 0)
	assert("LB" in session.hud.recap_lines(session.team_state,view)[2])
	tap(JOY_BUTTON_LEFT_SHOULDER)
	activate("Character select")
	picker.tabs.Rogue.grab_focus()
	tap(JOY_BUTTON_A)
	activate(picker.confirm.text)
	assert(view.sheet.switch_class.has_focus())
	tap(JOY_BUTTON_B)
	assert(not view.open)
	for i in 180: session._physics_process(session.Pilot.DT)
	assert(session.team_state.players[1].alive and session.team_state.players[1].role == session.inventory.ROLES[2])
	session.pilot.hp = 0
	session._physics_process(session.Pilot.DT)
	assert(session.team_state.phase == "result")
	var recap: String = session.hud.recap_lines(session.team_state,view)[2]
	assert("LB" in recap and "Rematch" in recap)
	tap(JOY_BUTTON_LEFT_SHOULDER)
	assert(view.open and view.sheet.start.has_focus())
	assert(view.sheet.back.text.ends_with("B"))
	var break_state: Dictionary = session.team_state.duplicate(true)
	break_state.phase = "break"
	var hint: String = session.hud.recap_lines(break_state,view)[2]
	assert("LB" in hint and "Character select" in hint)
	assert(session.hud.bold.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x < 560)
	Input.joy_connection_changed.emit(0,false)
	view.sheet.refresh()
	assert(view.sheet.start.has_focus() and not session.bindings.using_pad and view.sheet.back.text.ends_with("Tab"))
	assert("Tab" in session.hud.recap_lines(session.team_state,view)[2])
	Input.joy_connection_changed.emit(0,true)
	activate("Character select")
	picker.tabs.Operator.grab_focus()
	tap(JOY_BUTTON_A)
	activate(picker.confirm.text)
	assert(session.team_state.players[1].next == session.inventory.ROLES[1])
	activate("Rematch")
	assert(not view.open and session.team_state.phase == "live")
	print("GAMEPAD callsign, comfort, roster and rematch")
	print("GAMEPAD remapped jump and turn ", session.yaw)
	quit()
