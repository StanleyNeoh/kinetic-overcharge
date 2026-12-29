extends Node

# Run whole ticks synchronously, as in arena_audit. Wall times exclude rendering,
# frame caps and socket I/O. Trace runs write the complete outputs outside timing.
const Bot = preload("res://practice_bot.gd")
const Pilot = preload("res://pilot.gd")
const WARMUP := 120
const STEPS := 1200
const LANES := ["duel","squad","minefield","range","sensors","models"]
const GEAR := [
	{"role":"Rogue","katana":"Twin Fang","revolver":"Frontier"},
	{"role":"Hacker","sniper":"Marksman rifle","shotgun":"Mirage"},
	{"role":"Operator","launcher":"Demolisher","minigun":"Autocannon"},
	{"role":"Rogue","katana":"Twin Fang","revolver":"Frontier"},
]
var game
var teams
var controllers := {}
var trace: FileAccess
var failed := false

func _ready():
	run.call_deferred()

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failed = true

func action(id: int, command: String, data := {}):
	var reason: String = teams.action(id,command,data)
	check(reason.is_empty(),command+" "+reason)

func prepare(lane: String):
	seed(424242)
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	teams = game.teams
	controllers.clear()
	if lane=="models": return
	if lane=="range":
		game.go_home()
		game.hangar.hide()
		var config: Dictionary = game.hangar.practice.config.duplicate(true)
		config.merge({"count":3,"scored":false,"instant":true,"ammo":true,"god":true},true)
		game.inventory.role = "Operator"
		game.inventory.loadout.launcher = "Demolisher"
		game.start_training(0,config)
		check(teams.players.size()==41,"Free World targets")
		return
	game.create_lobby()
	var size := 2 if lane=="duel" else 8
	for i in range(1,size): check(game.add_bot(i%2)=="","add bot")
	action(1,"sandbox")
	var slots := [0,0]
	for p in teams.players.values():
		var slot: int = slots[p.team]
		var kit: Dictionary = GEAR[slot]
		if lane=="minefield":
			kit = GEAR[2] if slot<2 else {"role":"Hacker","shotgun":"Pump shotgun"}
		elif lane=="sensors":
			kit = {"role":"Hacker","sniper":"Sniper","shotgun":"Pump shotgun"}
		action(p.id,"class",kit)
		slots[p.team] += 1
	action(1,"settings",{"mode":"deathmatch","duration":120})
	action(1,"start")
	teams.combat.combat_tick = 0
	check(teams.players.size()==size and slots[0]==slots[1],"balanced sides")
	if lane not in ["minefield","sensors"]:
		controllers = game.bots.duplicate()
		controllers[1] = Bot.new(true)
		return
	# Use the same flat arena for heavy crossfire and overlapping sensors.
	# Seed the deployables once and begin timing after the setup period.
	var floor_body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = Vector3(300,1,300)
	floor_body.add_child(collider)
	floor_body.position.y = 149.5
	game.add_child(floor_body)
	slots = [0,0]
	for p in teams.players.values():
		var x: float = (slots[p.team]-1.5)*10.
		slots[p.team] += 1
		p.body.position = Vector3(x,150.903,30.-60.*p.team)
		p.body.velocity = Vector3.ZERO
		p.body.ground = true
		teams.aim(p.id,PI*p.team,0.)
		if lane=="sensors":
			teams.combat.beacons.append({"owner":p.id,"team":p.team,"position":Vector3(x,150.18,0),
				"hp":teams.combat.BEACON_HP,"created":0,"normal":Vector3.UP,"discovery":{}})
			p.beacon_cd = teams.combat.BEACON_RETRIEVE
			action(p.id,"slot_2")
			continue
		if p.role=="Hacker":
			action(p.id,"slot_2")
			continue
		for i in teams.combat.Demolisher.MINE_LIMIT:
			var at := Vector3(x,150.15,(i*4.+3.)*(1-2*p.team))
			teams.combat.Demolisher._launch(teams.combat,p,at,Vector3.DOWN,"Mine")
			var mine: Dictionary = teams.combat.orbs.back()
			mine.merge({"landed":true,"arm":0,"normal":Vector3.UP,"velocity":Vector3.ZERO},true)
			mine.trail.clear()

func inputs(lane: String, tick: int) -> Dictionary:
	if lane=="range":
		var neutral = game.training.prepare()
		var commands: Dictionary = neutral.duplicate() if neutral is Dictionary else game.bot_roster.commands(teams,game.bots)
		commands[1] = [sin(tick*.022)*.3,-.08,Vector2.ZERO,0]
		if tick%24==0: action(1,"ability1")
		if tick%42==1: action(1,"fire")
		return commands
	if lane not in ["minefield","sensors"]: return game.bot_roster.commands(teams,controllers)
	var result := {}
	for p in teams.players.values():
		result[p.id] = [PI*p.team,0.,Vector2.ZERO,0]
		if lane=="sensors":
			# Stagger two friendly and two enemy smoke deployments.
			if tick==60+p.slot_id*90 and p.slot_id<=4: action(p.id,"ability2")
		elif p.role=="Hacker" and tick%24==2:
			action(p.id,"charge")
			action(p.id,"release_charge")
	return result

