extends "res://tests/arena_audit.gd"
# Exercise the boundary between shared orders, pilot tactics and real inputs.
const Pilot = preload("res://pilot.gd")
const STILL := [0.,0.,Vector2.ZERO,0]
const CROSSING := Vector3(0,100,-12)
var checks := 0
var squad := {}
var mover: Dictionary
var guard: Dictionary
var enemy: Dictionary
var rival: Dictionary
var roster

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL ",label)

func start(mode: String):
	action(1,"sandbox")
	for id in teams.players: action(id,"class",{"role":"Hacker"})
	if mode!="sandbox":
		action(1,"settings",{"mode":mode,"duration":60})
		action(1,"start")
	var players: Array = teams.players.values()
	mover = players[0]
	enemy = players[1]
	guard = players[2]
	rival = players[3]
	squad = {1:Bot.new(true),guard.id:Bot.new(true)}
	for i in 4:
		var p: Dictionary = players[i]
		p.body.ground = true
		p.body.position = Vector3(-6 if i<2 else 6,100,22 if p.team==0 else 90)
		teams.aim(p.id,0. if p.team==0 else PI,0.)

func step(cmd: Dictionary):
	var host: Array = cmd[1]
	cmd.erase(1)
	cmd[enemy.id] = STILL
	cmd[rival.id] = STILL
	game.step_roster(host,cmd)

func sighting():
	teams.sightings[guard.id] = {enemy.id:{"at":CROSSING,"tick":teams.sight_tick}}

func attack():
	start("deathmatch")
	sighting()
	var first: Dictionary = roster.commands(teams,squad)
	check(first[1][2]==Vector2.ZERO and first[guard.id][2]==Vector2.ZERO,"both stage before committing")
	var air: int = 1 if roster.orders[1].job=="air" else guard.id
	var ground: int = 1 if air==guard.id else guard.id
	check(roster.orders[ground].job=="entry" and roster.orders[air].lane!=roster.orders[ground].lane,"separate attack lanes")
	step(first)
	var earlier := false
	var overlap := false
	var deployed := false
	for i in 75:
		var cmd: Dictionary = roster.commands(teams,squad)
		if cmd[air][2]!=Vector2.ZERO and cmd[ground][2]==Vector2.ZERO and roster.orders[ground].wait: earlier = true
		if roster.orders[air].stage=="engage" and roster.orders[ground].stage=="engage": overlap = true
		if teams.players[air].body.deployed and not teams.players[ground].body.deployed: deployed = true
		step(cmd)
	check(earlier and overlap,"air departs first and both engage")
	check(deployed,"only the aerial route opens wings during this approach")
	check(not squad[air].target and not squad[ground].target and not mover.shot_seq and not guard.shot_seq,"shared sighting grants neither target nor fire")
	check(roster.orders[air].context.threat==CROSSING,"movement of invisible enemy cannot update sampled point")
	teams.sight_tick += teams.MEMORY_TICKS
	roster.commands(teams,squad)
	check(roster.orders[air].context.threat==Vector3.ZERO,"expired sightings gone")
	start("deathmatch")
	sighting()
	roster.commands(teams,squad)
	guard.freeze = 12
	roster.commands(teams,squad)
	check(not roster.orders[1].wait and not roster.orders[guard.id].wait,"a blocked departure cancels the split")

func retreat():
	start("elimination")
	mover.body.hp = 25.
	sighting()
	var cmd: Dictionary = roster.commands(teams,squad)
	check(roster.orders[1].wait and roster.orders[guard.id].job=="cover","injured pilot requests cover")
	guard.reload = 6
	cmd = roster.commands(teams,squad)
	check(cmd[1][2]==Vector2.ZERO and roster.orders[1].wait,"reloading guard cannot release partner")
	guard.reload = 0
	var moved := false
	var transfer := false
	var returned := false
	var first := mover.body.position as Vector3
	var second := guard.body.position as Vector3
	for i in 180:
		cmd = roster.commands(teams,squad)
		var last: Dictionary = roster.orders[guard.id]
		if last.job=="cover" and cmd[1][2]!=Vector2.ZERO and cmd[guard.id][2]==Vector2.ZERO: moved = true
		if last.stage=="regroup" and cmd[guard.id][2]!=Vector2.ZERO:
			transfer = moved and roster.orders[1].job=="cover" and first.distance_to(mover.body.position)>8.
		step(cmd)
		if transfer and second.distance_to(guard.body.position)>8.:
			returned = true
			break
	check(moved,"mover crosses under a stationary guard")
	check(transfer,"guard follows only after the mover turns back with a usable weapon")
	check(returned,"both physically reach the fallback")
	start("elimination")
	mover.body.hp = 25.
	sighting()
	roster.commands(teams,squad)
	teams._death(guard)
	roster.commands(teams,squad)
	check(not roster.orders.has(guard.id) and not roster.orders[1].wait and roster.orders[1].partner==0,"casualty frees the survivor")

