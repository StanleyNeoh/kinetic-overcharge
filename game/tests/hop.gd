extends SceneTree

const Pilot = preload("res://pilot.gd")
var p := Pilot.new()
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ", title)
		failures += 1

func strafe(side: float, turn: float, speed := 40.0) -> Vector3:
	p.reset()
	p.position.y = 100
	p.velocity = Vector3.FORWARD * speed
	for tick in 48:
		p.step([-side * turn * tick * Pilot.DT, 0.0, Vector2(side, 0), 0])
	return p.velocity.slide(Vector3.UP)

func _initialize():
	await physics_frame
	p.spawn = Vector3(100, 0.92, 100)
	root.add_child(p)
	var platform := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = Vector3(40, 1, 400)
	platform.position = Vector3(100, -0.5, 100)
	platform.add_child(hit)
	root.add_child(platform)
	await physics_frame
	var fixed := strafe(1, 0)
	var right := strafe(1, 0.4)
	var left := strafe(-1, 0.4)
	check(fixed.is_equal_approx(Vector3(8, 0, -40)), "fixed strafe caps only lateral speed")
	check(right.length() > fixed.length() + 1 and right.x > fixed.x, "turn with strafe for extra speed")
	check(left.is_equal_approx(Vector3(-right.x, 0, right.z)), "mirrored left turn")
	check(strafe(1, 0.4, 100).angle_to(Vector3.FORWARD) < right.angle_to(Vector3.FORWARD), "heavy fast turn")
	for move in [Vector2.UP, Vector2.DOWN]:
		p.reset()
		p.position.y = 100
		p.velocity.z = move.y * 40
		for tick in 60: p.step([0.0, 0.0, move, 0])
		check(absf(p.velocity.z) == 40, "no straight speed farming")

	p.reset()
	p.velocity = Vector3(0, -2, -40)
	var hops := 0
	for tick in 120:
		var grounded := p.ground
		p.step([0.0, 0.0, Vector2.ZERO, Pilot.JUMP])
		if grounded and p.velocity.y > 0: hops += 1
	check(hops == 4 and is_equal_approx(p.velocity.z, -40), "hold chains four full speed hops")
	for tick in 40: p.step([0.0, 0.0, Vector2.ZERO, 0])
	check(p.ground and p.velocity.z > -40, "release lands and slows")
	p.reset()
	p.velocity = Vector3(0, -20, -40)
	p.step([0.0, 0.0, Vector2.ZERO, Pilot.PRESS])
	check(p.ground and p.hp == 100, "no fall damage")
	p.step([0.0, 0.0, Vector2.ZERO, 0])
	check(p.velocity.y > 0 and is_equal_approx(p.velocity.z, -8), "tap without hold takes off at normal pace")
	for mode in [[0,8], [Pilot.SPRINT,14]]:
		p.reset()
		for tick in 240:
			p.step([0.0,0.0,Vector2.UP,Pilot.JUMP | mode[0]])
		check(is_equal_approx(-p.velocity.z, mode[1]), "straight hops limited to pace")
	for hold in [0,Pilot.JUMP,Pilot.SLIDE]:
		p.reset()
		p.velocity = Vector3(0,-2,-40)
		p.step([0.0,0.0,Vector2.UP,hold | Pilot.BOOST])
		print("Boost landing flags=",hold," speed=",-p.velocity.z)
		check(p.ground and is_equal_approx(-p.velocity.z,56.2 if hold == Pilot.JUMP else 14.0 if hold == Pilot.SLIDE else 8.0),"landing grip")
	print("HOP failures=", failures)
	quit(1 if failures else 0)
