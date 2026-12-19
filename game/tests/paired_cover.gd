extends "res://tests/delayed_kits.gd"

func _initialize():
	create_timer(20.).timeout.connect(func(): quit(1))
	await connect_delayed_pair()
	var wall := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(16,40,.25)
	hit.shape = box
	wall.add_child(hit)
	root.add_child(wall)
	for air in [false,true]:
		for slot in 2:
			var base := Vector3(0,150,0) if air else Vector3(0,12.903,96)
			wall.position = base+Vector3.FORWARD*3
			var shooter: Dictionary = host.teams.players[2]
			var victim: Dictionary = host.teams.players[1]
			shooter.next = "Operator"
			for p in [shooter,victim]:
				host.teams._spawn(p)
				p.body.position = base
				p.body.velocity = Vector3.RIGHT*3
			victim.body.position.z -= 6
			guest.yaw = 0
			guest.pitch = -.07
			guest.team_action("slot_2" if slot else "slot_1")
			for i in 20: await physics_frame
			var incoming: int = victim.incoming_seq
			var ammo: int = shooter.ammo[slot]
			check(victim.body.ground != air,"correct surface")
			check(not shooter.body.ray(shooter.body.position,victim.body.position).is_empty(),"cover in path")
			if slot:
				# A single press never gets the minigun up to firing speed.
				for tick in host.teams.combat.SPIN_START-1:
					guest.team_action("fire")
					await physics_frame
			guest.team_action("fire")
			for i in 22: await physics_frame
			check(shooter.ammo[slot] == ammo-1 and guest.team_state.me.ammo == ammo-1,"shot confirmed")
			check(victim.body.hp == 100 and victim.incoming_seq == incoming,"wall prevents damage")
			check(host.team_state.me.incoming_seq == incoming and guest.team_state.me.hit_seq == shooter.hit_seq,"peer receipts agree")
			check(guest.team_state.players[1].alive,"victim remains alive")
	# Leave an open line at x=0. Lateral motion behind the edge breaks lock.
	wall.position = Vector3(8.45,150,-8)
	for role in host.teams.ROLES:
		var shooter: Dictionary = host.teams.players[2]
		var victim: Dictionary = host.teams.players[1]
		victim.next = role
		for p in [shooter,victim]:
			host.teams._spawn(p)
			p.body.position = Vector3(0,150,0)
		victim.body.position.z = -12
		guest.pitch = 0
		for i in 24: await physics_frame
		var ammo: int = shooter.ammo[0]
		guest.team_action("ability")
		for i in 15:
			await physics_frame
			if host.team_state.me.warning == "Lock": break
		check(host.team_state.me.warning == "Lock" and shooter.windup > 0,"lock warning "+role)
		victim.body.velocity.x = 12.
		var interrupted := false
		for i in 24:
			await physics_frame
			if shooter.missile == 15:
				interrupted = not shooter.body.ray(shooter.body.position,victim.body.position).is_empty()
		check(interrupted and not shooter.windup and shooter.ammo[0] == ammo,"cover cancels lock "+role)
		check(guest.team_state.me.ammo == ammo and not guest.team_state.players[2].windup and not host.team_state.me.warning,"both views clear "+role)
		check(victim.body.hp == 100 and host.teams.combat.orbs.is_empty(),"no missile "+role)
	wall.free()
	for slot in 2:
		var shooter: Dictionary = host.teams.players[2]
		var victim: Dictionary = host.teams.players[1]
		shooter.next = "Rogue"
		for p in [shooter,victim]:
			host.teams._spawn(p)
			p.body.position = Vector3(0,150,0)
			p.body.velocity = Vector3.FORWARD*22
			# The revolver is hitscan. Test steady airborne aim, independently
			# of the randomized takeoff spread covered by team_rules.
			p.body.steady_air_ticks = p.body.AIM_RECOVERY_TICKS
		victim.body.position.z = -3
		shooter.hidden = 120
		guest.pitch = -atan(.6/3.) if slot else -.15
		guest.team_action("slot_2" if slot else "slot_1")
		for i in 20: await physics_frame
		var before: int = victim.incoming_seq
		guest.team_action("fire")
		for i in 18: await physics_frame
		check(shooter.body.position.z < -8 and not shooter.body.ground,"moving airborne pursuit")
		check(victim.incoming_seq == before+1 and guest.team_state.me.hit_seq == shooter.hit_seq,"one mirrored pursuit hit")
		check(shooter.hidden > 0 and 2 in host.team_state.me.obscured,"attack keeps outline hidden")
	guest.offline("")
	host.offline("")
	print("PAIRED COVER %d checks, %d failures" % [checks,failures])
	quit(int(failures>0))
