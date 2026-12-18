extends SceneTree
const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
const Bot = preload("res://practice_bot.gd")
var failures := 0

func check(ok: bool, message: String):
	if not ok:
		printerr("FAIL ",message)
		failures += 1

func _initialize():
	await physics_frame
	var teams := Teams.new()
	var bot := Bot.new(true)
	for id in [1,2]:
		var body := Pilot.new()
		root.add_child(body)
		teams.join(id,body,str(id))
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.body.position = Vector3(0,100,30)
	q.body.position = Vector3(0,100,15)
	teams.carriers[0] = 2
	for i in 12: bot.think(teams,1)
	check(bot.target == 2,"observable thief")
	q.hidden = 240
	p.obscured = [2]
	for i in 12: bot.think(teams,1)
	check(bot.target == 2,"outline suppression preserves direct sight")
	q.hidden = 0
	p.smoked = [2]
	q.body.position = Vector3(80,100,-35)
	bot.think(teams,1)
	check(not bot.target and not bot.seen,"loss of contact stops shooting")
	for i in 12: bot.think(teams,1)
	check(bot.goal != q.body.position,"no tracking inside smoke")
	p.obscured.clear()
	p.smoked.clear()
	p.blind = 60
	q.body.position = Vector3(0,100,16)
	for i in 12: bot.think(teams,1)
	check(not bot.target and bot.goal != q.body.position,"blind bot cannot acquire")
	p.blind = 0
	for i in 12: bot.think(teams,1)
	check(bot.target == 2,"reacquire visible carrier")
	teams.leave(2)
	bot.think(teams,1)
	check(not bot.target,"disconnect clears contact")
	teams.phase = "break"
	var cmd := bot.think(teams,1)
	check(cmd[2] == Vector2.ZERO and not cmd[3],"neutral input through round break")
	teams.phase = "sandbox"
	for id in [4,3]:
		var foe := Pilot.new()
		root.add_child(foe)
		teams.join(id,foe,str(id))
		teams.players[id].team = 1
		teams.players[id].slot_id = id
		foe.position = p.body.position + Vector3(5 if id == 4 else -5,0,-15)
	bot.perceive(p,teams.players)
	check(bot.target == 3,"equal range ties use slot")
	print("SIGHT COMPLETE failures=",failures)
	quit(1 if failures else 0)
