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
	for mode in [[0,8],[Pilot.SPRINT,22],[Pilot.CROUCH,4]]:
		p.restore(grounded)
		p.position = Vector3(0,.901,42)
		for tick in 25: p.step([0.0,0.0,Vector2.UP,mode[0]])
		check(is_equal_approx(-p.velocity.z,mode[1]), "run, sprint and crouch")
	p.restore(grounded)
	p.step([0.0,0.0,Vector2.ZERO,Pilot.JUMP|Pilot.PRESS])
	check(not p.ground and p.velocity.y>0,"jump")
	var takeoff := p.snapshot()
	var apex := p.position.y
	for tick in 60:
		p.step(neutral)
		apex = maxf(apex,p.position.y)
	var height := apex - Arena.START.y
	print("Jump height ",height," m")
	check(height > 5.1 and height < 5.6,"standing jump height")
	p.restore(takeoff)
	p.step([0.0,0.0,Vector2.ZERO,Pilot.WING])
	check(p.deployed,"wing input")
	p.position = Vector3(0,60,0)
	p.velocity = Vector3.FORWARD*34
	p.axis = Vector3.FORWARD
	var state := p.snapshot()
	p.step([0.,0.,Vector2.ZERO,Pilot.WING])
	var v := p.velocity
	p.restore(state)
	p.axis = Vector3.BACK
	p.step([0.,0.,Vector2.ZERO,Pilot.WING])
	check(p.velocity.is_equal_approx(v),"backwards glide symmetry")
	p.restore(state)
	p.axis = Vector3.RIGHT
	p.step([0.,0.,Vector2.ZERO,Pilot.WING])
	check(p.velocity.length()<v.length() and absf(p.axis.dot(Vector3.FORWARD))>0,"unstable broadside")
	p.restore(state)
	p.step([0.0,0.0,Vector2.ZERO,Pilot.WING | Pilot.BRAKE])
	check(p.velocity.length()<v.length(),"brake")
	p.restore(state)
	p.step([PI,0.0,Vector2.ZERO,Pilot.WING])
	check(absf(p.axis.dot(Vector3.FORWARD))>0.999,"180 degree symmetry")
	check_wings(p,state)
	p.restore(state)
	p.deployed = false
	p.velocity = Vector3.ZERO
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BOOST])
	check(is_equal_approx(p.velocity.z,-18),"rear boost")
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BOOST|Pilot.INVERT])
	check(is_equal_approx(p.velocity.z,0) and p.hp==68,"immediate forward counterblast")
	p.reset()
	check(Pilot.impact(10)==0 and Pilot.impact(25)==1.5 and Pilot.impact(400)==8,"damage curve")
	p.position = Vector3(0,13.02,105)
	p.velocity = Vector3(30,-25,0)
	p.resolve_motion(Pilot.JUMP)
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
	await check_wall_run(p)
	if "--check-failure" in OS.get_cmdline_user_args(): check(false,"runner self-test")
	print("COMPLETE ", checks, " checks, ",failed," failures")
	quit(1 if failed else 0)

