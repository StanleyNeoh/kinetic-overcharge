extends SceneTree

const Pilot = preload("res://pilot.gd")
const FIRE := 1<<24 # Test-only request to spawn an Operator projectile.
const HOOK := Pilot.UTILITY
const MIN_LENGTH := Pilot.Utility.MIN_LENGTH
var p := Pilot.new()
var target := Pilot.new()
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ", title)
		failures += 1

func tick(flags := 0, pitch := 0.0):
	if flags & FIRE:
		Pilot.Utility.launch(p,p.position+Vector3.UP*.6,Vector3.FORWARD.rotated(Vector3.RIGHT,pitch))
	p.step([0.0, pitch, Vector2.ZERO, flags & ~FIRE])

func slab(pos: Vector3, size: Vector3):
	var body := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = size
	body.add_child(hit)
	body.position = pos
	root.add_child(body)

func _initialize():
	await physics_frame
	root.add_child(p)
	root.add_child(target)
	slab(Vector3(0, -0.05, 100), Vector3(40, 0.1, 40))
	slab(Vector3(0, 30, 88), Vector3(40, 20, 0.05))
	await physics_frame
	p.spawn = Vector3(0, 30, 100)
	p.is_operator = true
	p.tool_id = 1
	target.tool_id = 2
	test_pulses()
	test_remote()
	test_hook()
	test_players()
	test_tension()
	test_winch()
	print("UTILITY failures=", failures)
	quit(1 if failures else 0)

func test_remote():
	p.reset()
	Pilot.Utility.launch(p,p.position,Vector3.RIGHT)
	Pilot.Utility.launch(p,p.position,Vector3.FORWARD)
	p.rocket_ticks[1] = 2
	tick(Pilot.GUIDE)
	var saved := p.snapshot()
	check(p.remote_index == 1,"remote selects newest rocket")
	tick(Pilot.GUIDE)
	check(not p.controlling_rocket() and p.rockets.size() == 1,"expire releases camera")
	tick(Pilot.GUIDE)
	check(not p.controlling_rocket() and p.rockets[0][1].normalized() == Vector3.RIGHT,"held input never transfers to older rocket")
	p.restore(saved)
	check(p.controlling_rocket() and p.remote_index == 1,"snapshot restores selected rocket")
	tick()
	check(not p.controlling_rocket(),"release restores pilot")

func test_pulses():
	p.reset()
	p.position.y = 0.91
	tick(FIRE, -PI / 2)
	check(p.hp == 100 and p.velocity.y > 21, "floor impulse")
	tick(0,0)
	check(p.tool_cue.is_empty(),"no repeat on idle")
	p.reset()
	p.position.y = 0.91
	tick(FIRE | Pilot.BOOST, -PI / 2)
	check(p.hp == 90 and is_equal_approx(p.velocity.y,13.5), "launch plus boost")
	p.reset()
	p.position.y = 3.35
	p.velocity.y = -120
	tick(FIRE, -PI / 2)
	tick(FIRE, -PI / 2)
	check(p.tool_blasts.size() == 2 and p.ground and p.hp == 100, "two pulses land on the same tick")
	p.reset()
	for i in 5:
		tick(FIRE)
	var state := p.snapshot()
	tick(FIRE)
	check(p.tool_blasts.size() == 1,"swept thin wall")
	var after := p.snapshot()
	p.restore(state)
	tick(FIRE)
	check(after == p.snapshot(), "independent replay")
	check(var_to_bytes(p.snapshot()).size() < 950,"bounded network state")
	p.disabled = true
	tick()
	check(p.tool_blasts.is_empty(), "no stale pulse events")
	p.disabled = false
	p.reset()
	p.apply_tool_blast(p.position - Vector3.UP * 7.0)
	check(is_equal_approx(p.velocity.y,16.0) and p.hp == 100, "distance falloff")

