extends SceneTree

const Pilot = preload("res://pilot.gd")
var p := Pilot.new()
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ", title)
		failures += 1

func _initialize():
	await physics_frame
	root.add_child(p)
	p.spawn = Vector3(0, 60, 100)
	var wall := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = Vector3(1, 20, 20)
	wall.add_child(hit)
	wall.position = Vector3(-0.5, 60, 100)
	root.add_child(wall)
	var floor_body := StaticBody3D.new()
	var floor_hit := CollisionShape3D.new()
	floor_hit.shape = BoxShape3D.new()
	floor_hit.shape.size = Vector3(40, 1, 40)
	floor_body.add_child(floor_hit)
	floor_body.position = Vector3(10, -0.5, 100)
	root.add_child(floor_body)
	p.spawn.x = 10
	await physics_frame
	for blast in [Pilot.REAR, Pilot.FORWARD]:
		test_impulse(blast, -36.0 if blast == Pilot.REAR else 50.0)
		test_bonus(blast, -48.6 if blast == Pilot.REAR else 67.5)
		test_stack(blast)
	test_surface()
	test_launch()
	check(return_flick(true) > return_flick(false), "retract and return retains more momentum")
	test_health()
	test_limits()
	test_cruise()
	var cruise := quarter_turn(96, false)
	var fast := quarter_turn(180, false)
	var braking := quarter_turn(180, true)
	check(fast > cruise * 1.25 and braking < fast, "boosted turns take longer and braking tightens the arc")
	var basic := flight(false)
	var expert := flight(true)
	check(expert > basic, "expert gains distance")
	print("BOOST failures=", failures)
	quit(1 if failures else 0)

func test_launch():
	p.reset()
	p.position.y = 0.902
	p.ground = true
	var deaths := p.deaths
	p.step([0.0, -1.56, Vector2.ZERO, Pilot.JUMP | Pilot.BOOST | Pilot.FORWARD])
	check(p.velocity.y > 54 and p.hp == 90 and p.pulse_origin.y > 0 and p.pulse_origin.y < 0.05, "jump off floor blast")
	p.step([0.0, 0.0, Vector2.RIGHT, 0])
	check(p.velocity.x > 0 and p.velocity.y > 53, "air steering after launch")
	var airborne := p.snapshot()
	p.reset()
	p.restore(airborne)
	for tick in 480:
		p.step([0.0, 0.0, Vector2.ZERO, 0])
		if p.ground or p.deaths != deaths: break
	check(p.ground and p.deaths == deaths and p.hp == 100, "single boost jump returns safely")
	p.velocity.y = -55
	p.step([0.0, 0.0, Vector2.ZERO, 0])
	check(p.deaths == deaths + 1, "landing protection ends on touchdown")

func quarter_turn(speed: float, brake: bool) -> int:
	p.reset()
	p.velocity = Vector3.FORWARD * speed
	p.axis = Vector3.FORWARD
	p.deployed = true
	for tick in 300:
		# Sweep the view to the right while keeping the nearer wing direction.
		var yaw := maxf(-PI/2, atan2(-p.velocity.x,-p.velocity.z) - PI/3)
		p.step([yaw, 0.0, Vector2.ZERO, Pilot.LOCK | (Pilot.BRAKE if brake else 0)])
		if p.velocity.x > 0 and absf(p.velocity.z) < p.velocity.x * tan(deg_to_rad(5)):
			print("Turn speed=", speed, " brake=", brake, " seconds=", (tick+1)*Pilot.DT,
				" depth=", p.spawn.z-p.position.z, " final=", p.velocity.length())
			check(p.velocity.length() < speed * 0.9, "tight turns bleed speed")
			return tick+1
	check(false, "complete a quarter turn")
	return 0

func test_surface():
	p.reset()
	p.position.x = 0.41
	p.step([PI / 2, 0.0, Vector2.ZERO, Pilot.BOOST | Pilot.FORWARD])
	check(p.pulse_origin.x > 0 and p.pulse_origin.x < 0.05 and p.velocity.x > 46, "wall blast visible on near side")

func test_impulse(blast: int, expected: float):
	for deployed in [false, true]:
		p.reset()
		p.step([0.0, 0.0, Vector2.ZERO, Pilot.BOOST | blast | (Pilot.WING if deployed else 0)])
		check(is_equal_approx(p.velocity.z, expected), "impulse %s deployed=%s actual=%s" % [expected, deployed, p.velocity.z])

func test_bonus(blast: int, boosted: float):
	# The pulse is 1 m behind the impulse. Aim diagonally along the wall
	# so a ray along the blast misses terrain within the bonus radius.
	for distance in [0.99, 1.01]:
		p.reset()
		p.position.x = distance + 0.5
		var yaw := -PI / 6 if blast == Pilot.REAR else PI / 6
		p.step([yaw, 0.0, Vector2.ZERO, Pilot.BOOST | blast])
		var impulse := p.velocity.z / cos(yaw)
		var expected := boosted if distance < 1 else boosted / 1.35
		check(is_equal_approx(impulse, expected), "pulse %s m actual=%s" % [distance, impulse])