func check_wings(p: Pilot, state: Array):
	var neutral := [0.0,0.0,Vector2.ZERO,Pilot.WING]
	p.restore(state)
	p.axis = Vector3.RIGHT
	for tick in 8: p.step(neutral)
	check(absf(p.axis.dot(Vector3.FORWARD)) > .9, "broadside recovers toward view")
	for degrees in [89,91]:
		p.restore(state)
		p.axis = Vector3.FORWARD.rotated(Vector3.UP,deg_to_rad(degrees))
		var start := p.alignment()
		p.step(neutral)
		check(p.alignment()>start and signf(p.velocity.x)==(-1 if degrees==89 else 1),"nearest recovery %d"%degrees)
	p.restore(state)
	p.step([PI/2,0.0,Vector2.ZERO,Pilot.WING])
	var tie := p.velocity
	p.restore(state)
	p.axis = Vector3.BACK
	p.step([PI/2,0.0,Vector2.ZERO,Pilot.WING])
	check(absf(tie.x)>0 and p.velocity.is_equal_approx(tie),"steering tie independent of wing sign")
	p.restore(state)
	p.step([-PI/2,0.0,Vector2.ZERO,Pilot.WING])
	check(p.velocity.is_equal_approx(tie),"equivalent locked views choose same tie")
	p.restore(state)
	p.step([deg_to_rad(-10),0.0,Vector2.ZERO,Pilot.WING])
	var small_turn := p.velocity
	p.restore(state)
	p.step([deg_to_rad(170),0.0,Vector2.ZERO,Pilot.WING])
	check(p.velocity.is_equal_approx(small_turn) and small_turn.x>0,"170 requests minus ten")
	var partial := p.alignment()
	p.step(neutral)
	check(p.velocity.x>small_turn.x and p.alignment()>partial,"view steers while held")
	p.restore(state)
	p.axis = Vector3.RIGHT
	p.step(neutral)
	var coast := p.velocity.length()
	p.restore(state)
	p.axis = Vector3.RIGHT
	p.step([0.0,0.0,Vector2.ZERO,Pilot.WING|Pilot.BRAKE])
	check(p.velocity.length()<coast,"braking adds to broadside drag")
	p.restore(state)
	for tick in 10: p.step(neutral)
	var incoming := p.velocity
	p.step([0.0,0.0,Vector2.RIGHT,Pilot.BRAKE])
	check(not p.deployed and p.alignment()==1 and (p.velocity-incoming).is_equal_approx(Vector3(Pilot.AIR_STRAFE_ACCEL,-Pilot.GRAVITY,0)*Pilot.DT),"fall with only air strafe and gravity")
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

func check_wall_run(p: Pilot):
	surface(Vector3(60,85,0),Vector3(1,40,140))
	await physics_frame
	p.reset()
	p.position = Vector3(59.08,85,30)
	p.velocity = Vector3.FORWARD*18.
	var start := p.snapshot()
	var steer := Vector2(1,-1).normalized()
	var run := [0.,0.,Vector2.ZERO,Pilot.JUMP|Pilot.WING]
	p.step([0.,0.,steer,0])
	check(not p.wall_running,"wall requires held jump")
	p.restore(start)
	p.step([0.,0.,Vector2.UP,Pilot.JUMP|Pilot.WING])
	check(p.wall_running and not p.deployed,"passing beside a wall auto-attaches")
	p.position.x -= 2.
	p.step(run)
	check(p.deployed and not p.wall_running,"leaving wall resumes held glide")
	p.restore(start)
	p.position.x = 60.99
	p.step([PI,0.,Vector2.ZERO,Pilot.JUMP|Pilot.WING])
	check(p.wall_running and p.wall_normal.x > 0,"left wall attaches without steering")
	p.step([0.,0.,Vector2.ZERO,0])
	check(not p.wall_running and not p.deployed,"release drops from wall")
	p.restore(start)
	for vertical in [-6.,12.]:
		p.restore(start)
		p.velocity.y = vertical
		for i in 20: p.step(run)
		check(p.wall_running and is_zero_approx(p.velocity.y) and absf(p.position.y-85.) < .001 and p.position.z < 25.,"level wall run from rising or falling entry")
	var attached := p.snapshot()
	p.step([0.,0.,steer,Pilot.PRESS|Pilot.JUMP])
	p.step(run)
	check(not p.wall_running and p.velocity.x < -9. and p.velocity.y > 10.,"quick jump clears the wall even while steering into it")
	p.restore(attached)
	p.step([0.,0.,Vector2.ZERO,0])
	check(not p.wall_running and p.wall_grace > 0. and p.velocity.y < 0.,"release restores gravity")
	p.step([0.,0.,Vector2.ZERO,Pilot.PRESS|Pilot.JUMP])
	check(p.velocity.x < -9. and p.velocity.y > 10. and p.velocity.z < -15.,"wall jump preserves forward speed")
	p.restore(attached)
	check(p.wall_running,"wall state restored")
	p.position.x -= 2.
	p.step(run)
	check(p.deployed and not p.wall_running and p.velocity.z < -15.,"immediate flight off wall")
	for speed in [8.,18.]:
		p.restore(start)
		p.velocity = Vector3.FORWARD*speed
		for i in 35: p.step(run)
		check(p.wall_running == (speed > 8.),"entry speed affects duration")
		for i in (130 if speed > 8. else 20): p.step(run)
		check(not p.wall_running and p.velocity.y < 0.,"friction ends wall run and falling resumes")

