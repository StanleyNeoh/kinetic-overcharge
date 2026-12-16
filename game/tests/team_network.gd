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
			for i in 70: await physics_frame
		for game in games: game.team_action("fire")
		for i in 24: await physics_frame
		for game in games:
			var me: Dictionary = game.team_state.me
			if me.slot!=slot or me.ammo!=me.capacity-1:
				print("Loadout replication failed ", me.weapon," ",me.ammo)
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
	if not await verify_fragments(host,remote):
		print("Snapshot reassembly failed")
		quit(1)
		return
	print("TEAM_NETWORK eight pilots passed dedicated=",host.dedicated," webrtc=",rtc)
	for game in games: game.offline("")
	host.offline("")
	for i in 10: await physics_frame
	quit(0)

# Deliver fragments at the public RPC boundary in controlled order. Use a
# terminal generation so normal live traffic cannot satisfy these checks.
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
