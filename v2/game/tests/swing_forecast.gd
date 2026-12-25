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
	var farther := Pilot.new()
	root.add_child(target)
	root.add_child(farther)
	body.tool_id = 1
	target.tool_id = 2
	farther.tool_id = 3
	body.tool_targets = [farther,target]
	body.select_fang(true)
	body.position = Vector3(0,120,0)
	target.position = body.position + Vector3.FORWARD*2.5
	var aim := (body.position+body.eye_offset).direction_to(target.position)
	farther.position = body.position + body.eye_offset + aim*6.
	target.velocity = Vector3(62,27,-54)
	target.deployed = true
	farther.velocity = Vector3.LEFT*42.
	Pilot.Utility.step(body,Pilot.USE_TOOL,aim)
	check(body.anchor_id == 2 and body.rope_length == 2.5,"manual hook attaches inside four metres without adding slack")
	check(target.velocity == Vector3.ZERO and farther.velocity == Vector3.LEFT*42.,"only the first pilot hit loses flight momentum")
	target.velocity = Vector3.BACK
	Pilot.Utility.swing(body,false)
	check(target.velocity == Vector3.BACK,"attachment does not repeatedly freeze the target")
	# Run the same prepare, solve and sweep sequence as the host. Approach
	# faster than the reel, then keep flying with opposing steering inputs.
	body.velocity = Vector3(12,0,-84)
	var closest := INF
	var separation := 0.
	var drift := 0.
	var reversed := false
	for i in 120:
		body.defer_motion = true
		target.defer_motion = true
		var before := target.position - body.position
		body.step([0.,.1,Vector2.UP,Pilot.REEL | Pilot.WING])
		target.step([PI,-.1,Vector2.UP,Pilot.WING])
		body.solve_tether()
		target.solve_tether()
		body.finish_motion()
		target.finish_motion()
		var after := target.position - body.position
		if before.dot(after) < -.0001: reversed = true
		closest = minf(closest,after.length())
		if i >= 60:
			separation = maxf(separation,after.length())
			drift = maxf(drift,body.velocity.distance_to(target.velocity))
	check(body.tethered and body.rope_length == 0. and closest < .001,"Twin Fang reels all the way into contact")
	check(not reversed and separation < .001 and drift < .01,"flying pilots settle without oscillating or crossing")
	check(body.velocity.is_finite() and target.velocity.is_finite(),"zero-length tether stays finite")
	var guest := Pilot.new()
	root.add_child(guest)
	guest.restore(body.snapshot())
	guest.step([0.,0.,Vector2.ZERO,Pilot.REEL])
	check(guest.fang_drawn and guest.rope_length == 0. and guest.position.is_finite(),"guest replay keeps the fully reeled line")
	# Team contact leaves the two capsule centres apart on the host. The
	# guest only has an extrapolated anchor, with no second capsule to stop it.
	guest.anchor = guest.position + Vector3.FORWARD*.76
	guest.anchor_velocity = guest.velocity
	for i in 6: guest.step([0.,0.,Vector2.ZERO,Pilot.REEL])
	check(absf(guest.position.distance_to(guest.anchor)-.76) < .001,"guest replay holds contact between host snapshots")
	guest.free()
	Pilot.Utility.step(body,Pilot.RELEASE_TOOL,aim)
	check(not body.tethered and body.anchor_id == 0,"release clears the close tether")
	body.reset()
	body.position = Vector3(0,120,0)
	target.position = body.position + Vector3.FORWARD*2.5
	target.velocity = Vector3.UP*44.
	Pilot.Utility.step(body,Pilot.UTILITY | Pilot.USE_TOOL,aim)
	check(body.anchor_id == 2 and body.rope_length == Pilot.Utility.MIN_LENGTH and target.velocity == Vector3.UP*44.,"slot 3 keeps its minimum and target momentum")
	body.tool_targets.clear()
	body.tool_id = 0
	body.reset()
	target.free()
	farther.free()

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
	body.select_fang(false)
	body.position = Vector3(0,4,0)
	body.velocity = Vector3.DOWN
	path = Forecast.new()
	path.refresh(body)
	check(not body.tethered and path.impact == 1,"landing on the ground after release")
	print("SWING FORECAST failures=",failed)
	quit(int(failed>0))
