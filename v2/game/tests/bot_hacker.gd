extends SceneTree
const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
const Bot = preload("res://practice_bot.gd")
const START := Vector3(0,.904,22)
const ENEMY := Vector3(0,.904,-22)
var teams := Teams.new()
var bot := Bot.new(true)
var p: Dictionary
var friend: Dictionary
var enemy: Dictionary
var order: Dictionary
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if ok: return
	printerr("FAIL ",label)
	failures += 1

func box(at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	body.add_child(collider)
	body.position = at
	root.add_child(body)
	return body

func reset():
	teams.combat.beacons.clear()
	teams.combat.clouds.clear()
	teams.combat.sentries.clear()
	teams.settings.abilities = true
	for q in [p,friend,enemy]:
		q.body.hp = 100
		q.body.ground = true
		q.body.velocity = Vector3.ZERO
		q.body.hammer = false
		q.look = Vector3.FORWARD
		q.ammo = teams.combat.full_ammo(q.role)
		q.warning = ""
		q.commands.clear()
		q.smoked.clear()
		for field in ["smoke_cd","beacon_cd","blind","slot","cooldown","reload","armor"]: q[field] = 0
	p.body.position = START
	friend.body.position = START+Vector3.RIGHT*70.
	enemy.body.position = ENEMY
	bot.reset_life(p)
	bot.tick = 120
	order = {"job":"watch","context":{"mode":"hill","claims":[],"jobs":{},"threat":Vector3.ZERO,
		"contacts":{},"scanned":{}}}

func decide() -> Dictionary:
	bot.skill = bot.choose_skill(teams,p,order)
	return bot.skill

func cast(cmd: Dictionary, aim: Vector3):
	p.look = aim
	bot.skill = cmd
	check(bot.use_skill(teams,p,true),"issued "+cmd.label)
	teams.combat.before()

func screen() -> bool:
	reset()
	var c: Dictionary = order.context
	friend.body.position = START
	friend.look = Vector3.RIGHT
	p.body.position = Vector3(0,.904,0)
	p.slot = 1
	p.look = Vector3.BACK
	c.threat = ENEMY
	var cmd := decide()
	check(cmd.get("label")=="smoke","healthy Hacker protects the scoring pilot")
	check(cmd.aim.dot(cmd.move)<.4,"different decoy and escape headings")
	enemy.body.position = Vector3(-40,11,31)
	check(decide()==cmd,"unseen body cannot change a screen")
	enemy.body.position = ENEMY
	friend.look = Vector3.FORWARD
	check(not decide(),"preserve teammate aiming down the lane")
	friend.look = Vector3.RIGHT
	c.jobs[friend.id] = "cover"
	check(not decide(),"preserve cover commitment")
	c.jobs.clear()
	friend.body.velocity = Vector3.FORWARD*20.
	check(decide().get("action")!="ability2","carrier moving into cloud")
	friend.body.velocity = Vector3.ZERO
	teams.combat.sentries.append({"position":START,"team":p.team,"ammo":12,"aim":Vector3.FORWARD})
	check(not decide(),"avoid blinding sentry lane")
	teams.combat.sentries.clear()
	c.scanned[enemy.id] = true
	c.contacts[enemy.id] = {"at":p.body.position}
	check(not decide(),"do not hide a shared scan")
	c.scanned.clear()
	c.claims = [{"owner":friend.id,"kind":"smoke","at":p.body.position}]
	check(not decide(),"no duplicate screen")
	for kind in ["sentry","missile","beacon","coin","dash"]:
		c.claims = [{"owner":friend.id,"kind":kind,"at":START,"focus":ENEMY,"target":enemy.id}]
		check(not decide(),"no screen across allied "+kind+" claim")
	c.claims.clear()
	c.contacts[enemy.id] = {"at":ENEMY,"tick":teams.sight_tick-75}
	check(not decide(),"stale radar cannot justify a screen")
	c.contacts.clear()
	c.mode = "ctf"
	friend.body.hammer = true
	check(decide().get("label")=="smoke","screen the carrier outside the cloud")
	friend.body.hammer = false
	c.mode = "hill"
	p.body.position.x = 18.
	var approach := decide()
	check(approach.get("label")=="screen" and approach.point.x<15.,"move before deploying")
	p.body.position = Vector3(0,.904,0)
	cmd = decide()
	cast(cmd,cmd.aim)
	check(teams.combat.clouds.size()==1 and p.smoke_cd>0,"real smoke cooldown")
	check(friend.id in enemy.smoked and not friend.blind,"enemy loses angle without blinding holder")
	check(enemy.id not in p.smoked,"owner can see through cast")
	check(teams.combat.clouds[0].decoy.velocity.normalized().dot(cmd.aim)>.99,"decoy follows planned heading")
	bot.tick += 1
	check(decide().get("move")==cmd.move,"real pilot continues escape")
	return true

func reactions() -> bool:
	reset()
	p.warning = "Lock"
	check(decide().get("label")=="smoke" and decide().aim.dot(p.look)>.99,"break lock without inventing a bearing")
	p.warning = ""
	p.body.hp = 27
	order.context.threat = ENEMY
	order.job = "cover"
	check(not decide(),"no screen while promising cover")
	order.job = "watch"
	p.body.ground = false
	p.body.velocity = Vector3(4,4,24)
	check(decide().aim.dot(p.body.velocity.normalized())>.99,"airborne fake follows current trajectory")
	p.body.hammer = true
	check(not decide(),"hammer disables skills")
	p.body.hammer = false
	teams.settings.abilities = false
	check(not decide(),"ability settings")
	return true

func placement() -> bool:
	reset()
	check(not decide(),"no scan cost for an open route")
	var wall := box(Vector3(0,4,5),Vector3(28,8,2))
	await physics_frame
	reset()
	var cmd := decide()
	check(cmd.get("action")=="beacon" and cmd.claim.at.z>6.,"prefer near face of obstruction")
	check(not p.body.ray(p.body.position,cmd.claim.at) and not enemy.body.ray(ENEMY,cmd.claim.at).is_empty(),"core protected from return fire")
	friend.body.position = Vector3(0,1,15)
	check(not decide(),"teammate steps into the shot")
	reset()
	p.ammo[0] = 1
	check(not decide(),"save last sniper round")
	p.ammo[0] = 2
	order.context.claims = [{"owner":friend.id,"kind":"beacon","at":cmd.claim.at}]
	check(not decide(),"second sensor already promised")
	reset()
	cmd = decide()
	var before: int = p.ammo[0]
	cast(cmd,cmd.aim)
	check(teams.combat.beacons.size()==1 and p.ammo[0]==before-1,"surface shot actually placed")
	check(enemy.id in teams.combat.scan_state(p).contacts,"scan through the wall")
	check(teams.combat.beacons[0].normal.z>.99,"protected vertical face")
	p.beacon_cd = 0
	p.cooldown = 0
	bot.hacker = preload("res://bot_hacker.gd").new()
	check(not decide(),"keep useful sensor")
	teams.combat.beacons[0].position = Vector3(0,1,118)
	order.context.scanned[enemy.id] = true
	order.context.contacts[enemy.id] = {"at":Vector3(0,1,83)}
	check(not decide(),"keep distant active coverage")
	order.context.scanned.clear()
	bot.tick += 40
	cmd = decide()
	check(cmd.get("label")=="recall","relocate stale sensor")
	cast(cmd,p.look)
	check(not teams.combat.beacons and decide().get("action")=="beacon","actual recall permits new round")
	wall.free()
	return true

func direct() -> bool:
	reset()
	bot.contact = ENEMY
	bot.sampled_at = bot.tick
	bot.target = enemy.id
	check(not decide(),"wait for ordinary reaction")
	bot.seen = 100
	var cmd := decide()
	check(cmd.get("direct",false) and not cmd.has("aim"),"normal aim and drift on direct target")
	bot.target = 0
	check(not decide(),"lost sight before firing")
	bot.target = enemy.id
	cast(cmd,(p.body.position+p.body.eye_offset).direction_to(ENEMY))
	check(enemy.body.hp<=0 and teams.combat.beacons.size()==1,"real direct hit")
	return true

# Exercise the complete pilot turn, weapon queue and authoritative shot,
# without supplying a target or overriding the final aim direction.
func overcharge() -> bool:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1)
	game.load_arena(0)
	for body in game.roster.values(): game.configure_pilot(body)
	await physics_frame
	await physics_frame
	teams = game.teams
	var rival: int = teams.players.keys()[1]
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Hacker"})
	teams.action(1,"settings",{"mode":"hill"})
	teams.action(1,"start",{})
	p = teams.players[1]
	p.body.position = Vector3(18,.904,8)
	bot = Bot.new(true)
	for i in 140:
		var cmd := bot.think(teams,1,{"job":"anchor","hold":true,"lane":1.})
		game.step_roster(cmd,{rival:[PI,0.,Vector2.ZERO,0]})
		if teams.combat.beacons: break
	check(teams.combat.beacons.size()==1 and not bot.last_contact,"pre-place on Overcharge without seeing a rival")
	check(teams.hill_ticks[0]==bot.tick,"keep scoring during setup")
	check(p.ammo[0]==3,"single sniper round spent")
	game.free()
	await process_frame
	return true

func _initialize():
	await physics_frame
	var floor_body := box(Vector3(0,-.5,0),Vector3(180,1,180))
	teams.action(1,"sandbox",{})
	for id in [1,2,3]:
		var body := Pilot.new()
		root.add_child(body)
		teams.join(id,body,"")
	teams.action(1,"class",{"role":"Hacker"})
	p = teams.players[1]
	enemy = teams.players[2]
	friend = teams.players[3]
	friend.team = p.team
	enemy.team = 1-p.team
	await physics_frame
	for test in ["screen","reactions","placement","direct"]:
		check(await call(test)==true,test+" complete")
	for q in teams.players.values(): q.body.free()
	floor_body.free()
	check(await overcharge()==true,"Overcharge complete")
	print("BOT HACKER COMPLETE ",checks," checks, ",failures," failures")
	quit(int(failures>0))
