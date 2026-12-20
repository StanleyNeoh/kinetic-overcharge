extends SceneTree

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.offline("")
	game.show_menu(false)
	var repeats := 0
	var stale := 0
	Input.action_press("right")
	var prev := Vector3.ZERO
	for i in 160:
		await create_timer(0.).timeout
		if i >= 40:
			if game.camera.position.is_equal_approx(prev): repeats += 1
			if absf(game.camera.rotation.y-game.yaw) > .0001: stale += 1
		prev = game.camera.position
		game.yaw += .001
	Input.action_release("right")
	print("PAN repeats=",repeats," stale=",stale," pos=",prev)
	game.pilot.position += Vector3.UP*50
	game._process(.01)
	var snapped: bool = game.camera.position.is_equal_approx(game.pilot.position+game.pilot.eye_offset)
	game.queue_free()
	await create_timer(0.).timeout
	quit(1 if repeats or stale or not snapped else 0)
