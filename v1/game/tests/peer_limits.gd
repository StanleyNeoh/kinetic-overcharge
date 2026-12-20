extends "res://tests/peer_rematch.gd"

func _initialize():
	create_timer(15.).timeout.connect(func(): quit(1))
	await physics_frame
	var host = session()
	var guest = session()
	var to_host := []
	var to_guest := []
	host.multiplayer.multiplayer_peer = MemoryPeer.new(1,to_host,to_guest)
	guest.multiplayer.multiplayer_peer = MemoryPeer.new(2,to_guest,to_host)
	host.begin_host()
	host.team_action("sandbox")
	guest.solo = false
	host.multiplayer.multiplayer_peer.peer_connected.emit(2)
	guest.multiplayer.multiplayer_peer.peer_connected.emit(1)
	for i in 12: await physics_frame
	var defaults = host.teams.settings.duplicate()
	guest.team_action("settings",{"duration":90,"impact":false})
	for i in 8: await physics_frame
	check(guest.message == "Host only" and host.teams.settings == defaults,"guest cannot edit rules")
	for enabled in [false,true]:
		host.team_action("sandbox")
		host.team_action("settings",{"contact":enabled})
		for id in [1,2]:
			var side := 1 if id == 1 else -1
			host.roster[id].position = Vector3(-.6*side,120,0)
			host.roster[id].velocity = Vector3.RIGHT*20*side
		for i in 12: await physics_frame
		for id in [1,2]:
			var body = host.roster[id]
			var mirrored = guest.team_state.players[id]
			check((body.hp < 100) == enabled,"contact damage follows setting")
			check(signf(mirrored.velocity.x) == signf(body.velocity.x) and signf(mirrored.position.x) == signf(body.position.x),"contact movement replicated")
		check(is_equal_approx(guest.pilot.hp,host.roster[2].hp),"contact health reconciled")
	for knockback in [false,true]:
		host.team_action("sandbox")
		host.team_action("settings",{"contact":false,"knockback":knockback})
		host.pilot.position = Vector3(0,120,0)
		host.roster[2].position = Vector3(0,120,2)
		host.yaw = 0
		host.pitch = 0
		host.pending_boosts.append(host.pilot.REAR)
		for i in 12: await physics_frame
		check(host.roster[2].hp == 55 and guest.pilot.hp == 55,"pulse damage replicated")
		check((guest.team_state.players[2].velocity.z > 0) == knockback and (host.roster[2].velocity.z > 0) == knockback,"pulse displacement replicated")
	host.team_action("settings",defaults)
	host.team_action("sandbox")
	host.pilot.position = Vector3(0,120,0)
	host.roster[2].position = Vector3(0,120,-15)
	host.yaw = .3
	host.pitch = -.1
	for i in 5: await physics_frame
	var aim: Basis = host.camera.basis
	host.teams.combat._damage(host.teams.players[2],host.teams.players[1],99.)
	for i in 12:
		await physics_frame
		check(host.camera.basis.is_equal_approx(aim) and host.pilot.hp == 1,"no camera kick at one HP")
	check(guest.team_state.me.hit_seq == host.teams.players[2].hit_seq,"damage reached shooter")
	host.team_action("sandbox")
	host.team_action("class",{"role":"Operator"})
	host.team_action("slot_2")
	for i in 12: await physics_frame
	host.team_action("ability")
	for i in 9: await physics_frame
	for game in [host,guest]:
		check(game.team_state.beacons.size() == 1 and game.team_state.beacons[0].has("aim"),"both views receive sentry")
	host.team_action("slot_2")
	for i in 9: await physics_frame
	for game in [host,guest]:
		check(game.team_state.beacons.is_empty(),"both views remove retrieved sentry")
	check(host.team_state.me.weapon == "Minigun","pickup restores weapon")
	host.team_action("ability")
	for i in 4: await physics_frame
	var gun: Dictionary = host.teams.combat.sentries[0]
	host.teams.combat._damage_beacon(host.teams.players[2],gun,75)
	for i in 8: await physics_frame
	host.team_view.select_slot(2)
	check(host.team_view.rebuilding_minigun() and host.equipped_slot == 1,"destroyed gun cannot be selected")
	check(host.team_state.me.cd2 > 29. and guest.team_state.beacons.is_empty(),"countdown and marker removal")
	for scenario in ["pending","draw","expiry"]:
		host.team_action("settings",{"mode":"lts","respawns":1})
		host.team_action("start")
		for i in 8: await physics_frame
		check(guest.team_state.phase == "live","live match")
		for game in [host,guest]:
			check(not game.pilot.safe,"training toggle unavailable")
			game.team_action("practice")
		for i in 8: await physics_frame
		check(host.pilot.hp == 100 and host.roster[2].hp == 100,"practice commands denied")
		host.teams.pool = [1,0] if scenario == "pending" else [0,0]
		if scenario == "expiry": host.teams.timer = 1
		if scenario != "expiry": host.pilot.hp = 0
		host.roster[2].hp = 0
		for i in 8: await physics_frame
		for game in [host,guest]:
			var s = game.team_state
			check(s.phase == "result","result received")
			check(s.winning_team == (-1 if scenario == "draw" else 0),"winner "+scenario)
			check(s.final_score == ([0,0] if scenario == "draw" else [1,0]),"final score "+scenario)
			check(s.players[2].deaths == 1 and s.players[1].deaths == int(scenario != "expiry"),"one death each, reset between matches")
	guest.offline("")
	host.offline("")
	print("PEER LIMITS %d checks, %d failures" % [checks,failures])
	quit(int(failures > 0))
