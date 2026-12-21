extends SceneTree
const Site = preload("res://district/site.gd")
var world: Site
var errors := 0
var space: PhysicsDirectSpaceState3D
var drawing := []
var paints := []
func vertex(p: Vector3) -> Array:
	return [snappedf(p.x,.01),snappedf(p.y,.01),snappedf(p.z,.01)]

func record(kind: String, at: Vector3, size: Vector3, paint: String, solid: bool, basis: Basis):
	if not paints.has(paint): paints.append(paint)
	var pose := basis.get_euler()
	var row := [paints.find(paint),["box","cyl","orb","rock"].find(kind),int(solid)]+vertex(at)+vertex(size)
	if not pose.is_zero_approx(): row.append_array(vertex(pose*180./PI))
	drawing.append(row)

func path_points(line: Array) -> Array:
	var points := []
	for pt in line: points.append(vertex(pt))
	return points

func save_plan(slug: String):
	var data := {"id":slug,"paints":paints,"shapes":drawing,"gates":path_points(world.gates),
		"channels":path_points(world.channels),"walks":[],"stops":[],"alternatives":[]}
	for stop in world.stops: data.stops.append([stop.name]+vertex(stop.floor))
	for walk in world.walks: data.walks.append(path_points(walk))
	for route in world.alternatives: data.alternatives.append(path_points(route))
	var f := FileAccess.open("res://drawing.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()

func _initialize():
	run.call_deferred()

func check(valid: bool, note: String):
	if valid: return
	errors += 1
	printerr("FAIL ",note)

func line(a: Vector3,b: Vector3,note: String):
	var sphere := SphereShape3D.new()
	sphere.radius = .42
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform.origin = a
	query.motion = b-a
	var contact := space.cast_motion(query)
	if contact[0]<.999:
		check(false,note+" collision "+str(a.lerp(b,contact[0])))
	query.motion = Vector3.ZERO
	query.transform.origin = b
	check(space.intersect_shape(query,1).is_empty(),note+" blocked at "+str(b))

func floor_test(at: Vector3,note: String,epsilon := .27) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(at+Vector3.UP*epsilon,at-Vector3.UP*epsilon)
	var hit := space.intersect_ray(ray)
	var good: bool = not hit.is_empty() and hit.normal.y>.68
	check(good,note+" floor "+str(at))
	return good

func run():
	var arg := OS.get_cmdline_user_args()[0]
	world = load("res://district/worlds/"+arg+".gd").new()
	if not world: quit(1); return
	root.add_child(world)
	if "--survey" in OS.get_cmdline_user_args(): world.survey = record
	world.assemble()
	if world.survey.is_valid(): save_plan(arg)
	await physics_frame
	space = world.get_world_3d().direct_space_state
	print(arg,"  parts=",world.parts,"  colliders=",world.solids,"  stops=",world.stops.size(),"  gates=",world.gates.size()-1)
	check(world.gates.size()>=8,"flight")
	check(world.stops.size()>=7,"stops")
	check(world.walks.size()>=2,"walks")
	check(world.channels.size()>=2,"channels")
	for s in [-1,1]:
		for x in range(-12,13):
			var spawn := Vector3(x,12,96*s)
			floor_test(spawn,"base")
			line(spawn+Vector3.UP*.8,spawn+Vector3.UP*1.48,"spawn")
	floor_test(Vector3.ZERO,"hill")
	for pad in world.channels: line(pad+Vector3.UP*.91,pad+Vector3.UP*26.,"launch")
	for stop in world.stops:
		floor_test(stop.floor,stop.name)
		line(stop.floor+Vector3.UP*.75,stop.floor+Vector3.UP*1.68,stop.name)
	for route in world.walks:
		for n in range(1,route.size()):
			var a: Vector3 = route[n-1]
			var b: Vector3 = route[n]
			for h in [.91,1.33]: line(a+Vector3.UP*h,b+Vector3.UP*h,"walk")
			var count := maxi(1,ceili(a.distance_to(b)))
			for i in count+1:
				if not floor_test(a.lerp(b,float(i)/count),"walk"): break
	for route in [world.gates]+world.alternatives:
		for i in route.size():
			if i==0: floor_test(route[0]-Vector3.UP*.903,"start")
			else: line(route[i-1],route[i],"gate "+str(i))
	print("WORLD CHECK errors=",errors)
	quit(int(errors>0))
