extends SceneTree

const Pilot = preload("res://pilot.gd")
const Forecast = preload("res://swing_forecast.gd")
const IDLE := [0.,0.,Vector2.ZERO,0]
var body := Pilot.new()
var failed := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failed += 1

func obstacle(at: Vector3, size: Vector3):
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	wall.add_child(collider)
	wall.position = at
	root.add_child(wall)

func _initialize():
	call_deferred("run")

func check_cord():
	var lash := preload("res://whip_view.gd").new()
	var grip := Vector3(4,3,-2)
	for fps in [30,60,144]:
		lash.chain.clear()
		lash.dangle(1./fps,grip,1.,Vector3.ZERO)
		var tip: Vector3 = lash.chain[-1]
		var moved := grip + Vector3.RIGHT * .25
		lash.dangle(1./fps,moved,1.,Vector3.ZERO)
		check(lash.chain[-1].x < moved.x,"tip trails the moving grip")
		for i in fps*3: lash.dangle(1./fps,moved,1.,Vector3.ZERO)
		check(lash.chain[0] == moved,"cord remains pinned")
		check(lash.chain[-1].distance_to(tip + Vector3.RIGHT*.25) < .01,"gravity settles the cord at %d Hz"%fps)
		for i in lash.STEPS:
			check(lash.chain[i].distance_to(lash.chain[i+1]) <= lash.LENGTH/lash.STEPS+.0001,"no stretched links")
	lash.free()

func run():
	check_cord()
	obstacle(Vector3.DOWN,Vector3(200,2,200))
	obstacle(Vector3(0,16,-24),Vector3(40,32,1))
	root.add_child(body)
	await physics_frame
	await physics_frame
	body.equip_mobility("Wings",true)
	body.position = Vector3(0,10,0)
	body.velocity = Vector3(0,3,-30)
	body.ground = false
	var path := Forecast.new()
	var origin := body.position
	path.refresh(body)
	check(path.impact == 3 and path.points.size() < 60,"high speed collision terminates the arc")
	check(body.position == origin and body.velocity == Vector3(0,3,-30),"forecast is read-only")
	path.consider(body,path.points[10]+Vector3.RIGHT*2.,Vector3.LEFT*10.,3.2)
	check(path.intercept in range(1,11),"a moving target enters reach")
	for i in 18:
		body.step(IDLE)
		check(path.points[i].distance_to(body.position) < .01,"free fall tick "+str(i))
	body.position = Vector3(0,8,0)
	body.velocity = Vector3(8,-5,0)
	body.tethered = true
	body.anchor = Vector3(0,16,0)
	body.rope_length = 9.
	path = Forecast.new()
	path.refresh(body)
	check(not path.taut[0] and path.taut.has(1),"slack line becomes taut")
	for i in 42:
		body.step(IDLE)
		check(path.points[i].distance_to(body.position)<.01,"grapple swing tick "+str(i))
	var original := body.rope_length
	for i in 6: body.step([0.,0.,Vector2.ZERO,Pilot.REEL])
	check(body.rope_length < original,"neutral reel shortens the rope")
	for i in 18: body.step([0.,-.2,Vector2.ZERO,Pilot.REEL])
	check(body.rope_length < original,"looking down still reels in")
	# Swing past one anchor and attach to a different point on the wall.
	var old := body.anchor
	var aim := (body.position+body.eye_offset).direction_to(Vector3(5,16,-24))
	Pilot.Utility.transfer(body,aim)
	Pilot.Utility.advance_hook(body)
	check(body.tethered and body.anchor == old and body.hook_flying,"old tether survives during the outgoing shot")
	var cables := {}
	preload("res://tool_view.gd").describe(body,cables)
	check(cables.anchor == old and cables.transfer == body.hook_position,"other players see the attachment and outgoing hook")
	for i in 20:
		if body.hook_flying: Pilot.Utility.advance_hook(body)
	check(body.tethered and not body.hook_flying and body.anchor.z < -23.,"transfer completes on contact")
	body.equip_mobility("Wings")
	body.position = Vector3(0,4,0)
	body.velocity = Vector3.DOWN
	path = Forecast.new()
	path.refresh(body)
	check(not body.tethered and path.impact == 1,"landing on the ground after release")
	print("SWING FORECAST failures=",failed)
	quit(int(failed>0))
