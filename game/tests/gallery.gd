extends SceneTree
# Use an isolated APPDATA profile. This exercises Home's saved arena.
func tap(code: Key):
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func capture(page: String):
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+page+".png")

func _initialize():
	await process_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.go_home()
	var ui = game.hangar
	ui.choose_arena(0)
	ui.modes.trial.pressed.emit()
	ui.course_buttons[2].pressed.emit()
	ui.arena_card.grab_focus()
	tap(KEY_ENTER)
	assert(ui.gallery.visible and root.gui_get_focus_owner() == ui.destinations[0])
	tap(KEY_RIGHT)
	tap(KEY_DOWN)
	assert(root.gui_get_focus_owner() == ui.destinations[6])
	await capture("gallery")
	tap(KEY_ESCAPE)
	assert(root.gui_get_focus_owner() == ui.arena_card and game.arena_id == 0)
	var streams := {}
	for id in range(9,-1,-1):
		ui.arena_card.grab_focus()
		tap(KEY_ENTER)
		ui.destinations[id].grab_focus()
		tap(KEY_ENTER)
		assert(game.arena_id == id and not ui.gallery.visible)
		assert(ui.course == 0 and ui.course_buttons[1].visible == (id == 0))
		assert(ui.records[0].text == ui.record_text(game.trial_best(0)))
		ui.launch.grab_focus()
		tap(KEY_ENTER)
		for frame in 4: await process_frame
		assert(game.trial_index == 0 and not game.assisted)
		if id == 9: await capture("neon")
		if DisplayServer.get_name() != "headless":
			var sounds = game.sounds
			assert(sounds.ambient_id == id and sounds.ambience.playing)
			assert(sounds.ambience.volume_linear == 0.0)
			var stream: AudioStreamWAV = sounds.ambience.stream
			assert(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
			streams[hash(stream.data)] = true
			ui.enter.pressed.emit()
			sounds.wind_gain = 0.5
			await process_frame
			await process_frame
			assert(sounds.ambience.volume_linear > 0)
			sounds.wind_gain = 0.0
			await process_frame
			await process_frame
			assert(sounds.ambience.volume_linear == 0.0)
			game.go_home()
		else:
			tap(KEY_ESCAPE)
		assert(ui.choices.visible)
	if DisplayServer.get_name() != "headless": assert(streams.size() == 10)
	ui.modes.pursuit.pressed.emit()
	for i in 5:
		ui.modifier.pressed.emit()
		assert(game.modifier_id == i+1)
	for mode in ["bots","solo","trial"]:
		ui.modes[mode].pressed.emit()
		assert(game.modifier_id == 0 and not ui.modifier.visible)
	ui.modes.sandbox.pressed.emit()
	ui.choose_arena(8)
	await capture("sandbox")
	game.free()
	var restored = preload("res://main.tscn").instantiate()
	root.add_child(restored)
	restored.go_home()
	assert(restored.arena_id == 8)
	restored.hangar.choose_arena(0)
	print("GALLERY OK")
	quit()
