extends SceneTree

func _initialize():
	await physics_frame
	var failures := 0
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.offline("")
	game.show_menu(false)
	game.set_physics_process(false)
	game.bindings.mouse_speed = 100
	game.bindings.invert_mouse = false
	for mode in [Window.MODE_WINDOWED,Window.MODE_FULLSCREEN,Window.MODE_WINDOWED]:
		root.mode = mode
		for i in 4: await process_frame
		var actual := root.mode
		var hits := 0
		for zoom in [1,2,4,10]:
			game.team_view.scoped = zoom > 1
			game.team_view.options.scope = zoom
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
