extends SceneTree

const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
var failed := 0
var checks := 0
var teams
var bodies := {}

func _initialize():
	await process_frame
	for test in [roster, class_switch, action_view, pursuit_reset, departures, cover, encounters, effects, loadouts, ties, rounds, melee, guest_melee]:
		teams = Teams.new()
		if test.call() != true:
			failed += 1
		for body in bodies.values():
			body.free()
		bodies.clear()
	print("TEAM RULES %d checks, %d failures" % [checks, failed])
	quit(1 if failed or checks == 0 else 0)

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func enter(id: int, token := "") -> String:
	var body := Pilot.new()
	body.online = true
	root.add_child(body)
	bodies[id] = body
	return teams.join(id,body,token if token else str(id))

func roster() -> bool:
	teams.action(1,"sandbox",{})
	var starts := []
	for id in range(1,9):
		check(enter(id) == "", "team admission")
		check(not bodies[id].position in starts, "distinct spawn")
		starts.append(bodies[id].position)
	check(enter(9) != "", "capacity")
	check(teams.state_for(1).living == [4,4], "balanced teams")
	check(teams.action(1,"class",{"role":"Rogue"}) == "", "choose class")
	check(teams.state_for(2).players[1].role == "Rogue", "replicated role")
	return true

func tick(flags := {}, count := 1):
	for i in count:
		teams.before_tick()
		for id in bodies:
			bodies[id].step([0.0,0.0,Vector2.ZERO,flags.get(id,0)])
		teams.after_tick()

func duel():
	teams.action(1,"sandbox",{})
	enter(1)
	enter(2)

func class_switch() -> bool:
	duel()
	var p: Dictionary = teams.players[2]
	p.body.position = Vector3(6,23,-9)
	p.body.hp = 37
	p.body.tool_ammo = 0
	p.ammo[0] = 1
	p.cooldown = 9
	p.cd1 = 42
	p.freeze = 7
	var spawn: int = p.spawn_id
	check(teams.action(2,"class",{"role":"Unknown"}) != "", "reject invalid class")
	teams.action(2,"class",{"role":"Rogue"})
	check(p.role == "Rogue" and p.spawn_id == spawn and p.body.position == Vector3(6,23,-9),"sandbox changes in place")
	check(p.body.hp == 37 and p.body.tool_ammo == 0 and p.cooldown == 9 and p.freeze == 7,"no sandbox heal or timer reset")
	teams.action(2,"class",{"role":"Hacker"})
	check(p.ammo[0] == 1 and p.cd1 == 42,"switching back preserves magazines and abilities")
	teams.action(1,"start",{})
	p.slot = 1
	p.ammo[1] = 3
	p.body.hp = 27
	spawn = p.spawn_id
	for role in ["Operator","Hacker","Rogue","Rogue"]:
		teams.action(2,"class",{"role":role})
	check(p.role == "Hacker" and p.next == "Rogue" and p.spawn_id == spawn,"live changes only update next class")
	check(p.body.hp == 27 and p.slot == 1 and p.ammo[1] == 3,"queued changes keep active loadout")
	p.body.hp = 0
	tick({},181)
	check(p.role == "Rogue" and p.spawn_id == spawn+1,"queued class on LTS return")
	return true

func guest_melee() -> bool:
	duel()
	teams.action(1,"settings",{"mode":"elimination"})
	teams.action(1,"start",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,32,0)
	var stream := preload("res://movement_stream.gd").new()
	var flags := Pilot.UTILITY | Pilot.HOOK | Pilot.REEL
	stream.receive(1,[[0.0,-1.5,Vector2.ZERO,flags]])
	teams.aim(2,0,-1.5)
	teams.action(2,"melee",{})
	teams.aim(2,0,0)
	for i in 4:
		if i == 3:
			bodies[2].tethered = true
			bodies[2].anchor = bodies[1].position
			bodies[2].rope_length = 2.0
		teams.before_tick()
		bodies[1].step([0.0,0.0,Vector2.ZERO,0])
		stream.advance(bodies[2])
		teams.after_tick()
		check(teams.players[1].alive == (i < 3),"wait for buffered movement slot")
	check(teams.wins == [0,1] and teams.players[2].kills == 1,"vertical reel melee scores round")
	check(bodies[2].tethered and bodies[2].rope_length < 2,"strike preserves reel")
	return true

