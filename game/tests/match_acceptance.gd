extends "res://tests/team_rules.gd"

func _initialize():
	await physics_frame
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1,40,140)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(60,85,0)
	root.add_child(wall)
	var opposite := wall.duplicate()
	opposite.position.x = 58.
	root.add_child(opposite)
	await physics_frame
	teams = Teams.new()
	duel()
	teams.players[2].team = 0
	for id in [1,2]:
		var side := 1 if id == 1 else -1
		bodies[id].position = Vector3(59,85,side)
		bodies[id].velocity = Vector3.FORWARD*18*side
	tick({},8)
	check(bodies[1].position.z < -1 and bodies[2].position.z > 1,"teammates cross in one metre passage")
	opposite.free()
	teams.players[2].team = 1
	traversal_kits()
	for body in bodies.values(): body.free()
	bodies.clear()
	wall.free()
	for scenario in [elimination_timeout, final_reserve, pending_win, rematch_rules, restore_slots, kit_timers,
			dash_chain, smoke_expiry, frozen_contact, pulse_controls, contact_matrix]:
		teams = Teams.new()
		duel()
		if scenario.call() != true:
			failed += 1
		for body in bodies.values():
			body.free()
		bodies.clear()
	print("MATCH ACCEPTANCE %d checks, %d failures" % [checks,failed])
	quit(int(failed > 0 or checks == 0))

func start_match(settings: Dictionary):
	check(teams.action(1,"settings",settings) == "", "valid settings")
	check(teams.action(1,"start",{}) == "", "launch")

func traversal_kits():
	for role in Teams.ROLES:
		for wall in [false,true]:
			teams.action(1,"sandbox",{})
			teams.action(1,"class",{"role":role})
			var p = teams.players[1]
			p.body.position = Vector3(59.08 if wall else 0.,85,30)
			p.body.velocity = Vector3.FORWARD*18.
			var flags := {1:Pilot.JUMP|Pilot.WING}
			tick(flags)
			teams.action(1,"swap",{})
			tick(flags,15)
			check(p.slot == 1 and p.body.wall_running == wall and p.body.deployed != wall,"swap keeps traversal "+role)
			check(p.body.velocity.z < -10 and p.body.position.z < 28,"forward momentum "+role)
			if role == "Rogue":
				p.hidden = 120
				teams.action(1,"fire",{})
				tick(flags)
				check(p.hidden == 119 and p.swing > 0,"slash preserves concealment")
			else:
				p.ammo[1] -= 1
				teams.action(1,"reload",{})
				tick(flags)
				check(p.reload > 0 and p.body.wall_running == wall and p.body.deployed != wall,"reload keeps traversal "+role)

func elimination_timeout() -> bool:
	enter(3)
	enter(4)
	start_match({"mode":"elimination"})
	check(teams.timer == 10800,"three minute round")
	teams.timer = 1
	tick()
	check(teams.phase == "break" and teams.wins == [0,0],"timeout tie replays")
	tick({},300)
	for body in bodies.values(): body.hp = 0
	tick()
	check(teams.phase == "break" and teams.wins == [0,0],"simultaneous wipe replays")
	tick({},300)
	for p in teams.players.values():
		check(p.alive and p.body.hp == 100 and not p.body.disabled,"clean replay")
	bodies[1].hp = 0
	teams.timer = 1
	tick()
	check(teams.phase == "break" and teams.wins == [0,1],"two survivors beat one at timeout")
	return true

func final_reserve() -> bool:
	enter(3)
	enter(4)
	enter(5)
	enter(6)
	start_match({"respawns":1})
	teams.pool[0] = 1
	for id in [1,2]:
		bodies[id].hp = 42
		bodies[id].heal = Pilot.HEAL_DELAY
	tick({1:Pilot.RESET,2:Pilot.RESET})
	for id in [1,2]:
		check(bodies[id].hp == 42 and not bodies[id].safe,"no competitive reset or safety")
	teams.before_tick()
	bodies[1].outside = 3.0
	bodies[3].hp = 0
	teams.after_tick()
	for id in [1,2]:
		var s = teams.state_for(id)
		check(s.pool[0] == 0 and s.reserved[0] == 1,"last reserve spent once")
		check(s.players[1].respawn == 3 and not s.players[3].alive and not s.players[3].respawn,"lowest slot returns")
		check(s.players[5].alive and s.phase == "live","empty pool leaves living teammates in play")
	return true

func pending_win() -> bool:
	start_match({"respawns":1})
	teams.pool[1] = 0
	bodies[1].hp = 0
	bodies[2].hp = 0
	tick()
	for id in [1,2]:
		var s = teams.state_for(id)
		check(s.phase == "result" and s.winning_team == 0 and s.final_score == [1,0],"pending return wins")
	return true

