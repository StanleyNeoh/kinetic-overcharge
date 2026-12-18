extends "res://tests/delayed_kits.gd"

# Compare the first authoritative strike event with the first snapshot that
# reports death to the defender. No claims about display or input latency.
func _initialize():
	await physics_frame
	host = session()
	guest = session()
	var to_host := []
	var to_guest := []
	host.multiplayer.multiplayer_peer = SlowPeer.new(1,to_host,to_guest)
	guest.multiplayer.multiplayer_peer = SlowPeer.new(2,to_guest,to_host)
	host.begin_host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"sandbox","map":0})
	guest.solo = false
	host.multiplayer.multiplayer_peer.peer_connected.emit(2)
	guest.multiplayer.multiplayer_peer.peer_connected.emit(1)
	for i in 24: await physics_frame
	guest.team_action("team",{"team":1})
	for i in 14: await physics_frame
	host.team_action("launch_room")
	for i in 14: await physics_frame
	host.teams.settings.contact = false
	for distance in [2.4,2.6,4.0]:
		for speed in [0,60]:
			await measure(distance,speed)
	guest.offline("")
	host.offline("")
	print("STRIKE DELAY checks=",checks," failures=",failures)
	quit(int(failures>0))

func measure(distance: float, speed: int):
	var attacker: Dictionary = host.teams.players[1]
	var victim: Dictionary = host.teams.players[2]
	for p in [attacker,victim]:
		host.teams._spawn(p)
		p.body.position = Vector3(0,12.903,96)
		p.body.velocity = Vector3.ZERO
	victim.body.position.z -= distance
	host.yaw = 0
	host.pitch = 0
	for i in 8: await physics_frame
	host.show_menu(false)
	host.team_view.select_slot(3)
	for i in 42: await physics_frame
	print("STATE ",host.equipped_slot," ",host.team_view.open," ",host.menu," ",attacker.body.tool_equipped," ",guest.team_state.players[2].alive)
	check(attacker.body.tool_equipped and guest.team_state.players[2].alive,"equipped and ready")
	attacker.body.velocity = Vector3.FORWARD*speed
	host.team_view.strike()
	var outcome := 0
	var cue := 0
	var death := 0
	for tick in range(1,21):
		await physics_frame
		if not victim.alive and not outcome: outcome = tick
		if not guest.team_state.players[2].alive and not death: death = tick
		for event in guest.team_state.players[1].get("bursts",[]):
			if event[2] == "Strike" and not cue: cue = tick
	print("STRIKE distance=",distance," speed=",speed," host=",outcome," cue=",cue," death=",death)
	check(attacker.melee_cd>0,"strike consumed")
	if distance < 2.5:
		check(outcome>0 and death>=outcome+3 and cue>0,"replicated lethal strike")
	else:
		check(not outcome and not death and not cue,"outside reach")
