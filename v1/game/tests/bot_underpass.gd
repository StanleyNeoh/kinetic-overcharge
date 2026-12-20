extends SceneTree

const Bot = preload("res://practice_bot.gd")
var game
var failures := 0

func cross_tunnel(side: int):
	var teams = game.teams
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Rogue"})
	teams.action(1,"settings",{"mode":"lts","respawns":0})
	teams.action(1,"start",{})
	var other: int = game.bots.keys()[0]
	game.roster[other].position = Vector3(400,100,400)
	var bot := Bot.new(true)
	bot.seed_value = 17
	game.pilot.position = Vector3(side*7.,-5.099,side*2.)
	game.pilot.velocity = Vector3.ZERO
	for step in 480:
		game.step_roster(bot.think(teams,1),{other:[0.,0.,Vector2.ZERO,0]})
		var pos: Vector3 = game.pilot.position
		if pos.x*side <= -36 and pos.y >= .85 and game.pilot.ground:
			print("EXIT side=",side," ticks=",step+1)
			return
	printerr("FAIL underpass side=",side," final=",game.pilot.position)
	failures += 1

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1)
	game.load_arena(0)
	for body in game.roster.values(): game.configure_pilot(body)
	await physics_frame
	await physics_frame
	for side in [-1,1]: cross_tunnel(side)
	game.queue_free()
	await process_frame
	print("BOT UNDERPASS COMPLETE failures=",failures)
	quit(1 if failures else 0)
