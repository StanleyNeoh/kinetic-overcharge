extends SceneTree

const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
var failed := 0
var checks := 0
var teams
var bodies := {}

func _initialize():
	await process_frame
	for test in [roster]:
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
