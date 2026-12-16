extends SceneTree
# Drive a guest towards the host, checking both authoritative and replicated catches.
func _initialize():
	await physics_frame
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	if session.dedicated:
		var caught := false
		for i in 600:
			await physics_frame
			if session.count > 1: break
			if session.count == 1: caught = true
			if caught and session.count == 0:
				print("SERVER catches=1")
				quit(0)
				return
		quit(1)
		return
	var frames := 0
	var motion := false
	var host := "--host" in OS.get_cmdline_user_args()
	if host: session.tag = true
	for i in 480:
		await physics_frame
		if not session.have_other:
			continue
		if session.pilot.spawn.x > 0:
			if frames==0:
				session.yaw = atan2(3.0,4.0)
				Input.parse_input_event(key(true))
			if frames==32: Input.parse_input_event(key(false))
		if session.opponent.position.distance_to(session.pilot.position)<1.9 and frames>19:
			motion = true
		frames += 1
		if frames>=100:
			break
	var success: bool = frames >= 100 and motion and session.count == 1
	print("Room tuning ", session.pilot.tuning)
	if "--expect-quick" in OS.get_cmdline_user_args():
		success = success and session.pilot.tuning == "quick"
	var catches: int = session.count
	if "--dedicated-test" in OS.get_cmdline_user_args():
		for i in 30: await physics_frame
	# Keep the room alive until the guest has taken its own 100-frame sample.
	# Disconnect cleanup clears the live count on both peers.
	if host and success:
		for i in 180:
			await physics_frame
			if not session.have_other:
				break
	print("NETWORK frames=",frames," motion=",motion," catches=",catches)
	quit(0 if success else 1)

func key(down: bool) -> InputEventKey:
	var k := InputEventKey.new()
	k.keycode = KEY_W
	k.pressed = down
	return k
