extends SceneTree

const Pilot = preload("res://pilot.gd")
const FIRE := Pilot.UTILITY | Pilot.USE_TOOL
const HOOK := Pilot.UTILITY | Pilot.HOOK
var p := Pilot.new()
var target := Pilot.new()
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ", title)
		failures += 1

func tick(flags := 0, pitch := 0.0):
	p.step([0.0, pitch, Vector2.ZERO, flags])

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
	p.tool_id = 1
	target.tool_id = 2
	test_pulses()
	test_hook()
	test_players()
	print("UTILITY failures=", failures)
	quit(1 if failures else 0)

func test_pulses():
	p.reset()
	p.position.y = 0.91
	tick(FIRE, -PI / 2)
	check(p.hp == 100 and p.velocity.y > 89 and p.landing_credit > 89, "floor impulse")
	p.reset()
	p.position.y = 0.91
	tick(FIRE | Pilot.SLIDE | Pilot.BOOST, -PI / 2)
	check(p.hp == 90 and p.velocity.y > 98 and p.velocity.y < 99, "crouch plus boost")
	p.reset()
	p.position.y = 3.35
	p.velocity.y = -120
	tick(FIRE, -PI / 2)
	tick(FIRE, -PI / 2)
	check(p.tool_blasts.size() == 2 and p.velocity.y > 49, "timed pulses stack on the same tick")
	p.reset()
	for i in 5:
		tick(FIRE)
	check(p.rockets.size() == 4 and p.tool_ammo == 0, "four travelling pulses")
	var state := p.snapshot()
	print("Snapshot bytes=", var_to_bytes(state).size())
	check(var_to_bytes(state).size() < 950, "bounded network state")
	tick(Pilot.UTILITY | Pilot.REFILL)
	check(p.tool_blasts.size() == 1 and p.tool_reload > 0, "swept thin wall")
	var after := p.snapshot()
	for i in 90:
		tick()
	check(p.tool_ammo == 4 and p.rockets.is_empty(), "reload completes")
	p.restore(state)
	tick(Pilot.UTILITY | Pilot.REFILL)
	check(after == p.snapshot(), "independent replay")
	p.disabled = true
	tick()
	check(p.tool_blasts.is_empty(), "no stale pulse events")
	p.disabled = false
	p.reset()
	p.apply_tool_blast(p.position - Vector3.UP * 4.5)
	check(p.velocity.y == 45 and p.hp == 100, "distance falloff")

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
	check(p.rope_length == 1, "resume to minimum")
	p.rope_length = 0.8
	tick(HOOK | Pilot.REEL)
	check(p.rope_length == 0.8, "no payout below minimum")
	tick(HOOK | Pilot.RELEASE_TOOL)
	check(not p.tethered, "release")
	p.safe = false
	p.reset()
	tick(HOOK | Pilot.USE_TOOL)
	tick()
	check(p.tethered, "holstered hook still arrives")
	tick(Pilot.UTILITY)
	check(not p.tethered, "replacing the utility clears the line")

func test_players():
	p.tool_targets = [target]
	for reason in ["death", "disconnect", "blocked"]:
		p.reset()
		target.position = p.position + Vector3.FORWARD * 6
		tick(HOOK | Pilot.USE_TOOL)
		tick(HOOK)
		check(p.tethered and p.anchor_id == 2, "player attachment")
		p.velocity = Vector3.ZERO
		var length := p.rope_length
		target.position.z -= 0.5
		tick(HOOK)
		check(p.velocity.z < -29 and p.position.distance_to(target.position) <= length + 0.001,
			"moving anchor pulls a stationary wearer at fixed length")
		target.position.x += 0.5
		tick(HOOK | Pilot.REEL)
		check(p.anchor == target.position and target.velocity.is_zero_approx(), "follow only")
		match reason:
			"death": target.deaths += 1
			"disconnect": p.tool_targets.clear()
			"blocked": target.position.z = 80
		tick()
		check(not p.tethered, "release on " + reason)
		p.tool_targets = [target]
	p.reset()
	target.position = p.position + Vector3.FORWARD * 3
	tick(FIRE)
	tick()
	check(p.tool_blasts.size() == 1 and target.velocity.is_zero_approx(), "report contact to host")
