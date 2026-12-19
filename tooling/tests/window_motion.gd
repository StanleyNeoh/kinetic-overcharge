extends SceneTree

func _initialize():
	await physics_frame
	var failures := 0
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.team_action("select_room",{"mode":"sandbox","map":0})
	game.add_bot(1,"Operator")
	game.team_action("launch_room")
	game.team_action("class",{"role":"Rogue"})
	game.apply_team_state(game.view_for(1))
	print("MOTION weapon=",game.team_state.me.weapon," menu=",game.menu," phase=",game.team_state.phase)
	game.bindings.toggle_aim = true
	game.bindings.mouse_speed = 100
	game.bindings.invert_mouse = false
	for mode in [Window.MODE_WINDOWED,Window.MODE_FULLSCREEN,Window.MODE_WINDOWED]:
		root.mode = mode
		for i in 4: await process_frame
		var actual := root.mode
		var hits := 0
		for zoom in [1,2,4,10]:
			game.team_view.aim_latched = zoom > 1
			game.team_view.options.scope = maxi(2,zoom)
			game.team_view.refresh(.016)
			await RenderingServer.frame_post_draw
			if game.team_view.scoped != (zoom > 1):
				printerr("FAIL scope ",zoom)
				failures += 1
			var event := InputEventMouseMotion.new()
			event.screen_relative = Vector2(100,50)
			event.relative = event.screen_relative
			game.yaw = 0.
			game.pitch = 0.
			root.push_input(event)
			var scale: float = 1. if zoom == 1 else .75/zoom
			if absf(game.yaw+.2*scale) < .002*scale and absf(game.pitch+.1*scale) < .001*scale: hits += 1
		print("MOTION requested=",mode," actual=",actual," size=",root.size," capture=",Input.mouse_mode," sweeps=",hits)
		if hits != 4 or actual != mode or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: failures += 1
	game.queue_free()
	await create_timer(.3).timeout
	print("WINDOW MOTION failures=",failures)
	quit(int(failures>0))