func melee() -> bool:
	duel()
	enter(3)
	enter(4)
	var flags := {1:Pilot.UTILITY}
	bodies[1].position = Vector3(0,60,0)
	bodies[2].position = Vector3(0,60,-2)
	bodies[3].position = Vector3(0,60,-1)
	bodies[4].position = Vector3(0,60,-2.4)
	teams.action(1,"melee",{})
	tick({},13)
	tick(flags)
	check(not teams.players[1].kills,"holstered melee expires")
	teams.action(1,"melee",{})
	tick(flags)
	check(teams.players[2].deaths == 1 and teams.players[3].alive and teams.players[4].alive,"nearest enemy only")
	check(bodies[1].hp == 100 and bodies[1].tool_ammo == Pilot.TOOL_CAPACITY,"free launcher strike")
	check(teams.state_for(1).me.melee_cd > 0,"replicate recovery")
	teams.action(1,"melee",{})
	tick(flags,36)
	check(teams.players[4].alive,"no repeat through recovery")
	for condition in ["behind","far","shield","armor","friendly"]:
		bodies[1].position = Vector3(0,60,0)
		bodies[3].position = Vector3(0,60,-1)
		bodies[4].position = Vector3(0,60,-2)
		match condition:
			"behind": bodies[4].position.z = 1
			"far": bodies[4].position.z = -3
			"shield","armor": teams.players[4][condition] = 5
			"friendly": teams.action(1,"settings",{"friendly":true})
		teams.action(1,"melee",{})
		tick(flags)
		check(teams.players[4].alive and teams.players[1].melee_cd > 0,"melee blocked or missed: "+condition)
		if condition == "friendly":
			check(not teams.players[3].alive and teams.players[1].kills == 1,"friendly melee grants no kill")
		tick(flags,35)
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,-2)
	teams.action(1,"melee",{})
	tick({1:Pilot.UTILITY | Pilot.BOOST})
	check(not teams.players[2].alive and bodies[1].hp == 100-Pilot.BOOST_COST,"boost strike costs only boost")
	return true

func action_view() -> bool:
	duel()
	teams.action(1,"settings",{"continuous":true})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(6,30,0)
	bodies[2].hp = 40
	teams.aim(1,-PI/2,0)
	teams.action(1,"fire",{})
	teams.action(1,"ability1",{})
	teams.aim(1,0,0)
	tick()
	check(teams.players[1].casting == "Stall","acquire with press view")
	check(teams.players[1].kills == 1,"press view and exact lethal through continuous healing")
	return true

func pursuit_reset() -> bool:
	duel()
	var predicted := Pilot.new()
	root.add_child(predicted)
	predicted.restore(bodies[2].snapshot())
	teams.action(1,"pursuit",{})
	check(teams.action(1,"melee",{}) != "","Pursuit stays unarmed")
	var stream := preload("res://movement_stream.gd").new()
	stream.predict(predicted,[0.0,0.0,Vector2.ZERO,Pilot.RESET])
	stream.reconcile(predicted,0,bodies[2].snapshot())
	check(predicted.position == bodies[2].spawn,"replayed reset uses Pursuit spawn")
	predicted.free()
	return true

func rounds() -> bool:
	duel()
	check(teams.action(1,"settings",{"respawns":1}) == "", "custom pool")
	check(teams.action(1,"start",{}) == "", "begin LTS")
	tick({1:Pilot.BOOST,2:Pilot.BOOST},10)
	var s: Dictionary = teams.state_for(1)
	check(s.pool == [0,0] and s.reserved == [1,1] and s.effective == [1,1],"reserve on simultaneous deaths")
	check(teams.action(1,"class",{"role":"Operator"}) == "", "select on reservation")
	teams.leave(1)
	bodies[1].free()
	bodies.erase(1)
	tick({},60)
	check(enter(3,"1") == "" and teams.state_for(3).players[3].respawn == 2.0,"rejoin reservation")
	tick({},120)
	check(teams.state_for(3).players[3].role == "Operator" and bodies[3].hp == 100,"return selected")
	tick({3:Pilot.BOOST,2:Pilot.BOOST},10)
	check(teams.phase == "result" and teams.result == "Draw","simultaneous final deaths")
	teams.action(2,"settings",{"mode":"elimination"})
	teams.action(2,"rematch",{})
	teams.action(3,"class",{"role":"Rogue"})
	for i in 5:
		tick({2:Pilot.BOOST},10)
		if i < 4:
			check(teams.phase == "break","between rounds")
			tick({},300)
			check(teams.players[3].role == "Rogue","queued class on next elimination round")
	check(teams.phase == "result" and teams.wins == [5,0],"first to five")
	return true