func test_stack(blast: int):
	p.reset()
	p.step([0.0, 0.0, Vector2.ZERO, Pilot.BOOST | blast])
	var initial := p.velocity.z
	p.step([0.0, 0.0, Vector2.ZERO, Pilot.BOOST | blast])
	check(is_equal_approx(p.velocity.z, 2 * initial) and p.hp == 80, "consecutive presses stack at 10 HP each")

func test_health():
	var boost := [0.0, 0.0, Vector2.ZERO, Pilot.BOOST]
	var coast := [0.0, 0.0, Vector2.ZERO, 0]
	p.safe = true
	p.reset()
	p.step(boost)
	for tick in 120: p.step(coast)
	p.step(boost)
	for tick in 179: p.step(coast)
	check(p.hp == 80, "boost in practice restarts the three second healing delay")
	for tick in 55: p.step(coast)
	check(p.hp == 100, "health recovers after coasting")
	for hp in [10, 5]:
		p.hp = hp
		var deaths := p.deaths
		p.step(boost)
		check(p.deaths == deaths + 1 and p.step_event == "death", "fatal boost at %d HP" % hp)
		check(p.hp == 100 and p.position == p.spawn and p.velocity.is_zero_approx(), "normal respawn")
	p.safe = false

func flight(expert: bool) -> float:
	p.reset()
	var peak := 0.0
	for tick in 300:
		var flags := Pilot.LOCK
		var yaw := 0.0
		var pitch := 0.05
		if tick == 0:
			flags |= Pilot.WING
		if tick % 90 == 0:
			flags |= Pilot.BOOST
			if expert:
				yaw = PI
				pitch = -pitch
				flags |= Pilot.FORWARD
		p.step([yaw, pitch, Vector2.ZERO, flags])
		peak = maxf(peak, p.velocity.length())
	var distance := p.spawn.z - p.position.z
	print("flight expert=", expert, " distance=", distance, " altitude=", p.position.y, " peak=", peak)
	check(p.deployed and p.position.y >= p.spawn.y and distance > 140, "sustain altitude with repeated boosts")
	check(peak <= 400, "peak speed")
	return distance

func return_flick(retract: bool) -> float:
	p.reset()
	p.velocity = Vector3.FORWARD * 25
	p.deployed = true
	p.axis = Vector3.FORWARD
	var toggle := Pilot.WING if retract else 0
	p.step([PI, 0.0, Vector2.ZERO, Pilot.BOOST | Pilot.FORWARD | toggle])
	for tick in 9:
		p.step([0.0, 0.0, Vector2.ZERO, 0])
	p.step([0.0, 0.0, Vector2.ZERO, toggle])
	var before := -p.velocity.z
	for tick in 15:
		p.step([0.0, 0.0, Vector2.ZERO, 0])
	print("return retract=", retract, " horizontal=", before, " after 250ms=", -p.velocity.z)
	check(p.deployed and -p.velocity.z < before, "drag after deployment")
	return -p.velocity.z

func test_limits():
	var gains: Array[float] = []
	for speed in [144, 155, 179, 399]:
		p.reset()
		p.velocity = Vector3.FORWARD * speed
		p.step([0.0, 0.0, Vector2.ZERO, Pilot.BOOST])
		gains.append(-p.velocity.z - speed)
		check(p.velocity.length() <= 400, "absolute speed limit")
	print("rear boost gains at 144, 155, 179, 399 m/s ", gains)
	check(is_equal_approx(gains[0], 36) and gains[0] > gains[1] and gains[1] > gains[2], "soft ceiling")

func test_cruise():
	for lock in [0, Pilot.LOCK]:
		p.reset()
		p.velocity = Vector3.FORWARD * 14
		var reached := 0
		for tick in 180:
			p.step([0.0, 0.0, Vector2.UP, lock | (Pilot.WING if tick == 0 else 0)])
			if reached == 0 and -p.velocity.z >= 95: reached = tick + 1
		print("Cruise lock=", lock, " from 14 to 95 seconds=", reached*Pilot.DT, " speed=", p.velocity.length())
		check(reached > 0 and reached <= 100 and -p.velocity.z >= 95 and p.hp == 100, "fast sustained glide")
		for tick in 30: p.step([0.0, 0.0, Vector2.UP, Pilot.BRAKE | lock])
		check(p.velocity.length() < 55, "braking overrides acceleration")
	p.velocity = Vector3.FORWARD * 220
	for tick in 6: p.step([0.0, 0.0, Vector2.UP, Pilot.BOOST])
	print("Stacked peak=", p.velocity.length())
	check(p.velocity.length() > 390 and p.velocity.length() <= 400, "stacking reaches cap")
	p.reset()
	p.velocity = Vector3.UP * 60
	for tick in 960:
		p.step([0.0, 1.55, Vector2.UP, Pilot.LOCK | (Pilot.WING if tick == 0 else 0)])
	print("Climb altitude after 16 s=", p.position.y)
	check(p.position.y > 1500 and p.velocity.y > 94, "sustain steep ascent to upper arena")
