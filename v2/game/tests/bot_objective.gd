extends SceneTree

const Bot = preload("res://practice_bot.gd")
var game
var teams
var other: int
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func start(mode: String, role: String):
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":role})
	teams.action(other,"class",{"role":role})
	check(teams.action(1,"settings",{"mode":mode,"respawns":0}) == "","settings")
	check(teams.action(1,"start",{}) == "","start")

func mirror(role: String):
	start("lts",role)
	var a := Bot.new(true)
	var b := Bot.new(true)
	var mutual := 0
	for step in 1800:
		game.step_roster(a.think(teams,1),{other:b.think(teams,other)})
		if game.pilot.frozen and game.roster[other].frozen: mutual += 1
		if teams.phase == "result": break
	print("MIRROR ",game.arena_id," ",role," ticks=",a.tick," mutual=",mutual," outcome=",teams.result)
	check(a.stats.has("first_contact"),role+" no contact")
	check(mutual < 180,"mutual freeze prevents all fire")
	check(teams.phase == "result",role+" mirror did not finish")

func hold_center():
	start("hill","Hacker")
	game.roster[other].position = Vector3(400,100,400)
	var bot := Bot.new(true)
	for step in 1200:
		game.step_roster(bot.think(teams,1),{other:[0.,0.,Vector2.ZERO,0]})
		if teams.wins[0] >= 2: break
	check(teams.wins[0] >= 2,"bot reaches and holds center on map %d"%game.arena_id)

func run_flag(id: int):
	start("ctf","Hacker")
	var p: Dictionary = teams.players[id]
	var defender: int = other if id == 1 else 1
	game.roster[defender].position = Vector3(400,100,400)
	var bot := Bot.new(true)
	var pickup := 0
	var neutral := [0.,0.,Vector2.ZERO,0]
	for step in 2400:
		var cmd := bot.think(teams,id)
		game.step_roster(cmd if id == 1 else neutral,{other:cmd if id == other else neutral})
		if not pickup and teams.carriers[1-p.team] == id: pickup = step+1
		if teams.wins[p.team]: break
	print("FLAG map=",game.arena_id," side=",p.team," pickup=",pickup," ticks=",bot.tick," score=",teams.wins)
	check(pickup > 0 and teams.wins[p.team] == 1 and teams.wins[1-p.team] == 0,"unopposed capture")

# Both teams hold a flag. A defender sees the thief behind a nearer rival.
# Losing sight must cut off live pursuit, even when the flag is still stolen.
func pressure(size: int):
	teams.action(1,"sandbox",{})
	while game.roster.size() < size*2:
		if game.add_bot(game.roster.size()%2):
			check(false,"could not fill roster")
			return
	for team in 2:
		var allies := []
		var enemies := []
		for id in teams.players:
			if teams.players[id].team == team: allies.append(id)
			else: enemies.append(id)
		for abilities in [true,false]:
			teams.action(1,"sandbox",{})
			teams.action(1,"settings",{"abilities":abilities})
			start("ctf","Operator")
			for body in game.roster.values(): body.position = Vector3(300,100,300)
			var defender: Dictionary = teams.players[allies[0]]
			var carrier: Dictionary = teams.players[allies[1]]
			var thief: Dictionary = teams.players[enemies[0]]
			var decoy: Dictionary = teams.players[enemies[1]]
			teams.timer = 60
			teams.carriers[team] = thief.id
			teams.carriers[1-team] = carrier.id
			carrier.body.position = teams.BASES[team]
			var scout := Bot.new(true)
			defender.body.position = teams.BASES[team]
			thief.body.position = teams.BASES[1-team]
			decoy.body.position = teams.BASES[1-team]
			for step in 12: scout.think(teams,defender.id)
			check(scout.goal == teams.BASES[1-team] and scout.target == 0,"search enemy base during standoff")
			var runner := Bot.new(true)
			runner.think(teams,carrier.id)
			check(runner.goal == teams.BASES[team],"carrier waits at home")
			teams.carriers[team] = 0
			scout.think(teams,defender.id)
			check(scout.goal == teams.BASES[team],"support ally when home flag is safe")
			teams.carriers[team] = thief.id
			defender.body.position = Vector3(0,130,0)
			# Both opponents must be inside the defender's initial view.
			var forward := 1 if team else -1
			thief.body.position = Vector3(0,130,32*forward)
			decoy.body.position = Vector3(8,130,9*forward)
			var bot := Bot.new(true)
			for step in 12: bot.think(teams,defender.id)
			check(bot.target == thief.id,"visible flag thief takes priority")
			defender.smoked = [thief.id]
			thief.body.position = Vector3(0,130,30*forward)
			for step in 6: bot.think(teams,defender.id)
			check(bot.target != thief.id and bot.goal != thief.body.position,"no hidden pursuit")
			teams._flags()
			check(teams.wins == [0,0],"stolen home flag blocks score")
			teams._death(thief)
			teams._flags()
			teams._flags()
			check(teams.wins[team] == 1 and teams.wins[1-team] == 0,"score only once after return")
			print("PRESSURE size=",size," team=",team," abilities=",abilities," score=",teams.wins)

func recover_deck(id: int, depth: float):
	start("ctf","Rogue")
	var p: Dictionary = teams.players[id]
	var sign_z := 1 if p.team == 1 else -1
	var defender: int = other if id == 1 else 1
	game.roster[defender].position = Vector3(400,100,400)
	p.body.position = Vector3(5*sign_z,.903,depth*sign_z)
	p.body.velocity = Vector3.ZERO
	var bot := Bot.new(true)
	bot.seed_value = 1995
	var neutral := [0.,0.,Vector2.ZERO,0]
	for step in 1200:
		var cmd := bot.think(teams,id)
		game.step_roster(cmd if id == 1 else neutral,{other:cmd if id == other else neutral})
		if teams.carriers[1-p.team] == id: break
	print("DECK RECOVERY ",p.team," depth=",depth," ticks=",bot.tick," pos=",p.body.position)
	check(teams.carriers[1-p.team] == id,"reach flag after falling off deck")

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1)
	other = game.bots.keys()[0]
	teams = game.teams
	for map in [0,3]:
		game.load_arena(map)
		for body in game.roster.values(): game.configure_pilot(body)
		await physics_frame
		await physics_frame
		for role in ["Hacker","Rogue"]: mirror(role)
		hold_center()
		for id in [1,other]: run_flag(id)
		if map == 0:
			for id in [1,other]:
				# Check both actual lips plus the far end of the rear access ramp.
				# The old 87.5 m drop now lies inside the new 84..118 m apron.
				for depth in [134.5,118.5,83.5]: recover_deck(id,depth)
	for size in [2,4]: pressure(size)
	game.queue_free()
	await process_frame
	print("BOT OBJECTIVE COMPLETE failures=",failures)
	quit(1 if failures else 0)
