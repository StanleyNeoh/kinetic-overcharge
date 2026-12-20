extends SceneTree

# Render the exported model with the project artwork behind it. No game scenes load.
func _initialize():
	capture.call_deferred()

func capture():
	var args := OS.get_cmdline_user_args()
	var folder := args[0]
	var output := args[1]
	var error := DirAccess.make_dir_recursive_absolute(output)
	if error != OK:
		quit(1)
		return
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(folder.path_join("studio-02.glb"), state) != OK:
		quit(1)
		return
	var model := doc.generate_scene(state)
	root.add_child(model)
	var player := model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("Rogue toss")
	var plate := Image.load_from_file(folder.path_join("../../../round-2/maps/overcharge/study-01.png"))
	if not plate:
		quit(1)
		return
	var camera := Camera3D.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.84, 1.0)
	env.ambient_light_energy = 0.48
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	camera.environment = env
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = rad_to_deg(2*atan(18.0/32))
	camera.near = 0.01
	root.add_child(camera)
	camera.position = Vector3(0,0.109,0.54)
	camera.look_at(Vector3(0,0.055,-0.02))
	# Place the context plate behind all the geometry. Crop the painted chase pilot.
	var bg := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(5.625, 5.625 * 9 / 16)
	var paper := StandardMaterial3D.new()
	paper.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paper.albedo_texture = ImageTexture.create_from_image(plate)
	paper.uv1_scale = Vector3(0.64,0.579,1)
	paper.uv1_offset = Vector3(0.18,0.168,0)
	paper.albedo_color = Color(0.85,0.86,0.94)
	bg.mesh = quad
	bg.material_override = paper
	bg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(bg)
	bg.position.z = -5
	light(Vector3(-0.32,0.65,0.26), Color(1,0.84,0.71), 0.78, true)
	light(Vector3(0.22,0.31,-0.48), Color(0.78,0.89,1), 0.49, false)
	root.msaa_3d = Viewport.MSAA_4X
	for f in range(25):
		player.seek(f/24.0, true)
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		if image.save_png(output.path_join("%02d.png" % f)) != OK:
			quit(1)
			return
	print("Captured 25 frames of Rogue toss")
	quit()

func light(at: Vector3, tint: Color, strength: float, shadows: bool):
	var sun := DirectionalLight3D.new()
	sun.light_color = tint
	sun.light_energy = strength
	sun.shadow_enabled = shadows
	sun.directional_shadow_max_distance = 3
	sun.shadow_bias = 0.04
	root.add_child(sun)
	sun.position = at
	sun.look_at(Vector3.ZERO)
