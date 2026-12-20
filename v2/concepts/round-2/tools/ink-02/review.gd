extends SceneTree

var study := ""
var dest := ""
var which := ""
var ratio := 1.0
var lift := 0.0
var shots : Node3D

var camera := Camera3D.new()
var line := MeshInstance3D.new()
var models: Array[Node3D] = []
var frames := ""

func _initialize():
	var args := OS.get_cmdline_user_args()
	study = args[0]
	which = args[1]
	dest = study.path_join("../../characters/"+which+"/ink-02")
	ratio = {"rogue":1.0,"operator":193.0/181,"hacker":169.0/181}.get(which,1.0)
	if which not in ["lineup", "teams"] and args.size() > 2 and args[2] != 'face':
		frames = args[2]
		DirAccess.make_dir_recursive_absolute(frames)
	run.call_deferred()

var mip_cache := {}
func filter_fabric(mat: BaseMaterial3D):
	if not mat.resource_name.begins_with("Brushwork"):
		return
	for channel in [BaseMaterial3D.TEXTURE_ALBEDO, BaseMaterial3D.TEXTURE_NORMAL, BaseMaterial3D.TEXTURE_EMISSION]:
		var tex := mat.get_texture(channel)
		if tex == null:
			continue
		if not mip_cache.has(tex):
			var img := tex.get_image()
			if img.has_mipmaps():
				continue
			if img.is_compressed():
				assert(img.decompress() == OK)
			assert(img.generate_mipmaps(channel == BaseMaterial3D.TEXTURE_NORMAL) == OK)
			mip_cache[tex] = ImageTexture.create_from_image(img)
		mat.set_texture(channel,mip_cache[tex])
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

