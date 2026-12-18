extends SceneTree

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.go_home()
	var view = game.team_view
	var menu = game.settings
	menu.open()
	for key in ["master","voice","wind","cues","minimal","steady","dim","weapon","help"]:
		if not menu.choices.has(key):
			printerr("Missing preference ",key)
			quit(1)
			return
	menu.choices.fov.item_selected.emit(27)
	view.toggle_fov()
	assert(game.camera.fov == 95 and view.options.fov == 87)
	view.toggle_fov()
	assert(game.camera.fov == 87)
	menu.tabs.Audio.pressed.emit()
	assert(menu.pages.Audio.visible and menu.choices.master.has_focus())
	for key in ["master","wind","voice","cues","help","weapon"]:
		menu.choices[key].item_selected.emit(0)
	assert(AudioServer.is_bus_mute(0) and game.chat.voice_gain == 0)
	assert(not game.hud.help and not view.options.weapon)
	assert(game.sounds.wind_gain == 0 and game.sounds.cue_gain == 0)
	menu.close()
	assert(menu.visible and menu.tabs.Audio.has_focus())
	menu.choices.master.item_selected.emit(10)
	assert(not AudioServer.is_bus_mute(0) and game.chat.voice_gain == 0)
	view.toggle_fov()
	view.persist()
	var saved := ConfigFile.new()
	assert(saved.load(view.PREFS) == OK)
	assert(saved.get_value("comfort","fov") == 87 and saved.get_value("comfort","voice") == 0)
	assert(not saved.get_value("comfort","help"))
	game.queue_free()
	await process_frame
	print("COMFORT COMPLETE")
	quit()
