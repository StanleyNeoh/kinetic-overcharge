extends SceneTree
func _initialize():
	await process_frame
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.go_home()
	var u=g.hangar
	u.modes.solo.pressed.emit()
	u.launch.pressed.emit()
	for i in 6: await process_frame
	print("brief ",u.keys.get_global_rect()," note ",u.briefing_note.get_global_rect())
	u.enter.pressed.emit()
	for i in 4: await physics_frame
	await physics_frame
	var e=InputEventJoypadMotion.new()
	e.axis=JOY_AXIS_TRIGGER_RIGHT
	e.axis_value=1
	Input.parse_input_event(e.duplicate())
	Input.flush_buffered_events()
	print("pad triggered ",Input.is_action_pressed("rear_blast")," team mode ",g.pilot.team_mode," flags ",g.input_frame()[3])
	for i in 6: await physics_frame
	print("speed ",g.pilot.velocity," hp ",g.pilot.hp)
	g.go_home()
	u.modes.create.pressed.emit()
	u.launch.pressed.emit()
	var p=g.panel
	p.launch.pressed.emit()
	print("empty ",g.in_lobby," ",g.message)
	for side in [0,0,0,1,1,1,1]: p.bot_rows[side].pressed.emit()
	p.side_buttons[1].pressed.emit()
	print("full ",g.message," team ",g.lobby_teams[1])
	g.team_action("select_room",{"mode":"trial","map":0})
	g.team_action("select_room",{"mode":"lts","map":0})
	print("return ",g.bots.size())
	p.bot_rows[1].pressed.emit()
	p.launch.pressed.emit()
	for i in 4: await physics_frame
	g.team_action("practice")
	print("practice ",g.message)
	g.team_action("lobby")
	g.team_action("select_room",{"mode":"pursuit","map":0})
	p.launch.pressed.emit()
	print("pursuit ",g.in_lobby," ",g.message," roster ",g.roster.size())
	g.go_home()
	u.modes.create.pressed.emit()
	u.launch.pressed.emit()
	g.team_action("select_room",{"mode":"trial","map":0})
	p.launch.pressed.emit()
	e.axis_value=0
	Input.parse_input_event(e.duplicate())
	Input.flush_buffered_events()
	for i in 4: await physics_frame
	e.axis_value=1
	Input.parse_input_event(e.duplicate())
	Input.flush_buffered_events()
	for i in 6: await physics_frame
	print("trial speed ",g.pilot.velocity," hp ",g.pilot.hp)
	print("DONE")
	quit()
