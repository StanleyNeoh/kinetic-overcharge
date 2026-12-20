extends "res://tests/team_network.gd"

var updates: Array[PackedByteArray] = []

func record_roster(sender: int, message: PackedByteArray):
	if sender == 1: updates.append(message)

func verify_delivery(observer) -> bool:
	if updates.is_empty() or observer.fragments.size() != 1: return false
	var packet: PackedByteArray = updates.back()
	var accepted: int = observer.last_team_tick
	if packet.decode_s64(4) != accepted: return false
	# Even a well-formed packet may not move state forward from a guest.
	var forged := packet.duplicate()
	forged.encode_s64(4,accepted+1)
	observer.receive_roster(2,forged)
	if observer.last_team_tick != accepted: return false
	# Delayed delivery after a newer state must not roll back the roster.
	var stale := packet.duplicate()
	stale.encode_s64(4,accepted-1)
	observer.receive_roster(1,stale)
	return observer.last_team_tick == accepted and observer.fragments.size() == 1

func consistent(host) -> bool:
	var expected: Dictionary = host.teams.public_roster()
	if expected.size() != games.size(): return false
	for game in games:
		var rows: Dictionary = game.team_state.get("players",{})
		if rows.size() != expected.size(): return false
		for id in expected:
			if not rows.has(id) or rows[id].team != expected[id].team or rows[id].slot_id != expected[id].slot_id or not rows[id].online:
				return false
	return true

func recover_ammo(host, observer) -> bool:
	var id: int = observer.multiplayer.get_unique_id()
	var pilot: Dictionary = host.teams.players[id]
	host.teams.action(id,"class",{"role":"Operator"})
	host.teams.action(id,"slot_1",{})
	for i in 90:
		await physics_frame
		var me: Dictionary = observer.team_state.me
		if me.weapon == "Rocket launcher" and me.cooldown <= 0: break
	if observer.team_state.me.weapon != "Rocket launcher" or observer.team_state.me.ammo != 6: return false
	# Hold a partial newer generation open throughout the normal firing
	# deadline. There is no membership change to trigger a roster update.
	var partial := PackedByteArray()
	partial.resize(host.PART_BYTES)
	observer.sync_teams(host.chase_ticks+240,2048,2,0,partial)
	updates.clear()
	observer.multiplayer.peer_packet.connect(record_roster)
	observer.team_action("fire")
	for i in 60:
		await physics_frame
		if observer.team_state.me.ammo == 5: break
	observer.multiplayer.peer_packet.disconnect(record_roster)
	if pilot.ammo[0] != 5 or observer.team_state.me.ammo != 5 or updates.is_empty():
		print("Ammo host=",pilot.ammo[0]," guest=",observer.team_state.me.ammo," replies=",updates.size())
		return false
	if observer.fragments.size() != 1 or not host.snapshot_replies.has(id): return false
	# A second real request may already be queued by the time the first
	# response reaches the guest. Start this check after that send.
	for i in host.SNAPSHOT_RETRY:
		if host.snapshot_replies[id] <= host.chase_ticks: break
		await physics_frame
	var scheduled: int = host.snapshot_replies[id]
	host.receive_roster(id,host.SNAPSHOT_REQUEST.to_ascii_buffer())
	var retry: int = host.snapshot_replies[id]
	print("ROSTER scheduled=",scheduled," now=",host.chase_ticks," retry=",retry)
	if retry < scheduled+host.SNAPSHOT_RETRY or retry <= host.chase_ticks: return false
	host.receive_roster(id,host.SNAPSHOT_REQUEST.to_ascii_buffer())
	host.receive_roster(-1,host.SNAPSHOT_REQUEST.to_ascii_buffer())
	if host.snapshot_replies[id] != retry or host.snapshot_replies.has(-1): return false
	for i in 45:
		if observer.last_team_tick >= retry: break
		await physics_frame
	if observer.last_team_tick < retry or observer.team_state.me.ammo != 5: return false
	observer.assembling_tick = observer.last_team_tick
	observer.fragments.clear()
	print("ROSTER recovered ammo=5")
	return true

