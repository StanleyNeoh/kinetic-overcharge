extends "res://tests/delayed_kits.gd"

func launch():
	for p in host.teams.players.values():
		p.body.velocity = Vector3.FORWARD*24
		p.body.ground = false
		p.body.deployed = true
		p.body.axis = Vector3.FORWARD
	# Measure approach before any self-splash can reverse the shooter.
	for i in 18: await physics_frame
	for p in host.teams.players.values():
		check(p.body.deployed and p.body.position.z < -6.,"gliding before firing")

func shield():
	# At 10 m the direct target is shielded and the shooter is inside
	# the same explosion. Both events must survive in one snapshot.
	var shooter: Dictionary = host.teams.players[2]
	var target: Dictionary = host.teams.players[1]
	host.teams.settings.continuous = false
	shooter.next = "Operator"
	for p in [shooter,target]:
		host.teams._spawn(p)
		p.body.continuous = false
		p.body.position = Vector3(0,150,0)
	target.body.position.z -= 10
	guest.pitch = -.04
	host.pitch = guest.pitch
	guest.team_action("slot_1")
	launch.call_deferred()
	for i in 20: await physics_frame
	target.shield = 21
	var start: int = target.incoming_seq
	var outgoing: int = shooter.hit_seq
	var splash: int = shooter.incoming_seq
	guest.team_action("fire")
	for i in 19: await physics_frame
	print("SHIELD ",target.incoming_seq-start," ",shooter.hit_seq-outgoing," ",host.team_state.me.received," ",guest.team_state.me.hit," ",target.body.hp," ",guest.team_state.me.weapon)
	check(target.incoming_seq == start+1 and shooter.hit_seq == outgoing+2,"one direct hit and one splash")
	check(shooter.incoming_seq == splash+1 and shooter.body.hp < 100.,"shooter still receives splash")
	check(host.team_state.me.received == "PROTECTED" and guest.team_state.me.hit == "PROTECTED","shared protection cue")
	check(target.body.hp == 100. and host.team_state.me.loss == 0 and guest.team_state.me.amount == 0,"shield suppresses damage")

func _initialize():
	create_timer(20.).timeout.connect(func(): quit(1))
	await connect_delayed_pair()
	for game in [host,guest]:
		game.modifier_id = game.Pilot.Modifier.PERMANENT_WINGS
		game.yaw = 0.
		game.pitch = -.15
	for body in host.roster.values(): body.modifier_id = host.modifier_id
	for role in host.teams.ROLES:
		for slot in 2:
			for regen in [false,true]:
				# sample resets both bodies before yielding to the next physics step.
				launch.call_deferred()
				await sample(role,slot,true,regen)
				for key in [1,2]:
					check(host.team_state.players[key].deployed and guest.team_state.players[key].deployed,"glide on both peers")
	await shield()
	guest.offline("")
	host.offline("")
	print("GLIDE KITS checks=",checks," failures=",failures)
	quit(int(failures>0))
