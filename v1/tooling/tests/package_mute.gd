extends "package_recovery.gd"

func _initialize():
	await physics_frame
	var host = client()
	var listener = client()
	var speaker = client()
	var code := Crypto.new().generate_random_bytes(8).hex_encode()
	for game in [host,listener,speaker]: game.code.text = code
	host.host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"lts","map":0})
	listener.join_room()
	speaker.join_room()
	if not await wait_for_state(func(): return listener.in_lobby and speaker.in_lobby,"lobby"): return
	listener.team_action("team",{"team":0})
	speaker.team_action("team",{"team":1})
	if not await wait_for_state(func(): return host.roster.size() == 3,"three seats"): return
	host.team_action("launch_room")
	if not await wait_for_state(func(): return listener.team_state.get("phase") == "live" and speaker.team_state.get("phase") == "live","match"): return
	var raw := PackedByteArray()
	raw.resize(speaker.chat.FRAMES*2)
	var old: int = speaker.multiplayer.get_unique_id()
	var slot: int = host.teams.players[old].slot_id
	speaker.chat.begin_voice.rpc_id(1,raw,false)
	if not await wait_for_state(func(): return old in listener.chat.streams and old in host.chat.streams,"both receive"): return
	listener.chat.toggle_mute(old)
	speaker.offline("")
	if not await wait_for_state(func(): return not host.teams.players[old].body and old not in listener.chat.streams,"reserved"): return
	speaker.join_room()
	if not await wait_for_state(func(): return speaker.team_state.get("phase") == "live","rejoined"): return
	var id: int = speaker.multiplayer.get_unique_id()
	if not await wait_for_state(func(): return id != old and id in listener.chat.muted and old not in listener.chat.muted and host.teams.players[id].slot_id == slot,"mute followed seat"): return
	speaker.chat.begin_voice.rpc_id(1,raw,false)
	if not await wait_for_state(func(): return id in host.chat.streams,"unmuted host receives"): return
	for i in 12: await physics_frame
	if id in listener.chat.streams or id in listener.chat.voice_until:
		printerr("FAIL muted listener received voice")
		quit(1)
		return
	listener.chat.toggle_mute(id)
	speaker.chat.begin_voice.rpc_id(1,raw,false)
	if not await wait_for_state(func(): return id in listener.chat.streams,"unmute restores voice"): return
	speaker.offline("")
	listener.offline("")
	host.offline("")
	await create_timer(.3).timeout
	print("PACKAGED MUTE passed")
	quit()
