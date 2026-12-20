extends SceneTree
# Isolate first-shot tracking from movement spread and pathfinding. Keep the
# shooter planted, and vary the phase of a target crossing its field of view.
const Teams = preload("res://team_match.gd")
const Bot = preload("res://practice_bot.gd")
const Pilot = preload("res://pilot.gd")
var failed := false

func trial(role: String, level: int, speed: int):
	var teams := Teams.new()
	var a := Pilot.new()
	var b := Pilot.new()
	root.add_child(a)
	root.add_child(b)
	teams.join(1,a,"a")
	teams.join(2,b,"b")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":role})
	var p: Dictionary = teams.players[1]
	var hits := 0
	var shots := 0
	var first := 300
	var last := 0
	for sample in 48:
		teams.action(1,"sandbox",{})
		var bot := Bot.new(true)
		bot.seed_value = sample
		bot.difficulty = level
		p.slot = int(role == "Rogue")
		a.position = Vector3(0,100,0)
		a.ground = true
		var start: int = p.shot_seq
		for i in 240:
			var x := pingpong(sample*.67+i*speed/60.,16.)-8. if speed else 0.
			b.position = Vector3(x,100,-55)
			bot.think(teams,1)
			teams.before_tick()
			teams.after_tick()
			if p.shot_seq != start:
				shots += 1
				if bot.seen < bot.REACTION[level]: failed = true
				first = mini(first,i+1)
				last = maxi(last,i+1)
				if b.hp < 100.: hits += 1
				break
	# An idle shooter or perfect first shots across the full set would
	# invalidate the test of imperfect tracking.
	if shots != 48 or not hits or hits == shots or first == last: failed = true
	print("AIM,",role,",",level,",",speed,",",shots,",",hits,",",first,",",last)
	a.free()
	b.free()
	return hits

func _initialize():
	await physics_frame
	for role in ["Hacker","Rogue"]:
		var totals := [0,0,0]
		for level in 3:
			for speed in [0,8]: totals[level] += trial(role,level,speed)
		if not (totals[0] < totals[1] and totals[1] < totals[2]): failed = true
	print("BOT AIM COMPLETE failed=",failed)
	quit(int(failed))
