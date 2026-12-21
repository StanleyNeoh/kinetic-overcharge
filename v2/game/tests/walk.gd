extends SceneTree
# Exercise the actual 60 Hz controller in both directions on the walk routes.
# Use no powers, jump, flight, grapple or teleports between intermediate marks.
const Arena = preload("res://arena.gd")
const Catalog = preload("res://arena_catalog.gd")
const Pilot = preload("res://pilot.gd")
var player := Pilot.new()
var completed := 0
var failures := 0
var ticks := 0
var launches := 0

func _initialize():
	run.call_deferred()

func walk(route: Array, tag: String):
	player.spawn = route[0]+Vector3.UP*.903
	player.reset()
	player.hammer = true
	for goal in route.slice(1):
		var distance := player.position.distance_to(goal)
		var reached := false
		for i in ceili(36+distance*13):
			var delta: Vector3 = goal-player.position
			if Vector2(delta.x,delta.z).length()<.21 and absf(delta.y+.903)<.43:
				reached = true
				break
			var yaw := atan2(-delta.x,-delta.z)
			player.step([yaw,0.,Vector2.UP,0])
			ticks += 1
		if not reached:
			printerr("FAIL WALK ",tag," from ",route[0]," towards ",goal," at ",player.position)
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = player.collider.shape
			q.transform.origin = player.position+player.position.direction_to(goal)*.18
			for hit in player.get_world_3d().direct_space_state.intersect_shape(q,5):
				var body: StaticBody3D = hit.collider
				var owner := body.shape_find_owner(hit.shape)
				var pose := body.global_transform*body.shape_owner_get_transform(owner)
				var shape := body.shape_owner_get_shape(owner,0)
				print("  near ",pose.origin," ",shape.get_class()," ",shape.get_debug_mesh().get_aabb().size)
			failures += 1
			return
	completed += 1

func run():
	root.add_child(player)
	var requested := OS.get_cmdline_user_args()
	for id in Catalog.NAMES.size():
		if not requested.is_empty() and Catalog.FOLDERS[id] not in requested: continue
		var arena := Arena.new()
		arena.arena_id = id
		root.add_child(arena)
		arena.set_spawn_cover(true)
		player.arena_id = id
		player.channels = arena.custom.channels
		player.lower_limit = arena.custom.floor
		await physics_frame
		await physics_frame
		for pad in player.channels:
			# Let the capsule settle on raised treads before enabling the lift.
			player.channels = []
			player.spawn = pad+Vector3.UP*1.25
			player.reset()
			for tick in 15: player.step([0.,0.,Vector2.ZERO,0])
			if not player.ground or absf(player.position.y-pad.y-.9)>.4:
				printerr("FAIL PAD ",Catalog.NAMES[id]," ",pad," no supporting surface at ",player.position)
				failures += 1
			player.channels = arena.custom.channels
			for tick in 40: player.step([0.,0.,Vector2.ZERO,0])
			if player.position.y-pad.y<26.:
				printerr("FAIL LAUNCH ",Catalog.NAMES[id]," ",pad," reached ",player.position)
				failures += 1
			else:
				launches += 1
		var routes: Array = arena.district.site.walks
		print("WALK ",Catalog.NAMES[id]," ",routes.size()," routes")
		for line in routes:
			var reverse: Array = line.duplicate()
			reverse.reverse()
			walk(line,Catalog.NAMES[id]+" outbound")
			walk(reverse,Catalog.NAMES[id]+" return")
		arena.free()
		await physics_frame
	print("LAUNCH COMPLETE ",launches," pads")
	print("WALK COMPLETE ",completed," passed, ",failures," failed in ",ticks," ticks")
	quit(int(failures>0))
