extends SceneTree

const Pilot = preload("res://pilot.gd")
var pilot := Pilot.new()
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL ", label, " velocity=", pilot.velocity)
		failures += 1

func start(speed: float):
	pilot.reset()
	pilot.position = Vector3(100, 160, 100)
	pilot.velocity = Vector3.FORWARD * speed

func glide(ticks: int, yaw := 0., pitch := 0., move := Vector2.ZERO, flags := 0):
	for tick in ticks:
		pilot.step([yaw, pitch, move, Pilot.WING | flags])

func turn_back() -> bool:
	for opening in [true, false]:
		start(36.)
		if not opening: glide(12)
		var height := pilot.position.y
		glide(1, PI)
		check(pilot.alignment() < .01, "facing back loses alignment")
		check(pilot.velocity.z < -30., "turning leaves momentum intact at first")
		glide(44, PI, 0., Vector2.DOWN if opening else Vector2.ZERO)
		check(pilot.deployed and pilot.position.y < height - 6., "open wings lose lift in reverse")
		check(absf(pilot.velocity.z) < 4. and pilot.velocity.y < -14., "reverse drift gives way to a fall")
		glide(45, PI, -.8)
		check(pilot.velocity.z > 12. and pilot.velocity.y < -10., "dive builds speed along the new heading")
		glide(90, PI)
		check(pilot.velocity.z > 20. and absf(pilot.velocity.y) < 5., "level out after the dive")
	return true

func climb() -> bool:
	start(36.)
	glide(12)
	var height := pilot.position.y
	glide(36, 0., 1.2, Vector2.UP)
	check(pilot.position.y > height + 3. and pilot.velocity.y > 5., "pulling up converts speed into height")
	check(pilot.velocity.length() < 30., "the climb spends speed")
	glide(120, 0., 1.2, Vector2.UP)
	check(pilot.velocity.y < -18. and absf(pilot.velocity.z) < 4., "holding the climb stalls even with forward held")
	var fall := pilot.velocity.y
	glide(30, 0., 1.2, Vector2.UP)
	check(pilot.velocity.y < fall, "falling faster cannot restore lift while pointing up")
	glide(45, 0., -.9)
	check(pilot.velocity.z < -12., "pitching down recovers forward control")
	return true

func _initialize():
	await physics_frame
	root.add_child(pilot)
	pilot.channels = []
	start(36.)
	glide(60)
	check(pilot.velocity.z < -33. and absf(pilot.velocity.y) < 2., "level glide carries forward speed")
	glide(60, PI/2.)
	check(pilot.velocity.x < -20. and absf(pilot.velocity.y) < 6., "a right-angle turn keeps steering")
	start(0.)
	pilot.velocity = Vector3.DOWN * 25.
	glide(120)
	check(pilot.velocity.z < -20. and pilot.velocity.y > -10., "level wings can recover from a vertical fall")
	start(36.)
	glide(60, 0., 0., Vector2.ZERO, Pilot.BRAKE)
	check(pilot.velocity.z > -12. and pilot.velocity.z < 0., "air brake slows a forward glide")
	check(turn_back(), "turn checks completed")
	check(climb(), "climb checks completed")
	pilot.free()
	print("GLIDE COMPLETE ", checks, " checks, ", failures, " failures")
	quit(int(failures > 0))
