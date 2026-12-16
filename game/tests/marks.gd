extends SceneTree

func _initialize():
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(10,6,.2)
	wall.add_child(shape)
	var visual := MeshInstance3D.new()
	visual.mesh = BoxMesh.new()
	visual.mesh.size = shape.shape.size
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = Color("8092a0")
	visual.material_override = paint
	wall.add_child(visual)
	wall.position.z = -.1
	root.add_child(wall)
	var camera := Camera3D.new()
	camera.position.z = 3.
	root.add_child(camera)
	var fx := preload("res://flight_fx.gd").new()
	root.add_child(fx)
	fx.camera = camera
	fx.active = true
	await physics_frame
	await physics_frame
	var pellets := PackedVector3Array()
	for i in 8:
		var angle := i*PI/2.+(PI/4. if i >= 4 else 0.)
		pellets.append(Vector3(-1,0,0)+Vector3.RIGHT.rotated(Vector3.FORWARD,angle)*(.85 if i >= 4 else .325))
	var state := {"shot":[1,Vector3(-1,0,5),Vector3(-1,0,0),"Shotgun",true,false,pellets],
		"bursts":[[1,Vector3(1,0,.04),"Rocket"],[2,Vector3(0,0,4),"Rocket"]]}
	for i in 2: fx.combat(1,state,false,false)
	assert(fx.marks.size() == 10)
	assert(fx.marks.back().burn)
	for m in fx.marks: assert(is_equal_approx(m.at.z,.009))
	if DisplayServer.get_name() != "headless":
		fx.events.clear()
		fx.finish(.1)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://marks.png")
	fx._draw_marks(25.)
	assert(fx.marks.is_empty())
	for i in 150: fx._bullet_mark(Vector3.BACK,Vector3.ZERO)
	assert(fx.marks.size() == fx.MARK_LIMIT)
	fx.active = fx.multimesh != null
	fx.reset()
	assert(fx.marks.is_empty())
	print("MARKS OK")
	quit()
