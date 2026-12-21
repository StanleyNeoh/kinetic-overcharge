extends SceneTree

# Run against each staged game with the same headless editor binary.
# Each batch repeats identical short routes away from the new barriers.
const Arena = preload("res://arena.gd")
const Pilot = preload("res://pilot.gd")
const STEPS := 90
const REPEATS := 200

func _initialize():
	run.call_deferred()

func run():
	var arena := Arena.new()
	arena.training_world = true
	root.add_child(arena)
	var pilot := Pilot.new()
	root.add_child(pilot)
	await physics_frame
	var command := [0.,0.,Vector2.UP,0]
	for height in [.903,500.]:
		pilot.spawn = Vector3(0,height,72)
		for batch in 4:
			var start := Time.get_ticks_usec()
			for repeat in REPEATS:
				pilot.reset()
				for tick in STEPS:
					pilot.step(command)
			var elapsed := Time.get_ticks_usec()-start
			if batch:
				print("MOTION ",height," ",batch," ",STEPS*REPEATS," ",elapsed," ",pilot.position)
	pilot.free()
	arena.free()
	quit()
