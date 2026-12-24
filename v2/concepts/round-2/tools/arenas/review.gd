extends SceneTree

# Historical V1 layout snapshot exporter. Ink builds from its own district plans.
const Arena = preload("res://arena.gd")
const Catalog = preload("res://arena_catalog.gd")

func xyz(v: Vector3) -> Array:
	return [v.x, v.y, v.z]

func tint(material: Material) -> String:
	if material is ShaderMaterial:
		return material.get_shader_parameter("tint").to_html(false)
	return material.albedo_color.to_html(false)

func _initialize():
	await process_frame
	var dest := OS.get_cmdline_user_args()[0]
	for id in Catalog.NAMES.size():
		var arena := Arena.new()
		arena.arena_id = id
		root.add_child(arena)
		var slug := Catalog.title(id).to_lower().replace(" ", "-")
		var data := {"name": Catalog.title(id), "start": xyz(arena.start_point),
			"route": arena.points.map(xyz), "shapes": []}
		# Wild arenas batch some boxes and reparent their collision to the arena.
		var colors := {}
		for group in arena.find_children("*", "MultiMeshInstance3D", true, false):
			if not group.material_override: continue
			for i in group.multimesh.instance_count:
				var pose: Transform3D = group.multimesh.get_instance_transform(i)
				colors[pose.origin] = tint(group.material_override)
		for collider in arena.find_children("*", "CollisionShape3D", true, false):
			var model := collider.get_parent().get_parent()
			var shape: Shape3D = collider.shape
			var t: Transform3D = collider.global_transform
			var record := {"at": xyz(t.origin), "basis": xyz(t.basis.x)+xyz(t.basis.y)+xyz(t.basis.z)}
			if model is MeshInstance3D:
				record.color = tint(model.material_override)
			else:
				record.color = colors[t.origin]
			if shape is BoxShape3D:
				record.box = xyz(shape.size)
			else:
				var tube: CylinderMesh = model.mesh
				record.tube = [tube.bottom_radius, tube.top_radius, tube.height, tube.radial_segments]
				if shape is CylinderShape3D: record.round = true
				else: assert(shape is ConvexPolygonShape3D)
			data.shapes.append(record)
		var file := FileAccess.open(dest.path_join(slug+"/layout.json"), FileAccess.WRITE)
		file.store_string(JSON.stringify(data, "", true, true).replace("},{", "},\n{")+"\n")
		file.close()
		print(slug, " ", data.shapes.size(), " bodies")
		arena.free()
	quit()