func roles():
	start("hill")
	var bots := {guard.id:squad[guard.id]}
	mover.body.position = Vector3(10,1,8)
	guard.body.position = Vector3(12,1,6)
	roster.commands(teams,bots)
	check(not roster.orders.has(1) and roster.orders[guard.id].job!="anchor","human physically holds the hill")
	mover.body.position.y = 12.
	roster.commands(teams,bots)
	check(roster.orders[guard.id].job=="anchor" and not roster.orders[guard.id].partner,"human flying above the zone cannot relieve a holder")
	guard.body.hp = 25.
	roster.commands(teams,squad)
	check(roster.orders[1].job=="relief" and roster.orders[guard.id].job=="anchor","wounded holder remains until relieved")
	mover.body.position.y = 1.
	roster.commands(teams,squad)
	check(roster.orders[1].job=="anchor" and roster.orders[guard.id].job!="anchor","physical handoff changes the holder")
	start("elimination")
	roster.commands(teams,squad)
	var bot = squad[1]
	for t in [1,121,241]: bot.positions.observe(t,enemy.id,CROSSING,Vector3.BACK*20.,mover.body.position)
	teams.phase = "break"
	var quiet: Dictionary = roster.commands(teams,squad)
	check(roster.orders.is_empty() and quiet[1][2]==Vector2.ZERO and not quiet[1][3],"quiet break")
	teams.phase = "live"
	teams._round()
	roster.commands(teams,squad)
	check(bot.positions.read(1).count==3 and not bot.target and not bot.seen,"carry only broad patterns across rounds")
	action(1,"sandbox")
	roster.commands(teams,squad)
	check(bot.positions.read(1).count==0 and bot.lives==1,"new match clears previous patterns and lives")

# A real teammate contributes public observations and physical presence.
# They do not get a bot command, an assigned job or a readiness promise.
func mixed_team():
	start("ctf")
	var bots := {guard.id:squad[guard.id]}
	teams.carriers[1] = mover.id
	teams.combat.equip_hammer(mover)
	mover.body.position = Vector3(18,1,-75)
	guard.body.position = Vector3(12,1,-83)
	var human_view: Vector3 = mover.look
	var cmd: Dictionary = roster.commands(teams,bots)
	var order: Dictionary = roster.orders[guard.id]
	check(not cmd.has(mover.id) and not roster.orders.has(mover.id) and mover.look==human_view and mover.commands.is_empty(),"human retains view and controls")
	check(order.job=="escort" and order.partner==mover.id,"bot screens a human carrier")
	check(squad[guard.id].goal.is_equal_approx(mover.body.position.move_toward(teams.BASES[0],8.)),"screen the next corner")
	teams.carriers[0] = enemy.id
	roster.commands(teams,bots)
	check(roster.orders[guard.id].job=="intercept","a lock sends the only bot to recover the home hammer")
	start("deathmatch")
	bots = {guard.id:squad[guard.id]}
	teams.sightings[mover.id] = {enemy.id:{"at":CROSSING,"tick":teams.sight_tick}}
	guard.body.hp = 25.
	roster.commands(teams,bots)
	order = roster.orders[guard.id]
	check(order.context.threat==CROSSING and not squad[guard.id].target,"a human radar report provides only a search point")
	check(order.job=="solo" and not order.wait and not order.partner,"a solo bot never waits for a human to cover its retreat")

