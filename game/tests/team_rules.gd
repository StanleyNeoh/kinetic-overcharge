extends SceneTree

const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
var failed := 0
var checks := 0
var teams
var bodies := {}

func _initialize():
	await process_frame
	for test in [roster, loadouts, ties, rounds]:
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
	for i in 5:
		tick({2:Pilot.BOOST},10)
		if i < 4:
			check(teams.phase == "break","between rounds")
			tick({},300)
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
