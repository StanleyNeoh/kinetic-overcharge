extends SceneTree

# Only the explicit documentation refresh writes files. Routine tests stay read-only.
var destination := ""

func capture(tag: String):
	await process_frame
	await process_frame
	if destination != "":
		await RenderingServer.frame_post_draw
		var file := tag.to_lower().replace(" ","-")+".png"
		var result := root.get_texture().get_image().save_png(destination.path_join("captures/"+file))
		assert(result == OK)

func audition(effects):
	var waves := {}
	effects.random.seed = 13
	for key in ["accept","back","Sniper","Shotgun","Grapple","Flamethrower","wind","glide","Slash","Bow","pulse","Launch","Rocket","Parry","HIT","ELIMINATION"]:
		var clip: AudioStreamWAV = effects.synth(key)
		var pcm := clip.data
		var peak := 0.
		for i in range(0,pcm.size(),2):
			peak = maxf(peak,absf(pcm.decode_s16(i)/32768.))
		print("CUE ",key," peak ",peak)
		assert(peak > .015 and peak < .52)
		if destination.is_empty(): continue
		if key in ["wind","glide","Flamethrower"]:
			if key == "Flamethrower": pcm.append_array(pcm.duplicate())
			for i in range(0,pcm.size(),2):
				var fade := smoothstep(0.,.08,minf(i,pcm.size()-i)/44100.)
				pcm.encode_s16(i,int(pcm.decode_s16(i)*fade))
		clip.data = pcm
		var name: String = key.to_lower()
		var result := clip.save_to_wav(destination.path_join("audio/"+name+".wav"))
		assert(result == OK)
		var peaks := PackedInt32Array()
		peaks.resize(56)
		var count := pcm.size() >> 1
		for i in count:
			var bar := floori(float(i)*peaks.size()/count)
			peaks[bar] = maxi(peaks[bar],absi(pcm.decode_s16(i*2)))
		waves[name] = {"seconds":float(count)/clip.mix_rate,"peaks":peaks}
	if destination != "":
		var file := FileAccess.open(destination.path_join("audio/waves.js"),FileAccess.WRITE)
		assert(file != null)
		file.store_line("const waves = "+JSON.stringify(waves,"",false)+";")
		file.close()

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "--field-kit":
		assert(DisplayServer.get_name() != "headless")
		destination = args[1]
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	audition(game.sounds)
	await capture("Home")
	game.create_lobby()
	game.add_bot(1)
	game.publish_lobby()
	for role in ["Operator","Rogue","Hacker"]:
		var choice: Button = game.panel.classes[role]
		assert(choice.is_visible_in_tree())
		choice.pressed.emit()
		assert(game.lobby_roles[1] == role and choice.button_pressed)
	await capture("lobby")
	game.panel.launch.pressed.emit()
	assert(game.team_state.players[1].role == "Hacker")
	var view = game.team_view
	view.toggle()
	var sheet = view.sheet
	assert(sheet.switch_class.visible and not sheet.rules.visible)
	assert(not sheet.return_lobby.visible and not sheet.pilot_buttons[0].visible)
	assert(sheet.boards[0][1][4].text == "Alive")
	var enemy = game.team_state.players[game.bots.keys()[0]]
	enemy.kills = 7
	enemy.deaths = 3
	sheet.refresh()
	assert(sheet.boards[1][1][2].text == "7" and sheet.boards[1][1][3].text == "3")
	assert(sheet.boards[1][1][5].text == "2.33")
	await capture("teams")
	sheet.switch_class.pressed.emit()
	assert(sheet.pilot_buttons[0].is_visible_in_tree())
	view.toggle()
	game.show_menu(true)
	await capture("pause")
	game.panel.change_class.pressed.emit()
	assert(game.panel.classes.Hacker.is_visible_in_tree())
	await capture("Classes")
	game.settings.open()
	for page in game.settings.tabs:
		game.settings.select_page(page)
		assert(game.settings.pages[page].is_visible_in_tree())
		await capture(page)
	game.settings.close(true)
	game.show_menu(false)
	game.camera.position = Vector3(0,16,87)
	game.camera.rotation = Vector3(-.12,0,0)
	game.hud.hide()
	view.set_process(false)
	var model = view.emitter
	model.show()
	for kind in ["Sniper","Shotgun","Rocket launcher","Flamethrower","Grapple","Bow","Katana"]:
		var info := {"weapon":kind,"slot":0,"ammo":1,"capacity":1,"reload":0,"charge":0.,
			"blade":{"guard":false,"parry":0.,"swing":0.,"dash":0.,"cut":0,"follow":0.}}
		model.present(.4,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
		assert(model.weapon == kind and model.transform.is_finite())
		if kind not in ["Bow","Katana"]: assert(model.attachment.get_child_count() > 0)
		await capture(kind)
	model.hide()
	game.camera.position = Vector3(-10,-4,0)
	game.camera.rotation = Vector3(0,-PI/2,0)
	await capture("Underpass")
	game.hud.show()
	game.go_home()
	for role in ["Hacker","Operator","Rogue"]:
		game.hangar.select_role(role)
		await capture(role)
	game.queue_free()
	await process_frame
	print("FIELD KIT COMPLETE")
	quit()