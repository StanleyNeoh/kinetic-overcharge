extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func capture(page: String):
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+page+".png")

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.go_home()
	game.hangar.select_mode("solo")
	game.hangar.deploy()
	game.hangar.practice.start()
	await physics_frame
	var run = game.training
	check(run.has_method("field_hint"),"field direction available")
	if run.has_method("field_hint"):
		var camera = game.camera
		camera.position = game.pilot.position+Vector3.UP*.6
		var size := Vector2(1280,720)
		check(run.field_hint(size).is_empty(),"start with dummies")
		run.kills = 1
		for fov in [60.,78.,110.]:
			game.team_view.options.fov = fov
			camera.fov = fov
			for radar in [true,false]:
				game.hud.radar.visible = radar
				game.hud.radar.modulate.a = 1. if radar else 0.
				var suffix := "" if radar else "-no-radar"
				game.yaw = 0.
				camera.rotation.y = 0.
				game.hud.queue_redraw()
				await capture("turn-%d"%fov+suffix)
				var cue: Dictionary = run.field_hint(size)
				check(cue.text.begins_with("Turn") and cue.at.y > 312 and cue.at.x < size.x-100,"turn safely below radar")
				game.yaw = PI
				camera.rotation.y = PI
				game.hud.queue_redraw()
				await capture("field-%d"%fov+suffix)
				cue = run.field_hint(size)
				check("Target field" in cue.text and absf(cue.at.x-size.x*.5)<50,"marker in world")
		var count: int = run.remaining()
		var p = game.teams.players[2]
		game.teams._death(p)
		check(run.remaining()==count-1 and "active targets" in run.target_detail(),"active count drops")
		game.teams._spawn(p)
		check(run.remaining()==count,"active count recovers")
		game.pilot.position.z = 147
		check(run.field_hint(size).is_empty(),"arrived")
	game.queue_free()
	await create_timer(.3).timeout
	print("PRACTICE ROUTE COMPLETE failures=",failures)
	quit(int(failures>0))
