extends "res://tests/arena_audit.gd"
# Exercise real rules and physics. Report short scrimmages separately from
# isolated decision assertions. An Elimination sample covers one round.
func check(condition: bool, label: String):
	if not condition:
		printerr("FAIL ",label)
		failed = true

func decisions():
	var roster: Array = teams.players.values()
	var p: Dictionary = roster[0]
	var enemy: Dictionary = roster[1]
	var ally: Dictionary = roster[2]
	var rival: Dictionary = roster[3]
	var origin := Vector3(0,100,0)
	for mode in teams.MODES:
		action(1,"sandbox")
		action(1,"settings",{"mode":mode})
		action(1,"start")
		var bot := Bot.new(true)
		p.body.position = origin
		enemy.body.position = origin+Vector3.BACK*35
		rival.body.position = origin+Vector3.BACK*45
		ally.body.position = origin+Vector3.RIGHT*18
		match mode:
			"lts","elimination":
				p.body.hp = 25
				for i in 6: bot.think(teams,p.id)
				check(bot.goal == ally.body.position and bot.regrouping,mode+" wounded pilot regroups")
				if mode == "lts": teams.phase = "sudden"
				teams._death(ally)
				for i in 6: bot.think(teams,p.id)
				check(not bot.regrouping,mode+" no following fallen teammate")
				teams.phase = "break"
				var cmd: Array = bot.think(teams,p.id)
				check(not cmd[3] and cmd[2] == Vector2.ZERO and not p.commands,mode+" break")
			"deathmatch":
				enemy.body.position = origin+Vector3.FORWARD*20
				rival.body.position = origin+Vector3.FORWARD*25
				rival.body.hp = 20
				for i in 6: bot.think(teams,p.id)
				check(bot.target == enemy.id,"no reading unearned enemy health")
				p.focus[rival.id] = {"spawn":rival.spawn_id,"until":teams.combat.combat_tick+60}
				for i in 6: bot.think(teams,p.id)
				check(bot.target == rival.id and bot.seen < 6,"finish visible tagged rival with new reaction delay")
				p.smoked = [rival.id]
				for i in 6: bot.think(teams,p.id)
				check(bot.target == enemy.id,"cannot finish through smoke")
			"hill":
				p.body.position = Vector3(0,1,32)
				enemy.body.position = Vector3(0,1,15)
				var guard := Bot.new(true)
				bot.think(teams,p.id)
				guard.think(teams,ally.id)
				check(bot.lane != guard.lane,"split hill approaches")
				var cmd: Array
				for i in 6: cmd = bot.think(teams,p.id)
				var movement := Vector3(cmd[2].x,0,cmd[2].y).rotated(Vector3.UP,cmd[0])
				check(bot.target == enemy.id and movement.z < 0,"advance while tracking on hill")
			"ctf":
				teams.carriers[1] = ally.id
				ally.body.position = Vector3(4,1,-30)
				bot.think(teams,p.id)
				check(bot.goal.is_equal_approx(ally.body.position.move_toward(teams.BASES[0],8.)),"screen friendly carrier")
				teams.carriers[1] = p.id
				teams.combat.equip_hammer(p)
				p.body.position = Vector3(0,13,119)
				enemy.body.position = p.body.position+Vector3.BACK*2
				for i in 90: bot.think(teams,p.id)
				check(not p.commands.has("fire") and not p.commands.has("super_jump"),"carrier ignores unseen pursuer")
				check(bot.goal == teams.BASES[0],"carrier returns instead of hunting")
				enemy.body.position = p.body.position+Vector3.FORWARD*2
				for i in 48: bot.think(teams,p.id)
				check(not p.commands.has("fire"),"carrier still reacting")
				for i in 36: bot.think(teams,p.id)
				check(p.commands.has("fire"),"carrier protects return route")

# Observe combat results after simulation. Ability requests can miss,
# be interrupted, or leave a weapon waiting for a turn or a cooldown.
func record_skills(tally: Dictionary):
	var combat = teams.combat
	for p in teams.players.values():
		if p.smoke_cd==combat.SMOKE_DELAY: tally.smoke += 1
		if p.beacon_cd==combat.BEACON_RETRIEVE: tally.beacon += 1
		if p.missile==combat.MISSILE_COOLDOWN: tally.missile += 1
		for burst in p.bursts:
			if burst.expires!=combat.combat_tick+combat.BURST_TICKS: continue
			match burst.event[2]:
				"Sentry": tally.sentry += 1
				"Redirect": tally.dash += 1
	for orb in combat.orbs:
		if orb.kind=="Disc" and orb.age==1: tally.coins += 1
		if orb.kind=="Sentry" and orb.remaining==combat.SENTRY_RANGE: tally.rounds += 1

