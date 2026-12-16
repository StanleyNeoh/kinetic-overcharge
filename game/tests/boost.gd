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
		test_impulse(blast, -18.0 if blast == Pilot.REAR else 18.0)
		test_bonus(blast, -24.3 if blast == Pilot.REAR else 24.3)
		test_stack(blast)
	test_surface()
	test_launch()
	check(return_flick(true) > return_flick(false), "retract and return retains more momentum")
	test_health()
	test_limits()
	test_cruise()
	test_glide_energy()
	var cruise := quarter_turn(96, false)
	var fast := quarter_turn(180, false)
	var braking := quarter_turn(180, true)
	check(fast > cruise * 1.25 and braking < fast, "boosted turns take longer and braking tightens the arc")
	var basic := flight(false)
	var stacked := flight(true)
	check(stacked > basic, "extra boosts gain distance")
	print("BOOST failures=", failures)
	quit(1 if failures else 0)

func test_launch():
	p.is_operator = true
	var fire := 0
	for mode in [[Pilot.BOOST | Pilot.FORWARD,9.6], [Pilot.BOOST | Pilot.REAR,9.6], [fire,16.8]]:
		p.reset()
		p.position.y = 0.902
		p.ground = true
		var start := p.position.y
		if mode[0] == fire: Pilot.Utility.launch(p,p.position+Vector3.UP*.6,Vector3.DOWN)
		p.step([0.0, PI/2 if mode[0] & Pilot.REAR else -PI/2, Vector2.ZERO, mode[0]])
		for tick in 90:
			if p.velocity.y <= 0: break
			p.step([0.0, 0.0, Vector2.ZERO, 0])
		print("Launch ", mode[0], " rise=", p.position.y-start)
		check(absf(p.position.y-start-mode[1]) < 0.3,"launch height")

	p.reset()
	p.position.y = 0.902
	p.ground = true
	var deaths := p.deaths
	p.step([0.0, -1.56, Vector2.ZERO, Pilot.JUMP | Pilot.BOOST | Pilot.FORWARD])
	check(p.velocity.y > 23 and p.hp == 84 and p.pulse_origin.y > 0 and p.pulse_origin.y < 0.05, "jump off floor blast")
	p.step([0.0, 0.0, Vector2.RIGHT, 0])
	check(p.velocity.x > 0 and p.velocity.y > 22, "air steering after launch")
	var airborne := p.snapshot()
	p.reset()
	p.restore(airborne)
	for tick in 480:
		p.step([0.0, 0.0, Vector2.ZERO, 0])
		if p.ground or p.deaths != deaths: break
	check(p.ground and p.deaths == deaths and p.hp == 100, "single boost jump returns safely")
	p.velocity.y = -55
	p.step([0.0, 0.0, Vector2.ZERO, 0])
	check(p.deaths == deaths and p.hp == 100, "repeated falls deal no damage")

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
	for hp in [100, 2, 0]:
		p.reset()
		p.position.x = 0.5
		p.hp = hp
		p.velocity = Vector3.LEFT * 300
		p.resolve_motion(Vector3.ZERO, 0)
		check(p.hp == (92 if hp == 100 else 1 if hp else 0), "wall impact bounded at %d HP" % hp)
	p.reset()
	p.position.x = 0.41
	p.step([PI / 2, 0.0, Vector2.ZERO, Pilot.BOOST | Pilot.FORWARD])
	check(p.pulse_origin.x > 0 and p.pulse_origin.x < 0.05 and p.velocity.x > 15, "wall blast visible on near side")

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
	check(is_equal_approx(p.velocity.z, 2 * initial) and p.hp == 68, "consecutive presses stack at 16 HP each")

func test_health():
	var boost := [0.0, 0.0, Vector2.ZERO, Pilot.BOOST]
	var coast := [0.0, 0.0, Vector2.ZERO, 0]
	p.safe = true
	p.reset()
	p.step(boost)
	for tick in 22: p.step(coast)
	p.step(boost)
	for tick in 32: p.step(coast)
	check(p.hp == 68, "boost in practice restarts the 0.55 second healing delay")
	for tick in 80: p.step(coast)
	check(p.hp == 100, "health recovers after coasting")
	for hp in [16, 5]:
		p.hp = hp
		var deaths := p.deaths
		p.step(boost)
		check(p.deaths == deaths + 1 and p.step_event == "death", "fatal boost at %d HP" % hp)
		check(p.hp == 100 and p.position == p.spawn and p.velocity.is_zero_approx(), "normal respawn")
	p.safe = false