func test_hook():
	p.reset()
	tick(HOOK | Pilot.USE_TOOL)
	check(p.hook_flying and not p.tethered, "hook travels")
	var before := p.position
	tick(HOOK)
	check(p.tethered and is_equal_approx(before.distance_to(p.anchor), p.rope_length), "length at impact")
	var length := p.rope_length
	p.velocity = Vector3.RIGHT * 50
	for i in 4:
		tick()
	check(p.tethered and p.rope_length == length and p.velocity.z < -5, "switch keeps swing")
	tick(HOOK | Pilot.REEL)
	check(p.rope_length < length, "shorten")
	length = p.rope_length
	tick(HOOK)
	check(p.rope_length == length, "reel pauses")
	p.safe = true
	for i in 25:
		tick(HOOK | Pilot.REEL)
	check(p.rope_length > MIN_LENGTH, "tight fast arc slows the winch")
	for i in 65:
		tick(HOOK | Pilot.REEL)
	check(p.rope_length == MIN_LENGTH, "resume to minimum")
	tick(HOOK | Pilot.RELEASE_TOOL)
	check(not p.tethered, "release")
	p.safe = false
	p.reset()
	p.position.z = 90
	tick(HOOK | Pilot.USE_TOOL | Pilot.REEL)
	tick(HOOK | Pilot.REEL)
	check(p.tethered and p.rope_length == MIN_LENGTH, "nearby wall leaves slack")
	check(p.reel_speed == 0 and p.velocity.z == 0, "no kick on close attachment")
	p.reset()
	tick(HOOK | Pilot.USE_TOOL)
	tick()
	check(p.tethered, "holstered hook still arrives")
	tick(HOOK | Pilot.USE_TOOL)
	check(not p.tethered, "click detaches after holstering")

func test_players():
	p.tool_targets = [target]
	for reason in ["death", "disconnect", "blocked"]:
		p.reset()
		target.reset()
		target.position = p.position + Vector3.FORWARD * 6
		tick(HOOK | Pilot.USE_TOOL)
		tick(HOOK)
		check(p.tethered and p.anchor_id == 2, "player attachment")
		p.velocity = Vector3.ZERO
		target.velocity = Vector3.FORWARD * 20
		tick(HOOK)
		check(p.velocity.z < -9 and target.velocity.z > -11, "moving line shares tension")
		target.position += target.velocity * Pilot.DT + Vector3.RIGHT * 0.5
		tick(HOOK | Pilot.REEL)
		check(p.anchor == target.position and target.velocity.x < 0, "follow and pull")
		match reason:
			"death": target.deaths += 1
			"disconnect": p.tool_targets.clear()
			"blocked": target.position.z = 80
		tick()
		check(not p.tethered, "release on " + reason)
		p.tool_targets = [target]
	p.reset()
	target.reset()
	target.position = p.position + Vector3.FORWARD * 3
	tick(FIRE)
	tick()
	check(p.tool_blasts.size() == 1 and target.velocity.is_zero_approx(), "report contact to host")

func attach():
	p.reset()
	target.reset()
	target.position = p.position + Vector3.RIGHT * 12
	p.tethered = true
	p.anchor_id = target.tool_id
	p.anchor_deaths = target.deaths
	p.anchor = target.position
	p.rope_length = 12

func pull(owner_axis: Vector3, target_axis: Vector3) -> Vector2:
	attach()
	p.deployed = owner_axis != Vector3.ZERO
	target.deployed = target_axis != Vector3.ZERO
	p.axis = owner_axis
	target.axis = target_axis
	Pilot.Utility.swing(p, true)
	return Vector2(p.velocity.x, -target.velocity.x)

