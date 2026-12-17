extends SceneTree

const Pilot = preload("res://pilot.gd")
var failed := false

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ", title)
		failed = true

func underground(p: Pilot, side: int):
	p.reset()
	p.position = Vector3(-40*side, 0.903, 0)
	var deaths := p.deaths
	var low := 0.0
	var lost := 0
	for tick in 660:
		p.step([0.0, 0.0, Vector2(side, 0), 0])
		if tick > 2 and not p.ground:
			lost += 1
		low = minf(low, p.position.y)
		if p.position.x*side >= 40:
			break
	print("Walk underground side=", side, " airborne ticks=", lost)
	check(lost == 0, "continuous floor contact on ramps and seams")
	check(low < -4 and p.deaths == deaths and absf(p.position.y-0.9)<0.1 and p.position.x*side >= 40,
		"walk below the rings and climb out "+str(p.position))

func _initialize():
	await physics_frame
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	await physics_frame
	var p: Pilot = session.pilot
	circuits(p)
	walk_heights(p)
	for mode in ["ground", "sprint", "glide"]:
		lane(p, Vector3(-40,0.903,14), Vector3.RIGHT, 80, mode)
		lane(p, Vector3(36,14.903,51), Vector3.BACK, 30, mode)
		lane(p, Vector3(35,24.903,0), Vector3.RIGHT, 50, mode)
	for side in [-1, 1]:
		underground(p, side)
		for repeat in 3:
			cross_arena(p, side, false)
			cross_arena(p, side, true)
		channel(p, side, 0)
		channel(p, side, 24)
		var sprint := cross_hub(p, side, false)
		var flight := cross_hub(p, side, true)
		print("Hub ticks sprint=", sprint, " air=", flight)
		check(sprint > 0 and sprint < flight, "shortcut beats aerial arc")
	print("ARENA pass=", not failed)
	quit(1 if failed else 0)

func walk_heights(p: Pilot):
	for path in [[Vector3(0,.903,42),Vector2.UP,0,180],
			[Vector3(0,12.903,98),Vector2.UP,0,390],
			[Vector3(-40,.903,0),Vector2.RIGHT,0,640],
			[Vector3(0,.903,42),Vector2.UP,Pilot.SPRINT,70]]:
		p.reset()
		p.position = path[0]
		for i in 3: p.step([0.,0.,Vector2.ZERO,0])
		var peak := 0.
		var lost := 0
		var max_delta := 0.
		var prev := 0.
		for i in path[3]:
			var height := p.position.y
			p.step([0.,0.,path[1],path[2]])
			var change := p.position.y - height
			peak = maxf(peak,absf(change))
			max_delta = maxf(max_delta,absf(change-prev))
			prev = change
			if not p.ground and i > 1: lost += 1
		check(lost == 0,"stable grounded movement")
		check(peak < (.005 if path[0].z == 42 else .065),"smooth floor and ramp height")
		print("WALK ",path[0]," end=",p.position," peak=",peak," delta=",max_delta," lost=",lost)

func cross_hub(p: Pilot, side: int, air: bool) -> int:
	p.reset()
	p.position = Vector3(-40*side, 0.903, 0)
	p.velocity = Vector3(24*side,0,0)
	p.ground = true
	for tick in 300:
		var flags := Pilot.JUMP if air else Pilot.SPRINT
		if tick == 0: flags |= Pilot.BOOST
		if air and tick == 16: flags |= Pilot.WING
		if air and tick >= 16 and tick < 44: flags |= Pilot.BRAKE
		var aim := Vector3(side, 0, 0)
		if air:
			aim = (Vector3(side*40, 3, 0) - p.position).normalized() if tick >= 24 else Vector3(side,0.32,1.12).normalized()
			flags |= Pilot.LOCK
		p.step([atan2(-aim.x,-aim.z), asin(aim.y), Vector2.ZERO if air else Vector2.UP, flags])
		if p.position.x*side >= 40:
			check(absf(p.position.z)<4 and (p.deployed if air else p.position.y<3), "finish near opposite portal "+str(p.position))
			return tick+1
	printerr("Timed out ", air, p.position)
	return -1

# Sweep the playable capsule both ways along each segment.
func clear_path(p: Pilot, points: Array):
	for i in range(1, points.size()):
		for end in [i, i-1]:
			var start: Vector3 = points[2*i-1-end]
			p.position = start
			check(not p.test_move(p.global_transform, points[end]-start), str(start)+" to "+str(points[end]))