func flight(stacked: bool) -> float:
	p.reset()
	var peak := 0.0
	for tick in 300:
		var flags := Pilot.LOCK
		var yaw := 0.0
		var pitch := 0.035
		if tick == 0:
			flags |= Pilot.WING
		if tick % (60 if stacked else 90) == 0:
			flags |= Pilot.BOOST
			if stacked:
				yaw = PI
				pitch = -pitch
				flags |= Pilot.FORWARD
		p.step([yaw, pitch, Vector2.ZERO, flags])
		peak = maxf(peak, p.velocity.length())
	var distance := p.spawn.z - p.position.z
	print("flight stacked=", stacked, " distance=", distance, " altitude=", p.position.y, " peak=", peak)
	check(p.deployed and p.position.y >= p.spawn.y and distance > 125, "sustain altitude with repeated boosts")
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
	var energy := flight_energy()
	for tick in 15:
		p.step([0.0, 0.0, Vector2.ZERO, 0])
	print("return retract=", retract, " horizontal=", before, " after 250ms=", -p.velocity.z)
	check(p.deployed and flight_energy() < energy, "drag after deployment even when descending")
	return -p.velocity.z

func test_limits():
	var gains: Array[float] = []
	for speed in [162, 175, 179, 399]:
		p.reset()
		p.velocity = Vector3.FORWARD * speed
		p.step([0.0, 0.0, Vector2.ZERO, Pilot.BOOST])
		gains.append(-p.velocity.z - speed)
		check(p.velocity.length() <= 400, "absolute speed limit")
	print("rear boost gains at 162, 175, 179, 399 m/s ", gains)
	check(is_equal_approx(gains[0], 18) and gains[0] > gains[1] and gains[1] > gains[2], "soft ceiling")

func test_cruise():
	for lock in [0, Pilot.LOCK]:
		for speed in [40, 120]:
			p.reset()
			p.velocity = Vector3.FORWARD * speed
			for tick in 120:
				p.step([0.0, 0.0, Vector2.UP, lock | (Pilot.WING if tick == 0 else 0)])
			print("Coast lock=", lock, " from ", speed, " after 2s=", p.velocity.length())
			check(p.velocity.length() < speed and p.velocity.length() > speed*0.8, "glide coasts with W")
			for tick in 30: p.step([0.0, 0.0, Vector2.UP, Pilot.BRAKE | lock])
			check(p.velocity.length() < speed*0.6, "braking slows glide")
	p.reset()
	p.velocity = Vector3.DOWN * 20
	for tick in 30:
		p.step([0.0, -PI/2, Vector2.UP, Pilot.LOCK | (Pilot.WING if tick == 0 else 0)])
	print("Dive ",p.velocity)
	check(p.velocity.y < -33, "gravity accelerates a dive")

func flight_energy() -> float:
	return 0.5 * p.velocity.length_squared() + Pilot.GRAVITY * (p.position.y - p.spawn.y)

func test_glide_energy():
	for degrees in [-30, -5, 5, 30]:
		var pitch := deg_to_rad(degrees)
		p.reset()
		p.velocity = Vector3.FORWARD.rotated(Vector3.RIGHT, pitch) * 40
		for tick in 30:
			p.step([0.0, pitch, Vector2.UP, Pilot.LOCK | (Pilot.WING if tick == 0 else 0)])
		var rise := p.position.y - p.spawn.y
		var gain := p.velocity.length() - 40
		print("Glide pitch=", degrees, " rise=", rise, " speed change=", gain)
		check(rise * degrees > 0 and gain * signf(degrees) < -0.5, "trade height for speed at %d degrees" % degrees)

	# While changing pitch the view can point uphill during a descent, or vice versa.
	for input in [Vector2.ZERO, Vector2.UP, Vector2.RIGHT]:
		p.reset()
		p.position.y = 200
		p.velocity = Vector3.FORWARD * 45
		var dissipates := true
		var climbs := 0
		var descents := 0
		for tick in 240:
			var pitch := -0.45 if tick % 120 < 60 else 0.55
			var before := flight_energy()
			p.step([0.0, pitch, input, Pilot.LOCK | (Pilot.WING if tick == 0 else 0)])
			if flight_energy() > before + 0.01: dissipates = false
			if p.velocity.y > 1: climbs += 1
			if p.velocity.y < -1: descents += 1
		check(dissipates and climbs > 30 and descents > 30, "unpowered dive and pull-up cycles with " + str(input))

	for boosted in [false, true]:
		p.reset()
		p.velocity = Vector3.FORWARD * 8
		for tick in 30:
			var flags := Pilot.LOCK
			if tick == 0:
				flags |= Pilot.WING
				if boosted: flags |= Pilot.BOOST
			p.step([0.0, 0.4, Vector2.UP, flags])
		print("Slow pull-up boosted=", boosted, " rise=", p.position.y - p.spawn.y, " velocity=", p.velocity)
		if boosted:
			check(p.position.y > p.spawn.y + 1 and p.velocity.y > 0, "blast supplies a climb")
			for tick in 150: p.step([0.0, 0.4, Vector2.UP, Pilot.LOCK])
			check(p.velocity.y < 0, "climb stalls once blast speed runs out")
		else:
			check(p.position.y < p.spawn.y and p.velocity.y < 0, "holding forward cannot sustain a stalled climb")
			var slow := p.velocity.length()
			for tick in 30: p.step([0.0, -0.6, Vector2.UP, Pilot.LOCK])
			check(p.velocity.length() > slow + 5, "diving recovers speed after a stall")