func check_surfaces(p: Pilot):
	surface(Vector3(1,70,0),Vector3(1,48,90))
	surface(Vector3(40,69.5,0),Vector3(16,1,50),0.25)
	surface(Vector3(20,69.5,0),Vector3(14,1,50))
	surface(Vector3(20,70.5,-1),Vector3(14,1,1))
	surface(Vector3(23,72.6,0),Vector3(4,0.4,6))
	await physics_frame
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
			check(p.velocity.y<=Pilot.JUMP_SPEED,"blocked vault remains ordinary jump")
			for tick in 12:
				p.step(neutral)
				check(p.position.y<71.51 and p.position.z> -0.5,"capsule stays under ceiling before lip")
	p.reset()
	p.position = Vector3(18,70.901,15)
	p.ground = true
	var grounded := p.snapshot()
	for tick in Pilot.STAMINA_MAX:
		p.position = grounded[0]
		p.step([0.,0.,Vector2.UP,Pilot.SPRINT])
	check(p.stamina == 0,"full sprint drains in six seconds")
	p.step([0.,0.,Vector2.UP,Pilot.SPRINT])
	check(not p.sprinting,"exhaustion stops sprint")
	var depleted := p.snapshot()
	for tick in 245: p.step(neutral)
	check(p.stamina == Pilot.STAMINA_MAX,"rest refills stamina")
	p.restore(depleted)
	check(p.stamina == 0 and p.rest_ticks > 0,"prediction restores stamina")
	p.reset()
	p.position = Vector3(18,70.92,24)
	p.velocity = Vector3(0,-2,-15)
	var hops := 0
	for tick in 82:
		p.step([0.0,0.0,Vector2.ZERO,Pilot.JUMP])
		if p.ground: hops += 1
	check(hops==2 and p.velocity.z<-14,"held jump chains landings")
	p.step(wings)
	check(p.deployed,"deploy during bunny hopping")

	p.reset()
	p.position = Vector3(18,70.92,-24)
	p.ground = true
	p.velocity = Vector3(0,-2,-20)
	for tick in 8: p.step([0.0,0.0,Vector2.UP,Pilot.SPRINT])
	p.step(wings)
	check(p.deployed and p.velocity.z<-18,"carry sprint into flight off edge")

	p.reset()
	p.position = Vector3(0.1,80,20)
	p.velocity = Vector3(2,0,-16)
	var approach := p.snapshot()
	p.step([0.0,0.0,Vector2.ZERO,Pilot.JUMP])
	check(p.velocity.z<-15 and p.hp==100,"held jump glances safely along wall")
	var contact := p.position
	for tick in 10: p.step([0.0,0.0,Vector2.LEFT,0])
	check(p.position.x<contact.x and p.position.z<contact.z-2,"escape glancing contact")
	p.restore(approach)
	for i in 12: p.step([0.,0.,Vector2.UP,Pilot.JUMP])
	check(p.wall_running and p.velocity.z < -14,"held jump catches the wall automatically")
	p.step(neutral)
	p.step(jump)
	check(p.velocity.y > 0 and p.velocity.x < -9,"re-press jumps off the wall")
	p.step([0.,0.,Vector2.ZERO,Pilot.JUMP|Pilot.WING])
	check(p.deployed and p.velocity.z < -15,"wings open beside a wall with jump held")
	var heading := p.axis
	for i in 6: p.step([1.,.4,Vector2.ZERO,Pilot.JUMP|Pilot.WING])
	check(p.deployed and p.axis.dot(heading) < .98,"holding wings steers beside a wall")