func scrimmage(mode: String, map: int):
	action(1,"sandbox")
	var controllers := {}
	var slot := 0
	for id in teams.players:
		var controller := Bot.new(true)
		controller.seed_value = slot
		controllers[id] = controller
		action(id,"class",{"role":Teams.ROLES[(map+int(slot/2)+slot%2)%3]})
		slot += 1
	var loadouts := "--loadouts" in OS.get_cmdline_user_args()
	if loadouts: game.bot_roster.equip(teams,controllers,mode)
	var duration: int = Teams.DEFAULTS.duration if mode=="ctf" and "--full-hammer" in OS.get_cmdline_user_args() else 60
	if mode != "sandbox":
		action(1,"settings",{"mode":mode,"duration":duration,"respawns":1})
		action(1,"start")
	teams.combat.combat_tick = 0
	for player in teams.players.values(): player.shot_seq = 0
	var elapsed := 0
	var holds := 0
	var contest := 0
	var pickups := 0
	var attempts := 0
	var old := [0,0]
	var first := 0
	var skills := "--skills" in OS.get_cmdline_user_args()
	var tally := {"smoke":0,"beacon":0,"sentry":0,"rounds":0,"missile":0,"dash":0,"coins":0,"refunds":0}
	for p in teams.players.values(): tally.refunds -= p.refund_seq
	var trace := "--tactics" in OS.get_cmdline_user_args()
	var states := {}
	var stages := {}
	var flying := 0
	var active_ticks := 0
	var gear := {"marks":0,"mirages":0,"switches":0,"mines":0,"detonations":0,"domes":0,"vaults":0,"catches":0,"strikes":0,"flashes":0,"dodges":0,"focus":0}
	for p in teams.players.values(): gear.switches -= p.switch_seq
	while elapsed < (duration*60 if mode == "ctf" else 1800) and teams.phase in ["sandbox","live","sudden"]:
		var cmd: Dictionary = game.bot_roster.commands(teams,controllers)
		var host: Array = cmd[1]
		cmd.erase(1)
		game.step_roster(host,cmd)
		if skills: record_skills(tally)
		if loadouts:
			for p in teams.players.values():
				if p.mirage and p.mirage.ticks==1: gear.mirages += 1
				if p.mark_cd==teams.combat.Marksman.RECHARGE: gear.marks += 1
				if p.mine_cd==teams.combat.Demolisher.MINE_COOLDOWN: gear.mines += 1
				if p.evade_cd==60: gear.dodges += 1
				if game.bot_roster.orders.get(p.id,{}).has("focus_id"): gear.focus += 1
				for burst in p.bursts:
					if burst.expires!=teams.combat.combat_tick+teams.combat.BURST_TICKS: continue
					match burst.event[2]:
						"Mine": gear.detonations += 1
						"Barrier": gear.domes += 1
						"Vaulting Cut": gear.vaults += 1
						"Fang catch": gear.catches += 1
						"Fang strike": gear.strikes += 1
						"Flash": gear.flashes += 1
		if trace:
			for id in controllers:
				var p: Dictionary = teams.players[id]
				if not p.alive or not controllers[id].intent: continue
				active_ticks += 1
				if p.body.deployed: flying += 1
				var intent: Dictionary = controllers[id].intent
				states[intent.state] = true
				stages[intent.stage] = true
		elapsed += 1
		for team in 2:
			if not old[team] and teams.carriers[team]: pickups += 1
			old[team] = teams.carriers[team]
		if teams.hill_owner >= 0: holds += 1
		if teams.hill_owner == -2: contest += 1
		if not first and teams.wins.max(): first = elapsed
	var kills := 0
	var deaths := 0
	for p in teams.players.values():
		kills += p.kills
		deaths += p.deaths
		attempts += p.shot_seq
		tally.refunds += p.refund_seq
		gear.switches += p.switch_seq
	if loadouts:
		print("WEAPONS,",map,",",mode,",",",".join(gear.values().map(func(n): return str(n))))
	if skills:
		print("SKILLS,",map,",",mode,",",tally.smoke,",",tally.beacon,",",tally.sentry,",",tally.rounds,",",tally.missile,",",tally.dash,",",tally.coins,",",tally.refunds)
	print("MODE,",map,",",mode,",",elapsed,",",teams.phase,",",kills,",",deaths,",",attempts,",",teams.wins[0],",",teams.wins[1],",",holds,",",contest,",",pickups,",",first)
	if trace:
		print("TACTICS,",map,",",mode,",",flying,",",active_ticks,","," ".join(states.keys()),","," ".join(stages.keys()))
	if mode == "deathmatch" and kills != teams.wins[0]+teams.wins[1]: failed = true
	if mode == "hill" and holds != teams.hill_ticks[0]+teams.hill_ticks[1]: failed = true
	if mode == "sandbox" and (teams.phase != "sandbox" or teams.wins.max()): failed = true
	if mode == "elimination" and teams.pool.max(): failed = true
	if "--scrimmages-only" not in OS.get_cmdline_user_args():
		if mode == "hill": check(holds >= 60 and attempts > 0,"fight for the hill on map %d"%map)
		if mode == "ctf": check(pickups > 0,"reach a hammer on map %d"%map)
		if mode in ["deathmatch","sandbox","lts","elimination"]:
			check(kills > 0,"resolve contact in %s on map %d"%[mode,map])

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	for side in [1,0,1]:
		if game.add_bot(side): failed = true
	if "--full-teams" in OS.get_cmdline_user_args():
		for side in [0,1,0,1]:
			if game.add_bot(side): failed = true
	teams = game.teams
	var maps := range(game.Catalog.NAMES.size()) if "--all" in OS.get_cmdline_user_args() else [0,3]
	for map in maps:
		game.load_arena(map)
		for body in game.roster.values(): game.configure_pilot(body)
		await physics_frame
		await physics_frame
		if "--full-hammer" in OS.get_cmdline_user_args():
			scrimmage("ctf",map)
		else:
			for mode in game.BOT_MODES: scrimmage(mode,map)
	# Allow the same observational run against older controllers which
	# predate the new decision state checked by the regression cases.
	if "--scrimmages-only" not in OS.get_cmdline_user_args(): decisions()
	game.free()
	await process_frame
	print("BOT MODES COMPLETE failed=",failed)
	quit(int(failed))