# A rotating set of simultaneous grenades, coins, mines and sentry fire.
# Changes in list order must not rebuild unrelated equipment. Count models
# actually presented, excluding incidental placeholders and their children.
func display():
	var view = game.team_view
	view.set_process(false)
	if not view.fx.active: view.fx.setup()
	var seen := {}
	var samples := []
	var warm := 0
	var kinds := ["Mine","Grenade","Disc","Sentry","Mine","Disc","Grenade","Mine","Sentry","Mine","Mine"]
	var peak := 0
	for tick in WARMUP+STEPS:
		var items := []
		for i in kinds.size():
			var index := (i+int(tick/6))%kinds.size()
			if tick%24>=18 and index<3: continue
			var at := Vector3((index%6-2.5)*1.2,1.6+int(index/6)*1.1,-6.)
			var kind: String = kinds[index]
			items.append({"kind":kind,"team":index%2,"position":at,"velocity":Vector3.FORWARD,
				"landed":kind=="Mine" and (index!=0 or tick%12>=3),"normal":Vector3.UP,"armed":tick%24>=8,
				"yaw":.1,"age":tick/60.,"spin":tick*.1,"trail":PackedVector3Array([at+Vector3.LEFT*.4])})
		peak = maxi(peak,items.size())
		var t0 := Time.get_ticks_usec()
		view.fx.begin(view)
		view.volumes(view.orbs,items,0,false)
		view.fx.finish(Pilot.DT)
		var elapsed := Time.get_ticks_usec()-t0
		if tick>=WARMUP: samples.append(elapsed)
		check(view.orbs.size()==items.size(),"visible models")
		for model in view.orbs:
			seen[model.get_instance_id()] = true
			if trace:
				var lamp = model.get_meta("sensor",null) if model.has_meta("sensor") else null
				trace.store_var([model.transform,model.visible,lamp.visible if lamp else false,
					lamp.material_override.albedo_color if lamp and lamp.visible else Color.WHITE])
		if tick==WARMUP-1: warm = seen.size()
		await get_tree().process_frame
	report({"lane":"models","ticks":STEPS,"peak":peak,"created":seen.size(),"after_warmup":seen.size()-warm},{"total":samples})

# Exercise the rejection bounds with the original and optimized collision
# functions. Only the verification launches run these extra unscored cases.
func sweep_trace():
	var combat = teams.combat
	var p: Dictionary = combat.live[0]
	var q: Dictionary = combat.live[1]
	var body: Pilot = q.body
	var rng := RandomNumberGenerator.new()
	rng.seed = 48117
	var center := Vector3(0,220,0)
	var hits := [0,0,0,0,0]
	combat.orbs.clear()
	combat.barriers.clear()
	combat.beacons.clear()
	combat.sentries.clear()
	q.start = center
	body.position = center
	for group in 5:
		combat.live = [p,q] if group==0 else [p]
		if group:
			combat.beacons = [{"kind":["","Beacon","Mine","Disc","Barrier"][group],
				"team":q.team,"position":center,"hp":10}]
		for i in (16384 if not group else 4096):
			var direction := Vector3.FORWARD.rotated(Vector3.RIGHT,rng.randf_range(-1.55,1.55)).rotated(Vector3.UP,rng.randf_range(-PI,PI))
			var length: float = [0.,.01,1.4,3.,15.,80.,250.,2000.][i%8]
			var radius: float = [0.,.16,.32,.65][int(i/8)%4]
			var offset := direction.cross(Vector3.UP).normalized().rotated(direction,rng.randf_range(0.,TAU))
			var aim := center+offset*rng.randf_range(0.,6. if group==4 else 3.5)
			var start := aim-direction*length*rng.randf_range(.05,1.25)
			if group==0:
				body.combat_role = teams.ROLES[i%3]
				body.wing_right = Vector3.RIGHT.rotated(Vector3.UP,rng.randf_range(-PI,PI))
				body.crouched = bool(i&32)
				body.deployed = bool(i&64)
				body.ground = not body.deployed and bool(i&128)
				body.wall_normal = body.wing_right if i&256 and not body.ground else Vector3.ZERO
				body.axis = direction
				body.velocity = direction*rng.randf_range(0.,70.)
			var hit: Dictionary = combat._trace(p,start,start+direction*length,radius)
			if hit: hits[group] += 1
			trace.store_var(hit.get("point",Vector3.INF))
	for n in hits: check(n>0,"sweep hit coverage")
	print("SWEEPS ",JSON.stringify(hits))

