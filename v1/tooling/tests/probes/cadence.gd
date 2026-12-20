extends SceneTree
func _initialize():
	await physics_frame
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.create_lobby()
	g.team_action("select_room",{"mode":"sandbox","map":0})
	g.panel.launch.pressed.emit()
	for i in 10: await physics_frame
	g.team_action("class",{"role":"Hacker"})
	for i in 6: await physics_frame
	g.team_view.select_slot(2)
	for i in 24: await physics_frame
	var p=g.teams.players[1]
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	var seq=p.shot_seq
	var hits=[]
	var start=Engine.get_process_frames()
	for i in 600:
		await physics_frame
		if p.shot_seq!=seq:
			hits.append(i)
			seq=p.shot_seq
	print("CADENCE frames=",Engine.get_process_frames()-start," weapon=",g.team_state.me.weapon," shots=",hits.size()," ticks=",hits.slice(0,12))
	g.queue_free()
	await process_frame
	quit()
