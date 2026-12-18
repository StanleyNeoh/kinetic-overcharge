extends SceneTree

var games := []
var rtc := false
var room := Crypto.new().generate_random_bytes(5).hex_encode().to_upper()

func session():
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var game = preload("res://main.tscn").instantiate()
	branch.add_child(game)
	game.code.text = room
	return game

func connect_guest(game):
	if rtc: game.start_rtc(false)
	else: game.join_room()

func _initialize():
	await physics_frame
	rtc = "--webrtc-test" in OS.get_cmdline_user_args()
	var host = session()
	host.dedicated = "--dedicated-test" in OS.get_cmdline_user_args()
	if rtc: host.start_rtc(true)
	else: host.host()
	for i in 30: await physics_frame
	host.team_action("sandbox")
	if not host.dedicated: games.append(host)
	while games.size() < 8:
		var guest = session()
		games.append(guest)
		connect_guest(guest)
		for i in 8: await physics_frame
	for i in 360:
		await physics_frame
		if games.all(func(g): return g.team_state.get("players",{}).size()==8): break
	for game in games:
		if not game.connected or game.team_state.get("players",{}).size()!=8:
			print("Incomplete roster ", game.message)
			quit(1)
			return
	var remote = games.back()
	remote.team_action("pursuit")
	var roles := ["Hacker","Operator","Rogue"]
	for i in games.size():
		games[i].team_action("class",{"role":roles[i%3] if i!=7 else "Rogue"})
	for i in 30: await physics_frame
	var id = remote.multiplayer.get_unique_id()
	for game in games:
		var spawns := []
		for player in game.team_state.players.values():
			if player.position not in spawns: spawns.append(player.position)
		if not game.team_state.active or game.team_state.players[id].role!="Rogue" or spawns.size()!=8:
			print("Missing class, authority or distinct spawns")
			quit(1)
			return
	remote.team_view.aim_latched = true
	for i in 230:
		await physics_frame
		if remote.team_state.me.charge == 1: break
	if remote.team_state.me.charge != 1:
		printerr("Remote sniper scope did not reach full charge")
		quit(1)
		return
	remote.team_view.aim_latched = false
	for i in 30:
		await physics_frame
		if remote.team_state.me.charge == 0: break
	if remote.team_state.me.charge != 0:
		printerr("Remote sniper charge stuck on unscope")
		quit(1)
		return
	var origins := {}
	for i in games.size():
		var game = games[i]
		origins[game.multiplayer.get_unique_id()] = game.pilot.position
		game.yaw = wrapf(game.yaw + (i-3.5)*0.055,-PI,PI)
		game.pitch = 0.05+i*0.02
	# Wait for host confirmation before starting the timed movement segment.
	for game in games:
		if game.team_state.me.weapon == "Autocannon": game.team_action("charge")
	for i in 90:
		await physics_frame
		if games.all(func(g): return g.team_state.me.weapon != "Autocannon" or g.team_state.me.charge == 1): break
	Input.action_press("forward")
	for slot in 2:
		if slot:
			for game in games: game.team_action("swap")
			for i in 100:
				await physics_frame
				if games.all(func(g): return g.team_state.me.slot == slot and g.team_state.me.cooldown <= 0): break
		for game in games:
			game.team_action("release_charge" if game.team_state.me.weapon == "Autocannon" else "fire")
		for i in 60:
			await physics_frame
			if i >= 23 and games.all(func(g): return g.team_state.me.slot == slot and (g.team_state.me.weapon == "Katana" or g.team_state.me.ammo < g.team_state.me.capacity)): break
		for game in games:
			var me: Dictionary = game.team_state.me
			if me.slot!=slot or me.ammo!=me.capacity-int(me.weapon != "Katana"):
				var actor: int = game.multiplayer.get_unique_id()
				var actual: Dictionary = host.view_for(actor).me
				print("Loadout replication failed ", me.weapon," ",me.ammo," slot=",me.slot," expected=",slot,
					" host=",actual.weapon," ",actual.ammo," tick=",host.chase_ticks,
					" seen=",game.last_team_tick," assembling=",game.assembling_tick," parts=",game.fragments.keys(),
					" wait=",game.snapshot_wait," repair=",host.snapshot_replies.get(actor,-1))
				quit(1)
				return
	Input.action_release("forward")
	for game in games:
		for member in origins:
			var pos: Vector3 = game.team_state.players[member].position
			if absf(pos.z-origins[member].z)<1.0:
				print("Movement missing from roster")
				quit(1)
				return
	print("TEAM_PLAY moving=8 loadouts=6")
	var hacker = games[3]
	var hacker_id = hacker.multiplayer.get_unique_id()
	# The spawn decks are 192 m apart. Place an opponent inside the 90 m sphere.
	var contact_id: int = 0
	for key in host.teams.players:
		if host.teams.players[key].team != host.teams.players[hacker_id].team:
			contact_id = key
			break
	hacker.team_view.select_slot(1)
	hacker.team_action("charge_beacon")
	for i in 90:
		await physics_frame
		if hacker.team_state.me.beacon_speed >= 10.: break
	# Keep the target inside the beacon radius and near the apex of its arc
	# during Stall acquisition, even when eight clients delay the aim update.
	host.roster[contact_id].position = host.roster[hacker_id].position+Vector3(18,22,0)
	host.roster[contact_id].velocity = Vector3.ZERO
	for count in range(1,4):
		hacker.team_action("throw_beacon" if count == 1 else "ability")
		for j in 45:
			await physics_frame
			if host.teams.combat.beacons.size() >= count: break
	hacker.team_action("ability")
	for i in 60:
		await physics_frame
		if games.all(func(g): return g.team_state.beacons.size() == 3): break
	for game in games:
		var state: Dictionary = game.team_state
		var own_team: bool = state.players[game.multiplayer.get_unique_id()].team == state.players[hacker_id].team
		if game.multiplayer.get_unique_id() == contact_id and (not state.scanned or state.get("beacon_multiplier",0.) != 1.5):
			printerr("Missing initial damage warning on scanned client")
			quit(1)
			return
		if state.beacons.size() != 3 or state.beacons[0].own != (game == hacker) or (contact_id in state.contacts) != own_team or (not own_team and not state.contacts.is_empty()):
			printerr("Beacon visibility failed ",state.beacons.size()," ",state.contacts)
			quit(1)
			return
		if state.beacons.any(func(b): return b.time <= 25. or b.time > 30. or b.hp != 45):
			printerr("Thrown and placed beacon lifetimes failed to replicate")
			quit(1)
			return
	print("TEAM_BEACONS three per Hacker synchronized on eight clients")
	var contact = host.roster[contact_id]
	var head_test_position: Vector3 = contact.position
	hacker.team_view.select_slot(2)
	# Keep the head stationary while the reliable ability press is in transit.
	for i in 60:
		if not contact.frozen:
			contact.position = head_test_position
			contact.velocity = Vector3.ZERO
		var aim: Vector3 = host.roster[hacker_id].position.direction_to(contact.position)
		hacker.yaw = atan2(-aim.x,-aim.z)
		hacker.pitch = asin(aim.y)
		if i == 8: hacker.team_action("ability")
		await physics_frame
		if i >= 35 and games.all(func(g): return g.team_state.players[contact_id].freeze): break
	for game in games:
		var target: Dictionary = game.team_state.players[contact_id]
		if not target.tracked or target.slow != 1. or not target.freeze:
			printerr("Stall replication failed ",target.slow)
			quit(1)
			return
		if game.multiplayer.get_unique_id() == contact_id and game.pilot.motion_rate >= 1.:
			printerr("Stall missing from movement prediction")
			quit(1)
			return
	print("TEAM_STALL instant freeze synchronized on eight clients")
	remote.pitch = .6
	remote.team_action("charge")
	for i in 60:
		await physics_frame
		if remote.team_state.me.charge == 1: break
	remote.team_action("release_charge")
	var wave_seen := {}
	for i in 45:
		await physics_frame
		for game in games:
			for orb in game.team_state.orbs:
				if orb.kind == "Wave": wave_seen[game] = orb.axis
		if wave_seen.size() == games.size(): break
	if wave_seen.size() != games.size() or not wave_seen.values().all(func(axis): return axis.is_equal_approx(wave_seen[remote])):
		printerr("Katana wave replication failed ",wave_seen.size())
		quit(1)
		return
	print("TEAM_WAVE synchronized on ",wave_seen.size()," pilots")
	if not await smoke_sync(remote,id):
		quit(1)
		return
	host.team_action("settings",{"mode":"elimination" if "--rounds" in OS.get_cmdline_user_args() else "lts"})
	host.team_action("start")
	for i in 90: await physics_frame
	var previous: Dictionary = remote.team_state.duplicate(true)
	if previous.phase!="live":
		print("Missing live state")
		quit(1)
		return
	remote.offline("")
	for i in 40: await physics_frame
	if games[0].team_state.players.get(id,{}).get("online",false):
		quit(1)
		return
	connect_guest(remote)
	for i in 240:
		await physics_frame
		if remote.team_state.get("players",{}).size()==8: break
	if not remote.connected or remote.team_state.get("players",{}).size()!=8:
		print("Rejoin failed ",remote.message)
		quit(1)
		return
	var current: Dictionary = remote.team_state
	var player: Dictionary = current.players[remote.multiplayer.get_unique_id()]
	if current.phase!="live" or current.effective!=previous.effective or player.role!="Rogue" or player.slot_id!=previous.players[id].slot_id or player.team!=previous.players[id].team:
		print("Lost match identity or team resources")
		quit(1)
		return
	var manager = games[0]
	remote.team_action("lobby")
	for i in 6: await physics_frame
	assert(not host.in_lobby)
	manager.team_action("lobby")
	for i in 20: await physics_frame
	assert(games.all(func(g): return g.in_lobby and g.panel.lobby_card.visible and g.lobby_size == 8))
	manager.team_action("select_room",{"mode":"elimination","map":1})
	for i in 16: await physics_frame
	assert(remote.lobby_map == 1 and remote.lobby_mode == "elimination")
	manager.team_action("launch_room")
	for i in 60: await physics_frame
	for game in games:
		assert(game.connected and not game.in_lobby and game.arena_id == 1)
		assert(game.team_state.phase == "live" and game.team_state.settings.mode == "elimination")
		assert(game.team_state.players.size() == 8 and game.pilot.arena_id == 1)
	print("LOBBY changed map and mode with 8 pilots")
	if not await verify_fragments(host,remote):
		print("Snapshot reassembly failed")
		quit(1)
		return
	print("TEAM_NETWORK eight pilots passed dedicated=",host.dedicated," webrtc=",rtc)
	for game in games:
		if game != host: game.offline("")
	for i in 10: await physics_frame
	host.offline("")
	for i in 10: await physics_frame
	quit(0)

