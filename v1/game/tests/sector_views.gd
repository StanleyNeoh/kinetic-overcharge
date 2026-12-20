# Run with a rendering display, e.g. v1/scripts/bash/godot.sh --script res://tests/sector_views.gd
extends SceneTree

var failed := false

func _initialize():
	await physics_frame
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	await physics_frame

	for side in [1, -1]:
		for speed in [20, 48]:
			var p = session.pilot
			p.reset()
			p.position = Vector3(-24*side,16,26*side)
			p.velocity = Vector3(0,0,speed*side)
			var yaw := PI if side == 1 else 0.0
			for tick in 24:
				p.step([yaw,0.0,Vector2.ZERO,0])
			session.camera.position = p.position + Vector3.UP*0.6
			session.camera.rotation = Vector3(0,yaw,0)
			session.hud.queue_redraw()
			await read_mark(session.camera,Vector3(-24*side,21,63*side),9,side,"tower %d"%speed)
		for view in [
			["village", Vector3(-62,26,0),Vector3(-62,28,7.5),3.2],
			["underpass",Vector3(2.5,-4,0),Vector3(2.5,-3.5,6),3.2],
			["boundary",Vector3(60,15,110),Vector3(60,0,126),10],
			["ground",Vector3(36,10,32),Vector3(36,13,48.5),2.4]
		]:
			var mirror := Vector3(side,1,side)
			var point: Vector3 = view[2]*mirror
			session.camera.position = view[1]*mirror
			# Keep the reticle clear of the sampled stripe on the low bridge.
			var below: float = {"boundary":4.0,"ground":1.8}.get(view[0],0.7)
			session.camera.look_at(point-Vector3.UP*below)
			session.hud.queue_redraw()
			await read_mark(session.camera,point,view[3],side,view[0])
	session.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit(1 if failed else 0)

func read_mark(camera: Camera3D, center: Vector3, span: float, side: int, view: String):
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var pixels_per_unit := Vector2(frame.get_size()) / root.get_visible_rect().size
	# Count separate white strokes against dark paint without using hue.
	var strokes := 0
	var bright := false
	for i in range(-45,46):
		var point := center + Vector3.RIGHT*i*span/90.0
		var pixel := Vector2i(camera.unproject_position(point) * pixels_per_unit)
		var value := frame.get_pixelv(pixel).get_luminance()
		if value > 0.72 and not bright:
			strokes += 1
			bright = true
		if value < 0.35: bright = false
	print(view," side ",side,", visible strokes ", strokes)
	if strokes != (1 if side == 1 else 2):
		failed = true
	if OS.has_environment("SECTOR_CAPTURES"):
		frame.save_png(OS.get_environment("SECTOR_CAPTURES").path_join("%s-%d.png"%[view,side]))
