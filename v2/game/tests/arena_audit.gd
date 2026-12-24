extends SceneTree
# A deterministic diagnostic. Run with --fixed-fps 60. No rendering in the timing loop.
const Bot = preload("res://practice_bot.gd")
const Teams = preload("res://team_match.gd")
var game
var teams
var other: int
var failed := false
var validation := false
var varied := false
var level := 1
var causes := {}

func action(id: int, command: String, data := {}):
	var reason: String = teams.action(id,command,data)
	if reason:
		printerr("FAIL ",command," ",reason)
		failed = true

func duel(first: String, second: String, distance: int, pair: int, flip: int) -> int:
	action(1,"sandbox")
	action(1,"class",{"role":second if flip else first})
	action(other,"class",{"role":first if flip else second})
	action(1,"start")
	# Spread uses slot, sequence and combat tick. A long duel must not
	# change the next pairing's random stream.
	teams.combat.combat_tick = pair*1000
	for player in teams.players.values(): player.shot_seq = 0
	var a := Bot.new(true)
	var b := Bot.new(true)
	var swap := (pair % 2) if validation else 0
	a.seed_value = pair*2+1+swap
	b.seed_value = pair*2+2-swap
	a.difficulty = level
	b.difficulty = level
	if varied:
		# Vary phase and lane independently across arenas. Retain the same
		# controllers on each side when the two classes exchange places.
		a.seed_value = hash([pair,game.arena_id,0]) % 10000
		b.seed_value = hash([pair,game.arena_id,1]) % 10000
	if distance:
		game.pilot.position = Vector3(0,150.903,distance*.5)
		game.roster[other].position = Vector3(0,150.903,-distance*.5)
	for tick in 900:
		var cmd := a.think(teams,1)
		game.step_roster(cmd,{other:b.think(teams,other)})
		if teams.phase == "result":
			for player in teams.players.values():
				if not player.alive:
					var cause: String = player.death.cause
					causes[cause] = causes.get(cause,0)+1
			return (teams.winning_team ^ flip) if teams.winning_team >= 0 else 2
	return 3

func matchups(distance: int, start: int, count: int):
	for i in 3:
		for j in range(i+1,3):
			var results := [0,0,0,0]
			var sides := [0,0]
			for pair in range(start,start+count):
				for flip in 2:
					var result := duel(Teams.ROLES[i],Teams.ROLES[j],distance,pair,flip)
					results[result] += 1
					if result < 2: sides[result ^ flip] += 1
			print("DUEL ",Teams.ROLES[i]," ",Teams.ROLES[j]," ",distance," ",results)
			print("SIDES ",sides)

func duels():
	action(1,"settings",{"mode":"lts","respawns":0})
	var args := OS.get_cmdline_user_args()
	validation = "--validation" in args
	varied = "--field" in args or "--fresh" in args or "--verify" in args
	if "--easy" in args: level = 0
	if "--hard" in args: level = 2
	if validation or varied or "--maps" in args or "--lobby" in args:
		for map in game.Catalog.NAMES.size():
			game.load_arena(map)
			for body in game.roster.values(): game.configure_pilot(body)
			await physics_frame
			await physics_frame
			print("MAP ",game.Catalog.title(map))
			if "--verify" in args: matchups(0,300,8)
			elif "--fresh" in args: matchups(0,200,8)
			elif "--field" in args: matchups(0,100,4)
			elif "--lobby" in args: matchups(0,0,3)
			elif validation: matchups(0,20,8)
			else: matchups(0,16,4)
		return
	var floor_body := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = Vector3(300,1,300)
	floor_body.add_child(hit)
	floor_body.position.y = 149.5
	root.add_child(floor_body)
	await physics_frame
	for distance in [4,18,55,0]:
		if not distance:
			floor_body.free()
			await physics_frame
		matchups(distance,8 if "--holdout" in OS.get_cmdline_user_args() else 0,8)

func report(label: String, samples: Array):
	samples.sort()
	print("TIMING ",label," us p50=",samples[599]," p95=",samples[1139]," p99=",samples[1187])

func squads(rotation := 0):
	# One of each class per side. Rotate the fourth slot and use actual lobby
	# bot seeds. The host takes the one seed never assigned by add_bot().
	for i in 6:
		if not rotation and game.add_bot(i%2):
			failed = true
			return
	# A capped scrimmage can leave the previous rotation live.
	action(1,"sandbox")
	action(1,"settings",{"mode":"lts","respawns":0})
	for map in game.Catalog.NAMES.size():
		if rotation and map not in [0,1,8]: continue
		game.load_arena(map)
		for body in game.roster.values(): game.configure_pilot(body)
		await physics_frame
		await physics_frame
		for first in Teams.ROLES:
			for second in Teams.ROLES:
				if first == second: continue
				action(1,"sandbox")
				var slots := [0,0]
				for p in teams.players.values():
					var index: int = (slots[p.team]+rotation)%4
					var role: String = Teams.ROLES[index] if index < 3 else [first,second][p.team]
					action(p.id,"class",{"role":role})
					slots[p.team] += 1
				if slots != [4,4]: failed = true
				action(1,"start")
				teams.combat.combat_tick = 0
				for p in teams.players.values(): p.shot_seq = 0
				var controllers: Dictionary = game.bots.duplicate()
				controllers[1] = Bot.new(true)
				var elapsed := 0
				while elapsed < 1200 and teams.phase == "live":
					var commands: Dictionary = game.bot_roster.commands(teams,controllers)
					var cmd: Array = commands[1]
					commands.erase(1)
					game.step_roster(cmd,commands)
					elapsed += 1
				var winner: int = teams.winning_team if teams.phase == "result" else -2
				print("SQUAD,",game.Catalog.title(map),",",first,",",second,",",winner,",",elapsed,",",rotation)

func measure():
	action(1,"sandbox")
	for i in 6:
		if game.add_bot(i%2,Teams.ROLES[(i/2+1)%3]): return false
	action(1,"settings",{"mode":"deathmatch"})
	action(1,"start")
	var controllers: Dictionary = game.bots.duplicate()
	controllers[1] = Bot.new(true)
	var decisions := []
	var simulation := []
	var snapshots := []
	var total := []
	for tick in 1320:
		var t := Time.get_ticks_usec()
		var commands: Dictionary = game.bot_roster.commands(teams,controllers)
		var cmd: Array = commands[1]
		commands.erase(1)
		var u := Time.get_ticks_usec()
		game.step_roster(cmd,commands)
		var v := Time.get_ticks_usec()
		game.view_for(1)
		var w := Time.get_ticks_usec()
		if tick >= 120:
			decisions.append(u-t)
			simulation.append(v-u)
			snapshots.append(w-v)
			total.append(w-t)
	report("decision",decisions)
	report("simulation",simulation)
	report("view",snapshots)
	report("total",total)
	print("SCORE ",teams.wins)
	return teams.players.size() == 8 and teams.phase == "live"

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	if game.add_bot(1):
		quit(1)
		return
	other = game.bots.keys()[0]
	teams = game.teams
	await physics_frame
	if "--squads" in OS.get_cmdline_user_args():
		await squads()
		if "--rotate" in OS.get_cmdline_user_args():
			for rotation in range(1,4): await squads(rotation)
	elif "--duels" in OS.get_cmdline_user_args():
		await duels()
		print("CAUSES ",JSON.stringify(causes))
	else:
		failed = not measure() or failed
	game.free()
	await process_frame
	print("AUDIT COMPLETE failed=",failed)
	quit(int(failed))
