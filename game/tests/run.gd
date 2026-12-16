extends SceneTree
const Pilot = preload("res://pilot.gd")
const Arena = preload("res://arena.gd")
var failed := 0
var checks := 0
func check(ok: bool, title: String):
	checks += 1
	if not ok:
		printerr("FAIL ",title)
		failed += 1

func _initialize():
	await physics_frame
	var scene = preload("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	await physics_frame
	var p: Pilot = scene.pilot
	var neutral := [0.0,0.0,Vector2.ZERO,0]
	for i in 5: p.step(neutral)
	check(p.ground,"spawn grounded")
	var grounded := p.snapshot()
	for mode in [[0,8],[Pilot.SPRINT,14],[Pilot.SLIDE,4]]:
		p.restore(grounded)
		for tick in 25: p.step([0.0,0.0,Vector2.UP,mode[0]])
		check(not p.slide and is_equal_approx(-p.velocity.z,mode[1]), "run, sprint and crouch")
	p.restore(grounded)
	p.step([0.0,0.0,Vector2.ZERO,Pilot.JUMP|Pilot.PRESS])
	check(not p.ground and p.velocity.y>0,"jump")
	p.step([0.0,0.0,Vector2.ZERO,Pilot.WING])
	check(p.deployed,"wing input")
	p.position = Vector3(0,60,0)
	p.velocity = Vector3.FORWARD*34
	p.axis = Vector3.FORWARD
	var state := p.snapshot()
	p.step(neutral)
	var v := p.velocity
	p.restore(state)
	p.axis = Vector3.BACK
	p.step(neutral)
	check(p.velocity.is_equal_approx(v),"backwards glide symmetry")
	p.restore(state)
	p.axis = Vector3.RIGHT
	p.step(neutral)
	check(p.velocity.length()<v.length() and p.axis==Vector3.RIGHT,"unstable broadside")
	p.restore(state)
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BRAKE])
	check(p.velocity.length()<v.length(),"brake")
	p.restore(state)
	p.step([PI,0.0,Vector2.ZERO,Pilot.LOCK])
	check(p.axis.dot(Vector3.FORWARD)>0.999,"180 degree symmetry")
	check_wings(p,state)
	p.restore(state)
	p.deployed = false
	p.velocity = Vector3.ZERO
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BOOST])
	check(is_equal_approx(p.velocity.z,-12),"rear boost")
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BOOST|Pilot.INVERT])
	check(is_equal_approx(p.velocity.z,0) and p.hp==80,"immediate forward counterblast")
	p.reset()
	check(Pilot.impact(10)==0 and Pilot.impact(25)==1.5 and Pilot.impact(400)==8,"damage curve")
	p.position = Vector3(0,13.02,105)
	p.velocity = Vector3(30,-25,0)
	p.resolve_motion(Vector3.ZERO,Pilot.JUMP)
	check(p.hp==100 and p.velocity.x>29,"tangential speed")
	p.reset()
	p.position = Arena.CHANNELS[0]+Vector3.UP*2
	p.velocity.x = 10
	p.step(neutral)
	check(p.velocity.y>=60 and p.velocity.x==10,"launch channel")
	p.reset()
	for i in 230:
		var start: Vector3 = p.position
		p.step([0.0,0.0,Vector2.UP,0])
		scene.course_tick(start)
	print("Course: ",p.position, " gate ",scene.gate)
	check(scene.gate>=1,"first gate on foot")
	for g in Arena.GATES:
		p.position = g
		check(not p.test_move(p.global_transform,Vector3.DOWN*0.02),"clear gate "+str(g))
	p.reset()
	p.position = Vector3(0,13.1,105)
	p.velocity = Vector3.DOWN*50
	p.step(neutral)
	check(p.deaths==0 and p.ground and p.hp==100,"safe landing")
	await check_surfaces(p)
	if "--check-failure" in OS.get_cmdline_user_args(): check(false,"runner self-test")
	print("COMPLETE ", checks, " checks, ",failed," failures")
	quit(1 if failed else 0)

