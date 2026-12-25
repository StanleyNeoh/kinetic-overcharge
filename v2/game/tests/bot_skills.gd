extends "res://tests/bot_tactics.gd"
# End-to-end perception, team reservations and skill input arbitration.
const WALL := Vector3(0,100,0)
const CONTACT := Vector3(-6,100,8)

func solid(at: Vector3, size: Vector3):
	var box := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	box.add_child(collider)
	box.position = at
	root.add_child(box)
	return box

func beacon():
	teams.combat.beacons.append({"owner":guard.id,"team":guard.team,"position":Vector3(4,100,3),
		"hp":teams.combat.BEACON_HP,"created":teams.combat.combat_tick,"normal":Vector3.UP,"discovery":{}})

func smoke(at: Vector3) -> Dictionary:
	var cloud := {"owner":enemy.id,"team":enemy.team,"position":at,"radius":15.,"time":360,"life":240,
		"decoy":{"position":CONTACT,"flying":true,"jumping":false,"velocity":Vector3.ZERO}}
	teams.combat.clouds.append(cloud)
	return cloud

func scan_sharing():
	start("sandbox")
	enemy.body.position = CROSSING
	# The Hacker is human controlled. Its ally receives no privileged job
	# information and should see precisely the same legal scan.
	squad.erase(guard.id)
	beacon()
	for i in 8: roster.commands(teams,squad)
	var c: Dictionary = roster.orders[1].context
	check(c.scanned.has(enemy.id) and c.threat==CROSSING,"friendly beacon reports an occluded pilot")
	check(not c.jobs.has(guard.id) and not c.scanned.has(rival.id),"human left alone, distant enemy excluded")
	check(not squad[1].target and not mover.commands.has("fire"),"a scan behind a wall is not a firing solution")
	var cloud := smoke(CROSSING)
	cloud.erase("decoy")
	roster.commands(teams,squad)
	check(not roster.orders[1].context.contacts.has(enemy.id),"smoke suppresses live scan")
	teams.combat.clouds.clear()
	teams.combat.beacons.clear()
	sighting()
	enemy.body.position = CROSSING+Vector3.RIGHT*10.
	roster.commands(teams,squad)
	c = roster.orders[1].context
	check(not c.scanned and c.threat==CROSSING,"lost beacon leaves only the last radar sample")
	teams.sight_tick += teams.MEMORY_TICKS
	roster.commands(teams,squad)
	check(not roster.orders[1].context.contacts,"lost contact expires")

func visual_sample(pos: Vector3, double: bool) -> Array:
	start("sandbox")
	enemy.body.position = pos
	var cloud := smoke(Vector3(0,100,-30))
	if not double: cloud.erase("decoy")
	var inputs := []
	var bot = squad[1]
	for i in 12:
		inputs.append(bot.think(teams,1))
		check(not mover.commands.has("fire"),"always observe reaction time")
	check(bot.contact==CONTACT and bot.target==enemy.id,"track a visible appearance")
	return inputs

func perception():
	var real := visual_sample(CONTACT,false)
	var fake := visual_sample(CROSSING,true)
	check(real==fake,"same visible route produces same controls")
	check(fake==visual_sample(CROSSING+Vector3.LEFT*10.,true),"hidden owner cannot steer a decoy observer")
	var bot = squad[1]
	beacon()
	var c: Dictionary = roster._context(teams,mover.team,"sandbox",teams._counts(),[mover,guard])
	bot.think(teams,1,{"context":c})
	check(not bot.target and not bot.seen,"live contradictory scan ends the false chase")
	teams.combat.beacons.clear()
	teams.combat.clouds[0].decoy.position = CROSSING
	for i in 7: bot.think(teams,1)
	check(not bot.target,"wall blocks a double")
	teams.combat.clouds[0].decoy.position = CONTACT
	teams.combat.clouds[0].position = CONTACT
	for i in 7: bot.think(teams,1)
	check(not bot.target,"smoke blocks a double")

func prepare_pair(reverse: bool):
	start("sandbox")
	if reverse: squad = {guard.id:squad[guard.id],1:squad[1]}
	enemy.body.position = CONTACT
	roster.commands(teams,squad)
	for bot in squad.values():
		bot.target = enemy.id
		bot.target_spawn = enemy.spawn_id
		bot.tick = 96
		bot.seen = 72
		bot.sampled_at = 96
		bot.contact = CONTACT
		bot.goal = CONTACT
	roster.commands(teams,squad)

func reservations():
	for reverse in [false,true]:
		prepare_pair(reverse)
		var c: Dictionary = roster.orders[1].context
		check(c.claims.size()==1 and c.claims[0].owner==1 and c.claims[0].kind=="beacon","one direct round by stable slot priority")
		check(not guard.commands.has("ability1"),"partner holds duplicate beacon")
		mover.alive = false
		roster.commands(teams,squad)
		c = roster.orders[guard.id].context
		check(c.claims.size()==1 and c.claims[0].owner==guard.id,"survivor can take over abandoned plan")
	prepare_pair(false)
	teams.settings.abilities = false
	roster.commands(teams,squad)
	check(not roster.orders[1].context.claims and not squad[1].skill,"disabled skills release reservations")
	teams.settings.abilities = true
	teams.combat.equip_hammer(mover)
	roster.commands(teams,squad)
	check(not squad[1].skill,"carrier abandons the planned shot")

