extends "res://tests/course.gd"

func _initialize():
	await physics_frame
	session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	session.trial_path = "user://trial_test_%d.cfg" % OS.get_process_id()
	p = session.pilot
	await physics_frame
	for i in Arena.ROUTES.size():
		session.start_trial(i)
		for tick in 120:
			var start := p.position
			p.step([session.yaw,session.pitch,Vector2.ZERO,0])
			session.course_tick(start)
		check(session.clock == 0,"idle start")
		session.restart_trial()
		if i == Arena.CLASSIC: fly_lap()
		else: run_trial(i)
		check(session.trial_record and is_equal_approx(session.trial_best(i),session.clock),"save best")
		session.restart_trial()
		check(session.gate == 0 and session.clock == 0 and p.position == Arena.STARTS[i],"retry")
	session.start_trial(0)
	var record: float = session.best
	p.safe = true
	run_trial(0)
	check(session.clock < record and session.assisted and not session.trial_record and session.best == record,"training")
	session.offline("")
	check(session.trial_index == -1 and session.arena.route == Arena.CLASSIC,"exit trial")
	DirAccess.remove_absolute(session.trial_path)
	print("TRIALS failures=", failures)
	quit(int(failures > 0))

func run_trial(i: int):
	var points: Array = Arena.ROUTES[i]
	for tick in 3600:
		var start := p.position
		if i == 0:
			p.step([session.yaw,0.0,Vector2.UP,Pilot.SPRINT if p.safe else 0])
		else:
			var offset: Vector3 = points[session.gate] - start
			var aim := (offset.normalized()*42 - p.velocity*0.5 + Vector3.UP*0.85).normalized()
			var flags := Pilot.LOCK
			if p.velocity.length() > 42: flags |= Pilot.BRAKE
			if p.ground: flags |= Pilot.JUMP
			elif not p.deployed: flags |= Pilot.WING
			if tick > 0 and p.velocity.length() < 12: flags |= Pilot.BOOST
			p.step([atan2(-aim.x,-aim.z),asin(aim.y),Vector2.UP,flags])
		session.course_tick(start)
		if session.gate == points.size() or p.deaths: break
	print("Trial ",i," gates=",session.gate," seconds=",session.clock," at=",p.position)
	check(session.gate == points.size() and p.deaths == 0,"continuous route")
