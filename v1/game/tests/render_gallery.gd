extends SceneTree
# Rebuild the gallery with --resolution 1280x720 --script res://tests/render_gallery.gd

const SHOTS = [
	[Vector3(39,42,94),Vector3(0,24,0)],
	[Vector3(25,402,449),Vector3(0,270,-50)],
	[Vector3(100,519,366),Vector3(0,323,0)],
	[Vector3(35,49,128),Vector3(0,30,-40)],
	[Vector3(13,167,465),Vector3(0,52,0)],
	[Vector3(212,345,30),Vector3(0,217,0)],
	[Vector3(54,95,329),Vector3(0,38,0)],
	[Vector3(10,232,375),Vector3(0,155,-20)],
	[Vector3(43,230,410),Vector3(0,156,-40)],
	[Vector3(8,132,285),Vector3(0,67,0)]
]

func _initialize():
	await process_frame
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.far = 3300
	cam.fov = 57
	for id in SHOTS.size():
		var arena := preload("res://arena.gd").new()
		arena.arena_id = id
		root.add_child(arena)
		arena.mark_gate(arena.points.size())
		cam.position = SHOTS[id][0]
		cam.look_at(SHOTS[id][1])
		for frame in 3: await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(800,450,Image.INTERPOLATE_LANCZOS)
		shot.save_jpg("res://previews/%d.jpg"%id,0.94)
		arena.free()
	quit()
