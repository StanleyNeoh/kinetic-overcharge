extends SceneTree
# A fixed firing lane isolates decisions from route selection. Resolve the
# actual commands, timers, projectiles and damage through the host.
const Bot = preload("res://practice_bot.gd")
const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const Roster = preload("res://bot_roster.gd")
const START := Vector3(0,.904,36)
const HACKER := {"role":"Hacker","sniper":"Marksman rifle","shotgun":"Mirage"}
const OPERATOR := {"role":"Operator","launcher":"Demolisher","minigun":"Autocannon"}
const ROGUE := {"role":"Rogue","katana":"Twin Fang","revolver":"Flashpoint"}
var teams := Teams.new()
var roster := Roster.new()
var p: Dictionary
var q: Dictionary
var ally: Dictionary
var rival: Dictionary
var bot: Bot
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func lane(kit: Dictionary, distance: float, abilities := true):
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"deathmatch","abilities":abilities,"friendly":false})
	teams.action(1,"class",kit)
	teams.action(3,"class",HACKER)
	teams.action(1,"start",{})
	teams.sightings.clear()
	roster.reset()
	bot = Bot.new(true)
	bot.difficulty = 2
	p.body.position = START
	q.body.position = START+Vector3.FORWARD*distance
	ally.body.position = START+Vector3.RIGHT*50.
	rival.body.position = START+Vector3.BACK*45.
	for member in teams.players.values():
		member.body.velocity = Vector3.ZERO
		member.body.ground = true
		member.shield = 0
		teams.aim(member.id,PI if member.team else 0.,0.)

func tick():
	bot.think(teams,1)
	teams.before_tick()
	teams.after_tick()

func mark() -> bool:
	lane(HACKER,65.)
	p.ammo[0] = 0
	for i in 80:
		tick()
		if p.lock_ticks: break
	check(p.lock_ticks>0 and not p.scoped and bot.seen>=bot.react_at,"acquire with empty rifle after reaction")
	q.body.position = START+Vector3.BACK*30.
	for i in 5: tick()
	check(not p.lock_ticks and not p.mark_cd and not bot.skill,"broken sight cancels an unpaid lock")
	lane(HACKER,65.)
	for i in 140:
		tick()
		if q.marked: break
	check(q.marked>0 and p.mark_cd>0 and not teams.combat.beacons,"complete Mark for Death without a beacon")
	check(p.ammo[0]<8 and not p.scoped,"marksman fires during acquisition at long range")
	var squad := {1:bot,3:Bot.new(true)}
	q.body.position = START+Vector3.BACK*35.
	for i in 7: roster.commands(teams,squad)
	var c: Dictionary = roster.orders[3].context
	check(c.scanned.has(2) and c.contacts[2].at==q.body.position,"mark alone updates allied radar")
	check(not squad[3].target and not ally.commands.has("fire"),"a shared position cannot authorize fire")
	q.marked = 0
	roster.commands(teams,squad)
	check(not roster.orders[3].context.scanned,"expired mark leaves no live track")
	return true

