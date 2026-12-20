extends SceneTree

const PILOTS = ["hacker", "operator", "rogue"]
var valid := true
var actors: Array[Node3D] = []
var clips: Array[AnimationPlayer] = []

func _initialize() -> void:
	run.call_deferred()

func require(ok: bool, what: String) -> void:
	if not ok:
		valid = false
		push_error(what)

func inspect(pilot: String, folder: String) -> void:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var source := folder.path_join(pilot).path_join("flight-01.glb")
	if doc.append_from_file(source, state) != OK:
		require(false, source)
		return
	var actor := doc.generate_scene(state) as Node3D
	root.add_child(actor)
	actors.append(actor)
	var rigs := actor.find_children("*", "Skeleton3D", true, false)
	var players := actor.find_children("*", "AnimationPlayer", true, false)
	if rigs.size() != 1 or players.size() != 1:
		require(false, "Expected one skeleton and animation player per pilot")
		return
	var rig := rigs[0] as Skeleton3D
	var player := players[0] as AnimationPlayer
	clips.append(player)
	var meshes := actor.find_children("*", "MeshInstance3D", true, false)
	var triangles := 0
	var coverage := {}
	var bounds := AABB()
	for item in meshes:
		var mesh := item as MeshInstance3D
		require(mesh.skin != null, "Missing skin on " + mesh.name)
		bounds = bounds.merge(mesh.global_transform * mesh.get_aabb())
		for surface in mesh.mesh.get_surface_count():
			var arrays := mesh.mesh.surface_get_arrays(surface)
			var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			triangles += arrays[Mesh.ARRAY_INDEX].size() / 3
			require(weights.size() == pos.size() * 4, "Missing vertex weights on " + mesh.name)
			for v in pos.size():
				var weight_sum := 0.0
				for j in range(4*v,4*v+4):
					weight_sum += weights[j]
					if weights[j] > 0.01:
						var label := mesh.skin.get_bind_name(bones[j])
						if label.is_empty():
							label = rig.get_bone_name(mesh.skin.get_bind_bone(bones[j]))
						coverage[label] = true
				if not pos[v].is_finite() or absf(weight_sum - 1.0) > 0.002:
					require(false, "Invalid vertex or weight on " + mesh.name)
					return
	print(pilot, "   meshes ", meshes.size(), "   tris ", triangles, "   bones ", rig.get_bone_count(),
		"   weighted ", coverage.size(), "   size ", bounds.size)
	require(bounds.size.y > 1.62 and bounds.size.y < 2.12, "Unexpected height")
	for name in ["head", "pelvis", "chest", "neck", "waist"]:
		require(coverage.has(name), "Missing influence " + name)
	for side in [".L", ".R"]:
		for part in ["thigh","shin","foot","upperarm","forearm","wrist","wing0","wing1","wing2"]:
			require(coverage.has(part+side), "Missing influence "+part+side)
		for digit in range(1,6):
			for segment in range(1,4):
				var name := "finger%d-%d%s" % [digit,segment,side]
				require(coverage.has(name), "Missing influence "+name)
				if segment > 1:
					var parent := rig.get_bone_parent(rig.find_bone(name))
					require(rig.get_bone_name(parent) == "finger%d-%d%s" % [digit,segment-1,side], "Finger chain "+name)
	if not player.has_animation("Deploy wings") or not player.has_animation("Portrait"):
		require(false, "Pose or deployment clip missing")
		return
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("Deploy wings")
	player.seek(0,true)
	var folded := rig.get_bone_pose_rotation(rig.find_bone("wing0.L"))
	for side in [".L",".R"]:
		for slot in range(3):
			var joint := rig.find_bone("wing%d%s" % [slot,side])
			player.seek(0,true)
			var start := rig.get_bone_pose_rotation(joint)
			player.seek(8.0/24,true)
			var mid := rig.get_bone_pose_rotation(joint)
			player.seek(9.5/24,true)
			require(mid.is_equal_approx(rig.get_bone_pose_rotation(joint)), "Interpolated hold")
			player.seek(1,true)
			require(start.angle_to(rig.get_bone_pose_rotation(joint)) > 0.52, "Wing failed to open")
	player.seek(0,true)
	require(rig.get_bone_pose_rotation(rig.find_bone("wing0.L")).is_equal_approx(folded), "Reset failed")

	var hand := rig.find_bone("finger3-3.L")
	var rest := rig.get_bone_global_pose(hand)
	player.play("Portrait")
	player.seek(0,true)
	require(rest.origin.distance_to(rig.get_bone_global_pose(hand).origin)>0.025,"Portrait hand movement")
	rig.reset_bone_poses()
	player.play("Deploy wings")
	player.seek(0,true)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	for pilot in PILOTS:
		inspect(pilot,args[0])
	if valid and args.size()>1:
		await shoot(args[1])
	print("Trio check ", "PASS" if valid else "FAIL")
	quit(0 if valid else 1)

func sun(at: Vector3, tint: Color, strength: float, shadows: bool):
	var light := DirectionalLight3D.new()
	light.light_color = tint
	light.light_energy = strength
	light.shadow_enabled = shadows
	light.directional_shadow_max_distance = 13
	light.shadow_bias = 0.04
	root.add_child(light)
	light.position = at
	light.look_at(Vector3.ZERO)

func shoot(path: String):
	DirAccess.make_dir_recursive_absolute(path)
	root.msaa_3d = Viewport.MSAA_4X
	var camera := Camera3D.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("bcc3cc")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.84, 1.0)
	env.ambient_light_energy = 0.52
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	camera.environment = env
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(camera)
	camera.position = Vector3(0,1.04,5)
	camera.size = 2.23
	var stage := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(25,25)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("b5becb")
	plane.material = floor_material
	stage.mesh = plane
	root.add_child(stage)
	sun(Vector3(-2,3,2), Color(1,.85,.72),.81,true)
	sun(Vector3(1,2,-2), Color(.78,.87,1),.68,false)
	for view in ["front","profile","rear","deployed","silhouette","flex"]:
		for i in actors.size():
			actors[i].position.x = (i-1)*(1.78 if view in ["deployed","silhouette"] else 1.19)
			actors[i].rotation.y = {"front":0.0,"profile":1.57,"rear":PI,"deployed":PI,"silhouette":PI,"flex":.21}[view]
			clips[i].seek(1 if view in ["deployed","silhouette"] else 0,true)
			for item in actors[i].find_children("*","MeshInstance3D",true,false):
				if view=="silhouette":
					var m := StandardMaterial3D.new()
					m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					m.albedo_color = Color("131624")
					m.cull_mode = BaseMaterial3D.CULL_DISABLED
					item.material_override = m
				else:
					item.material_override = null
			if view=="flex":
				var rig := actors[i].find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
				rig.reset_bone_poses()
				clips[i].play("Portrait")
				clips[i].seek(0,true)
				var knee := rig.find_bone("shin.R")
				var axis := rig.get_bone_global_rest(knee).basis.inverse()*Vector3.RIGHT
				rig.set_bone_pose_rotation(knee,rig.get_bone_pose_rotation(knee)*Quaternion(axis.normalized(),.55))
		camera.size = 3.23 if view in ["deployed","silhouette"] else 2.23
		if view=="silhouette":camera.size=6.9
		await process_frame
		await RenderingServer.frame_post_draw
		var capture := root.get_texture().get_image()
		capture.convert(Image.FORMAT_RGB8)
		require(capture.save_png(path.path_join(view+".png")) == OK, "Capture failed")