func hammer():
	start("ctf")
	mover.body.position = Vector3(0,12.904,111)
	mover.body.hp = 25.
	teams.carriers[1] = 1
	teams.combat.equip_hammer(mover)
	teams.carriers[0] = enemy.id
	var cmd: Dictionary = roster.commands(teams,squad)
	check(not mover.commands.has("throw_hammer") and not cmd[1][3] & (Pilot.WING | Pilot.BOOST),"locked ring and carrier movement limits")
	teams.carriers[0] = 0
	for i in 30:
		cmd = roster.commands(teams,squad)
		step(cmd)
		if teams.wins[0]: break
	check(squad[1].stats.get("throw_issued",0)==1 and teams.wins[0]==1,"clear throw crosses an unlocked scoring ring")
	start("ctf")
	teams.carriers[1] = 1
	teams.combat.equip_hammer(mover)
	mover.body.hp = 25.
	mover.body.position = Vector3(0,100,5)
	guard.body.position = Vector3(0,100,28)
	roster.commands(teams,squad)
	squad[1].sidestep = 34
	for i in 60:
		cmd = roster.commands(teams,squad)
		if mover.commands.has("throw_hammer"): break
	check(mover.commands.has("throw_hammer") and squad[1].intent.state=="C09","blocked wounded carrier finds a safe pass")
	for i in 36:
		step({1:STILL,guard.id:STILL})
		if teams.carriers[1]==guard.id: break
	check(teams.carriers[1]==guard.id,"receiver can legally collect the landing")

