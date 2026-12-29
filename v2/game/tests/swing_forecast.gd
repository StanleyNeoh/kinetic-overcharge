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

func check_fang():
	var target := Pilot.new()
	root.add_child(target)
	body.tool_id = 1
	target.tool_id = 2
	body.tool_targets = [target]
	body.select_fang(true)
	body.position = Vector3(0,120,0)
	var aim := Vector3.FORWARD
	Pilot.Utility.step(body,Pilot.USE_TOOL,aim)
	check(not body.tethered and not body.hook_flying,"the primary blades cannot throw a grapple")
	target.position = body.position + Vector3.FORWARD*2.5
	aim = (body.position+body.eye_offset).direction_to(target.position)
	target.velocity = Vector3.UP*44.
	Pilot.Utility.step(body,Pilot.UTILITY | Pilot.USE_TOOL,aim)
	check(body.anchor_id == 2 and body.rope_length == Pilot.Utility.MIN_LENGTH and target.velocity == Vector3.UP*44.,"slot 3 keeps its minimum and target momentum")
	var guest := Pilot.new()
	root.add_child(guest)
	guest.restore(body.snapshot())
	guest.step([0.,0.,Vector2.ZERO,Pilot.UTILITY | Pilot.REEL])
	check(guest.tool_equipped and guest.rope_length == Pilot.Utility.MIN_LENGTH and guest.position.is_finite(),"slot three keeps its minimum during guest replay")
	guest.free()
	Pilot.Utility.step(body,Pilot.UTILITY|Pilot.RELEASE_TOOL,aim)
	check(not body.tethered and body.anchor_id == 0,"release clears the independent grapple")
	body.tool_targets.clear()
	body.tool_id = 0
	body.reset()
	target.free()

func run():
	obstacle(Vector3.DOWN,Vector3(200,2,200))
	obstacle(Vector3(0,16,-24),Vector3(40,32,1))
	root.add_child(body)
	await physics_frame
	await physics_frame
	check_fang()
	body.select_fang(true)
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
	for i in 6: body.step([0.,0.,Vector2.ZERO,Pilot.UTILITY | Pilot.REEL])
	check(body.rope_length < original,"neutral reel shortens the rope")
	var reeled := body.rope_length
	var winch := body.reel_speed
	path = Forecast.new()
	path.refresh(body)
	check(winch > 0. and body.reel_speed == winch and body.rope_length == reeled,"forecast leaves the running winch alone")
	for i in 12:
		body.step([0.,0.,Vector2.ZERO,Pilot.UTILITY])
		check(body.rope_length == reeled and path.points[i].distance_to(body.position)<.01,"forecast while reeling matches releasing Aim at tick "+str(i))
	for i in 18: body.step([0.,-.2,Vector2.ZERO,Pilot.UTILITY | Pilot.REEL])
	check(body.rope_length < reeled,"looking down still reels in")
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
	Pilot.Utility.release_hook(body)
	body.select_fang(false)
	body.position = Vector3(0,4,0)
	body.velocity = Vector3.DOWN
	path = Forecast.new()
	path.refresh(body)
	check(not body.tethered and path.impact == 1,"landing on the ground after release")
	print("SWING FORECAST failures=",failed)
	quit(int(failed>0))