func rematch_rules() -> bool:
	var defaults = teams.settings.duplicate()
	check(defaults.mode == "lts" and defaults.duration == 600 and defaults.respawns == 5,"initial defaults")
	for bad in [{"mode":"bad"},{"duration":9},{"size":0},{"respawns":21},{"friendly":1},{"duration":90,"unknown":true}]:
		check(teams.action(1,"settings",bad) != "" and teams.settings == defaults,"atomic rejection")
	start_match({"duration":90,"respawns":0,"impact":false})
	for id in [1,2]: bodies[id].hp = 0
	tick()
	for id in [1,2]:
		var s = teams.state_for(id)
		check(s.phase == "result" and s.winning_team == -1 and s.final_score == [0,0],"simultaneous draw")
	check(teams.action(1,"rematch",{}) == "","restart")
	check(teams.timer == 5400 and teams.pool == [0,0] and not teams.settings.impact,"preserve custom rules")
	for p in teams.players.values():
		check(p.alive and not p.kills and not p.deaths,"clear personal score")
	check(Teams.new().settings == defaults,"fresh room independent")
	check(teams.action(1,"pursuit",{}) == "" and not teams.active and not bodies[1].team_mode,"return to unarmed play")
	return true

func restore_slots() -> bool:
	enter(3)
	enter(4)
	start_match({"mode":"elimination"})
	bodies[1].hp = 37
	bodies[1].heal = Pilot.HEAL_DELAY
	bodies[2].hp = 0
	tick()
	for id in [1,2]:
		teams.leave(id)
		check(teams.players[id].grace == 1800,"thirty second reservation")
		check(enter(id+4,str(id)) == "","return to reserved slot")
		var p = teams.players[id+4]
		check(p.team == id-1 and p.slot_id == id and p.alive == (id == 1),"team and eligibility retained")
		check(p.body.hp == (37 if id == 1 else 0),"preserve health")
	return true

func kit_timers() -> bool:
	var p = teams.players[1]
	p.beacon_ready.append(120)
	p.charges = 1
	p.recharge = 100
	p.armor_cd = 1800
	p.recovery = 240
	p.missile = 60
	for role in ["Operator","Rogue","Hacker","Operator","Hacker","Rogue"]:
		teams.action(1,"class",{"role":role})
		tick({},5)
	check(p.charges == 1 and p.recharge == 70,"Rogue recharge across roles")
	check(p.armor_cd == 1770 and p.recovery == 210 and p.missile == 30,"Operator recovery across roles")
	check(p.beacon_ready == [120] and teams.combat.combat_tick == 30,"beacon deadline unchanged")
	return true

func dash_chain() -> bool:
	teams.action(1,"class",{"role":"Rogue"})
	var p = teams.players[1]
	p.body.position = Vector3(0,100,0)
	p.body.velocity = Vector3.RIGHT*40
	p.body.deployed = true
	teams.aim(1,0,0)
	for index in 3:
		if index: combat_ticks(18)
		teams.action(1,"ability2",{})
		combat_ticks(1)
		check(p.body.axis.is_equal_approx(Vector3.FORWARD) and is_equal_approx(-p.body.velocity.z,64.+24*index),"dash realigns wings and adds speed")
		check(p.charges == 2-index and p.hidden == 240 and p.redirect_seq == index+1,"refresh concealment once")
		check(teams.state_for(2).players[1].redirect_seq == index+1,"observer receives trail event")
	tick({1:Pilot.BOOST})
	check(p.body.boosted and not p.charges,"ordinary boost with empty dash pool")
	combat_ticks(18)
	teams.action(1,"ability2",{})
	teams.action(1,"ability1",{})
	combat_ticks(1)
	check(p.redirect_seq == 3 and teams.combat.clouds.is_empty(),"empty pool denies smoke and dash")
	combat_ticks(219)
	check(p.hidden == 1 and p.charges == 1,"first recharge precedes visibility")
	combat_ticks(1)
	check(not p.hidden and not teams.state_for(2).players[1].hidden,"concealment expires on both views")
	return true

func smoke_expiry() -> bool:
	enter(3)
	teams.action(1,"class",{"role":"Rogue"})
	for id in [1,2,3]:
		bodies[id].position = Vector3(id*2,100,0)
	teams.players[1].charges = 1
	teams.players[1].recharge = 100
	teams.action(1,"ability1",{})
	combat_ticks(1)
	check(teams.combat.clouds[0].time == 300,"five second cloud")
	combat_ticks(299)
	for id in [2,3]:
		check(1 in teams.state_for(id).me.obscured,"enemy and ally obscured through last tick")
	combat_ticks(1)
	for id in [2,3]:
		check(1 not in teams.state_for(id).me.obscured and teams.state_for(id).me.blind > 0,"outline and blindness have separate expiry")
	combat_ticks(59)
	for id in [2,3]:
		check(not teams.state_for(id).me.blind,"both observers recover together")
	return true

