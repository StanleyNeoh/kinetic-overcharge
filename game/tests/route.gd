extends SceneTree

const Pilot = preload("res://pilot.gd")
const Arena = preload("res://arena.gd")

# Cross the first gate's Z plane from the practice spawn.
func run_route(p: Pilot) -> Dictionary:
	for tick in 180:
		var flags := 0
		if tick == 20: flags = Pilot.PRESS | Pilot.JUMP
		if tick == 21: flags = Pilot.BOOST
		if tick == 32: flags = Pilot.WING
		p.step([0.0, 0.0, Vector2.UP, flags])
		if p.position.z <= Arena.GATES[0].z:
			return {"seconds": (tick + 1) * Pilot.DT, "speed": p.velocity.length(), "endpoint": p.position}
	return {}

func _initialize():
	await physics_frame
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	await physics_frame
	var p: Pilot = session.pilot
	var initial := p.snapshot()
	var first := run_route(p)
	p.restore(initial)
	var second := run_route(p)
	if first.is_empty() or second.is_empty():
		printerr("Route timed out")
		quit(1)
		return
	var expected := "quick" if "--tuning=quick" in OS.get_cmdline_user_args() else "baseline"
	p.restore(initial)
	p.position = Vector3(0, 60, 0)
	p.step([0.0, 0.0, Vector2.ZERO, Pilot.BOOST])
	var ok: bool = (
		p.tuning == expected
		and is_equal_approx(-p.velocity.z, 20.25 if expected == "quick" else 18.0)
		and absf(first.seconds - second.seconds) <= Pilot.DT
		and absf(first.speed - second.speed) <= 0.01
		and first.endpoint.distance_to(second.endpoint) <= 0.01
		and first.speed > 0
	)
	print("ROUTE ", p.tuning, " settings=", Pilot.TUNING[p.tuning], " build=", OS.get_environment("KO_BUILD"),
		" ", first, " ", second, " pass=", ok)
	quit(0 if ok else 1)
