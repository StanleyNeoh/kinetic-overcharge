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
	for tick in 660:
		p.step([0.0, 0.0, Vector2(side, 0), 0])
		low = minf(low, p.position.y)
		if p.position.x*side >= 40:
			break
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
	for side in [-1, 1]:
		underground(p, side)
		var slide := cross_hub(p, side, false)
		var flight := cross_hub(p, side, true)
		print("Hub ticks slide=", slide, " air=", flight)
		check(slide > 0 and slide < flight, "shortcut beats aerial arc")
	print("ARENA pass=", not failed)
	quit(1 if failed else 0)

func cross_hub(p: Pilot, side: int, air: bool) -> int:
	p.reset()
	p.position = Vector3(-40*side, 0.903, 0)
	p.velocity = Vector3(24*side,0,0)
	p.ground = true
	for tick in 300:
		var flags := Pilot.JUMP if air else Pilot.SLIDE
		if tick == 0: flags |= Pilot.BOOST
		if air and tick == 25: flags |= Pilot.WING
		var aim := Vector3(side, 0, 0)
		if air:
			aim = (Vector3(side*40, 3, 0) - p.position).normalized() if tick >= 39 else Vector3(side,0.32,1.12).normalized()
			flags |= Pilot.LOCK
		p.step([atan2(-aim.x,-aim.z), asin(aim.y), Vector2.ZERO, flags])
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
		for tick in 360:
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
			p.step([0.0,0.0,Vector2.ZERO,Pilot.SLIDE])
		check(p.velocity.x*s < -2 and p.velocity.z>20, "bank redirects slide")
