extends SceneTree

const Preview = preload("res://arenas/preview.gd")
const COUNTS = [463,330,808,565,898,682,560,725,415,377]
var passed := 0
var failed := 0

func check(ok: bool, label: String):
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func key(scene: Preview, code: Key):
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	scene._unhandled_input(event)

func _initialize():
	await process_frame
	var scene := Preview.new()
	root.add_child(scene)
	for shader in [preload("finish.gdshader"),preload("horizon.gdshader"),preload("ink.gdshader"),preload("clouds.gdshader")]:
		check(not shader.get_shader_uniform_list().is_empty(), shader.resource_path)
	for index in COUNTS.size():
		if index: key(scene,KEY_RIGHT)
		var name: String = scene.arena.layout.name
		check(scene.id == index, name+" cycle")
		check(is_instance_valid(scene.arena.weather) == (index in [6,7,9]),name+" weather")
		var bodies := scene.arena.find_children("*","CollisionShape3D",true,false)
		var plan := scene.arena.flight
		var count: int = COUNTS[index]-plan.omit.size()+plan.decks.size()+plan.blocks.size()+plan.bridges.size()
		check(bodies.size()==count, name+" collider count")
		var meshes := scene.arena.find_children("*","MeshInstance3D",true,false)
		var valid := not meshes.is_empty()
		for part in meshes:
			if part.mesh is PlaneMesh: continue
			var format: int = part.mesh.surface_get_format(0)
			valid = valid and part.material_override is ShaderMaterial and (format & Mesh.ARRAY_FORMAT_COLOR)!=0 and (format & Mesh.ARRAY_FORMAT_TEX_UV)!=0
		check(valid,name+" painted surfaces")
		key(scene,KEY_TAB)
		check(scene.waypoint==0, name+" first route point")
		key(scene,KEY_V)
		for frame in 10: await physics_frame
		check(scene.walking and scene.walker.is_on_floor(),name+" grounded start")
		check(absf(scene.walker.position.y-scene.arena.layout.start[1])<.15,name+" deck height")
		var ground := scene.walker.position
		var space := scene.get_world_3d().direct_space_state
		var missed := []
		var bands := {}
		for deck in plan.decks:
			var at := Preview.Arena.xyz(deck.at)
			var surface := PhysicsRayQueryParameters3D.create(at+Vector3.UP*2.3,at-Vector3.UP*.4)
			surface.hit_from_inside = true
			var found := space.intersect_ray(surface)
			if found.is_empty() or absf(found.position.y-at.y)>.1:
				if deck.kind!="street": missed.append(at)
			else:
				bands[floori(at.y/300.)] = true
		check(missed.is_empty(),name+" deck centre clearance "+str(missed.slice(0,8))+" count "+str(missed.size()))
		check(bands.size()>=10,name+" vertical distribution")
		var clear := true
		for span in plan.bridges:
			var midpoint := (Preview.Arena.xyz(span[0])+Preview.Arena.xyz(span[1]))*.5
			var probe := PhysicsRayQueryParameters3D.create(midpoint+Vector3.UP*.25,midpoint-Vector3.UP*.25)
			if space.intersect_ray(probe).is_empty(): clear=false
		check(clear,name+" bridge surfaces")
		var ray := PhysicsRayQueryParameters3D.create(ground,ground-Vector3.UP*2.)
		check(not space.intersect_ray(ray).is_empty(),name+" launch surface")
		key(scene,KEY_SPACE)
		await physics_frame
		await physics_frame
		check(scene.walker.position.y>ground.y,name+" jump")
		key(scene,KEY_M)
		key(scene,KEY_BRACKETRIGHT)
		for frame in 4: await physics_frame
		check(scene.chart.visible and scene.walker.is_on_floor(),name+" land in district")
		var level := scene.walker.position.y
		key(scene,KEY_PAGEDOWN)
		for frame in 4: await physics_frame
		check(scene.walker.is_on_floor() and scene.walker.position.y<level,name+" lower street")
		key(scene,KEY_PAGEUP)
		for frame in 4: await physics_frame
		check(scene.walker.is_on_floor() and absf(scene.walker.position.y-level)<.1,name+" upper street")
		key(scene,KEY_F)
		check(scene.flying_body and not scene.walking,name+" solid flight")
		key(scene,KEY_M)
		key(scene,KEY_R)
		check(not scene.walking and scene.camera.position.is_equal_approx(scene.VIEWS[index][0]),name+" landmark")
		print(name,"  ",meshes.size()," meshes  ",bodies.size()," shapes")
	key(scene,KEY_RIGHT)
	check(scene.id==0,"wrap forward")
	key(scene,KEY_LEFT)
	check(scene.id==9,"wrap backward")
	scene.free()
	await process_frame
	print("Arenas ",passed," passed, ",failed," failed")
	quit(1 if failed or passed!=176 else 0)
