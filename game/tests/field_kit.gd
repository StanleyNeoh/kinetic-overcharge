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
	for key in ["accept","back","Sniper","Shotgun","Grapple","Minigun","wind","glide","Slash","Revolver","Ricochet","pulse","Launch","Rocket","Parry","HIT","ELIMINATION"]:
		var clip: AudioStreamWAV = effects.synth(key)
		var pcm := clip.data
		var peak := 0.
		for i in range(0,pcm.size(),2):
			peak = maxf(peak,absf(pcm.decode_s16(i)/32768.))
		print("CUE ",key," peak ",peak)
		assert(peak > .015 and peak < .52)
		if destination.is_empty(): continue
		if key in ["wind","glide","Minigun"]:
			if key == "Minigun": pcm.append_array(pcm.duplicate())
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
	game.hud.queue_redraw()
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
	game.hud.queue_redraw()
	await capture("teams")
	sheet.switch_class.pressed.emit()
	assert(sheet.pilot_buttons[0].is_visible_in_tree())
	view.toggle()
	game.show_menu(true)
	game.hud.queue_redraw()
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
	game.hud.queue_redraw()
	await capture("HUD")
	view.set_process(false)
	view.scoped = true
	view.emitter.hide()
	game.team_state.me.beacon_loaded = true
	var fov: float = game.camera.fov
	game.camera.fov = rad_to_deg(2*atan(tan(deg_to_rad(fov*.5))/view.options.scope))
	game.hud.queue_redraw()
	await capture("Beacon scope")
	game.camera.fov = fov
	game.team_state.me.beacon_loaded = false
	view.scoped = false
	game.hud.hide()
	var model = view.emitter
	model.show()
	for kind in ["Sniper","Shotgun","Rocket launcher","Minigun","Grapple","Revolver","Katana"]:
		var info := {"weapon":kind,"slot":0,"ammo":1,"capacity":1,"reload":0,"charge":0.,
			"blade":{"guard":false,"parry":0.,"swing":0.,"dash":0.,"cut":0,"follow":0.}}
		model.present(.4,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
		assert(model.weapon == kind and model.transform.is_finite())
		if kind not in ["Katana"]: assert(model.attachment.get_child_count() > 0)
		await capture(kind)
		if kind in ["Sniper","Revolver"]:
			var beacon: bool = kind == "Sniper"
			var indicator: Node3D = model.beacon_lights if beacon else model.disc_lights
			var flag := "beacon_loaded" if beacon else "disc_active"
			assert(not indicator.visible)
			info[flag] = true
			model.present(.4,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			assert(indicator.visible)
			await capture("Beacon loaded" if beacon else "Coin active")
			info.charge = 1.
			model.present(.4,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			assert(indicator.visible)
			info[flag] = false
			model.present(.4,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			assert(not indicator.visible)
		if kind == "Revolver":
			info = info.duplicate()
			info.refund_seq = 1
			info.disc_active = true
			model.present(.025,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			model.present(.02,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			if not view.options.reduced:
				assert(model.fan_hand.visible and model.refund_round.visible and model.drum.position.x == 0.)
			await capture("Coin reload")
			model.present(.2,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			model.present(.1,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			assert(not model.refund_round.visible and not model.fan_hand.visible and model.drum.position.x == 0.)
			info = info.duplicate()
			info.fan = 4
			info.ammo = 6
			model.present(.2,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			assert(model.fan_hand.visible and model.spur.rotation.x > .5)
			await capture("Fan fire")
			info = info.duplicate()
			info.fan = 0
			info.fanning = true
			info.ammo = 5
			model.present(.04,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			assert(model.spur.rotation.x < .1)
			var lift: float = model.fan_hand.position.y
			model.present(.06,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
			if not view.options.reduced: assert(model.fan_hand.position.y < lift-10.)
			# Five hits arrive in three snapshots. The hammer hand stays free during fire.
			for hits in [1,2,2]:
				info = info.duplicate()
				info.refund_seq += hits
				model.present(.08,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
				assert(not model.refund_round.visible and model.drum.position.x == 0.)
			info.fanning = false
			var slides := 0
			for frame in 36:
				var visible_before: bool = model.refund_round.visible
				model.present(1./60.,info,view.options,78.,Color.CYAN,100.,Vector3.ZERO,1,false)
				if not visible_before and model.refund_round.visible: slides += 1
				assert(model.drum.position.x == 0.)
			assert(slides == (0 if view.options.reduced else 5))
			assert(not model.fan_hand.visible and not model.refund_pending)
	model.hide()
	game.camera.position = Vector3(0,17.4,87)
	game.camera.rotation = Vector3(-.44,0,0)
	var pose := {"role":"Hacker","team":1,"position":Vector3(0,15.5,83),"velocity":Vector3.FORWARD*50,
		"axis":Vector3.FORWARD,"yaw":0.,"deployed":true,"ground":false,"freeze":0.,
		"pulse_seq":0,"redirect_seq":0,"armor":0.,"shield":0.,"recovery":0.}
	var glider := preload("res://flight_suit.gd").new(pose)
	game.add_child(glider)
	glider.pose(pose,1.,true,false)
	await capture("Glide")
	glider.free()
	var sensor := preload("res://beacon_view.gd").new()
	game.add_child(sensor)
	var surface: Dictionary = game.pilot.ray(Vector3(0,16,82),Vector3(0,-10,82))
	assert(not surface.is_empty())
	var mount: Vector3 = surface.position+surface.normal*.18
	game.camera.position = mount+Vector3(2.5,3.8,2.8)
	game.camera.look_at(mount+surface.normal*.45)
	sensor.present({"position":mount,"normal":surface.normal,"hp":45,"radius":60.,"time":.5},true,false)
	assert(sensor.mount.basis.y.is_equal_approx(surface.normal))
	await capture("Beacon")
	sensor.free()
	game.camera.position = Vector3(-10,-4,0)
	game.camera.rotation = Vector3(0,-PI/2,0)
	await capture("Underpass")
	game.hud.show()
	game.go_home()
	for role in ["Hacker","Operator","Rogue"]:
		game.hangar.select_role(role)
		await capture(role)
	game.hangar.select_mode("solo")
	game.hangar.deploy()
	await capture("Practice")
	game.hangar.practice.choose(6)
	game.hangar.practice.rows[6].grab_focus()
	await capture("Combat courses")
	game.hangar.practice.choose(5)
	game.hangar.practice.rows[5].grab_focus()
	await capture("Swing City")
	game.hangar.practice.school()
	game.tutorial.choose(5)
	game.tutorial.select(1)
	game.tutorial.begin.grab_focus()
	await capture("School")
	game.tutorial.select(2)
	await capture("Coin wall bounce")
	game.tutorial.choose(2)
	game.tutorial.select(2)
	await capture("Reel in")
	game.queue_free()
	await create_timer(.25).timeout
	print("FIELD KIT COMPLETE")
	quit()
