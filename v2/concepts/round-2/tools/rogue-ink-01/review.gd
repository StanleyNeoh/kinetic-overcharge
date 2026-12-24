extends SceneTree

var study := ""
var camera := Camera3D.new()
var line := MeshInstance3D.new()
var models: Array[Node3D] = []
var frames := ""

func _initialize():
	var args := OS.get_cmdline_user_args()
	study = args[0]
	if args.size() > 1:
		frames = args[1]
		DirAccess.make_dir_recursive_absolute(frames)
	run.call_deferred()

func pilot(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	assert(doc.append_from_file(path, state) == OK)
	var model := doc.generate_scene(state) as Node3D
	root.add_child(model)
	models.append(model)
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	var animator: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	assert(skeleton.get_bone_count() == 63)
	for action in ["Portrait", "Deploy wings"]:
		assert(animator.has_animation(action))
		animator.play(action)
		animator.seek(0.0, true)
	animator.pause()
	var triangles := 0
	var detail := 0
	for m in model.find_children("*","MeshInstance3D",true,false):
		assert(m.skin)
		for i in m.mesh.get_surface_count():
			var data = m.mesh.surface_get_arrays(i)
			var n: int = data[Mesh.ARRAY_INDEX].size() / 3
			triangles += n
			if m.name.begins_with("Face") or m.name.begins_with("Hair") or m.name.begins_with("Portrait"):
				detail += n
				var mat = m.mesh.surface_get_material(i)
				if mat.resource_name.contains("swept"):
					print("Hair alpha ",mat.transparency)
					assert(mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR)
			for v in data[Mesh.ARRAY_VERTEX]:
				assert(v.is_finite())
	print(path.get_file()," triangles ",triangles," head ",detail)
	return model

func light(pos: Vector3, tint: Color, strength: float):
	var sun := DirectionalLight3D.new()
	sun.light_color = tint
	sun.light_energy = strength
	root.add_child(sun)
	sun.position = pos
	sun.look_at(Vector3.ZERO)

func capture(name: String, size: float, height: float, ink: bool):
	camera.size = size
	camera.position = Vector3(0,height,4)
	line.visible = ink
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var output := study.path_join("../../../../../build/rogue-ink-01").simplify_path()
	DirAccess.make_dir_recursive_absolute(output)
	assert(img.save_png(output.path_join(name+".png")) == OK)

func run():
	root.msaa_3d = Viewport.MSAA_4X
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("bec7d5")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ebe3f1")
	env.ambient_light_energy = 0.45
	camera.environment = env
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 15.0
	root.add_child(camera)
	light(Vector3(-3,4,3),Color("ffe9d7"),0.77)
	light(Vector3(3,1,-2),Color("d8e7ff"),0.58)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = FileAccess.get_file_as_string(study.path_join("contour.gdshader"))
	assert(not mat.shader.get_shader_uniform_list().is_empty())
	if DisplayServer.get_name()=="headless":
		print("Contour loaded")
		line.free()
		quit()
		return
	var quad := QuadMesh.new()
	quad.size = Vector2(2,2)
	line.mesh = quad
	line.material_override = mat
	line.extra_cull_margin = 10
	camera.add_child(line)
	var folder := study.path_join("../../characters/rogue/ink-01")
	var before := pilot(study.path_join("../../../round-1/characters/rogue/flight-01.glb"))
	var after := pilot(folder.path_join("rogue.glb"))
	before.position.x = -0.224
	after.position.x = 0.224
	for obj in models:
		obj.rotation.y = deg_to_rad(22)
	await capture("compare",0.50,1.669,false)
	before.visible = false
	after.position.x = 0
	after.rotation.y = deg_to_rad(29)
	await capture("plain",0.75,1.572,false)
	await capture("contour",0.75,1.572,true)
	var left := pilot(folder.path_join("rogue.glb"))
	var right := pilot(folder.path_join("rogue.glb"))
	left.position.x = -0.39
	right.position.x = 0.39
	left.rotation.y = 0.0
	after.rotation.y = deg_to_rad(-86)
	right.rotation.y = deg_to_rad(159)
	await capture("angles",0.65,1.673,false)
	left.visible = false
	right.visible = false
	camera.size = 0.55
	camera.position.y = 1.647
	line.visible = true
	for i in range(48):
		after.rotation.y = deg_to_rad(22.5+i*7.5)
		await process_frame
		await RenderingServer.frame_post_draw
		if not frames.is_empty():
			var img := root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			var crop := img.get_region(Rect2i(350, 0, 900, 900))
			crop.resize(540,540,Image.INTERPOLATE_LANCZOS)
			assert(crop.save_png(frames.path_join("%02d.png" % i)) == OK)
	after.rotation.y = deg_to_rad(-19)
	await capture("full",2.1,0.96,true)
	print("Rogue Ink PASS")
	quit()
