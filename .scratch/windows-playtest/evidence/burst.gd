extends "res://tests/team_network.gd"

func _initialize():
	await physics_frame
	var host = session()
	host.host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"lts","map":0})
	var enemy = session()
	var ally = session()
	var viewer = session()
	for guest in [enemy,ally,viewer]:
		connect_guest(guest)
		for frame in 120:
			await physics_frame
			if guest.in_lobby: break
		assert(guest.in_lobby and guest.spectating)
	enemy.team_action("team",{"team":1})
	ally.team_action("team",{"team":0})
	for frame in 15: await physics_frame
	host.team_action("launch_room")
	for frame in 15: await physics_frame
	assert(host.team_state.phase == "live" and viewer.spectating)
	ally.chat.setup_capture()
	var index := AudioServer.get_bus_index(ally.chat.mic.bus)
	assert(index > 0 and AudioServer.is_bus_mute(index))
	assert(AudioServer.get_bus_effect(index,0) == ally.chat.capture and not ally.chat.mic.playing)
	var samples := PackedVector2Array()
	samples.resize(960)
	samples.fill(Vector2.ONE*.25)
	var raw: PackedByteArray = ally.chat.encode(samples)
	assert(raw.size() == 640 and raw.decode_s16(0) == 8192)
	ally.chat.send_text("hold the base",true)
	ally.chat.submit_voice.rpc_id(1,raw)
	viewer.chat.submit_voice.rpc_id(1,raw)
	viewer.chat.submit_text.rpc_id(1,"spectator",true)
	for frame in 12: await physics_frame
	assert(host.chat.lines.size() == 1 and ally.chat.lines.size() == 1)
	assert(enemy.chat.lines.is_empty() and viewer.chat.lines.is_empty())
	assert(host.chat.streams.size() == 1 and enemy.chat.streams.is_empty() and viewer.chat.streams.is_empty())
	host.chat.send_text("go",false)
	host.chat.relay_voice(1,raw)
	for frame in 12: await physics_frame
	print("voice ally ",ally.chat.streams.keys()," enemy ",enemy.chat.streams.keys()," viewer ",viewer.chat.streams.keys()," ally team ",ally.chat.has_team()," host recipients ",host.chat.recipients(1,true)," ally id ",ally.multiplayer.get_unique_id())
	for frame in 60: await physics_frame
	print("after delay ",ally.chat.streams.size())
	for frame in 30:
		host.chat.relay_voice(1,raw)
		await physics_frame
	print("after burst ",ally.chat.streams.size()," enemy ",enemy.chat.streams.size()," spectator ",viewer.chat.streams.size())
	assert(enemy.chat.lines.size() == 1 and viewer.chat.lines.size() == 1)
	assert(ally.chat.lines.size() == 2 and host.chat.lines.size() == 2)
	host.chat.open(true)
	assert(host.chat.editing and host.input_frame()[3] == 0)
	host.team_action("lobby")
	for frame in 12: await physics_frame
	assert(not host.chat.editing and ally.chat.lines.is_empty() and host.chat.streams.is_empty())
	print("COMMUNICATIONS OK")
	quit()