func frozen_contact() -> bool:
	teams.action(2,"class",{"role":"Rogue"})
	var target = teams.players[2]
	bodies[1].position = Vector3(0,80,0)
	bodies[2].position = Vector3(0,80,-10)
	target.charges = 1
	target.recharge = 60
	teams.action(1,"ability1",{})
	combat_ticks(1)
	teams.action(1,"ability2",{})
	combat_ticks(1)
	check(target.freeze == 1,"Stall acquired")
	enter(3)
	bodies[3].position = bodies[2].position+Vector3.LEFT*.8
	bodies[3].velocity = Vector3.RIGHT*20
	var at: Vector3 = bodies[2].position
	tick()
	check(bodies[3].velocity.x < 0 and bodies[2].position == at,"frozen pilot deflects contact")
	bodies[3].position = at+Vector3.FORWARD*2
	tick({3:Pilot.BOOST})
	check(bodies[2].position == at and bodies[2].velocity.is_zero_approx(),"no pulse displacement while frozen")
	check(target.recharge == 56,"charge timer advances while frozen")
	teams.action(2,"ability1",{})
	combat_ticks(2)
	check(not target.freeze and teams.combat.clouds.size() == 1,"smoke ends freeze")
	return true

func pulse_controls() -> bool:
	for protection in [true,false]:
		teams.action(1,"sandbox",{})
		teams.action(1,"settings",{"protection":protection})
		bodies[1].position = Vector3(0,30,0)
		bodies[2].position = Vector3(0,30,2)
		tick({1:Pilot.BOOST,2:Pilot.BOOST})
		check(bodies[2].hp == (84 if protection else 39),"independent protection setting")
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,2)
	tick({1:Pilot.BOOST})
	check(bodies[2].velocity.z > 0 and not bodies[2].frozen and bodies[2].motion_rate == 1,"push leaves controls active")
	var pushed: Array = bodies[2].snapshot()
	var reference := Pilot.new()
	root.add_child(reference)
	reference.online = true
	reference.team_mode = true
	reference.position = bodies[2].position
	reference.velocity = bodies[2].velocity
	reference.hp = bodies[2].hp
	reference.heal = bodies[2].heal
	var fresh := reference.snapshot()
	for flags in [0,Pilot.SPRINT,Pilot.CROUCH,Pilot.PRESS|Pilot.JUMP,Pilot.WING,Pilot.WING|Pilot.BRAKE,
			Pilot.BOOST|Pilot.REAR,Pilot.BOOST|Pilot.FORWARD,Pilot.BOOST|Pilot.INVERT,Pilot.UTILITY|Pilot.USE_TOOL]:
		bodies[2].restore(pushed)
		reference.restore(fresh)
		var cmd := [.2,-.1,Vector2(.6,-.8),flags]
		bodies[2].step(cmd)
		reference.step(cmd)
		check(bodies[2].velocity.is_equal_approx(reference.velocity) and bodies[2].deployed == reference.deployed and bodies[2].boosted == reference.boosted,"post-pulse input matches free pilot %d" % flags)
	reference.free()
	bodies[2].restore(pushed)
	tick({2:Pilot.WING})
	check(bodies[2].deployed,"glide after displacement")
	tick({2:Pilot.BOOST})
	check(bodies[2].boosted,"boost after displacement")
	return true

func contact_matrix() -> bool:
	for speed in [12.,40.,100.]:
		for lateral in [0.,8.]:
			for friendly in [false,true]:
				teams.action(1,"sandbox",{})
				teams.players[2].team = 0 if friendly else 1
				for id in [1,2]:
					var side := 1 if id == 1 else -1
					bodies[id].position = Vector3(-.41*side,30,0)
					bodies[id].velocity = Vector3(speed*.5*side,0,lateral*side)
				teams.before_tick()
				for id in [1,2]:
					bodies[id].position += bodies[id].velocity*Pilot.DT
				teams.after_tick()
				for id in [1,2]:
					var body = bodies[id]
					var side := 1 if id == 1 else -1
					var expected := 100. if friendly or speed <= 20 else 100.-Pilot.impact(speed*.5)
					check(is_equal_approx(body.hp,expected),"single contact damage")
					check(is_equal_approx(body.velocity.x,side*speed*(.5 if friendly else -.25)),"single normal impulse")
					check(is_equal_approx(body.velocity.z,side*lateral),"tangential motion unchanged")
	return true
