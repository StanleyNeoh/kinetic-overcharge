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
		games[i].team_action("class",{"role":roles[i%3] if i!=7 else "Hacker"})
	for i in 30: await physics_frame
	var id = remote.multiplayer.get_unique_id()
	for game in games:
		var spawns := []
		for player in game.team_state.players.values():
			if player.position not in spawns: spawns.append(player.position)
		if not game.team_state.active or game.team_state.players[id].role!="Hacker" or spawns.size()!=8:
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
	Input.action_press("forward")
	for slot in 2:
		if slot:
			for game in games: game.team_action("swap")
			for i in 100:
				await physics_frame
				if games.all(func(g): return g.team_state.me.slot == slot and g.team_state.me.cooldown <= 0): break
		for game in games:
			if game.team_state.me.weapon in ["Shotgun","Bow"]:
				game.team_action("charge")
				game.team_action("release_charge")
			else: game.team_action("fire")
		for i in 60:
			await physics_frame
			# A single tap cannot spin up the Minigun. Sustain through its first shot.
			if i < host.teams.combat.SPIN_START-1:
				for game in games:
					if game.team_state.me.weapon == "Minigun": game.team_action("fire")
			if i >= 23 and games.all(func(g): return g.team_state.me.slot == slot and (g.team_state.me.weapon in ["Katana","Bow"] or g.team_state.me.ammo < g.team_state.me.capacity)): break
		for game in games:
			var me: Dictionary = game.team_state.me
			if me.slot!=slot or me.ammo!=me.capacity-int(me.weapon not in ["Katana","Bow"]):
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
	# The spawn decks are 192 m apart. Place an opponent inside the 60 m sphere.
	var contact_id: int = 0
	for key in host.teams.players:
		if host.teams.players[key].team != host.teams.players[hacker_id].team:
			contact_id = key
			break
	hacker.team_view.select_slot(1)
	hacker.pitch = -1.45
	for i in 75:
		await physics_frame
		if hacker.team_state.me.slot == 0 and not hacker.team_state.me.cooldown and i > 12: break
	host.roster[contact_id].position = host.roster[hacker_id].position+Vector3(18,8,0)
	host.roster[contact_id].velocity = Vector3.ZERO
	hacker.team_action("ability")
	hacker.team_action("fire")
	for i in 60:
		await physics_frame
		if games.all(func(g): return g.team_state.beacons.size() == 1): break
	for game in games:
		var state: Dictionary = game.team_state
		var own_team: bool = state.players[game.multiplayer.get_unique_id()].team == state.players[hacker_id].team
		if game.multiplayer.get_unique_id() == contact_id and (not state.scanned):
			printerr("Missing scan warning on scanned client")
			quit(1)
			return
		if state.beacons.size() != 1 or state.beacons[0].own != (game == hacker) or (contact_id in state.contacts) != own_team or (not own_team and not state.contacts.is_empty()):
			printerr("Beacon visibility failed ",state.beacons.size()," ",state.contacts)
			quit(1)
			return
		if state.beacons[0].hp != 45 or state.beacons[0].radius != 60 or not state.beacons[0].normal.is_normalized():
			printerr("Beacon properties failed to replicate")
			quit(1)
			return
	print("TEAM_BEACONS beacon round synchronized on eight clients")
	var rogue = games[2]
	rogue.team_view.select_slot(2)
	# Keep the wave clear of buildings for its full lifetime.
	var shooter = host.roster[rogue.multiplayer.get_unique_id()]
	shooter.position.y += 130.
	shooter.velocity = Vector3.ZERO
	rogue.pitch = .6
	rogue.team_action("ability")
	for i in 60:
		await physics_frame
		if rogue.team_state.me.bomb_loaded: break
	if not rogue.team_state.me.bomb_loaded or rogue.team_state.me.bomb:
		printerr("Bomb round failed to load")
		quit(1)
		return
	rogue.team_action("charge")
	rogue.team_action("release_charge")
	for i in 60:
		await physics_frame
		if games.all(func(g): return g.team_state.orbs.any(func(o): return o.kind == "Bomb" and o.hp == 30)): break
	if not games.all(func(g): return g.team_state.orbs.any(func(o): return o.kind == "Bomb" and o.hp == 30)):
		printerr("Arrow Bomb missing from client snapshots")
		quit(1)
		return
	rogue.team_action("ability")
	var bursts_seen := {}
	var fragments_seen := {}
	var rogue_id: int = rogue.multiplayer.get_unique_id()
	for i in 60:
		await physics_frame
		for g in games:
			if g.team_state.has("fragments"): fragments_seen[g] = true
			# The repeated burst event survives the loss of short-lived projectile snapshots.
			var events: Array = g.team_state.players[rogue_id].get("bursts",[])
			if events.any(func(e): return e[2] == "Bomb") and not g.team_state.orbs.any(func(o): return o.kind == "Bomb"):
				bursts_seen[g] = true
		if bursts_seen.size() == games.size() and fragments_seen.size() == games.size(): break
	print("TEAM_BOMB bursts=",bursts_seen.size()," fragment views=",fragments_seen.size())
	if bursts_seen.size() != games.size() or fragments_seen.size() <= 1:
		printerr("Missing remote Arrow Bomb burst")
		quit(1)
		return
	rogue.team_view.select_slot(1)
	for i in 60:
		await physics_frame
		if rogue.team_state.me.slot == 0 and not rogue.team_state.me.cooldown: break
	rogue.team_action("charge")
	for i in 60:
		await physics_frame
		if rogue.team_state.me.charge == 1: break
	rogue.team_action("release_charge")
	var wave_seen := {}
	for i in 95:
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
	if current.phase!="live" or current.effective!=previous.effective or player.role!="Hacker" or player.slot_id!=previous.players[id].slot_id or player.team!=previous.players[id].team:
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
	remote.team_action("slot_2")
	for i in 30: await physics_frame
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