func check_wings(p: Pilot, state: Array):
	var neutral := [0.0,0.0,Vector2.ZERO,0]
	p.restore(state)
	p.axis = Vector3.RIGHT
	for tick in 8: p.step(neutral)
	check(p.axis == Vector3.RIGHT and is_zero_approx(p.velocity.x), "broadside never turns itself")
	for degrees in [89,91]:
		p.restore(state)
		p.axis = Vector3.FORWARD.rotated(Vector3.UP,deg_to_rad(degrees))
		var start := p.alignment()
		p.step(neutral)
		check(p.alignment()>start and signf(p.velocity.x)==(-1 if degrees==89 else 1),"nearest recovery %d"%degrees)
	p.restore(state)
	p.step([PI/2,0.0,Vector2.ZERO,Pilot.LOCK])
	var tie := p.velocity
	p.restore(state)
	p.axis = Vector3.BACK
	p.step([PI/2,0.0,Vector2.ZERO,Pilot.LOCK])
	check(absf(tie.x)>0 and p.velocity.is_equal_approx(tie),"locked tie independent of wing sign")
	p.restore(state)
	p.step([-PI/2,0.0,Vector2.ZERO,Pilot.LOCK])
	check(p.velocity.is_equal_approx(tie),"equivalent locked views choose same tie")
	p.restore(state)
	p.step([deg_to_rad(-10),0.0,Vector2.ZERO,Pilot.LOCK])
	var small_turn := p.velocity
	p.restore(state)
	p.step([deg_to_rad(170),0.0,Vector2.ZERO,Pilot.LOCK])
	check(p.velocity.is_equal_approx(small_turn) and small_turn.x>0,"170 requests minus ten")
	var partial := p.alignment()
	p.step(neutral)
	check(p.velocity.x>small_turn.x and p.alignment()>partial,"release keeps turning during recovery")
	p.restore(state)
	p.axis = Vector3.RIGHT
	p.step(neutral)
	var coast := p.velocity.length()
	p.restore(state)
	p.axis = Vector3.RIGHT
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BRAKE])
	check(p.velocity.length()<coast,"braking adds to broadside drag")
	p.restore(state)
	for tick in 10: p.step(neutral)
	var incoming := p.velocity
	p.step([0.0,0.0,Vector2.RIGHT,Pilot.WING|Pilot.BRAKE|Pilot.LOCK])
	check(not p.deployed and p.alignment()==1 and (p.velocity-incoming).is_equal_approx(Vector3(Pilot.AIR_STRAFE_ACCEL,-Pilot.GRAVITY,0)*Pilot.DT),"fall with only air strafe and gravity")
	for tick in 10: p.step(neutral)
	p.step([PI/4,0.0,Vector2.ZERO,Pilot.WING])
	check(p.deployed and p.axis.is_equal_approx(Vector3(-1,0,-1).normalized()),"open on cursor")
	check(p.alignment()>0.70 and p.alignment()<0.75,"meter reflects opening motion")

func surface(center: Vector3, size: Vector3, tilt := 0.0):
	var body := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	hit.shape = box
	body.add_child(hit)
	body.position = center
	body.rotation.x = tilt
	root.add_child(body)

