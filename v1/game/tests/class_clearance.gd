extends SceneTree

const Pilot = preload("res://pilot.gd")
const Teams = preload("res://team_match.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	var p: Pilot = game.pilot
	var initial := p.snapshot()
	var teams := Teams.new()
	teams.action(1,"sandbox",{})
	teams.join(1,p,"local")
	var reference := []
	for role in Teams.ROLES:
		teams.action(1,"class",{"role":role})
		p.restore(initial)
		p.team_mode = true
		check(teams.players[1].role == role and p.is_operator == (role == "Operator"),"applied role")
		for i in 60:
			var flags := 0
			if i == 20: flags = Pilot.PRESS | Pilot.JUMP
			if i == 21: flags = Pilot.BOOST
			if i >= 32: flags = Pilot.WING
			p.step([0.,0.,Vector2.UP,flags])
			if reference.size() <= i: reference.append([p.position,p.velocity])
			check(p.position.is_equal_approx(reference[i][0]) and p.velocity.is_equal_approx(reference[i][1]),"same traversal")
		check(p.deployed and p.position.z <= Pilot.Arena.GATES[0].z,"glide through gate")
		check(p.get_shape_owners().size() == 1 and is_equal_approx(p.collider.shape.radius,.38) and is_equal_approx(p.collider.shape.height,1.8),"single shared collision capsule")
		for offset in [0.,.37,.39,1.]:
			var point: Vector3 = p.position+Vector3.RIGHT*offset
			var hit := Pilot.Utility.capsule_contact(point+Vector3.FORWARD,point+Vector3.BACK,p.position)
			check(hit.is_finite() == (offset < .38),"wing does not extend damageable body")
	game.solo = true
	game.menu = false
	game.yaw = .25
	game.pitch = -.12
	var flight := p.snapshot()
	var path := []
	Input.action_press("forward")
	Input.action_press("jump")
	for health in [100.,1.]:
		p.restore(flight)
		p.hp = health
		for i in 30:
			game._physics_process(Pilot.DT)
			if path.size() <= i: path.append([p.position,p.velocity,game.camera.transform])
			check(p.position.is_equal_approx(path[i][0]) and p.velocity.is_equal_approx(path[i][1]),"same control at low health")
			check(game.camera.transform.is_equal_approx(path[i][2]),"same camera at low health")
		check(p.position.distance_to(path[0][0]) > 1.,"flight advanced")
	Input.action_release("jump")
	Input.action_release("forward")
	print("CLASS CLEARANCE %d checks, %d failures" % [checks,failures])
	quit(int(failures > 0))
