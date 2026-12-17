extends SceneTree
# Follow the gates using only synthetic gamepad events and the default layout.

func axis(code: JoyAxis, value: float):
	var event := InputEventJoypadMotion.new()
	event.axis = code
	event.axis_value = value
	Input.parse_input_event(event)

func button(code: JoyButton, down: bool):
	var event := InputEventJoypadButton.new()
	event.button_index = code
	event.pressed = down
	Input.parse_input_event(event)

func _initialize():
	await physics_frame
	var session = load("res://main.tscn").instantiate()
	root.add_child(session)
	var gates = session.arena.GATES
	var p = session.pilot
	for i in 6: await physics_frame
	var cleared := 0
	var last_pulse := -90
	for tick in 2400:
		var offset: Vector3 = gates[session.gate] - p.position
		if session.gate == 3: offset = Vector3(19,10,-31) - p.position
		if session.gate == 4 and p.position.x < 30:
			offset = Vector3(30,9,-44) - p.position
		var aim: Vector3 = (offset.normalized()*21 - p.velocity*0.5 + Vector3.UP*0.85).normalized()
		var path: Vector3 = p.velocity.normalized()
		if p.deployed and aim.dot(path) < 0.5:
			aim = path.slerp(aim,0.3)
		# Convert the steering error into right-stick travel at the default 360°/s.
		# Compensate for the radial 20% dead zone before sending the input.
		var desired := Vector2(wrapf(session.yaw - atan2(-aim.x,-aim.z),-PI,PI),session.pitch - asin(aim.y))
		var stick := (desired / deg_to_rad(6)).limit_length()
		stick = stick * 0.8 + stick.normalized()*0.2
		axis(JOY_AXIS_RIGHT_X,stick.x)
		axis(JOY_AXIS_RIGHT_Y,stick.y)
		button(JOY_BUTTON_A,p.ground and tick > 0)
		button(JOY_BUTTON_B,p.velocity.length() > 18)
		button(JOY_BUTTON_RIGHT_SHOULDER,not p.ground and not p.deployed)
		if tick > 1 and p.velocity.length() < 12 and tick - last_pulse >= 90: last_pulse = tick
		axis(JOY_AXIS_TRIGGER_RIGHT,1 if tick == last_pulse else 0)
		Input.flush_buffered_events()
		await physics_frame
		if session.gate != cleared:
			cleared = session.gate
			print("Gate ",cleared," t=", session.clock," position=",p.position)
		if session.gate == 8 or p.deaths: break
	print("GAMEPAD LAP gates=",session.gate," seconds=",session.clock," deaths=",p.deaths," best=",session.best)
	quit(0 if session.gate == 8 and p.deaths == 0 and session.best > 0 else 1)