# Supply concrete observations and public scores to the real selector. These
# are decision tests. Physics and execution have separate assertions above.
func example(key: String):
	var bot = squad[1]
	bot.reset_life(mover)
	bot.tick = 180
	var context: Dictionary = teams._counts()
	context.threat = Vector3.ZERO
	var order := {"context":context,"job":"solo","lane":1.}
	var origin: Vector3 = mover.body.position
	bot.contact = origin+Vector3.FORWARD*16.
	if key in ["H03","H04","H08","H13","H16","H18"]:
		mover.body.position = Vector3(10,1,10)
		teams.hill_owner = 0
	if key in ["H05","H11","H15"]: teams.hill_owner = 0
	if key in ["H07","H19","H20"]: teams.hill_owner = 1
	if key in ["H09","H10","D06","E13","L13","S17"]:
		bot.target = enemy.id
		bot.visible_count = 2
	if key in ["H06","H08","H11","C08","C12","C16","D03","D04","D07","D09","D10","D11","D12","D13","D14","L03","L09","L11","L12","L19","E06","E08","E10","E11","E12","E15","E16","E17","S19"] or (key>="S02" and key<="S13"):
		bot.target = enemy.id
		bot.visible_count = 1
	if key in ["D03","E10"]:
		bot.tactics.choose(teams,mover,bot,order,Vector3.ZERO)
		context.living[0] = 1
		bot.tick += 13
	if key in ["E02","L20","E11","S09","L10","S08","E04","E05","S20","D08","S10"]:
		var entry := CROSSING
		var speed := Vector3.BACK*18. if key in ["E02","E11","L20","S09"] else Vector3.ZERO
		if key in ["D08","S10"]: entry.y += 8.
		for t in [1,110]:
			bot.positions.observe(t,enemy.id,entry,speed,origin)
			bot.positions.observe(t+12,enemy.id,entry,speed,origin)
		bot.lives = 2
	if key in ["H13","C09","C12","D12","D13","L06","L12","E16","S07"]: mover.body.hp = 25.
	if key in ["D12","L12","S05","S06","S07"]:
		mover.body.ground = false
		mover.body.deployed = true
	if key in ["H17","C04","D16","S14"]: bot.core = {"kind":"Sentry"}
	if key in ["H18","D18","D19","D20","H19","C10","L14","L15","L16","E18","E19","E20"]: teams.timer = 150
	if key>="C06" and key<="C12":
		teams.carriers[1] = 1
		mover.body.hammer = true
		bot.hammer_contact = bot.target
	match key:
		"H02","E03": order.job = "entry"
		"H04": order.job = "support"
		"H05","E07","D07": order.job = "watch"
		"H06","D09":
			bot.contact.y += 8.
			bot.observed_velocity = Vector3.DOWN*11.
		"H08": teams.hill_owner = -2
		"H10","L02","C02": order.job = "air"
		"H11":
			order.job = "air"
			bot.contact.y += 10.
		"H12": order.job = "relief"
		"H13": order.job = "withdraw"
		"H14","L07":
			context.living[0] = 1
			context.reserved[0] = 1
		"H15","D15":
			order.job = "watch"
			context.threat = CROSSING
		"H16","C07": bot.sidestep = 15
		"H18","D18": teams.wins[0] = 3
		"H19","D19": teams.wins[1] = 3
		"H20": order.stage = "commit"
		"C03": order.job = "steal"
		"C05": mover.body.position = teams.BASES[1]+Vector3.BACK*9.
		"C08": bot.contact = origin+Vector3.FORWARD*2.
		"C09":
			order.partner = guard.id
			guard.body.position = origin+Vector3.BACK*22.
			bot.sidestep = 20
		"C10": mover.body.position = teams.BASES[0]+Vector3.BACK*14.
		"C11","C12":
			teams.carriers[0] = rival.id
			mover.body.position = teams.BASES[0]
			bot.contact = mover.body.position+Vector3.FORWARD*14.
		"C13","C14":
			teams.carriers[1] = guard.id
			order.job = "escort" if key=="C13" else "support"
		"C15": order.job = "defend"
		"C16","C17","C20":
			teams.carriers[0] = enemy.id
			if key=="C20": teams.carriers[1] = guard.id
		"C18","C19": teams.combat.loose_hammers[int(key=="C19")] = {"landed":true}
		"D02","S16","E09":
			order.job = "support"
			order.partner = guard.id
			context.threat = bot.contact
		"D04": bot.wounded_target = true
		"D05": bot.last_contact = bot.tick-6
		"D10": bot.contact.y -= 9.
		"D11":
			bot.contact = origin+Vector3.FORWARD*9.
			bot.observed_velocity = Vector3.BACK*20.
		"D14","S18": mover.reload = 12
		"D17","L08":
			bot.lives = 2
			bot.tick = 66
			order.partner = guard.id
			guard.body.position = origin+Vector3.FORWARD*33.
		"L03","E06": order.partner = guard.id
		"L04":
			teams.pool[0] = 1
			mover.body.hp = 46.
		"L05": order.job = "cover"
		"L09":
			context.living[1] = 1
			context.reserved[1] = 1
		"L11":
			teams.pool[0] = 0
			order.partner = guard.id
		"L13","E13","E19": context.living[0] = 1
		"L14": context.effective[1] = 2
		"L15": context.effective[0] = 2
		"L17","L19":
			context.living[1] = 1
			context.effective[1] = 1
			if key=="L19":
				bot.contact = origin+Vector3.FORWARD*6.
				bot.wounded_target = true
		"L18":
			context.living[0] = 1
			context.effective[0] = 1
		"E05":
			order.job = "air"
			order.partner = guard.id
		"E08","S12": bot.contact = origin+Vector3.FORWARD*39.
		"E11":
			bot.contact = origin+Vector3.FORWARD*10.
			bot.observed_velocity = Vector3.FORWARD*13.
		"E12","E14","E18": context.living[1] = 1
		"E15": context.living = [1,1]
		"E17","S11": bot.contact.y += 16.
		"S03": bot.contact.y += 9.
		"S04": bot.observed_velocity = Vector3.UP*10.
		"S06","S13": bot.contact = origin+Vector3.FORWARD*6.
		"S15": mover.blind = 15
		"S19": mover.body.position = teams.BASES[1]
		"S20": bot.tick = 545
	var choice: Dictionary = bot.tactics.choose(teams,mover,bot,order,Vector3(12,1,12))
	check(choice.state==key,"%s selected %s instead"%[key,choice.state])
	teams.phase = "sandbox"
	bot.tick += 1
	var next: Dictionary = bot.tactics.choose(teams,mover,bot,{"job":"recover","stage":"recover"},Vector3.ZERO)
	check(next.job=="recover" and next.mode=="sandbox" and next.stage=="recover",key+" accepts interruption")

func playbooks():
	var modes := {"H":"hill","C":"ctf","D":"deathmatch","L":"lts","E":"elimination","S":"sandbox"}
	for prefix in modes:
		for number in range(1,21):
			start(modes[prefix])
			example(prefix+"%02d"%number)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	for side in [1,0,1]: check(game.add_bot(side)=="","add pilot")
	teams = game.teams
	roster = game.bot_roster
	# A known open firing lane above the live arena, with normal collision,
	# gravity and movement. The scoring throw uses the actual home deck.
	var deck := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = Vector3(200,1,200)
	deck.add_child(collider)
	deck.position.y = 98.597
	root.add_child(deck)
	await physics_frame
	await physics_frame
	attack()
	retreat()
	roles()
	mixed_team()
	hammer()
	playbooks()
	deck.free()
	game.free()
	await process_frame
	print("BOT TACTICS COMPLETE ",checks," checks failed=",failed)
	quit(int(failed or checks==0))
