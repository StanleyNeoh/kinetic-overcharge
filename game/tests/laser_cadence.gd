extends SceneTree

var failures := 0

func check(condition: bool, label: String):
	if not condition:
		failures += 1
		push_error(label)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.create_lobby()
	game.team_action("select_room",{"mode":"sandbox","map":0})
	game.panel.launch.pressed.emit()
	for i in 10: await physics_frame
	game.team_action("class",{"role":"Operator"})
	for i in 6: await physics_frame
	game.team_view.select_slot(2)
	for i in 24: await physics_frame
	var p: Dictionary = game.teams.players[1]
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	var seq: int = p.shot_seq
	var hits := []
	for tick in 276:
		await physics_frame
		if seq != p.shot_seq:
			hits.append(tick)
			seq = p.shot_seq
	var expected := []
	for shot in 40: expected.append(shot*6)
	check(hits == expected,"Unexpected flame timing %s" % [hits.slice(0,12)])
	check(p.ammo[1] == 0 and p.reload == 49,"Unexpected ammo/reload %s %s" % [p.ammo,p.reload])
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	for tick in 64: await physics_frame
	check(seq == p.shot_seq and p.ammo[1] == 40,"Fire persisted after release")
	print("FLAME COMPLETE shots=",hits.size()," failures=",failures)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