func focus() -> bool:
	# Outside the 23–44 m staged flank. Both pilots are free to engage.
	lane(HACKER,49.)
	ally.body.position = START+Vector3.RIGHT*3.
	rival.body.position = START+Vector3.FORWARD*19.
	var squad := {3:Bot.new(true),1:bot}
	for i in 9: roster.commands(teams,squad)
	check(bot.target==4 and squad[3].target==4,"unmarked pair initially tracks nearer rival")
	q.marked = 300
	q.mark_team = p.team
	for i in 8: roster.commands(teams,squad)
	check(bot.target==2 and squad[3].target==2,"two observers prioritize a confirmed mark")
	check(bot.seen<bot.react_at and not p.commands.has("fire"),"priority change restarts recognition")
	for i in 150: roster.commands(teams,squad)
	check(not roster.orders[1].has("focus_id") and bot.target==4,"bounded commitment returns to local threats")
	lane(HACKER,42.)
	ally.body.position = START+Vector3.RIGHT*3.
	squad = {3:Bot.new(true),1:bot}
	for i in 2: roster.commands(teams,squad)
	for member in [p,ally]:
		var controller: Bot = squad[member.id]
		controller.tick = 78
		controller.target = q.id
		controller.target_spawn = q.spawn_id
		controller.contact = q.body.position
		controller.sampled_at = 78
		controller.seen = 76
		member.ready_target = q.id
	roster.commands(teams,squad)
	check(p.commands.has("ability1") and not ally.commands.has("ability1"),"one lock in stable slot order")
	check(not roster.orders[3].has("focus_id"),"a reservation alone cannot start focus fire")
	teams.action(1,"sandbox",{})
	roster.equip(teams,squad,"hill")
	check(p.loadout.sniper=="Sniper" and ally.loadout.sniper=="Marksman rifle","complementary kits even with reversed iteration")
	check(p.loadout.shotgun=="Mirage" and ally.loadout.shotgun=="Pump shotgun","duplicate class covers both secondaries")
	return true

func body_switch() -> bool:
	lane(HACKER,16.)
	for i in 80:
		tick()
		if p.mirage and p.ammo[1]<30: break
	check(p.mirage!=null and p.ammo[1]<30 and not p.charging and not teams.combat.clouds,"Mirage deploys and fires without shotgun input")
	if not p.mirage: return false
	var seq: int = p.switch_seq
	p.body.hp = 20.
	p.mirage.actor.body.ground = true
	tick()
	check(p.switch_seq==seq+1 and p.body.hp==100. and p.mirage.actor.body.hp<21.,"escape in the healthier body")
	tick()
	check(bot.seen<bot.react_at and not p.commands.has("body_switch"),"reacquire after switching bodies")
	return true

func ordnance() -> bool:
	lane(OPERATOR,36.)
	for i in 130:
		tick()
		if q.body.web_lines: break
	check(p.mine_cd>0 and not p.mine_loaded and not p.missile,"web launches once in place of a missile")
	check(not q.body.web_lines.is_empty() and bot.stats.get("burst_web_issued",0)==1,"burst within reach of target and terrain")
	var squad := {1:bot,3:Bot.new(true)}
	for i in 5:
		roster.commands(teams,squad)
		teams.before_tick()
		teams.after_tick()
	check(roster.orders[3].get("focus_id",0)==q.id,"observed web calls focus fire without a mark")
	for i in 160:
		tick()
		if q.body.hp<100 and q.last_damage_kind=="Direct grenade": break
	check(q.body.hp<100 and q.last_damage_kind=="Direct grenade","gravity-compensated follow-up hits the snared target")
	lane(OPERATOR,14.)
	for i in 110:
		tick()
		if q.body.hp<100: break
	check(teams.combat.barriers.size()==1 and not teams.combat.sentries,"protect the close fight with one dome")
	check(q.body.hp<100 and p.ammo[1]<16 and p.ammo[0]==4,"fire shells outward without close grenade splash")
	if not teams.combat.barriers: return false
	p.barrier_cd = 0
	ally.body.position = p.body.position
	p.body.position += Vector3.RIGHT*28.
	q.body.position += Vector3.BACK*55.
	for i in 6: tick()
	check(teams.combat.barriers.size()==1,"preserve a teammate's cover")
	ally.body.position = p.body.position+Vector3.RIGHT*4.
	for i in 6: tick()
	check(teams.combat.barriers.is_empty(),"recall abandoned dome")
	return true

