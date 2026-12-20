extends SceneTree
# Use an isolated APPDATA profile. This exercises Home's saved arena.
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
	ui.modes.create.pressed.emit()
	ui.launch.pressed.emit()
	var panel = game.panel
	panel.lobby_mode.select(game.ROOM_MODES.find("trial"))
	panel.lobby_mode.item_selected.emit(panel.lobby_mode.selected)
	var combined := 0
	for flag in panel.modifier.LABELS:
		panel.modifier.get_popup().id_pressed.emit(flag)
		combined |= flag
		assert(game.modifier_id == combined)
	panel.modifier.get_popup().id_pressed.emit(0)
	assert(game.modifier_id == 0)
	var streams := {}
	for id in range(9,-1,-1):
		panel.lobby_arena.select(id)
		panel.lobby_arena.item_selected.emit(id)
		assert(game.lobby_map == id and panel.preview.texture != null)
		assert(panel.course_pick.item_count == (3 if id == 0 else 1))
		panel.launch.pressed.emit()
		for frame in 4: await process_frame
		assert(game.trial_index == 0 and not game.assisted)
		if id == 9: await capture("neon")
		if DisplayServer.get_name() != "headless":
			var sounds = game.sounds
			assert(sounds.ambient_id == id and sounds.ambience.playing)
			var stream: AudioStreamWAV = sounds.ambience.stream
			assert(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
			streams[hash(stream.data)] = true
			sounds.wind_gain = 0.5
			await process_frame
			await process_frame
			assert(sounds.ambience.volume_linear > 0)
			sounds.wind_gain = 0.0
			await process_frame
			await process_frame
			assert(sounds.ambience.volume_linear == 0.0)
		game.team_action("lobby")
		assert(game.in_lobby and panel.lobby_arena.selected == id)
	if DisplayServer.get_name() != "headless": assert(streams.size() == 10)
	game.go_home()
	assert(ui.visible and game.arena_id == 0)
	print("GALLERY OK")
	quit()
