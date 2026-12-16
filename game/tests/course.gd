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
	session.set_physics_process(false)
	await physics_frame
	check_skyline()
	p.reset()
	fly_lap()
	session.best = 0
	p.reset()
	session.reset_course()
	session.set_physics_process(true)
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
		p.position = Vector3(820, 1, 0)
		p.velocity = Vector3.ZERO
		for tick in 179: await physics_frame
		check(p.outside > 2.97 and p.position.x > Arena.LIMIT, "warn for three seconds")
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
	check(session.gate == 8 and p.deaths == 0 and p.ground, "landing keeps progress")
	print("COURSE failures=", failures)
	quit(int(failures > 0))

func check_skyline():
	var idle := [0.0,0.0,Vector2.ZERO,0]
	for pad in Arena.CHANNELS.slice(2):
		p.reset()
		p.position = pad + Vector3.UP*2
		p.step(idle)
		check(p.launch>0 and p.velocity.y>30 and p.outside==0, "skyline pad %s"%pad)
		if pad.y>0:
			p.reset()
			p.position = pad - Vector3.UP*20
			p.step(idle)
			check(p.launch==0, "no launch beneath deck %s"%pad)
	for side in [-1,1]:
		p.position = Vector3(0,42,220*side)
		check(not p.test_move(p.global_transform,Vector3(0,350,560*side)), "portal climb")
		p.position = Vector3(-700,70,460*side)
		check(not p.test_move(p.global_transform,Vector3.RIGHT*1400), "east-west lane")
		p.position = Vector3(460*side,70,-700)
		check(not p.test_move(p.global_transform,Vector3.BACK*1400), "north-south lane")
		p.position = Vector3(0,650,600*side)
		check(not p.test_move(p.global_transform,Vector3(0,700,-1200*side)), "upper climb")
		p.reset()
		p.position = Vector3(799*side,1599,-799*side)
		p.step(idle)
		check(p.outside==0, "inside far corner")
		p.position.y = 1601
		p.step(idle)
		check(p.outside>0, "ceiling warning")

# Start on the runway and steer the same pilot continuously through all gates.
func fly_lap():
	for tick in 1200:
		var start := p.position
		var offset: Vector3 = Arena.GATES[session.gate] - start
		# Round the west wall of the launch channel before turning east.
		if session.gate == 4 and start.x < 30:
			offset = Vector3(30,9,-44) - start
		var aim := (offset.normalized()*21 - p.velocity*0.5 + Vector3.UP*0.85).normalized()
		var path := p.velocity.normalized()
		if p.deployed and aim.dot(path) < 0.5:
			aim = path.slerp(aim,0.3)
		var flags := Pilot.LOCK
		if p.velocity.length() > 23: flags |= Pilot.BRAKE
		if p.ground: flags |= Pilot.JUMP
		elif not p.deployed: flags |= Pilot.WING
		if tick > 0 and p.velocity.length() < 12: flags |= Pilot.BOOST
		# Pitch down on takeoff to stay under the first ring with the higher jump.
		p.step([atan2(-aim.x,-aim.z),-0.6 if tick==1 else asin(aim.y),Vector2.ZERO,flags])
		session.course_tick(start)
		if session.gate == Arena.GATES.size() or p.deaths: break
	print("Continuous lap gates=",session.gate," seconds=",session.clock," deaths=",p.deaths)
	check(session.gate == Arena.GATES.size() and p.deaths == 0 and session.best > 0, "continuous clean lap")
