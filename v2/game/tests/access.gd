extends SceneTree

# A clearance test for the rooms in the atlas. Starting at the hill, grow a
# connected set of swept, upright pilot capsules. Free flight is allowed.
# This proves an opening exists, not that a particular manoeuvre is easy.
const Catalog = preload("res://arena_catalog.gd")
const Site = preload("res://district/site.gd")
const EYE := Vector3.UP*.935
const STEPS := [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK,Vector3.UP,Vector3.DOWN]
var space: PhysicsDirectSpaceState3D
var query := PhysicsShapeQueryParameters3D.new()
var known: Array[Vector3] = []
var passed := 0
var failed := 0
var gates_checked := 0

func _initialize():
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = .38
	query.shape = capsule
	query.collision_mask = 1
	run.call_deferred()

func clear_at(at: Vector3) -> bool:
	query.transform.origin = at
	query.motion = Vector3.ZERO
	return space.intersect_shape(query,1).is_empty()

# The marked floor is architectural datum. Find the actual standing height
# on a rug, tile or tread and still require the full capsule to fit there.
func standing(floor_at: Vector3) -> Vector3:
	var ray := PhysicsRayQueryParameters3D.create(floor_at+Vector3.UP*.24,floor_at-Vector3.UP*.24,1)
	var hit := space.intersect_ray(ray)
	if hit and hit.normal.y>.68: return hit.position+EYE
	return floor_at+EYE

func report_obstruction(at: Vector3):
	query.transform.origin = at
	query.motion = Vector3.ZERO
	for hit in space.intersect_shape(query,3):
		var body: StaticBody3D = hit.collider
		var owner := body.shape_find_owner(hit.shape)
		var pose := body.global_transform*body.shape_owner_get_transform(owner)
		var shape := body.shape_owner_get_shape(owner,0)
		print("  blocked at ",at," by ",pose.origin," ",shape.get_class()," ",shape.get_debug_mesh().get_aabb().size)

func passage(a: Vector3,b: Vector3) -> bool:
	if a.is_equal_approx(b): return true
	query.transform.origin = a
	query.motion = b-a
	return space.cast_motion(query)[0] >= 1.

func find_passage(start: Vector3, stride: float, limit: int) -> bool:
	var targets := known.duplicate()
	targets.sort_custom(func(a,b): return start.distance_squared_to(a) < start.distance_squared_to(b))
	var paths := {Vector3i.ZERO:Vector3i.ZERO}
	var queue := [Vector3i.ZERO]
	var blocked := {}
	var n := 0
	while n<queue.size() and n<limit:
		var cell: Vector3i = queue[n]
		var point := start+Vector3(cell)*stride
		n += 1
		# Prefer nearby routes. Occasionally check all the more distant exits.
		var tries := targets.size() if n==1 or n%37==0 else mini(targets.size(),3)
		for j in tries:
			if passage(point,targets[j]):
				while cell!=Vector3i.ZERO:
					if n%5==0: known.append(start+Vector3(cell)*stride)
					cell = paths[cell]
					n -= 1
				known.append(start)
				return true
		for step in STEPS:
			var near := cell+Vector3i(step)
			if paths.has(near) or blocked.has(near): continue
			var dest := start+Vector3(near)*stride
			if not clear_at(dest):
				blocked[near] = true
				continue
			if passage(point,dest):
				queue.append(near)
				paths[near] = cell
	return false

func run():
	var args := OS.get_cmdline_user_args()
	for slug in Catalog.FOLDERS:
		if not args.is_empty() and slug not in args: continue
		var site: Site = load("res://district/worlds/"+slug+".gd").new()
		root.add_child(site)
		site.assemble(false)
		await physics_frame
		space = site.get_world_3d().direct_space_state
		known.clear()
		var hill := standing(Vector3.ZERO)
		if not clear_at(hill):
			report_obstruction(hill)
			printerr("FAIL ",slug," hill blocked")
			failed += 1
			site.free()
			continue
		known.append(hill)
		for height in [5,15,35,60,120]:
			var p: Vector3 = Vector3.UP*height
			if clear_at(p) and passage(hill,p): known.append(p)
		var routes := Catalog.Flights.lines(slug,site)
		for course in routes:
			# Take off before descending. A straight dive from a standing
			# start would send the pilot's feet into the launch surface.
			var last: Vector3 = course[0]
			var takeoff := last+Vector3.UP
			if not clear_at(last) or not clear_at(takeoff) or not passage(last,takeoff):
				report_obstruction(last)
				report_obstruction(takeoff)
				printerr("FAIL ",slug," takeoff at ",last)
				failed += 1
			last = takeoff
			for i in range(1,course.size()):
				if not clear_at(course[i]) or not passage(last,course[i]):
					printerr("FAIL ",slug," flight into gate ",i," at ",course[i])
					failed += 1
				if routes.find(course)>site.alternatives.size():
					for pad in site.channels:
						var volume := AABB(pad-Vector3(5,0,6),Vector3(10,26,12))
						if volume.intersects_segment(last,course[i])!=null:
							printerr("FAIL ",slug," gate approach crosses launch at ",pad)
							failed += 1
				last = course[i]
				gates_checked += 1
		for gate in site.gates:
			if not clear_at(gate): continue
			for point in known.duplicate():
				if passage(gate,point):
					known.append(gate)
					break
		var remaining := site.stops.duplicate()
		for sweep in [[2.,650],[1.,5500],[.72,26000]]:
			for stop in remaining.duplicate():
				var at := standing(stop.floor)
				if clear_at(at) and find_passage(at,sweep[0],sweep[1]):
					remaining.erase(stop)
					passed += 1
		for stop in remaining:
			report_obstruction(standing(stop.floor))
			printerr("FAIL ",slug," no passage found for ",stop.name," at ",stop.floor)
			failed += 1
		print("ACCESS ",slug," ",site.stops.size()-remaining.size(),"/",site.stops.size())
		site.free()
		await physics_frame
	print("FLIGHT CAPSULES ",gates_checked," gate approaches")
	print("ACCESS COMPLETE ",passed," passed, ",failed," failed")
	quit(int(failed>0))
