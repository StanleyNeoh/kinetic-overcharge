extends SceneTree

const Arena = preload("res://arena.gd")
const Pilot = preload("res://pilot.gd")
var session
var p: Pilot
var failures := 0

func check(ok: bool, message: String):
	if not ok:
		printerr("FAIL ", message)
		failures += 1

func approach(i: int, offset := Vector3.ZERO):
	var previous: Vector3 = Arena.START if i == 0 else Arena.GATES[i-1]
	var direction := previous.direction_to(Arena.GATES[i])
	p.position = Arena.GATES[i] + offset - direction * 2
	p.velocity = direction * 80
	await physics_frame
	check(session.gate <= i, "approach alone must not count")
	await physics_frame

func _initialize():
	await physics_frame
	session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	p = session.pilot
	await physics_frame
	await approach(1)
	await approach(0, Vector3.RIGHT * 5.75)
	check(session.gate == 0, "miss and out-of-order crossings")
	for i in 8:
		await approach(i)
		check(session.gate == i+1, "cross gate %d at speed" % (i+1))
	check(session.best > 0, "record clean finish")
	Input.action_press("reset")
	await physics_frame
	Input.action_release("reset")
	await physics_frame
	check(session.gate == 0 and session.clock == 0 and p.position == Arena.START, "restart")
	p.safe = true
	for cleared in [0, 1]:
		if cleared: await approach(0)
		p.position = Vector3(150, 1, 0)
		p.velocity = Vector3.ZERO
		for tick in 179: await physics_frame
		check(p.outside > 2.97 and p.position.x > 134, "warn for three seconds")
		await physics_frame
		var target: Vector3 = Arena.GATES[0] if cleared else Arena.START
		check(p.position == target and session.gate == cleared and p.velocity == Vector3.ZERO, "safe checkpoint")
		check(p.deaths == 0 and p.outside == 0, "training recovery is not a death")
	var clean: float = session.best
	p.safe = false
	for i in range(1,8): await approach(i)
	check(session.gate == 8 and session.best == clean and "Assisted" in session.message, "assisted finish after disabling training")
	p.position = Vector3(0,13.1,105)
	p.velocity = Vector3.DOWN*50
	await physics_frame
	check(session.gate == 0 and p.deaths == 1 and p.position == Arena.START, "normal lethal impact resets progress")
	print("COURSE failures=", failures)
	quit(int(failures > 0))