# Deliver fragments at the public RPC boundary in controlled order. Use a
# terminal generation so normal live traffic cannot satisfy these checks.
func smoke_sync(remote, id: int) -> bool:
	var listeners := []
	var received := []
	for game in games:
		var fx = preload("res://flight_fx.gd").new()
		fx.active = true
		listeners.append(fx)
		var cues := []
		received.append(cues)
		fx.ability_cue.connect(func(kind,at,own):
			if kind == "Smoke": cues.append([at,own]))
	remote.team_action("slot_1")
	remote.team_action("ability")
	var synced := true
	# Allow for round-trip latency before the first cloud snapshot.
	for tick in 100:
		await physics_frame
		for i in games.size():
			var state: Dictionary = games[i].team_state
			for repeat in 2:
				listeners[i].combat(id,state.players[id],games[i]==remote,true)
			if state.clouds.is_empty():
				if received[i].size(): synced = false
			elif not state.clouds[0].has("decoy") or received[i] != [[state.clouds[0].position,games[i]==remote]]:
				synced = false
		if tick >= 30 and games.all(func(g): return g.team_state.clouds and g.team_state.clouds[0].get("decoy",{}).get("flying",false)): break
	for fx in listeners: fx.free()
	synced = synced and received.all(func(cues): return cues.size()==1)
	synced = synced and games.all(func(g): return g.team_state.clouds and g.team_state.clouds[0].get("decoy",{}).get("flying",false))
	print("TEAM_SMOKE audio, cloud and decoy flight synced=",synced," listeners=",received.size())
	if not synced: print("Smoke receipts ",received," cloud counts ",games.map(func(g): return g.team_state.clouds.size()))
	return synced

