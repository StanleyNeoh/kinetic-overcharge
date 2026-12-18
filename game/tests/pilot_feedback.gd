extends SceneTree

const Pilot = preload("res://pilot.gd")
var failed := 0

func check(ok: bool, label: String):
	if not ok:
		failed += 1
		printerr("FAIL ",label)

func cancel():
	for down in [true,false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.pressed = down
		root.push_input(key,true)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	for tick in range(1,601):
		var seconds := tick/60.
		var displayed: float = game.hud.tenths(seconds)
		check(displayed >= seconds and displayed < seconds+.1,"positive tenths")
	game.create_lobby()
	game.panel.controls.grab_focus()
	game.panel.controls.pressed.emit()
	for button in game.settings.find_children("*","Button",true,false):
		if button.text == "Controls":
			button.pressed.emit()
			break
	game.bindings.listen("fire")
	cancel()
	check(game.bindings.visible and game.bindings.listening == "","capture cancellation")
	cancel()
	check(game.settings.visible and not game.bindings.visible,"Controls returns to Settings")
	check(root.gui_get_focus_owner() is Button and root.gui_get_focus_owner().text == "Controls","Controls focus")
	cancel()
	check(game.in_lobby and game.panel.visible and game.panel.controls.has_focus(),"Settings returns to lobby opener")
	game.offline("")
	game.show_menu(false)
	for zoom in [1,2,4,10]:
		game.team_view.scoped = zoom > 1
		game.team_view.options.scope = zoom
		for width in [960,1280,1920]:
			var event := InputEventMouseMotion.new()
			event.screen_relative = Vector2(100,50)
			event.relative = event.screen_relative * (1280.0/width)
			game.yaw = 0.
			game.pitch = 0.
			game.bindings.invert_mouse = true
			game._unhandled_input(event)
			var scale: float = game.team_view.look_scale()
			check(is_equal_approx(game.yaw,-.2*scale) and is_equal_approx(game.pitch,.1*scale),"mouse %d zoom %d" % [width,zoom])
	var body: Pilot = game.pilot
	if not body.has_method("safe_boosts"):
		check(false,"no safe Boost count")
	else:
		for armor in [false,true]:
			body.armored = armor
			body.hp = 100.
			check(body.call("safe_boosts") == (49 if armor else 9),"safe uses at full health")
			for delta in [-.1,0.,.1]:
				body.hp = body.boost_cost + delta
				check(body.call("safe_boosts") == int(delta > 0) and body.boost_lethal == (delta <= 0),"lethal threshold")
		body.modifier_id = Pilot.Modifier.UNLIMITED_BOOST
		check(not body.boost_lethal and body.call("safe_boosts") == -1,"free boost")
	game.team_view.scoped = false
	game.queue_free()
	await process_frame
	print("FEEDBACK COMPLETE failures=",failed)
	quit(1 if failed else 0)