func ties() -> bool:
	duel()
	enter(3)
	enter(4)
	teams.action(1,"settings",{"respawns":1})
	teams.action(1,"start",{})
	tick({1:Pilot.BOOST},10)
	tick({},180)
	tick({1:Pilot.BOOST,3:Pilot.BOOST},10)
	var s: Dictionary = teams.state_for(1)
	check(s.reserved == [1,0] and s.players[1].respawn > 0 and not s.players[3].alive,"one last return")
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"elimination","duration":10})
	teams.action(1,"start",{})
	tick({1:Pilot.BOOST,2:Pilot.BOOST,3:Pilot.BOOST,4:Pilot.BOOST},10)
	check(teams.phase == "break" and teams.wins == [0,0],"tie awards no point")
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"lts","duration":10})
	teams.action(1,"start",{})
	for i in 590:
		for body in bodies.values():
			body.position.y = 50
		tick()
	tick({1:Pilot.BOOST,2:Pilot.BOOST},10)
	s = teams.state_for(1)
	check(s.phase == "sudden" and s.reserved == [1,1] and s.pool == [0,0],"expiry honors existing reservations")
	tick({3:Pilot.BOOST,4:Pilot.BOOST},10)
	check(teams.state_for(1).effective == [1,1],"no new returns")
	return true

func loadouts() -> bool:
	duel()
	for role in ["Hacker","Operator","Rogue"]:
		for slot in 2:
			teams.action(1,"sandbox",{})
			teams.action(1,"class",{"role":role})
			teams.action(2,"class",{"role":"Hacker"})
			bodies[1].position = Vector3(0,30,0)
			bodies[2].position = Vector3(0,30,-6)
			for body in bodies.values():
				body.velocity = Vector3.RIGHT*12
				body.deployed = true
				body.axis = Vector3.RIGHT
			if slot == 1:
				teams.action(1,"swap",{})
				tick({},15)
			teams.action(1,"fire",{})
			tick({},20)
			check(bodies[2].hp < 100 and bodies[2].deployed,"gliding hit %s %d" % [role,slot])
			var s: Dictionary = teams.state_for(1)
			check(s.me.slot == slot and s.me.ammo < s.me.capacity,"host ammo")
			teams.action(1,"reload",{})
			tick()
			check(teams.state_for(1).me.reload > 0 and bodies[1].deployed,"reload without disruption")
	teams.action(1,"practice",{})
	tick()
	check(bodies[1].hp == 1,"low HP drill")
	for i in 422:
		for body in bodies.values():
			body.position.y = 50
		tick()
	check(bodies[1].hp == 100,"heal in seven seconds")
	return true

func effects() -> bool:
	duel()
	teams.action(2,"class",{"role":"Rogue"})
	for speed in [0.0, 390.0]:
		bodies[2].velocity = Vector3.RIGHT * speed
		teams.action(2,"ability1",{})
		teams.before_tick()
		check(is_equal_approx(bodies[2].velocity.length(),35.0 if speed == 0 else 400.0),"redirect launch and cap")
		teams.after_tick()
		tick({},12)
	teams.action(1,"class",{"role":"Rogue"})
	bodies[1].velocity = Vector3.BACK*40
	bodies[1].deployed = true
	teams.action(1,"ability1",{})
	tick()
	check(is_equal_approx(bodies[1].axis.z,-1) and absf(bodies[1].velocity.z+56)<0.1,"redirect 180")
	check(teams.state_for(1).me.charges == 2,"charge spent")
	teams.action(1,"ability2",{})
	tick()
	var s: Dictionary = teams.state_for(1)
	check(s.clouds.size() == 1 and s.clouds[0].radius == 9 and s.me.charges == 0,"spend remaining on smoke")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Hacker"})
	teams.action(2,"class",{"role":"Operator"})
	bodies[1].position = Vector3(0,70,0)
	bodies[2].position = Vector3(0,70,-10)
	teams.action(1,"ability1",{})
	tick()
	check(teams.state_for(2).me.warning != "","target warned")
	tick({},36)
	check(bodies[2].frozen,"stall lock")
	var at: Vector3 = bodies[2].position
	teams.action(2,"ability1",{})
	teams.action(1,"ability2",{})
	tick({2:Pilot.BOOST})
	check(bodies[2].position == at and teams.state_for(2).me.lightning == 3,"armor available while frozen")
	teams.action(2,"lightning",{})
	tick({},24)
	check(bodies[2].emp and bodies[2].armored and teams.state_for(2).me.lightning == 2,"EMP preserves armor")
	tick({2:Pilot.WING})
	tick({},65)
	check(not bodies[2].frozen and bodies[2].emp and not bodies[2].deployed,"release into EMP")
	for i in 115:
		for body in bodies.values():
			body.position.y = 70
		tick()
	check(bodies[2].deployed and not bodies[2].emp and not bodies[2].armored and teams.state_for(2).me.lightning == 0,"buffer and expiry")
	return true

