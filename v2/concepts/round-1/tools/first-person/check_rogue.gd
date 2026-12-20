extends SceneTree

func _initialize():
	check_model.call_deferred()

func check_model():
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var path := OS.get_cmdline_user_args()[0]
	if doc.append_from_file(path, state) != OK:
		quit(1)
		return
	var model := doc.generate_scene(state)
	if not model:
		quit(1)
		return
	root.add_child(model)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	var bounds := AABB()
	for node in meshes:
		var box: AABB = node.global_transform * node.get_aabb()
		print(node.name, " ", box.size)
		bounds = bounds.merge(box)
	var ok := bounds.size.x > 0.4 and bounds.size.x < 1.0
	if path.ends_with("studio-01.glb"):
		ok = ok and meshes.size() == 6
	else:
		ok = verify_toss(model, meshes) and meshes.size() == 7 and ok
	print("Bounds in metres ", bounds, " pass ", ok)
	model.free()
	quit(0 if ok else 1)

func verify_toss(model: Node, meshes: Array) -> bool:
	var materials := {}
	var triangles := 0
	for mesh in meshes:
		for i in mesh.mesh.get_surface_count():
			var surface: Material = mesh.mesh.surface_get_material(i)
			var arrays: Array = mesh.mesh.surface_get_arrays(i)
			triangles += arrays[Mesh.ARRAY_INDEX].size() / 3
			if surface.resource_name in ["Graphite leather", "Padded leather", "Brick twill", "Rolled hem"]:
				print(surface.resource_name, " ", surface.albedo_color)
				if not surface.normal_enabled or not surface.normal_texture or not surface.roughness_texture:
					return false
				if not surface.albedo_texture or not arrays[Mesh.ARRAY_TANGENT] or not arrays[Mesh.ARRAY_TEX_UV]:
					return false
				var tint: Color = surface.albedo_color
				if "leather" in surface.resource_name and tint.v > 0.5:
					return false
				if not "leather" in surface.resource_name and tint.r < tint.g * 2:
					return false
				materials[surface.resource_name] = true
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if players.size() != 1:
		return false
	var player := players[0] as AnimationPlayer
	var names: PackedStringArray = player.get_animation_list()
	print(triangles, " triangles, clips ", names)
	if names.size() != 1:
		return false
	var coin := model.find_child("Ricochet Coin", true, false) as Node3D
	var thumb := model.find_child("Thumb pivot", true, false) as Node3D
	var hand := model.find_child("Left * toss", true, false) as Node3D
	if not coin or not thumb or not hand:
		return false
	player.play(names[0])
	player.seek(0, true)
	var start := coin.global_position
	var initial := thumb.transform
	var rest := hand.transform
	player.seek(8.0 / 24, true)
	var flick := initial != thumb.transform and rest != hand.transform
	var release := thumb.transform
	var origin := coin.global_position
	player.seek(9.5 / 24, true)
	var hold := thumb.transform.is_equal_approx(release) and coin.global_position.distance_to(origin) > 0.1
	player.seek(1.0, true)
	var travel := coin.global_position.distance_to(start)
	print("Coin travel ", travel, " m, wrist and thumb move ", flick)
	print("Held thumb during flight ", hold)
	return materials.size() == 4 and flick and hold and travel > 2 and travel < 3
