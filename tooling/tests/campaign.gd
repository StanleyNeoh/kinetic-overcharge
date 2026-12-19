# One isolated battle. campaign.py owns pairing, validation and atomic commits.
extends SceneTree

const Bot = preload("res://practice_bot.gd")
const Pilot = preload("res://pilot.gd")
var game
var teams
var controllers := {}
var metrics := {}
var trajectory := HashingContext.new()
var events := []

func _initialize():
	await physics_frame
	var directory := OS.get_cmdline_user_args()[0]
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(directory+"/leg.json"))
	seed(int(spec.seed))
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.load_arena(int(spec.arena))
	teams = game.teams
	var error := setup(spec)
	if error:
		push_error(error)
		quit(1)
		return
	await physics_frame
	await physics_frame
	var inputs := FileAccess.open(directory+"/inputs.bin",FileAccess.WRITE)
	var report := simulate(spec,inputs)
	inputs.close()
	game.queue_free()
	await process_frame
	print("BATTLE ",JSON.stringify(report))
	quit()

func setup(spec: Dictionary) -> String:
	# Controller order remains constant when we permute peer IDs or registration.
	for i in spec.pilots.size():
		var config: Dictionary = spec.pilots[i]
		var bot := Bot.new(true)
		bot.seed_value = int(config.seed)
		bot.difficulty = int(spec.level)
		controllers[int(config.id)] = bot
	for i in spec.join_order:
		var config: Dictionary = spec.pilots[int(i)]
		var id := int(config.id)
		var body: Pilot = game.pilot if id == 1 else Pilot.new()
		if id != 1: game.add_child(body)
		game.configure_pilot(body)
		body.online = true
		body.tool_id = id
		game.roster[id] = body
		var reason: String = teams.join(id,body,str(id))
		if reason: return reason
		var p: Dictionary = teams.players[id]
		p.team = int(config.side)
		p.next = config.role
		p.slot_id = int(config.slot)
		p.practice_spawn = Vector3(config.x,config.y,config.z)
	for command in ["sandbox","settings","start"]:
		var options := {"mode":spec.mode,"duration":int(spec.duration),"balance":false,
			"respawns":int(spec.respawns),"abilities":spec.abilities}
		var error: String = teams.action(1,command,options if command == "settings" else {})
		if error: return error
	for id in controllers:
		var p: Dictionary = teams.players[id]
		p.body.hp = int(spec.hp)
		if spec.hp < 100: p.body.heal = Pilot.HEAL_DELAY
		p.range_stats = {"shots":0,"hits":0,"damage":0.0,"airshots":0,"streak":0,"peak":0}
		metrics[id] = {"first_contact":0,"first_shot":0,"first_damage":0,"first_death":0,
			"ability_requests":0,"ready_target_ticks":0,"frozen_ticks":0,"air_ticks":0,
			"sprint_ticks":0,"wing_ticks":0,"boost_requests":0,"last_boost_request":0,
			"death_within_60_of_request":0,"slot_ticks":[0,0],"life":p.spawn_id,
			"respawns":0,"last_spawn":1,"deaths_within_60_of_spawn":0,
			"receipt_seq":0,"damage_by_target":{},"deaths":0,"kills":0}
	return ""

func observe(id: int, tick: int):
	var p: Dictionary = teams.players[id]
	var m: Dictionary = metrics[id]
	if p.range_stats.shots and not m.first_shot: m.first_shot = tick
	if p.range_stats.damage and not m.first_damage: m.first_damage = tick
	if p.spawn_id != m.life:
		m.life = p.spawn_id
		m.respawns += 1
		m.last_spawn = tick
	if p.deaths > m.deaths:
		if not m.first_death: m.first_death = tick
		if tick-m.last_spawn < 60: m.deaths_within_60_of_spawn += 1
		if m.last_boost_request and tick-m.last_boost_request < 60: m.death_within_60_of_request += 1
	m.deaths = p.deaths
	m.kills = p.kills
	for receipt in p.receipts:
		var hit: Array = receipt.event
		if hit[0] <= m.receipt_seq: continue
		m.receipt_seq = hit[0]
		var target := str(hit[4])
		m.damage_by_target[target] = m.damage_by_target.get(target,0)+hit[2]
	if p.alive and teams.phase not in ["break","result"]:
		m.slot_ticks[p.slot] += 1
		if p.ready_target: m.ready_target_ticks += 1
		if p.freeze: m.frozen_ticks += 1
		if not p.body.ground: m.air_ticks += 1
		if p.body.sprinting: m.sprint_ticks += 1
		if p.body.deployed: m.wing_ticks += 1
	trajectory.update(var_to_bytes([p.body.position,p.body.velocity,p.body.hp,p.slot,p.alive]))

func simulate(spec: Dictionary, inputs: FileAccess) -> Dictionary:
	trajectory.start(HashingContext.HASH_SHA256)
	var tick := 0
	var contact := 0
	var last := []
	var start := Time.get_ticks_usec()
	while tick < int(spec.ticks) and teams.phase != "result":
		tick += 1
		var commands := {}
		var frame := []
		for id in controllers:
			var p: Dictionary = teams.players[id]
			var m: Dictionary = metrics[id]
			var bot: Bot = controllers[id]
			var cmd := bot.think(teams,id)
			commands[id] = cmd
			frame.append([cmd,p.commands])
			if bot.target and p.alive and not m.first_contact:
				m.first_contact = tick
				if not contact: contact = tick
			if p.commands.has("ability1") or p.commands.has("ability2"): m.ability_requests += 1
			if cmd[3] & Pilot.BOOST:
				m.boost_requests += 1
				m.last_boost_request = tick
		inputs.store_var(frame)
		game.step_roster(commands[1],commands)
		for id in controllers: observe(id,tick)
		var objective: Array = [teams.phase,teams.wins.duplicate(),teams.carriers.duplicate(),teams.pool.duplicate()]
		if objective != last:
			events.append([tick,objective])
			last = objective
	var elapsed := Time.get_ticks_usec()-start
	var pilots := []
	for id in controllers:
		var p: Dictionary = teams.players[id]
		var m: Dictionary = metrics[id]
		m.hp = p.body.hp
		m.range_stats = p.range_stats
		m.decisions = controllers[id].stats
		pilots.append(m)
	var reason := "timeout" if contact else "no_contact"
	if teams.phase == "result": reason = "draw" if teams.result == "Draw" else "completed"
	return {"ticks":tick,"simulation_us":elapsed,"contact":contact,"reason":reason,
		"result":teams.result,"events":events,"pilots":pilots,"settings":teams.settings,
		"trajectory":trajectory.finish().hex_encode(),"tuning":game.pilot.tuning}
