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
	var expected := [14,23,32,40,47,53,59,64,68,72]
	for tick in range(76,276,3): expected.append(tick)
	check(hits == expected,"Unexpected minigun timing %s" % [hits.slice(0,12)])
	check(p.ammo[1] == 43 and not p.reload,"Unexpected ammo/reload %s %s" % [p.ammo,p.reload])
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	for tick in 64: await physics_frame
	check(seq == p.shot_seq and p.ammo[1] == 43 and not p.charging,"Fire persisted after release")
	print("MINIGUN COMPLETE shots=",hits.size()," failures=",failures)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
