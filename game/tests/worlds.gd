extends "res://tests/course.gd"

func _initialize():
	await physics_frame
	session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	session.trial_path = "user://world_test_%d.cfg" % OS.get_process_id()
	p = session.pilot
	var names: Array = session.trial_names.duplicate()
	for id in range(1,Arena.Catalog.NAMES.size()+Arena.Catalog.TRACKS.size()):
		var old = session.arena
		if id < Arena.Catalog.NAMES.size(): session.select_arena(id)
		else: session.load_arena(id)
		await physics_frame
		check(not is_instance_valid(old),"previous arena removed")
		check(session.trial_names.size() == 1 and not session.trial_names[0] in names,"unique time trial")
		names.append(session.trial_names[0])
		check(p.arena_id == id and not Arena.CHANNELS[0] in p.channels,"map channels")
		for channel in p.channels:
			p.reset()
			p.position = channel + Vector3.UP*2
			p.step([0.0,0.0,Vector2.ZERO,0])
			check(p.launch > 0,"launch channel")
		session.start_trial(0)
		var points: Array = session.arena.points
		var deaths := p.deaths
		for tick in 4800:
			var start := p.position
			var offset: Vector3 = points[session.gate] - start
			var aim := (offset.normalized()*42 - p.velocity*0.5 + Vector3.UP*0.85).normalized()
			var flags := Pilot.LOCK
			if p.velocity.length() > 42: flags |= Pilot.BRAKE
			if p.ground: flags |= Pilot.JUMP
			elif not p.deployed: flags |= Pilot.WING
			if tick > 0 and p.velocity.length() < 12: flags |= Pilot.BOOST
			p.step([atan2(-aim.x,-aim.z),asin(aim.y),Vector2.UP,flags])
			session.course_tick(start)
			if session.gate == points.size() or p.deaths != deaths: break
		print(session.trial_names[0]," gates=",session.gate," seconds=",session.clock," at=",p.position)
		check(session.gate == points.size() and p.deaths == deaths,"continuous route")
		check(session.trial_record and is_equal_approx(session.trial_best(0),session.clock),"map record")
		session.restart_trial()
		check(session.gate == 0 and p.position == session.arena.start_point,"restart")
		session.offline("")
		check(session.arena_id == id and p.position == Arena.START,"return to map")
	session.select_arena(0)
	check(session.trial_names.size() == 3 and p.channels == Arena.CHANNELS,"restore original")
	DirAccess.remove_absolute(session.trial_path)
	print("WORLDS failures=", failures)
	quit(int(failures > 0))
