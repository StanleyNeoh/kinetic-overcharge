extends SceneTree
const Pilot = preload("res://pilot.gd")
const Bot = preload("res://practice_bot.gd")
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1)
	var teams = game.teams
	var p: Dictionary = teams.players[1]
	var other: Dictionary = teams.players[game.bots.keys()[0]]
	teams.action(1,"sandbox",{})
	# Isolate the approach from the arena's spawn cover and launch channels.
	var runway := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var slab := BoxShape3D.new()
	slab.size = Vector3(20,2,150)
	collision.shape = slab
	runway.add_child(collision)
	runway.position.y = 99.
	game.add_child(runway)
	await physics_frame
	for side in [0,1]:
		p.team = side
		other.team = 1-side
		var facing := 1 if not side else -1
		var bot := Bot.new(true)
		teams._spawn(p)
		other.body.position = Vector3(0,150,0)
		p.body.position = Vector3(0,12.903,96*facing)
		# Hold the pilot against the spawn wall with a failed jump. Once
		# stuck for a full observation window the bot can pull to the lip.
		p.body.position.z = 91.3*facing
		bot.reset_life(p)
		p.body.ground = true
		bot.tick = 59
		var hooked := false
		for tick in 160:
			var command := bot.think(teams,1)
			if tick == 0: check(command[3] & Pilot.USE_TOOL != 0,"grounded launch")
			p.body.step(command)
			if p.body.tethered: hooked = true
		check(hooked and not p.body.tethered,"grapple and release")
		check(p.body.position.z*facing < 85,"escape stuck deck")
		teams._spawn(p)
		p.body.position = Vector3(0,32,75*facing)
		p.body.ground = false
		p.body.velocity = Vector3(0,-4,-17*facing)
		var flew := false
		for tick in 45:
			p.body.step(bot.think(teams,1))
			flew = flew or p.body.deployed
		check(flew,"glide across open descent")
		other.body.position = p.body.position + Vector3(0,0,-10*facing)
		for tick in 9: p.body.step(bot.think(teams,1))
		check(not p.body.deployed and bot.target != 0,"fold for close combat")
		teams._spawn(p)
		p.body.position = Vector3(0,150,10*facing)
		other.body.position = Vector3(0,150,0)
		p.body.hp = 25.
		p.body.heal = 180
		for tick in 85: p.body.step(bot.think(teams,1))
		check(p.body.hp > 0 and p.body.position.z*facing > 13,"survive and open escape distance")
		# Same runway and range. Only the opponent's elevation changes.
		teams.action(1,"class",{"role":"Operator"})
		for height in [0.,10.]:
			teams._spawn(p)
			p.body.position = Vector3(0,100.903,62*facing)
			p.body.velocity = Vector3.ZERO
			other.body.position = p.body.position+Vector3(0,height,-62*facing)
			bot.reset_life(p)
			var airborne := 0
			var gain := 0.
			for step in 125:
				p.body.step(bot.think(teams,1))
				if p.body.deployed and bot.target:
					airborne += 1
					gain = maxf(gain,p.body.position.y-100.903)
			print("CLIMB side=",side," target_height=",height," wing_ticks=",airborne," gain=",gain)
			check(bot.target != 0,"keeps sight along runway")
			if height:
				check(airborne >= 20 and gain > 4.,"climb toward elevated target")
			else:
				check(not airborne,"stay grounded on level firing lane")
	game.queue_free()
	await process_frame
	print("BOT MOTION COMPLETE failures=",failures)
	quit(1 if failures else 0)