func verify_fragments(host, remote) -> bool:
	var state: Dictionary = remote.team_state.duplicate(true)
	state.probe = Crypto.new().generate_random_bytes(2600)
	var raw := var_to_bytes(state)
	var packet := raw.compress(host.CODEC)
	var parts := ceili(float(packet.size())/host.PART_BYTES)
	var tick := 1000000
	var first := packet.slice(0,host.PART_BYTES)
	remote.sync_teams(tick,raw.size(),parts,0,first)
	remote.sync_teams(tick+1,raw.size(),parts,0,first)
	remote.sync_teams(tick+1,raw.size(),parts,0,first)
	for index in range(parts-1,0,-1):
		var start: int = index*host.PART_BYTES
		var chunk := packet.slice(start,start+host.PART_BYTES)
		remote.sync_teams(tick,raw.size(),parts,index,chunk)
		remote.sync_teams(tick+1,raw.size()+1,parts,index,chunk)
		if index!=1: remote.sync_teams(tick+1,raw.size(),parts,index,chunk)
	if remote.team_state.has("probe"): return false
	remote.sync_teams(tick+2,raw.size(),1,0,packet)
	remote.sync_teams(tick+1,raw.size(),parts,1,packet.slice(host.PART_BYTES,2*host.PART_BYTES))
	if remote.team_state.get("probe")!=state.probe: return false
	for i in 2: await physics_frame
	return remote.team_state.get("probe")==state.probe