func check_surfaces(p: Pilot):
	surface(Vector3(1,70,0),Vector3(1,48,90))
	surface(Vector3(40,69.5,0),Vector3(16,1,50),0.25)
	surface(Vector3(20,69.5,0),Vector3(14,1,50))
	surface(Vector3(20,70.5,-1),Vector3(14,1,1))
	surface(Vector3(23,72.6,0),Vector3(4,0.4,6))
	await physics_frame
	var run := [0.0,0.0,Vector2.RIGHT,Pilot.JUMP]
	var durations := []
	for speed in [8,16]:
		p.reset()
		p.position = Vector3(0.1,80,20)
		p.velocity = Vector3(2,0,-speed)
		p.step(run)
		var ticks := 0
		while p.wall!=Vector3.ZERO and ticks<150:
			ticks += 1
			p.step(run)
		durations.append(ticks)
	print("Wall run ticks ",durations)
	check(durations[0]>0 and durations[0]<durations[1] and durations[1]<150,"wall run depends on entry speed")
	var neutral := [0.0,0.0,Vector2.ZERO,0]
	var wings := [0.0,0.0,Vector2.ZERO,Pilot.WING]
	var jump := [0.0,0.0,Vector2.UP,Pilot.JUMP|Pilot.PRESS]
	for x in [17,23]:
		p.reset()
		p.position = Vector3(x,70.92,0.25)
		p.velocity = Vector3(0,-2,-12)
		p.step(jump)
		p.step(jump)
		if x==17:
			check(p.position.y>71.9 and p.velocity.z<=-12,"vault clears lip at entry speed")
			p.step(wings)
			check(p.deployed and p.velocity.z<-11,"deploy after vault")
		else:
			check(p.velocity.y<=8,"blocked vault remains ordinary jump")
			for tick in 12:
				p.step(neutral)
				check(p.position.y<71.51 and p.position.z> -0.5,"capsule stays under ceiling before lip")
	var speeds := []
	for steer in [Vector2.ZERO,Vector2.UP,Vector2.RIGHT]:
		p.reset()
		p.position = Vector3(18,70.92,15)
		p.velocity = Vector3(0,-2,-20)
		var flags := 0 if steer==Vector2.ZERO else Pilot.SLIDE
		for tick in 12: p.step([0.0,0.0,steer,flags])
		speeds.append(p.velocity.length())
	print("Landing speeds ",speeds)
	check(speeds[1]>11 and speeds[1]<12 and speeds[0]<1,"slide spends speed on landing")
	check(speeds[2]<speeds[1]-1 and p.velocity.x>0,"sharp carve spends speed")
	for direction in [-1,1]:
		p.reset()
		p.position = Vector3(40,70.97,0)
		p.ground = true
		p.velocity = Vector3(0,-7,15*direction)
		for tick in 20: p.step([0.0,0.0,Vector2(0.2,direction).normalized(),Pilot.SLIDE])
		print("Ramp ",p.velocity)
		check(p.slide and p.velocity.x>0 and (p.velocity.length()-15)*direction>0,"carve uphill and downhill")
	p.reset()
	p.position = Vector3(18,70.92,20)
	p.velocity = Vector3(0,-2,-15)
	var hops := 0
	for tick in 55:
		p.step([0.0,0.0,Vector2.ZERO,Pilot.JUMP])
		if p.ground: hops += 1
	check(hops==2 and p.velocity.z<-14,"held jump chains landings")
	p.step(wings)
	check(p.deployed,"deploy during bunny hopping")

	p.reset()
	p.position = Vector3(18,70.92,-24)
	p.ground = true
	p.velocity = Vector3(0,-2,-20)
	for tick in 8: p.step([0.0,0.0,Vector2.ZERO,Pilot.SLIDE])
	p.step(wings)
	check(p.deployed and p.velocity.z<-18,"carry slide into flight off edge")

	p.reset()
	p.position = Vector3(0.1,80,20)
	p.velocity = Vector3(2,0,-16)
	var approach := p.snapshot()
	p.step([0.0,0.0,Vector2.ZERO,Pilot.JUMP])
	check(p.wall==Vector3.ZERO and p.velocity.z<-15 and p.hp==100,"held jump glances safely without wall run")
	var contact := p.position
	for tick in 10: p.step([0.0,0.0,Vector2.LEFT,0])
	check(p.position.x<contact.x and p.position.z<contact.z-2,"escape glancing contact")
	for delay in [0,3,10]:
		p.restore(approach)
		p.step(run)
		check(p.wall!=Vector3.ZERO,"deliberate wall run")
		p.step(neutral)
		check(p.wall==Vector3.ZERO,"release detaches")
		if delay:
			for tick in delay: p.step(neutral)
			p.step(jump)
			if delay==3:
				check(p.velocity.x<-8 and p.velocity.y>7,"wall jump during grace")
			else:
				check(absf(p.velocity.x)<1 and p.velocity.y<0,"expired grace")
		p.step(wings)
		check(p.deployed and p.velocity.z<-15,"deploy after wall exit")