func circuits(p: Pilot):
	clear_path(p, [Vector3(-124,16,-124),Vector3(124,16,-124),Vector3(124,16,124),
		Vector3(-124,16,124),Vector3(-124,16,-124)])
	for s in [-1,1]:
		# Weave between the outer pillars, skim the channel trim and cut a tunnel corner.
		clear_path(p, [Vector3(81*s,16,0),Vector3(89*s,16,0),Vector3(97*s,16,0),Vector3(97*s,16,16)])
		clear_path(p, [Vector3(-38*s,16,43*s),Vector3(-38*s,16,26*s)])
		clear_path(p, [Vector3(30*s,11,46*s),Vector3(30*s,11,86*s)])
		clear_path(p, [Vector3(0,12,0),Vector3(10*s,12,39*s),Vector3(10*s,12,47*s),
			Vector3(-10*s,12,47*s),Vector3(-10*s,12,39*s),Vector3(0,12,0)])
		p.reset()
		p.position = Vector3(35*s,33.405,0)
		for tick in 400:
			p.step([0.0,0.0,Vector2(s,0),0])
		check(p.position.y > 33 and p.position.x*s > 85, "connected roofs")
		clear_path(p, [Vector3(35*s,34,0),Vector3(89*s,34,0)])
		clear_path(p, [Vector3(35*s,25,0),Vector3(89*s,25,0)])
		clear_path(p, [Vector3(-50*s,15,34*s),Vector3(-38*s,15,34*s),
			Vector3(-38*s,27,34*s),Vector3(-38*s,27,0),Vector3(-65*s,27,0),
			Vector3(-65*s,27,34*s),Vector3(-50*s,15,34*s)])
		p.reset()
		p.position = Vector3(131*s,8,0)
		p.velocity = Vector3(0,-16,25)
		for tick in 30:
			p.step([0.0,0.0,Vector2(0,1),Pilot.SPRINT])
		check(p.velocity.z>10, "sprint across bank")

func cross_arena(p: Pilot, side: int, chain: bool):
	const BOOST_INTERVAL := 75
	p.reset()
	p.position = Vector3(side*74, 0.903, side*133)
	p.ground = true
	var deaths := p.deaths
	for tick in 720:
		var flags := Pilot.SPRINT
		# Space four boosts across the crossing to stay under five seconds.
		if tick % BOOST_INTERVAL == 0 and (chain or tick < 4*BOOST_INTERVAL): flags |= Pilot.BOOST
		p.step([0.0 if side == 1 else PI, 0.0, Vector2.UP, flags])
		if p.position.z*side <= -133:
			var on_target := tick+1 >= 270 and tick+1 <= 300
			print("Edge side=%d chain=%s ticks=%d final=%.2f target=%s" % [side, chain, tick+1, p.velocity.length(), on_target])
			check((chain or on_target) and deaths == p.deaths, "clean crossing, four blasts in 4.5-5 s")
			return
	check(false, "edge timeout "+str(p.position))

func channel(p: Pilot, side: int, speed: int):
	p.reset()
	p.position = Vector3(-38*side, 1.103, 39*side)
	p.velocity = Vector3(0,0,-side*speed)
	p.ground = true
	for tick in 90:
		p.step([0.0,0.0,Vector2.ZERO,0])
		if p.position.y > 26:
			print("Channel entry=", speed, " ticks=", tick+1, " velocity=", p.velocity)
			check(absf(p.velocity.z + side*speed)<1.3, "retain channel speed")
			return
	check(false, "channel timeout "+str(p.position))

func lane(p: Pilot, start: Vector3, direction: Vector3, distance: int, mode: String):
	p.reset()
	p.position = start
	p.ground = true
	var deaths := p.deaths
	var yaw := atan2(-direction.x, -direction.z)
	if mode != "ground":
		p.velocity = direction*24
	for tick in 660:
		var flags := 0
		if mode == "sprint": flags = Pilot.SPRINT
		if mode != "ground" and tick == 0: flags |= Pilot.BOOST
		if mode == "glide":
			if tick == 0: flags |= Pilot.JUMP
			if tick == 10: flags |= Pilot.WING
			flags |= Pilot.LOCK
		p.step([yaw,0.0,Vector2.UP if mode != "glide" else Vector2.ZERO,flags])
		if (p.position-start).dot(direction) >= distance:
			print("Lane ", start, " ", mode, " ticks=", tick+1, " final=", p.velocity.length())
			var valid := p.ground
			if mode == "sprint": valid = p.sprinting
			if mode == "glide": valid = p.deployed
			check(valid and p.deaths == deaths and p.position.y >= start.y-0.1, mode+" finish "+str(p.position))
			return
	check(false, mode+" timeout "+str(p.position))
