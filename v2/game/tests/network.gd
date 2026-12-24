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
				if session.events != ["catch", "swap"]:
					print("Expected dedicated catch and swap, got ", session.events)
					quit(1)
					return
				for j in 60: await physics_frame
				print("SERVER catches=1")
				quit(0)
				return
		quit(1)
		return
	var frames := 0
	var motion := false
	var fired := false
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
		# Both pilots shoot into clear sky after the catch. The guest must see
		# authoritative ammo consumption without changing the pursuit score.
		if frames==36: session.team_action("class",{"role":"Hacker"})
		if frames==48: session.team_view.select_slot(1)
		if frames==68:
			session.pitch = 1.3
			session.team_action("fire")
		var kit: Dictionary = session.team_state.get("me",{})
		if kit.get("weapon")=="Sniper" and kit.ammo<kit.capacity: fired = true
		if session.opponent.position.distance_to(session.pilot.position)<1.9 and frames>19:
			motion = true
		frames += 1
		if frames>=100:
			break
	var success: bool = frames >= 100 and fired and motion and session.count == 1
	print("Room tuning ", session.pilot.tuning)
	if "--expect-quick" in OS.get_cmdline_user_args():
		success = success and session.pilot.tuning == "quick"
	var catches: int = session.count
	if host and success:
		for i in 90:
			await physics_frame
			if session.other(1).position.distance_to(session.other(1).spawn)<1: break
		var a = session.pilot
		var b = session.other(1)
		a.position = Vector3(-0.65,90,0)
		b.position = Vector3(0.65,90,1.95)
		a.velocity = Vector3.RIGHT*80
		b.velocity = Vector3.LEFT*80
		await physics_frame
		print("Swept catches ", session.count)
		success = session.count == 2
		await physics_frame
		session.arena.box(Vector3(0,90,0),Vector3(0.1,5,5),Color.WHITE)
		a.position = Vector3(-0.9,90,0)
		b.position = Vector3(0.9,90,0)
		a.velocity = Vector3.ZERO
		b.velocity = Vector3.ZERO
		for i in 5: await physics_frame
		success = success and session.count == 2
		a.position.z = 5
		b.position.z = 5
		for i in 5: await physics_frame
		success = success and session.count == 3
		session.change_mode(false)
		await physics_frame
		session.change_mode(false)
		await physics_frame
		success = success and session.count == 0
		session.change_mode(false)
		b.position.x = 4
		await physics_frame
		b.position.x = 0.9
		await physics_frame
		session.change_mode(false)
		await physics_frame
		print("Catch after free pursuit ", session.count)
		success = success and session.count == 1
		session.change_mode(true)
		for i in 5: await physics_frame
		success = success and session.count == 0
		a.position = Vector3(session.Catalog.LIMITS[session.arena_id]+20,90,0)
		a.outside = 3
		await physics_frame
		success = success and a.position == a.spawn
		session.change_mode(false)
		session.change_mode(false)
	elif not host and not "--dedicated-test" in OS.get_cmdline_user_args():
		Input.action_press("reset")
		await physics_frame
		Input.action_release("reset")
		for i in 65: await physics_frame
	if not "--dedicated-test" in OS.get_cmdline_user_args():
		print("After swap ",session.tag," ",session.count," ",session.pilot.safe)
		success = success and session.tag and session.count == 0 and session.hunter != 1 and session.pilot.safe
		success = success and session.events == ["catch","reset","catch","catch","free","tag","free","tag","catch","swap","death","free","tag"]
		var feed: Array = session.team_view.death_feed
		success = success and feed.size() == 1 and feed[0].victim == session.pilot_name(1,1) \
			and feed[0].cause == "Out of bounds" and not feed[0].has("killer")
	else:
		success = success and not session.pilot.safe
	if "--dedicated-test" in OS.get_cmdline_user_args():
		var first_guest: bool = session.hunter == session.multiplayer.get_unique_id()
		for i in 20: await physics_frame
		if first_guest:
			var swap := InputEventAction.new()
			swap.action = "swap"
			swap.pressed = true
			Input.parse_input_event(swap)
		for i in 40: await physics_frame
		success = success and session.have_other and session.count == 0
		success = success and first_guest != (session.hunter == session.multiplayer.get_unique_id())
		success = success and session.events == ["catch", "swap"]
	# Keep the room alive until the guest has taken its own 100-frame sample.
	# Disconnect cleanup clears the live count on both peers.
	if host and success:
		for i in 180:
			await physics_frame
			if not session.have_other:
				break
	print("NETWORK frames=",frames," motion=",motion," armed=",fired," catches=",catches)
	quit(0 if success else 1)

func key(down: bool) -> InputEventKey:
	var k := InputEventKey.new()
	k.keycode = KEY_W
	k.pressed = down
	return k