func arbitration():
	start("sandbox")
	var bot = squad[1]
	bot.think(teams,1)
	bot.skill = {"action":"ability2","aim":Vector3.BACK,"slot":1,"busy":true}
	check(bot.use_skill(teams,mover,true) and mover.commands.get("slot",0)==1 and not mover.commands.has("ability2"),"weapon selection precedes use")
	mover.commands.clear()
	mover.slot = 1
	check(bot.use_skill(teams,mover,true) and not mover.commands,"turn precedes use")
	teams.aim(1,PI,0.)
	check(bot.use_skill(teams,mover,true) and mover.commands.has("ability2"),"aligned cast uses normal combat input")
	mover.commands.clear()
	mover.freeze = 20
	bot.think(teams,1)
	check(not bot.skill and not mover.commands.has("ability2"),"frozen pilot abandons setup")
	mover.freeze = 0
	action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	bot.think(teams,1)
	check(bot.rogue!=null and bot.hacker==null,"role change discards private planner state")
	var earlier = bot.rogue
	mover.spawn_id += 1
	bot.think(teams,1)
	check(bot.rogue!=earlier and not bot.target,"new life forgets former plans")

# A human Hacker fires into a barrier. Only the resulting scan can
# inform the Rogue on the other side of the deck about the hidden defender.
func shared_corner():
	start("sandbox")
	action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	action(1,"settings",{"mode":"deathmatch","duration":60})
	action(1,"start")
	var at := Vector3(0,100,10)
	mover.body.position = at
	guard.body.position = Vector3(-6,100,8)
	enemy.body.position = at+Vector3(5,0,9)
	rival.body.position = Vector3(80,100,86)
	for p in teams.players.values():
		p.body.ground = true
		p.body.velocity = Vector3.ZERO
		p.shield = 0
		teams.aim(p.id,0.,0.)
	action(guard.id,"ability1")
	action(guard.id,"fire")
	step({1:STILL,guard.id:STILL})
	check(teams.combat.beacons.size()==1,"Hacker placed a real core")
	var bot = squad[1]
	var hidden := true
	var only_scan := true
	var prior: int = mover.refund_seq
	for i in 180:
		var c: Dictionary = roster._context(teams,mover.team,"deathmatch",teams._counts(),[mover,guard])
		if not c.scanned.has(enemy.id) or teams.sightings.get(guard.id,{}).has(enemy.id) or teams.sightings.get(1,{}).has(enemy.id):
			only_scan = false
		var order := {"job":"solo","context":c}
		if i<bot.react_at: order.merge({"point":at,"hold":true,"ground":true})
		step({1:bot.think(teams,1,order),guard.id:STILL})
		if bot.target or not mover.body.ray(mover.body.position+mover.body.eye_offset,enemy.body.position+Vector3.UP*.7): hidden = false
		if mover.refund_seq>prior and enemy.body.hp<100.: break
	check(hidden and only_scan,"only the live scan informed the protected Rogue")
	check(mover.refund_seq>prior and enemy.body.hp==10.,"real beacon contact led to a 90 damage ricochet crit")

# After a knockback the floor under Overcharge's ramp looks safe.
# A straight approach to the central ring walks into the sloping ceiling.
func apron_exit():
	start("sandbox")
	action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	action(1,"settings",{"mode":"lts","duration":60})
	action(1,"start")
	var body: Pilot = mover.body
	body.position = Vector3(8,.903,57.1)
	body.velocity = Vector3.ZERO
	body.ground = true
	for q in [guard,enemy,rival]:
		q.body.position = Vector3(90.,100.,q.slot_id*5.)
	var bot = squad[1]
	check(not body.ray(body.position,body.position+Vector3.UP*7.).is_empty(),"starting beneath the Overcharge ramp")
	var clear := false
	for i in 360:
		step({1:bot.think(teams,1),guard.id:STILL})
		if i%20==0 and "--trace" in OS.get_cmdline_user_args(): print("APRON ",i," ",body.position," ",bot.goal," ",bot.intent," ",bot.skill)
		if absf(body.position.x)>22. and body.position.z<66.:
			clear = true
			break
	check(clear and mover.alive,"leave the ramp through its open side")

func deck_exit():
	for side in [-1,1]:
		start("lts")
		var body: Pilot = mover.body
		body.position = Vector3(side*26.39,.903,88.39)
		for q in [guard,enemy,rival]:
			q.body.position = Vector3(90.,100.,q.slot_id*5.)
		var bot = squad[1]
		bot.seed_value = 2 if side == 1 else 1
		for i in 180:
			step({1:bot.think(teams,1),guard.id:STILL})
			if body.position.z < 81.: break
		check(body.position.z < 81. and mover.alive,"clear launch deck buttress on side %d"%side)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	for side in [1,0,1]: check(game.add_bot(side)=="","add pilot")
	teams = game.teams
	roster = game.bot_roster
	var deck = solid(Vector3(0,98.597,0),Vector3(200,1,200))
	var wall = solid(WALL,Vector3(60,10,1))
	await physics_frame
	await physics_frame
	scan_sharing()
	perception()
	reservations()
	arbitration()
	var corner = solid(Vector3(2.5,104,14.5),Vector3(3,10,5))
	await physics_frame
	await physics_frame
	shared_corner()
	apron_exit()
	deck_exit()
	corner.free()
	wall.free()
	deck.free()
	game.free()
	await process_frame
	print("BOT SKILLS COMPLETE ",checks," checks failed=",failed)
	quit(int(failed or checks==0))
