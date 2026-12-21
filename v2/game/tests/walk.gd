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
		var routes: Array = arena.district.site.walks
		print("WALK ",Catalog.NAMES[id]," ",routes.size()," routes")
		for line in routes:
			var reverse: Array = line.duplicate()
			reverse.reverse()
			walk(line,Catalog.NAMES[id]+" outbound")
			walk(reverse,Catalog.NAMES[id]+" return")
		arena.free()
		await physics_frame
	print("WALK COMPLETE ",completed," passed, ",failures," failed in ",ticks," ticks")
	quit(int(failures>0))