func report(row: Dictionary, samples: Dictionary):
	for stage in samples:
		var ordered: Array = samples[stage]
		if ordered.is_empty(): continue
		ordered.sort()
		var n := ordered.size()
		row[stage] = [ordered[ceili(n*.5)-1],ordered[ceili(n*.95)-1],ordered[ceili(n*.99)-1],ordered.reduce(func(a,b): return a+b)]
	print("WEAPON ",JSON.stringify(row))

func measure(lane: String):
	prepare(lane)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if lane=="models":
		await display()
		game.free()
		await get_tree().process_frame
		return true
	var samples := {"inputs":[],"simulation":[],"local":[],"remote":[],"encode":[],"total":[]}
	# The same scene runs against revisions predating broadcast_views.
	var batched: bool = game.has_method("broadcast_views")
	var peak := 0
	var smoke_peak := 0
	var moves := {"vaults":0,"mines":0,"marks":0,"coins":0}
	var sent := 0
	var fingerprint := 0
	for tick in WARMUP+STEPS:
		var start: Vector3 = game.pilot.position
		var send: bool = lane!="range" and (tick+1)%3==0
		var t0 := Time.get_ticks_usec()
		var commands := inputs(lane,tick)
		var cmd: Array = commands[1]
		commands.erase(1)
		var t1 := Time.get_ticks_usec()
		game.step_roster(cmd,commands)
		if lane=="range": game.training.observe(start)
		var t2 := Time.get_ticks_usec()
		var shared: Dictionary = game.broadcast_views() if send and batched else {}
		var local: Dictionary = game.view_for(1,shared)
		game.apply_team_state(local)
		var t3 := Time.get_ticks_usec()
		var guests := []
		if send:
			if not batched: shared = game.public_roster()
			for id in game.roster:
				if id!=1: guests.append(game.view_for(id,shared))
		var t4 := Time.get_ticks_usec()
		var packets := []
		for view in guests:
			var raw := var_to_bytes(view)
			packets.append(raw.compress(game.CODEC))
		var t5 := Time.get_ticks_usec()
		peak = maxi(peak,local.orbs.size())
		smoke_peak = maxi(smoke_peak,local.clouds.size())
		for p in teams.players.values():
			if p.mine_cd==teams.combat.Demolisher.MINE_COOLDOWN: moves.mines += 1
			if p.mark_cd==teams.combat.Marksman.RECHARGE: moves.marks += 1
			for burst in p.bursts:
				if burst.expires==teams.combat.combat_tick+teams.combat.BURST_TICKS and burst.event[2]=="Vaulting Cut":
					moves.vaults += 1
		for orb in teams.combat.orbs:
			if orb.kind=="Disc" and orb.age==1: moves.coins += 1
		for packet in packets: sent += packet.size()
		if trace: trace.store_var([cmd,commands,local,guests,packets])
		fingerprint = hash([fingerprint,cmd,commands,local,packets])
		if tick<WARMUP: continue
		samples.inputs.append(t1-t0)
		samples.simulation.append(t2-t1)
		samples.local.append(t3-t2)
		if send:
			samples.remote.append(t4-t3)
			samples.encode.append(t5-t4)
		samples.total.append(t5-t0)
	check(teams.phase==("sandbox" if lane=="range" else "live"),"unfinished match")
	if lane=="minefield": check(peak==60,"twenty mines plus forty pellets")
	if lane=="range": check(peak>=5,"mine limit exercised")
	if lane=="sensors": check(teams.combat.beacons.size()==8 and game.team_state.contacts.size()==4 and smoke_peak>=2,"overlapping scans")
	report({"lane":lane,"ticks":STEPS,"peak":peak,"smoke_peak":smoke_peak,"moves":moves,"bytes":sent,"fingerprint":fingerprint,"score":teams.wins},samples)
	if trace and lane=="minefield": sweep_trace()
	game.free()
	await get_tree().process_frame
	return true

func run():
	var lanes := LANES.duplicate()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--trace="):
			trace = FileAccess.open(arg.trim_prefix("--trace="),FileAccess.WRITE)
			check(trace!=null,"open output")
		if arg.begins_with("--lane="):
			lanes = [arg.trim_prefix("--lane=")]
			check(lanes[0] in LANES,"unknown lane")
	for lane in lanes:
		if failed: break
		check(await measure(lane)==true,"completed "+lane)
	if trace:
		trace.flush()
		check(trace.get_error()==OK and trace.get_position()>0,"complete output")
		trace.close()
	if not failed: print("WEAPON PERFORMANCE COMPLETE ",lanes.size())
	get_tree().quit(int(failed))
