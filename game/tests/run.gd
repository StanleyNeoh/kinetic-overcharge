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
	check(is_equal_approx(p.velocity.z,-16),"rear boost")
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BOOST|Pilot.INVERT])
	check(is_equal_approx(p.velocity.z,-16),"cooldown")
	p.cooldown = 0
	p.step([0.0,0.0,Vector2.ZERO,Pilot.BOOST])
	check(is_equal_approx(p.velocity.z,7.2),"forward blast")
	check(Pilot.impact(10)==0 and Pilot.impact(25)==25 and Pilot.impact(40)==100,"damage curve")
	p.position = Vector3(0,13.02,105)
	p.velocity = Vector3(30,-25,0)
	p.resolve_motion(Vector3.ZERO,false)
	check(is_equal_approx(p.hp,75) and p.velocity.x>29,"tangential speed")
	p.reset()
	p.position = Arena.CHANNELS[0]+Vector3.UP*2
	p.velocity.x = 10
	p.step(neutral)
	check(p.velocity.y>=39 and p.velocity.x==10,"launch channel")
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
	check(p.deaths==1 and p.position==p.spawn,"fatal landing")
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
	check(not p.deployed and p.alignment()==1 and (p.velocity-incoming).is_equal_approx(Vector3(7,-20,0)*Pilot.DT),"fall with only air strafe and gravity")
	for tick in 10: p.step(neutral)
	p.step([PI/4,0.0,Vector2.ZERO,Pilot.WING])
	check(p.deployed and p.axis.is_equal_approx(Vector3(-1,0,-1).normalized()),"open on cursor")
	check(p.alignment()>0.70 and p.alignment()<0.75,"meter reflects opening motion")
