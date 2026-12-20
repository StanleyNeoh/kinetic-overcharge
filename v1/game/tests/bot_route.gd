extends SceneTree
const Bot = preload("res://practice_bot.gd")
var failures := 0

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1)
	var other: int = game.bots.keys()[0]
	var teams = game.teams
	teams.settings.balance = false
	teams.settings.respawns = 0
	for level in 3:
		teams.action(1,"sandbox",{})
		teams.action(other,"class",{"role":"Operator"})
		teams.action(1,"start",{})
		await physics_frame
		var a := Bot.new(true)
		var b := Bot.new(true)
		a.difficulty = level
		b.difficulty = level
		var contact := 0
		var damage := 0
		var flight := 0
		var pursuit := 0
		for tick in 1800:
			game.step_roster(a.think(teams,1),{other:b.think(teams,other)})
			if game.pilot.deployed:
				flight += 1
				if a.target: pursuit += 1
			if not contact and (a.target or b.target): contact = tick+1
			if contact and (teams.players[1].receipts or teams.players[other].receipts):
				damage = tick+1
				break
		print("ROUTE level=",level," contact=",contact," damage=",damage," flight=",flight," pursuit=",pursuit," positions=",game.pilot.position," ",game.roster[other].position)
		if not contact or not damage: failures += 1
		if flight < 60 or pursuit < 10:
			printerr("Expected a sustained approach and continued flight after contact")
			failures += 1
	game.queue_free()
	await process_frame
	print("BOT ROUTE COMPLETE failures=",failures)
	quit(1 if failures else 0)
