extends "res://tests/team_network.gd"

func _initialize():
	create_timer(16.0).timeout.connect(func(): quit(1))
	await physics_frame
	var host = session()
	rtc = "--webrtc-test" in OS.get_cmdline_user_args()
	if rtc:
		OS.set_environment("KO_ICE_SERVERS","[]")
		host.start_rtc(true)
	else: host.host()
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
	ally.settings.open()
	ally.settings.callsign.text = "Falcon"
	ally.settings.close()
	enemy.rename_pilot.rpc_id(1,"Falcon")
	for frame in 6: await physics_frame
	var ally_name: String = viewer.pilot_names[ally.multiplayer.get_unique_id()]
	assert(ally_name.begins_with("Falcon") and viewer.pilot_names[enemy.multiplayer.get_unique_id()] != ally_name)
	assert(host.pilot_names == viewer.pilot_names)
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
	ally.chat.begin_voice.rpc_id(1,raw)
	viewer.chat.submit_voice.rpc_id(1,raw)
	viewer.chat.submit_text.rpc_id(1,"spectator",true)
	for frame in 12: await physics_frame
	assert(host.chat.lines.size() == 1 and ally.chat.lines.size() == 1)
	assert(enemy.chat.lines.is_empty() and viewer.chat.lines.is_empty())
	assert(host.chat.streams.size() == 1 and enemy.chat.streams.is_empty() and viewer.chat.streams.is_empty())
	host.chat.send_text("go",false)
	host.chat.relay_voice(1,raw)
	for frame in 12: await physics_frame
	assert(ally.chat.streams.size() == 1 and enemy.chat.streams.is_empty())
	assert(enemy.chat.lines.size() == 1 and viewer.chat.lines.size() == 1)
	assert(ally.chat.lines.size() == 2 and host.chat.lines.size() == 2)
	var burst_start := Time.get_ticks_msec()
	for frame in 25:
		host.chat.relay_voice(1,raw)
		ally.chat.submit_voice.rpc_id(1,raw)
		await create_timer(.02).timeout
	assert(ally.chat.voice_until.size()==1 and host.chat.voice_until.size()==1)
	assert(host.chat.voice_until.values().front() > burst_start + 320)
	assert(ally.chat.voice_until.values().front() > burst_start + 320)
	assert(enemy.chat.streams.is_empty() and viewer.chat.streams.is_empty())
	viewer.chat.begin_voice.rpc_id(1,raw,false)
	host.chat.relay_voice(1,raw,false)
	for frame in 60:
		await physics_frame
		if enemy.chat.streams.size() == 2 and viewer.chat.streams.size() == 1: break
	assert(enemy.chat.streams.size() == 2 and viewer.chat.streams.size() == 1)
	assert(host.chat.streams.has(viewer.multiplayer.get_unique_id()))
	assert("Falcon" in host.chat.lines[0])
	# The room keeps the reserved slot while the transport ID changes.
	var old_id := int(ally.multiplayer.get_unique_id())
	host.chat.toggle_mute(old_id)
	enemy.chat.toggle_mute(old_id)
	ally.offline("")
	for frame in 40: await physics_frame
	assert(not host.chat.streams.has(old_id) and not enemy.pilot_names.has(old_id))
	connect_guest(ally)
	for frame in 240:
		await physics_frame
		if ally.connected and ally.team_state.get("phase","") == "live": break
	assert(ally.connected and ally.team_state.get("phase","") == "live")
	var new_id := int(ally.multiplayer.get_unique_id())
	for frame in 60:
		await physics_frame
		if enemy.chat.muted.has(new_id): break
	assert(host.chat.muted.has(new_id) and enemy.chat.muted.has(new_id))
	ally.chat.begin_voice.rpc_id(1,raw,false)
	for frame in 60:
		await physics_frame
		if viewer.chat.streams.has(new_id): break
	assert(viewer.chat.streams.has(new_id))
	assert(not host.chat.streams.has(new_id) and not enemy.chat.streams.has(new_id))
	enemy.chat.toggle_mute(new_id)
	ally.chat.begin_voice.rpc_id(1,raw,false)
	for frame in 60:
		await physics_frame
		if enemy.chat.streams.has(new_id): break
	assert(enemy.chat.streams.has(new_id) and not host.chat.streams.has(new_id))
	print("COMMUNICATIONS rejoin mute passed")
	host.chat.open(true)
	assert(host.chat.editing and host.input_frame()[3] == 0)
	host.team_action("lobby")
	for frame in 12: await physics_frame
	assert(not host.chat.editing and ally.chat.lines.is_empty() and host.chat.streams.is_empty())
	for guest in [ally,enemy,viewer]: guest.offline("")
	for frame in 10: await physics_frame
	assert(host.inbox.is_empty() and host.lobby_size == 1)
	host.offline("")
	print("COMMUNICATIONS OK")
	quit()