func settle(host) -> bool:
	for i in 180:
		await physics_frame
		if consistent(host): return true
	printerr("FAIL roster at ",games.size()," pilots")
	print("Expected ",host.teams.players.size()," slots at tick ",host.chase_ticks)
	for game in games:
		var rows: Dictionary = game.team_state.get("players",{})
		print("Observed ",rows.size()," rows at tick ",game.last_team_tick," assembling ",game.assembling_tick,
			" fragments ",game.fragments.keys(),"/",game.assembling_count," connected=",game.connected," lobby=",game.in_lobby)
		for id in host.teams.players:
			var p = host.teams.players[id]
			var row: Dictionary = rows.get(id,{})
			if row.get("team") != p.team or row.get("slot_id") != p.slot_id or not row.get("online",false):
				print("Mismatch slot ",p.slot_id," expected team ",p.team," observed ",row.get("team"),"/",row.get("slot_id"),"/",row.get("online"))
	quit(1)
	return false

func _initialize():
	await physics_frame
	var host = session()
	host.dedicated = "--dedicated-test" in OS.get_cmdline_user_args()
	host.host()
	for i in 30: await physics_frame
	host.team_action("sandbox")
	if not host.dedicated: games.append(host)
	while games.size() < 8:
		# A newer snapshot can be in flight before an earlier reliable
		# membership change arrives. Leave it incomplete on one observer.
		var observer = games[0] if games.size() == 5 and host.dedicated else null
		if observer:
			observer.multiplayer.peer_packet.connect(record_roster)
			var partial := PackedByteArray()
			partial.resize(host.PART_BYTES)
			observer.sync_teams(host.chase_ticks+240,2048,2,0,partial)
		var pilot = session()
		games.append(pilot)
		connect_guest(pilot)
		if not await settle(host): return
		if observer:
			if not verify_delivery(observer):
				printerr("FAIL membership delivery, authority or snapshot ordering")
				quit(1)
				return
			observer.multiplayer.peer_packet.disconnect(record_roster)
			observer.assembling_tick = observer.last_team_tick
			observer.fragments.clear()
		if games.size() == 6 and "--churn" in OS.get_cmdline_user_args():
			for cycle in 30:
				var returning = games.pop_back()
				returning.offline("")
				if not await settle(host): return
				games.append(returning)
				connect_guest(returning)
				if not await settle(host): return
				print("ROSTER cycle=",cycle+1," tick=",host.chase_ticks)
	if not await recover_ammo(host,games.back()):
		printerr("FAIL stale ammo recovery")
		quit(1)
		return
	var peer: ENetMultiplayerPeer = host.multiplayer.multiplayer_peer
	peer.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA)
	peer.host.pop_statistic(ENetConnection.HOST_TOTAL_RECEIVED_DATA)
	var start := Time.get_ticks_usec()
	Input.action_press("forward")
	for i in 120: await physics_frame
	Input.action_release("forward")
	var elapsed := Time.get_ticks_usec()-start
	var sent := int(peer.host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA))
	var received := int(peer.host.pop_statistic(ENetConnection.HOST_TOTAL_RECEIVED_DATA))
	print("ENET TRAFFIC usec=",elapsed," sent=",sent," received=",received)
	if not consistent(host) or sent <= 0 or received <= 0:
		quit(1)
		return
	var returning = games.pop_back()
	var peer_id_before_departure: int = returning.multiplayer.get_unique_id()
	returning.offline("")
	if not await settle(host): return
	if host.snapshot_replies.has(peer_id_before_departure):
		quit(1)
		return
	games.append(returning)
	connect_guest(returning)
	if not await settle(host): return
	for game in games:
		if game != host: game.offline("")
	host.offline("")
	print("ROSTER TRAFFIC passed dedicated=",host.dedicated)
	quit()
