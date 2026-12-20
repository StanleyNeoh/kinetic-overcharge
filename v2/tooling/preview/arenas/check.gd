extends SceneTree

const Preview = preload("res://arenas/preview.gd")
const COUNTS = [8,8,8,8,8,7,8,8,7,9]
const LINKS = [10,10,10,9,8,8,10,9,8,12]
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

func check_detail(scene: Preview):
	# Query-only shapes in a separate layer catch visual obstructions on the
	# route. They never ship as collision on the optional decoration.
	var detail:=scene.arena.detail
	for part in detail.find_children("*","MeshInstance3D",true,false):
		var body:=StaticBody3D.new()
		body.collision_layer=2
		body.collision_mask=0
		part.add_child(body)
		var shape:=CollisionShape3D.new()
		shape.shape=part.mesh.create_trimesh_shape()
		body.add_child(shape)
	await physics_frame
	var line: Array=scene.arena.flight.route
	var space:=scene.get_world_3d().direct_space_state
	var cast:=PhysicsShapeQueryParameters3D.new()
	var orb:=SphereShape3D.new()
	orb.radius=2.
	cast.shape=orb
	cast.collision_mask=2
	var valid:=true
	for j in range(line.size()-1):
		var a := Preview.Arena.xyz(line[j])
		var b := Preview.Arena.xyz(line[j+1])
		cast.transform=Transform3D(Basis.IDENTITY,a)
		cast.motion=b-a
		var sweep:=space.cast_motion(cast)
		if sweep[0]<.99999:
			var at:=a.lerp(b,sweep[1])
			cast.transform.origin=at
			cast.motion=Vector3.ZERO
			var hits:=space.intersect_shape(cast,1)
			print("Detail blocked ",scene.arena.flight.name," ",j," at ",at," by ", hits[0].collider.get_parent().name if hits else "?")
			valid=false
	check(valid,scene.arena.flight.name+" airspace with decorative assets")

func _initialize():
	await process_frame
	var scene := Preview.new()
	root.add_child(scene)
	for shader in [preload("finish.gdshader"),preload("horizon.gdshader"),preload("ink.gdshader"),preload("clouds.gdshader")]:
		check(not shader.get_shader_uniform_list().is_empty(), shader.resource_path)
	for index in COUNTS.size():
		if index: key(scene,KEY_RIGHT)
		var name: String = scene.arena.flight.name
		check(scene.id == index, name+" cycle")
		check(is_instance_valid(scene.arena.weather) == (index in [6,7,9]),name+" weather")
		var bodies := scene.arena.find_children("*","CollisionShape3D",true,false)
		var plan := scene.arena.flight
		check(plan.sectors.size()==COUNTS[index] and plan.bridges.size()==LINKS[index],name+" selected layout")
		check(plan.stops.size()==3,name+" rotation candidates")
		check(bodies.size()>=plan.sectors.size()+plan.bridges.size(),name+" solid mesh groups")
		var meshes := scene.arena.find_children("*","MeshInstance3D",true,false)
		var valid := not meshes.is_empty()
		for part in meshes:
			if part.mesh is PlaneMesh or part.mesh is BoxMesh: continue
			var format: int = part.mesh.surface_get_format(0)
			valid = valid and part.material_override is ShaderMaterial and (format & Mesh.ARRAY_FORMAT_COLOR)!=0 and (format & Mesh.ARRAY_FORMAT_TEX_UV)!=0
		check(valid,name+" painted surfaces")
		key(scene,KEY_TAB)
		check(scene.waypoint==0, name+" first route point")
		key(scene,KEY_V)
		for frame in 10: await physics_frame
		check(scene.walking and scene.walker.is_on_floor(),name+" grounded start")
		check(absf(scene.walker.position.y-scene.arena.flight.stops[0].at[1]-.9)<.15,name+" deck height")
		var ground := scene.walker.position
		var space := scene.get_world_3d().direct_space_state
		var survey := PhysicsShapeQueryParameters3D.new()
		var orb := SphereShape3D.new()
		orb.radius = 2.
		survey.shape = orb
		survey.exclude = [scene.walker.get_rid()]
		var corridor := true
		for j in plan.route.size()-1:
			var a := Preview.Arena.xyz(plan.route[j])
			var b := Preview.Arena.xyz(plan.route[j+1])
			survey.transform = Transform3D(Basis.IDENTITY,a)
			survey.motion = Vector3.ZERO
			var start_clear := space.intersect_shape(survey,1).is_empty()
			survey.motion = b-a
			var result := space.cast_motion(survey)
			if not start_clear or result[0]<.99999:
				print("blocked ",name," segment ",j," near ",a.lerp(b,result[0]) if start_clear else a)
				corridor = false
		check(corridor,name+" flight path")
		var missed := []
		var bands := {}
		for deck in plan.decks:
			var at := Preview.Arena.xyz(deck.at)
			var surface := PhysicsRayQueryParameters3D.create(at+Vector3.UP*2.3,at-Vector3.UP*.4)
			surface.exclude = [scene.walker.get_rid()]
			surface.hit_from_inside = true
			var found := space.intersect_ray(surface)
			if found.is_empty() or absf(found.position.y-at.y)>.1:
				missed.append(at)
				if not found.is_empty(): print("miss ",name," ",at," ",found.position," ",found.collider.get_parent().name)
			else:
				bands[floori(at.y/100.)] = true
		check(missed.is_empty(),name+" deck centre clearance "+str(missed.slice(0,8))+" count "+str(missed.size()))
		check(bands.size()>=5,name+" vertical distribution")
		var clear := true
		for span in plan.bridges:
			var midpoint := (Preview.Arena.xyz(span[0])+Preview.Arena.xyz(span[1]))*.5
			var probe := PhysicsRayQueryParameters3D.create(midpoint+Vector3.UP*.25,midpoint-Vector3.UP*.25)
			if space.intersect_ray(probe).is_empty():
				clear=false
				print(name," miss ",span[3])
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
		check(not scene.walking and scene.camera.position.is_equal_approx(Preview.Arena.xyz(plan.view[0])),name+" landmark")
		await check_detail(scene)
		print(name,"  ",plan.decks.size()," landings  ",meshes.size()," meshes  ",bodies.size()," shapes")
	key(scene,KEY_RIGHT)
	check(scene.id==0,"wrap forward")
	key(scene,KEY_LEFT)
	check(scene.id==9,"wrap backward")
	scene.free()
	await process_frame
	print("Arenas ",passed," passed, ",failed," failed")
	quit(1 if failed or passed!=216 else 0)
