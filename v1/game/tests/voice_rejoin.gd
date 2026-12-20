extends "res://tests/peer_soak.gd"

func _initialize():
	await physics_frame
	var host = session()
	var guest = session()
	var upstream := []
	var downstream := []
	var server := Link.new(1,upstream,downstream)
	host.multiplayer.multiplayer_peer = server
	host.begin_host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"lts","map":0})
	var raw := PackedByteArray()
	raw.resize(host.chat.FRAMES*2)
	for id in [2,3,4]:
		server.remote_id = id
		var client := Link.new(id,downstream,upstream)
		guest.solo = false
		guest.multiplayer.multiplayer_peer = client
		server.peer_connected.emit(id)
		client.peer_connected.emit(1)
		for i in 18: await physics_frame
		if id == 2:
			guest.team_action("team",{"team":1})
			for i in 8: await physics_frame
			host.team_action("launch_room")
		for i in 24: await physics_frame
		check(host.teams.players.has(id) and guest.connected,"guest connected")
		guest.chat.begin_voice.rpc_id(1,raw,false)
		for i in 6: await physics_frame
		if id == 2:
			check(host.chat.voice_until.has(id),"initial voice")
			host.chat.toggle_mute(id)
		check(host.chat.muted.size()==1 and host.chat.muted.has(id),"mute follows returning pilot")
		check(not host.chat.voice_until.has(id),"no audio on return")
		guest.chat.begin_voice.rpc_id(1,raw,true)
		for i in 6: await physics_frame
		check(not host.chat.voice_until.has(id),"team channel isolated")
		server.peer_disconnected.emit(id)
		guest.multiplayer.server_disconnected.emit()
		upstream.clear()
		downstream.clear()
		for i in 12: await physics_frame
		check(not host.chat.streams.has(id),"release disconnected speaker")
	host.offline("")
	check(host.chat.muted.is_empty(),"separate rooms have independent mute lists")
	await create_timer(.3).timeout
	print("VOICE REJOIN checks=",checks," failures=",failures)
	quit(int(failures>0))