func test_tension():
	# Isolate a terrain swing from gravity, locomotion and collisions.
	p.reset()
	p.anchor = p.position + Vector3.RIGHT * 12
	p.rope_length = 12
	p.velocity = Vector3.BACK * 40
	for i in 60:
		Pilot.Utility.swing(p, false)
		p.position += p.velocity * Pilot.DT
	check(absf(p.velocity.length() - 40) < 0.2, "swing retains momentum")
	check(absf(p.position.distance_to(p.anchor) - 12) < 0.02, "tight terrain swing")
	var folded := pull(Vector3.ZERO, Vector3.ZERO)
	check(folded.x > 1.5 and folded.x == folded.y, "equal folded pull")
	check(pull(Vector3.RIGHT, Vector3.LEFT) == folded, "parallel and antiparallel")
	var resisted := pull(Vector3.ZERO, Vector3.UP)
	check(resisted.y < folded.y * 0.5 and resisted.x > folded.x, "target resists broadside")
	check(pull(Vector3.UP, Vector3.ZERO).is_equal_approx(Vector2(resisted.y, resisted.x)),
		"owner resists independently")
	var diagonal := pull(Vector3.ZERO, Vector3(1,1,0).normalized())
	check(diagonal.y > resisted.y and diagonal.y < folded.y, "continuous wing resistance")
	attach()
	p.rope_length += 2
	p.velocity = Vector3.BACK * 12
	target.velocity = Vector3.FORWARD * 12
	Pilot.Utility.swing(p, true)
	check(p.velocity.z == 12 and target.velocity.z == -12 and p.velocity.x == 0, "slack")
	attach()
	var speed := 0.0
	for i in 60:
		var bodies := [target, p] if i % 2 else [p, target]
		for body in bodies:
			body.defer_motion = true
			body.step([0.0, 0.0, Vector2.ZERO, HOOK | Pilot.REEL if body == p else 0])
		for body in bodies: body.solve_tether()
		for body in bodies: body.finish_motion()
		var gap := target.position.x - p.position.x
		var closing := p.velocity.x - target.velocity.x
		check(absf(closing - speed) < 7.5, "smooth reel acceleration and braking")
		check(gap >= MIN_LENGTH - 0.01 and absf(gap - p.rope_length) < 0.03, "small stretch and no overshoot")
		check(absf(target.velocity.x + p.velocity.x) < 0.001, "symmetric moving pair")
		speed = closing
	check(p.rope_length == MIN_LENGTH and absf(speed) < 0.1, "rest at minimum")
	attach()
	tick(HOOK | Pilot.REEL)
	var snapshot := p.snapshot()
	var other := target.snapshot()
	p.tool_id = 0
	p.tool_targets.clear()
	tick(HOOK | Pilot.REEL)
	var predicted := p.snapshot()
	p.restore(snapshot)
	tick(HOOK | Pilot.REEL)
	check(p.snapshot() == predicted and other == target.snapshot(), "replay only moves local pilot")

func test_winch():
	p.reset()
	p.rope_length = 32.0
	p.anchor = p.position + Vector3.RIGHT * p.rope_length
	p.tethered = true
	var previous := 0.0
	for frame in 120:
		Pilot.Utility.swing(p, true)
		p.position += p.velocity * Pilot.DT
		if frame == 6:
			check(is_equal_approx(p.velocity.x, Pilot.Utility.REEL_SPEED), "full pull on long line")
		if p.rope_length < 20.0:
			check(p.velocity.x <= previous + 0.001, "straight pull eases continuously")
		previous = p.velocity.x
	check(p.rope_length == MIN_LENGTH and absf(previous) < 0.1, "straight reel stops")
	check(absf(p.position.distance_to(p.anchor) - MIN_LENGTH) < 0.03, "straight reel holds distance")

	# Same approach, different anchor offset and entry speed.
	for speed in [50.,120.,180.]:
		for radius in [12.,36.,72.]:
			p.reset()
			p.position = Vector3(0,100,0)
			p.anchor = p.position+Vector3.RIGHT*radius
			p.anchor_mobility = 0.
			p.anchor_velocity = Vector3.ZERO
			p.rope_length = radius
			p.tethered = true
			p.velocity = Vector3.FORWARD*speed
			var peak := 0.
			var boosts := 0
			for frame in 300:
				if p.rope_length <= MIN_LENGTH or not p.tethered: break
				var flags := HOOK | Pilot.REEL
				if speed == 180. and radius == 72. and p.rope_length < 24. and boosts < 6:
					flags |= Pilot.BOOST | Pilot.REAR
					boosts += 1
				var v := p.velocity.normalized()
				p.step([atan2(-v.x,-v.z),asin(v.y),Vector2.ZERO,flags])
				peak = maxf(peak,p.velocity.length())
			if speed == 180. and radius == 72.:
				check(peak > 370. and p.velocity.length() < peak*.8,"timed release beats holding the winch")
			print("SWING ",speed," radius=",radius," peak=",peak," end=",p.velocity.length())
			check(peak <= Pilot.MAX_SPEED,"existing global limit")
