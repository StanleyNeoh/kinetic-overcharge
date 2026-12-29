extends SceneTree

const Bot = preload("res://practice_bot.gd")
const Pilot = preload("res://pilot.gd")
const IDLE := [0.,0.,Vector2.ZERO,0]
var teams := preload("res://team_match.gd").new()
var player := Pilot.new()
var rival := Pilot.new()
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func block(at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	body.add_child(collider)
	body.position = at
	root.add_child(body)
	return body

func start(at: Vector3, enemy: Vector3, mode := "deathmatch") -> Bot:
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":mode,"abilities":true})
	teams.action(1,"class",{"role":"Rogue","revolver":"Frontier"})
	teams.action(1,"start",{})
	player.position = at
	rival.position = enemy
	for pilot in [player,rival]:
		pilot.ground = true
		pilot.velocity = Vector3.ZERO
	teams.players[2].shield = 0
	return Bot.new(true)

func step(bot: Bot, report: Vector3, wait := false, last_seen := -1) -> bool:
	var context: Dictionary = teams._counts()
	context.contacts = {2:{"at":report,"tick":teams.sight_tick if last_seen<0 else last_seen}}
	context.scanned = {2:true} if last_seen<0 else {}
	var order := {"job":"solo","context":context}
	if wait: order.merge({"point":player.position,"hold":true,"ground":true})
	var cmd := bot.think(teams,1,order)
	if not cmd: return false
	var p: Dictionary = teams.players[1]
	if "--trace" in OS.get_cmdline_user_args() and (bot.tick%10==0 or p.commands.has("fire") or p.commands.has("ability1") or p.commands.has("ability2")):
		print(bot.tick," ",player.position," skill=",bot.skill," slot=",p.slot," cast=",p.commands," report=",bot.target," hp=",rival.hp)
	teams.before_tick()
	player.step(cmd)
	rival.step(IDLE)
	teams.after_tick()
	return true

func corner(bank := false) -> bool:
	# Worked example in bot-skills.md with a wall taller than the throw.
	var at := Vector3(24 if bank else 0,.903,0)
	var enemy := at+Vector3(5,0,9)
	var bot := start(at,enemy)
	var p: Dictionary = teams.players[1]
	p.coins = 2
	p.disc_cd = 120
	var thrown := 0
	var hidden := true
	for i in 200:
		if not step(bot,enemy,i<bot.react_at): return false
		if not thrown and p.coins<2: thrown = bot.tick
		if not player.ray(player.position+player.eye_offset,enemy+Vector3.UP*.7): hidden = false
		if p.refund_seq and rival.hp<100.: break
	print("CORNER thrown=",thrown," hit=",bot.tick," hp=",rival.hp," pos=",player.position," stats=",bot.stats)
	check(hidden and player.position.distance_to(at)<.2,"stepped out of cover")
	check(thrown>=bot.react_at and thrown<120,"did not spend a spare during recharge after reaction")
	check(p.disc_used and p.refund_seq>0 and rival.hp==10.,"expected a 90 damage ricochet crit from cover")
	if bank: check(p.disc_bank_hit,"no wall bounce before the corner shot")
	if not step(bot,enemy): return false
	check(bot.stats.get("coin_damage",0)==1,"missing confirmed coin damage")
	return true

func swerve() -> bool:
	var at := Vector3(-22,.903,0)
	var enemy := at+Vector3.FORWARD*20.
	var bot := start(at,enemy)
	player.hp = 22.
	player.heal = 5.
	var p: Dictionary = teams.players[1]
	var previous: int = p.redirect_seq
	var dashes := []
	var headings := []
	for i in 155:
		if not step(bot,enemy,i<bot.react_at): return false
		if previous!=p.redirect_seq:
			dashes.append(bot.tick)
			headings.append(player.velocity.normalized())
			previous = p.redirect_seq
		if dashes.size()==2: break
	print("SWERVE ticks=",dashes," headings=",headings)
	check(dashes.size()==2 and dashes[1]-dashes[0]==18,"missed earliest legal second redirect")
	check(headings.size()==2 and headings[0].dot(headings[1])<.6,"did not change heading")
	return true

func miss() -> bool:
	var at := Vector3(0,.903,0)
	var enemy := Vector3(5,.903,9)
	var bot := start(at,enemy)
	var p: Dictionary = teams.players[1]
	var refunds: int = p.refund_seq
	var last_seen := -1
	for i in 150:
		if not step(bot,enemy,i<bot.react_at,last_seen): return false
		# The contact goes stale. The bot receives no live replacement.
		if p.coins<3 and last_seen<0:
			last_seen = teams.sight_tick
			rival.position = Vector3(55,.903,50)
		if bot.stats.get("coin_no_target",0): break
	check(p.refund_seq>refunds and rival.hp==100.,"moving target did not leave a refunded miss")
	check(bot.stats.get("coin_no_target",0)==1 and not bot.stats.has("coin_damage"),"refund mistaken for damage")
	bot.tick += 120
	teams.sight_tick += 120
	var expired := {"contacts":{2:{"at":enemy,"tick":last_seen}}}
	check(not bot.rogue.plan(teams,p,bot,{"context":expired}),"continued from stale evidence")
	return true

func options() -> bool:
	var at := Vector3(2.5,.903,-7)
	var bot := start(at,at+Vector3.BACK*7.)
	var p: Dictionary = teams.players[1]
	bot.reset_life(p)
	bot.tick = 100
	bot.intent = {"mode":"deathmatch","job":"solo"}
	bot.target = 2
	bot.seen = bot.react_at
	bot.contact = rival.position
	check(bot.rogue.plan(teams,p,bot,{}).is_empty(),"dash into wall")
	bot.contact = at+Vector3.LEFT*8.
	check(bot.rogue.plan(teams,p,bot,{}).get("action","")=="ability1","clear slash")
	player.floor_axis = Vector3(-.3,1,0).normalized()
	check(not bot.rogue.plan(teams,p,bot,{}),"assumed level braking on ramp")
	player.floor_axis = Vector3.UP
	var claim := {"kind":"dash","owner":3,"at":at+Vector3(-4,0,4),"focus":at+Vector3(-4,0,-4),"target":2}
	var order := {"context":{"claims":[claim]}}
	check(not bot.rogue.plan(teams,p,bot,order),"crossed another Rogue's dash")
	p.charges = 1
	check(not bot.rogue.plan(teams,p,bot,{}),"spent last charge on ordinary chase")
	p.charges = 3
	player.velocity = Vector3.LEFT*64.
	check(not bot.rogue.plan(teams,p,bot,{}),"failed to reserve braking space")
	player.velocity = Vector3.ZERO
	bot.seen = bot.react_at-1
	check(not bot.rogue.plan(teams,p,bot,{}),"attacked without reaction")
	bot.seen += 1
	for flag in ["reload","freeze","blind"]:
		p[flag] = 1
		check(not bot.rogue.plan(teams,p,bot,{}),"acted while "+flag)
		p[flag] = 0
	player.hammer = true
	check(not bot.rogue.plan(teams,p,bot,{}),"hammer carrier used skill")
	player.hammer = false
	bot.intent.mode = "hill"
	player.position = Vector3(20,.903,0)
	bot.contact = player.position+Vector3.RIGHT*8.
	check(not bot.rogue.plan(teams,p,bot,{}),"abandoned hill on chase")
	player.position = Vector3(-32,.903,0)
	bot.target = 0
	check(bot.rogue.plan(teams,p,bot,{}).get("action","")=="ability1","missed contest dash")
	bot.intent.mode = "deathmatch"
	bot.target = 2
	bot.contact = player.position+Vector3.RIGHT*15.
	p.slot = 1
	claim.kind = "coin"
	claim.at = player.position
	check(not bot.rogue.plan(teams,p,bot,order),"duplicated protected shot")
	check(bot.rogue.plan(teams,p,bot,{}).get("action","")=="ability2","declined direct combat toss")
	claim.kind = "smoke"
	claim.at = player.position
	check(not bot.rogue.plan(teams,p,bot,order),"tossed into incoming smoke")
	p.loadout.revolver = "Flashpoint"
	p.charges = 0
	bot.contact = player.position+Vector3.RIGHT*6.
	bot.facing_us = false
	check(not bot.rogue.plan(teams,p,bot,{}),"save Flash Pulse against a pilot looking away")
	bot.facing_us = true
	check(bot.rogue.plan(teams,p,bot,{}).get("action") == "ability2","use Ability for Flash Pulse")
	p.pulse_cd = 150
	check(bot.rogue.plan(teams,p,bot,{}).get("action") == "sidearm_alt","follow Flash Pulse with Afterimage on Aim")
	return true

func recovery() -> bool:
	var bot := start(Vector3(0,5,80),Vector3(60,.9,60),"hill")
	player.ground = false
	player.velocity = Vector3(0,-6,0)
	player.hp = 19.
	player.heal = 5.
	for i in 22:
		if not step(bot,rival.position): return false
	check(player.hp==19. and player.velocity.y>20. and bot.stats.get("dash_issued",0)==1,"no safe recovery substitution")
	return true

func vault_paths() -> bool:
	var at := Vector3(-25,.903,0)
	var bot := start(at,at+Vector3.FORWARD*17.)
	var p: Dictionary = teams.players[1]
	p.loadout.katana = "Twin Fang"
	# At this range a blocked vault can otherwise fall back to throwing a coin.
	p.coins = 0
	bot.reset_life(p)
	bot.intent = {"mode":"deathmatch","job":"solo","lane":1}
	bot.tick = 100
	bot.target = 2
	bot.contact = rival.position
	bot.seen = bot.react_at-1
	bot.facing_us = true
	check(not bot.rogue.plan(teams,p,bot,{}),"no pre-emptive catch before reaction")
	bot.seen += 1
	check(bot.rogue.plan(teams,p,bot,{}).get("action") == "guard","hold guard against an opponent facing the blades")
	p.guard_meter = 30
	check(bot.rogue.plan(teams,p,bot,{}).get("action") == "ability1","vault after spending half a meter without catching a shot")
	p.guard_meter = 60
	p.charges = 0
	check(not bot.rogue.plan(teams,p,bot,{}),"skip catch and vault without charges")
	p.charges = 3
	bot.facing_us = false
	var plan := bot.rogue.plan(teams,p,bot,{})
	check(plan.get("data",{}).get("x") == 100,"open preferred flank when the opponent looks away")
	var right := block(at+Vector3(3,3.5,-10),Vector3(2,6,2))
	plan = bot.rogue.plan(teams,p,bot,{})
	check(plan.get("data",{}).get("x") == -100,"vault on the free flank when the preferred path is blocked")
	var left := block(at+Vector3(-3,3.5,-10),Vector3(2,6,2))
	check(not bot.rogue.plan(teams,p,bot,{}),"two blocked flanks cancel the vault")
	right.free()
	left.free()
	var end := block(at+Vector3(0,2,-29),Vector3(2,6,1))
	check(not bot.rogue.plan(teams,p,bot,{}),"the landing needs enough room to brake")
	end.free()
	bot.intent.job = "escort"
	check(not bot.rogue.plan(teams,p,bot,{}),"an escort holds formation")
	bot.intent.job = "solo"
	bot.facing_us = true
	p.primed = true
	check(bot.rogue.plan(teams,p,bot,{}).get("action") == "ability1","spend the caught shot instead of attempting another catch")
	return true

func twin_fang() -> bool:
	var bot := start(Vector3(-16,.903,0),Vector3(-16,.903,-9))
	var p: Dictionary = teams.players[1]
	p.loadout.katana = "Twin Fang"
	player.tool_id = 1
	rival.tool_id = 2
	player.tool_targets = [rival]
	var curved := false
	var loss := 0.
	for i in 150:
		var before := rival.hp
		if not step(bot,rival.position): return false
		curved = curved or (player.vault_ticks > 0 and player.position.y > 2.8)
		if teams.players[2].get("last_damage_kind","") == "Vaulting Cut":
			loss = before-rival.hp
			break
	check(curved and bot.stats.get("vault_cut_issued",0) == 1,"Twin Fang bot commits to one visible crossing")
	check(not player.tethered and loss == 60.,"bot curves through a 60 damage cut")
	check(not p.guard_held and p.charges == 2 and not p.dash,"Twin Fang bot lowers guard and spends one vault charge")
	return true

func _initialize():
	await physics_frame
	block(Vector3(0,-1,0),Vector3(150,2,150))
	block(Vector3(2.5,5,4.5),Vector3(3,10,5))
	block(Vector3(26.5,5,4.5),Vector3(3,10,5))
	# The throw peels away from the firing line. Bank it off the back wall
	# before it clears the near face of the corner.
	block(Vector3(26.25,5,.515),Vector3(2.5,10,1))
	block(Vector3(26.25,5,-1.5),Vector3(2.5,10,1))
	for body in [player,rival]:
		root.add_child(body)
		body.arena_id = Pilot.Arena.Catalog.ORBIT
		body.lower_limit = -98.
		body.channels = []
		teams.join(teams.players.size()+1,body,"")
	await physics_frame
	await physics_frame
	check(corner(),"corner simulation")
	check(corner(true),"bank simulation")
	check(miss(),"coin feedback")
	check(swerve(),"swerve simulation")
	check(options(),"constraints")
	check(recovery(),"recovery")
	check(vault_paths(),"vault path constraints")
	check(twin_fang(),"Twin Fang simulation")
	print("BOT ROGUE COMPLETE ",checks," checks, ",failures," failures")
	quit(int(failures>0 or checks==0))