func pilot(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	assert(doc.append_from_file(path, state) == OK)
	var model := doc.generate_scene(state) as Node3D
	root.add_child(model)
	models.append(model)
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	if OS.get_cmdline_user_args()[1] not in ["lineup", "teams"]:
		var head := skeleton.find_bone("head")
		assert(head >= 0)
		lift = skeleton.get_bone_global_rest(head).origin.y - 1.61*ratio
		assert(absf(lift)<0.12, "Unexpected head rest height")
	if OS.get_cmdline_user_args().has("face"):
		return model
	var animator: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	assert(skeleton.get_bone_count() == {"rogue":73,"hacker":74,"operator":72}[which])
	for action in ["Portrait", "Deploy wings"]:
		assert(animator.has_animation(action))
		animator.play(action)
		animator.seek(0.0, true)
	animator.pause()
	skeleton.reset_bone_poses()
	var triangles := 0
	var detail := 0
	for m in model.find_children("*","MeshInstance3D",true,false):
		assert(m.skin)
		for i in m.mesh.get_surface_count():
			filter_fabric(m.mesh.surface_get_material(i))
			var data = m.mesh.surface_get_arrays(i)
			var n: int = data[Mesh.ARRAY_INDEX].size() / 3
			triangles += n
			if not (m.name.begins_with("Portrait") or m.name.begins_with("Hair") or m.name.begins_with("Visor")):
				assert(data[Mesh.ARRAY_COLOR] != null,"Missing baked shading")
			if m.name.begins_with("Face") or m.name.begins_with("Hair") or m.name.begins_with("Portrait"):
				detail += n
				var mat = m.mesh.surface_get_material(i)
				if mat.resource_name.contains("swept"):
					print("Hair alpha ",mat.transparency)
					assert(mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR)
			var weights = data[Mesh.ARRAY_WEIGHTS]
			for vertex in data[Mesh.ARRAY_VERTEX].size():
				assert(data[Mesh.ARRAY_VERTEX][vertex].is_finite())
				var base: int = vertex*4
				assert(abs(weights[base]+weights[base+1]+weights[base+2]+weights[base+3]-1.0)<.003)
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
	var full := name in ["views","flight"]
	camera.size = size*ratio + (lift if full else 0.0)
	camera.position = Vector3(0,height*ratio + lift*(0.5 if full else 1.0),4)
	line.visible = ink
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	assert(img.save_png(dest.path_join(name+".png")) == OK)

func run():
	root.msaa_3d = Viewport.MSAA_4X
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("cdd5dc")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ebe3f1")
	env.ambient_light_energy = 0.53
	camera.environment = env
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.far = 15.0
	root.add_child(camera)
	light(Vector3(-3,4,3),Color("ffe9d7"),0.89)
	light(Vector3(3,1,-2),Color("d8e7ff"),0.73)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = FileAccess.get_file_as_string(study.path_join("../rogue-ink-01/contour.gdshader"))
	assert(not mat.shader.get_shader_uniform_list().is_empty())
	if DisplayServer.get_name()=="headless" and which != "teams":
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
	if which == "teams":
		await teams()
		quit()
		return
	if which == "lineup":
		await lineup()
		quit()
		return
	if OS.get_cmdline_user_args().has("face"):
		await portraits(study.path_join("../../../../../build/"+which+"face.glb"))
		quit()
		return
	await portraits(dest.path_join(which+".glb"))
	for item in models:
		root.remove_child(item)
		item.free()
	models.clear()
	var actor := pilot(dest.path_join(which+".glb"))
	var left := pilot(dest.path_join(which+".glb"))
	var right := pilot(dest.path_join(which+".glb"))
	left.position.x = -1.16*ratio
	right.position.x = 1.16*ratio
	left.rotation.y = 0.0
	actor.rotation.y = PI/2
	right.rotation.y = PI
	mat.set_shader_parameter("radius_px",1.25)
	mat.set_shader_parameter("gap_m",0.014)
	await capture("views",2.09,.957,true)
	actor.rotation.y = deg_to_rad(-73)
	left.rotation.y = deg_to_rad(12)
	right.rotation.y = deg_to_rad(157)
	left.position.x = -0.45*ratio
	right.position.x = 0.45*ratio
	await capture("heads",.761,1.654,true)
	left.visible=false
	right.visible=false
	actor.rotation.y=deg_to_rad(-32)
	await capture("close",.743,1.556,true)
	actor.rotation.y=PI
	var animation: AnimationPlayer = actor.find_children("*", "AnimationPlayer", true, false)[0]
	animation.play("Deploy wings")
	animation.seek(1,true)
	animation.pause()
	await capture("flight",2.09,.96,true)
	actor.rotation.y=deg_to_rad(-17)
	actor.find_children("*","Skeleton3D",true,false)[0].reset_bone_poses()
	animation.play("Portrait")
	animation.seek(0,true)
	animation.pause()
	await capture("gesture",1.07,1.404,true)
	if not frames.is_empty():
		for kind in ["turn","bust"]:
			camera.size = (2.09 if kind=="turn" else .605)*ratio + (lift if kind=="turn" else 0.0)
			camera.position.y = (0.957 if kind=="turn" else 1.639)*ratio + lift*(0.5 if kind=="turn" else 1.0)
			if kind=="bust":
				actor.find_children("*","Skeleton3D",true,false)[0].reset_bone_poses()
				animation.play("Deploy wings")
				animation.seek(0,true)
				animation.pause()
			for i in range(48):
				actor.rotation.y = deg_to_rad(-22.5+i*7.5)
				await process_frame
				await RenderingServer.frame_post_draw
				var img := root.get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				var h := img.get_height()
				var crop := img.get_region(Rect2i((img.get_width()-h)/2,0,h,h))
				var size := 760 if kind=="turn" else 576
				crop.resize(size,size,Image.INTERPOLATE_LANCZOS)
				assert(crop.save_png(frames.path_join(kind+"%02d.png" % i)) == OK)
	print(which," Ink review PASS")
	quit()

func portraits(file: String):
	var left := pilot(file)
	var mid := pilot(file)
	var right := pilot(file)
	var span := .408 if which=="hacker" else .345
	left.position.x = -span*ratio
	right.position.x = span*ratio
	if which=='hacker':mid.position.x = -.035*ratio
	mid.rotation.y = deg_to_rad(-38)
	right.rotation.y = deg_to_rad(77)
	var style := line.material_override as ShaderMaterial
	style.set_shader_parameter("radius_px",2.55)
	style.set_shader_parameter("gap_m",.013)
	var width := .73 if which=="hacker" else .63
	await capture("face-plain",width,1.676,false)
	await capture("face-ink",width,1.676,true)
	# Keep shoulders and folded wings out of neighbouring portrait panels.
	left.position.x = 0
	mid.position.x = (.012 if which=='hacker' else -.035)*ratio
	right.position.x = 0
	mid.rotation.y = PI/2
	right.rotation.y = PI
	camera.size = (.408 if which=='hacker' else .354)*ratio
	camera.position.y = 1.699*ratio + lift
	style.set_shader_parameter("radius_px",2.9)
	var sheet := Image.create_empty(2172,724,false,Image.FORMAT_RGB8)
	var subjects := [left,mid,right]
	for i in 3:
		for actor in subjects:
			actor.visible = actor == subjects[i]
		await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var h := img.get_height()
		var tile := img.get_region(Rect2i((img.get_width()-h)/2,0,h,h))
		tile.convert(Image.FORMAT_RGB8)
		tile.resize(724,724,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(tile,Rect2i(0,0,724,724),Vector2i(i*724,0))
	assert(sheet.save_png(dest.path_join("profiles.png")) == OK)
	print(which," portrait views saved")

func lineup():
	# One orthographic camera and ground plane, in metres. An optional
	# directory holds a previous set of <pilot>/<pilot>.glb for comparison.
	var args := OS.get_cmdline_user_args()
	var previous := args.size() > 2
	var base := study.path_join("../../characters")
	dest = args[2] if previous else base.path_join("trio")
	for i in 3:
		which = ["hacker","operator","rogue"][i]
		var folder := args[2].path_join(which) if previous else base.path_join(which+"/ink-02")
		var body := pilot(folder.path_join(which+".glb"))
		body.position.x = (i-1)*1.26
	var style := line.material_override as ShaderMaterial
	style.set_shader_parameter("radius_px",1.4)
	style.set_shader_parameter("gap_m",.014)
	await capture("ink-02",2.265,1.065,true)
	if not previous:
		dest = study
		for actor in models:
			actor.rotation.y = PI/2
		await capture("body-side",2.265,1.065,true)
		for actor in models:
			actor.rotation.y = deg_to_rad(-17)
			var anim: AnimationPlayer = actor.find_children("*","AnimationPlayer",true,false)[0]
			anim.play("Portrait")
			anim.seek(0,true)
			anim.pause()
		await capture("body-poses",2.265,1.065,true)
	print("Lineup PASS")

func teams():
	var base := study.path_join("../../characters")
	dest = study.path_join("../../../../../build/ink-teams").simplify_path()
	DirAccess.make_dir_recursive_absolute(dest)
	var style := line.material_override as ShaderMaterial
	style.set_shader_parameter("radius_px",1.4)
	style.set_shader_parameter("gap_m",.014)
	for team in ["red", "blue"]:
		for i in 3:
			which = ["hacker","operator","rogue"][i]
			var body := pilot(base.path_join("%s/ink-02/%s-%s.glb" % [which, which, team]))
			body.position.x = (i-1)*1.26
		if DisplayServer.get_name() != "headless":
			await capture(team,2.265,1.065,true)
			for actor in models:
				actor.rotation.y = PI/2
			await capture(team+"-side",2.265,1.065,true)
			for actor in models:
				actor.rotation.y = PI
			await capture(team+"-back",2.265,1.065,true)
			for actor in models:
				actor.position.x *= 1.95
				var anim: AnimationPlayer = actor.find_children("*","AnimationPlayer",true,false)[0]
				anim.play("Deploy wings")
				anim.seek(1,true)
				anim.pause()
			await capture(team+"-flight",4.65,1.065,true)
		for actor in models:
			actor.free()
		models.clear()
		mip_cache.clear()
	print("Team review PASS")