func encounters() -> bool:
	duel()
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,2)
	tick({1:Pilot.BOOST,2:Pilot.BOOST})
	check(bodies[1].hp == 90 and bodies[2].hp == 90,"simultaneous boost protection")
	teams.action(1,"sandbox",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,2)
	tick({1:Pilot.BOOST})
	check(bodies[2].hp < 100 and bodies[2].velocity.z > 0 and bodies[2].velocity.z <= 9,"opponent pulse impulse")
	for enabled in [true,false]:
		teams.action(1,"sandbox",{})
		teams.action(1,"settings",{"contact":enabled})
		bodies[1].position = Vector3(-0.6,30,0)
		bodies[2].position = Vector3(0.6,30,0)
		bodies[1].velocity = Vector3.RIGHT*20
		bodies[2].velocity = Vector3.LEFT*20
		tick()
		check((bodies[1].velocity.x < 0) == enabled,"contact toggle")
		check((bodies[1].hp < 100) == enabled,"contact damage toggle")
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"contact":true})
	for id in [1,2]:
		bodies[id].position = Vector3(-0.6 if id == 1 else 0.6,30,0)
		bodies[id].velocity = Vector3.RIGHT * (100 if id == 1 else -100)
		bodies[id].hp = 2
	tick()
	check(bodies[1].hp == 1 and bodies[2].hp == 1,"high-speed contact cannot kill")
	return true

func cover() -> bool:
	duel()
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8,10,0.2)
	collision.shape = box
	wall.add_child(collision)
	wall.position = Vector3(0,30,3.5)
	root.add_child(wall)
	bodies[1].position = Vector3(0,30,5)
	bodies[2].position = Vector3(0,30,2)
	teams.action(1,"fire",{})
	teams.action(1,"ability2",{})
	tick({},25)
	check(bodies[2].hp == 100 and not bodies[2].emp,"wall stops hit and EMP")
	bodies[1].position.z = 4.5
	bodies[2].position.z = 2.5
	teams.action(1,"melee",{})
	tick({1:Pilot.UTILITY})
	check(bodies[2].hp == 100,"wall stops melee")
	for speed in [29,50]:
		teams.action(1,"sandbox",{})
		bodies[1].position = Vector3(0,30,0)
		bodies[2].position = Vector3(0,30,1)
		bodies[2].velocity = Vector3.BACK*speed
		tick({1:Pilot.BOOST})
		tick({},5)
		var s: Dictionary = teams.state_for(1)
		check(s.players[2].deaths == 0 and bodies[2].hp > 75,"minor collision after pulse")
		check(s.players[1].kills == 0,"no collision kills")
	teams.action(1,"start",{})
	bodies[1].position = Vector3(0,30,0)
	bodies[2].position = Vector3(0,30,1)
	bodies[2].velocity = Vector3.BACK*29
	tick({1:Pilot.BOOST})
	teams.leave(1)
	bodies[1].free()
	bodies.erase(1)
	enter(3,"1")
	tick({},5)
	check(teams.players[3].kills == 0,"rejoin after nonlethal impact")
	wall.free()
	return true

func departures() -> bool:
	duel()
	teams.action(1,"start",{})
	tick({2:Pilot.BOOST},10)
	teams.leave(2)
	bodies[2].free()
	bodies.erase(2)
	tick({},181)
	check(enter(3,"2") == "" and teams.state_for(3).players[3].alive,"overdue reservation granted immediately")
	teams.action(3,"class",{"role":"Operator"})
	check(teams.players[3].role == "Hacker" and teams.players[3].next == "Operator","reconnection still queues changes")
	teams.leave(3)
	bodies[3].free()
	bodies.erase(3)
	for i in 1800:
		bodies[1].position.y = 50
		tick()
	check(teams.phase == "result" and teams.result == "Team 1 wins","forfeit after grace")
	return true