func protected_lanes() -> bool:
	lane(OPERATOR,32.)
	bot.reset_life(p)
	p.look = Vector3.FORWARD
	var line: Vector3 = q.body.position
	var order := {"focus":line}
	p.slot = 1
	check(bot.report(teams,p,1,[],order).cover,"ready Autocannon needs no spin-up")
	var barrier := {"owner":q.id,"position":START+Vector3.FORWARD*15.,"team":q.team,"hp":100,"kind":"Barrier"}
	teams.combat.barriers.append(barrier)
	check(not bot.report(teams,p,2,[],order).cover,"enemy dome blocks promised cover")
	barrier.team = p.team
	check(bot.report(teams,p,3,[],order).cover,"friendly dome lets the guard shoot")
	teams.settings.friendly = true
	ally.body.position = line+Vector3.RIGHT*3.
	check(not bot.operator.safe_shot(teams,p,line,32.),"unsafe explosive shell")
	ally.body.position += Vector3.RIGHT*9.
	check(bot.operator.safe_shot(teams,p,line,32.),"safe shell")
	p.slot = 0
	check(not bot.operator.safe_shot(teams,p,line,32.),"same angle unsafe with a grenade")
	p.mine_loaded = true
	check(not bot.report(teams,p,4,[],order).cover,"Web Grenade cannot promise damage")
	lane(HACKER,32.)
	p.slot = 1
	p.look = Vector3.FORWARD
	check(not bot.positions.can_cover(p,line),"Mirage cannot cover beyond its reach")
	check(bot.positions.can_cover(p,START+Vector3.FORWARD*16.),"Mirage covers without charging")
	return true

func fan() -> bool:
	for interrupt in [false,true]:
		lane({"role":"Rogue","revolver":"Frontier","katana":"Katana"},16.)
		p.slot = 1
		q.body.web_lines = [{"at":q.body.position+Vector3.DOWN,"length":1.5,"ticks":200}]
		for i in 55:
			tick()
			if p.charging: break
		check(p.charging>0 and bot.webbed,"prepare a fan against a visible snare")
		var shots: int = p.shot_seq
		var rounds: int = p.ammo[1]
		if interrupt: q.body.position = START+Vector3.BACK*30.
		for i in 32: tick()
		if interrupt:
			check(p.shot_seq==shots and not p.charging,"abandon a fan when sight breaks")
		else:
			check(p.shot_seq==shots+3 and p.ammo[1]==rounds-3,"release exactly three Frontier rounds")
	return true

func boundaries() -> bool:
	for kit in [HACKER,OPERATOR,ROGUE]:
		lane(kit,16.,false)
		var shots: int = p.shot_seq
		for i in 100:
			tick()
			if p.shot_seq>shots: break
		check(p.shot_seq>shots and p.slot==1,"secondary fires with abilities off for "+kit.role)
		check(not bot.skill and not p.mirage and not p.mine_loaded and not p.grab_cd,"no class action for "+kit.role)
	lane(OPERATOR,40.)
	for i in 75:
		tick()
		if p.mine_loaded: break
	check(p.mine_loaded,"saw load before launch")
	q.body.position = START+Vector3.BACK*20.
	p.blind = 1
	for i in 6: tick()
	check(not p.mine_loaded and not p.mine_cd,"lost target cancels unspent Web Grenade")
	teams.action(1,"sandbox",{})
	teams.action(1,"class",OPERATOR)
	bot.reset_life(p)
	var old := bot.operator
	teams.action(1,"class",{"role":"Operator","launcher":"Rocket launcher"})
	bot.think(teams,1)
	check(bot.operator!=old,"same class equipment change discards old plan")
	return true

func _initialize():
	await physics_frame
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(200,1,200)
	floor_body.add_child(shape)
	floor_body.position.y = -.5
	root.add_child(floor_body)
	for id in range(1,5):
		var body := Pilot.new()
		root.add_child(body)
		body.tool_id = id
		body.arena_id = Pilot.Arena.Catalog.ORBIT
		teams.join(id,body,"")
	p = teams.players[1]
	q = teams.players[2]
	ally = teams.players[3]
	rival = teams.players[4]
	await physics_frame
	for test: String in ["mark","focus","body_switch","ordnance","protected_lanes","fan","boundaries"]:
		check(call(test)==true,test+" completed")
	for member in teams.players.values(): member.body.free()
	floor_body.free()
	print("BOT LOADOUTS COMPLETE ",checks," checks, ",failures," failures")
	quit(int(failures>0 or checks==0))
