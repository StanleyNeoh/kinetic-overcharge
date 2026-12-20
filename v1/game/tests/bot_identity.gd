extends SceneTree

const Bot = preload("res://practice_bot.gd")
const Pilot = preload("res://pilot.gd")
const Teams = preload("res://team_match.gd")
var failures := 0

func sample(id: int, side: int, seed_value: int) -> Array:
	var teams := Teams.new()
	teams.action(1,"sandbox",{})
	var body := Pilot.new()
	root.add_child(body)
	teams.join(id,body,str(id))
	var p: Dictionary = teams.players[id]
	p.team = side
	body.position = Vector3(0,12,96 if side == 0 else -96)
	var bot := Bot.new(true)
	bot.set("seed_value",seed_value)
	var trace := []
	for tick in 140:
		var cmd := bot.think(teams,id)
		var yaw: float = cmd[0] - (PI if side else 0.)
		trace.append([snappedf(sin(yaw),.0001),snappedf(cos(yaw),.0001),cmd[2],cmd[3]])
	bot.target = 100
	bot.seen = 120
	p.spawn_id = p.get("spawn_id",0)+1
	bot.think(teams,id)
	if bot.target or bot.seen or bot.tick != 1:
		failures += 1
		printerr("Stale perception on respawn")
	body.free()
	return trace

func _initialize():
	await physics_frame
	var control := sample(1,0,17)
	if control != sample(8,0,17) or control != sample(3,1,17):
		printerr("Identity or side changed steering")
		failures += 1
	if control == sample(1,0,21):
		printerr("Seed did not change trajectory")
		failures += 1
	print("BOT IDENTITY COMPLETE failures=",failures)
	quit(1 if failures else 0)
