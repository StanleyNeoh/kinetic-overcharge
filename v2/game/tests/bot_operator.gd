extends SceneTree

const Bot = preload("res://practice_bot.gd")
const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
const Combat = preload("res://team_combat.gd")
const HERE := Vector3(0,.904,0)
var teams := Teams.new()
var op := Bot.new(true)
var p: Dictionary
var enemy: Dictionary
var ally: Dictionary
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if ok: return
	failures += 1
	printerr("FAIL ",label)

func box(at: Vector3, size: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.shape.size = size
	wall.add_child(collision)
	wall.position = at
	root.add_child(wall)
	return wall

func reset(mode: String):
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":mode,"friendly":true})
	teams.action(1,"start",{})
	p.body.position = HERE
	p.body.ground = true
	p.body.velocity = Vector3.ZERO
	enemy.body.position = Vector3(0,1,-100)
	ally.body.position = Vector3(80,1,20)
	teams.aim(p.id,0,0)
	op = Bot.new(true)
	op.reset_life(p)
	op.intent = {"mode":mode}

func step():
	var cmd := op.think(teams,p.id,{"job":"anchor","lane":1.})
	teams.before_tick()
	p.body.step(cmd)
	teams.after_tick()

func deployment() -> bool:
	reset("hill")
	var pillar := box(Vector3(0,2,-2),Vector3(5,4,.7))
	var screen := box(Vector3(23,5,-22),Vector3(8,10,3))
	await physics_frame
	var first := op.operator.plan(teams,p,op,{})
	check(first.has("point") and first.point.x>3.,"walk around the pillar toward a recessed corner")
	if not first.has("claim"): return false
	var gun_at: Vector3 = first.claim.at
	var crossing: Vector3 = first.claim.focus
	check(not p.body.ray(gun_at,crossing),"gun sees the crossing")
	check(not p.body.ray(Vector3(28,2,-28),gun_at).is_empty(),"far approach cannot see the gun")
	enemy.body.position.x = 24.
	var hidden := Bot.Operator.new().plan(teams,p,op,{})
	check(first==hidden,"unseen opponent has no effect on setup")
	var claim: Dictionary = first.claim.duplicate()
	claim.owner = ally.id
	var duplicate := Bot.Operator.new().plan(teams,p,op,{"context":{"claims":[claim]}})
	check(not duplicate or duplicate.claim.focus.distance_to(crossing)>8.,"another Operator covers a distinct lane")
	var rail := box(gun_at.lerp(crossing,.4),Vector3(.7,2.,.7))
	await physics_frame
	check(not op.operator._lane_open(teams.combat,p,gun_at,crossing),"rail across the firing line invalidates placement")
	rail.free()
	var ticks := 0
	while not teams.combat.sentries and ticks<125:
		step()
		ticks += 1
	check(teams.combat.sentries.size()==1,"deploy using real controls before first contact")
	check(teams.hill_ticks[0]==ticks,"operator scores throughout setup")
	if not teams.combat.sentries: return false
	var gun: Dictionary = teams.combat.sentries[0]
	check(gun.position.distance_to(gun_at)<1. and p.slot==0,"deployment matches preview and returns launcher")
	step()
	check(op.skill.has("aim") and op.skill.aim.dot(gun.aim)<.9,"pilot guards another entrance")
	enemy.body.position = crossing
	var initial: int = gun.ammo
	for i in 32:
		teams.before_tick()
		teams.after_tick()
	check(gun.ammo<initial and enemy.body.hp<100,"sentry acquires and hits an entering rival")
	enemy.body.position = Vector3(0,1,-110)
	gun.ammo = 0
	p.ammo[1] = 0
	for i in 235:
		step()
		if teams.combat.sentries and teams.combat.sentries[0].ammo: break
	check(op.stats.get("sentry_reload_issued",0)==1,"retrieve and reload depleted gun")
	check(teams.combat.sentries and teams.combat.sentries[0].ammo==Combat.KITS.Operator[1].capacity,"redeploy with full magazine")
	screen.free()
	pillar.free()
	return true

func legality() -> bool:
	reset("ctf")
	p.body.position = Teams.BASES[0]+Vector3.RIGHT*8.
	var deck := box(Vector3(0,11.5,96),Vector3(80,1,50))
	await physics_frame
	var defend := {"job":"defend"}
	check(op.operator.plan(teams,p,op,defend).has("claim"),"cover the home pickup before contact")
	check(not op.operator.plan(teams,p,op,{"job":"steal"}),"runner keeps moving")
	teams.carriers[p.team] = enemy.id
	check(not op.operator.plan(teams,p,op,defend),"abandon home setup to recover hammer")
	teams.carriers[p.team] = 0
	var drop: Vector3 = p.body.position+Vector3.LEFT*14.
	teams.combat.loose_hammers[1] = {"position":drop,"landed":true}
	check(not Bot.Operator.new().plan(teams,p,op,defend),"closest pilot prioritizes the loose hammer")
	ally.body.position = drop+Vector3.RIGHT*3.
	check(Bot.Operator.new().plan(teams,p,op,defend).has("claim"),"screen a teammate's recovery instead of duplicating the touch")
	teams.combat.loose_hammers.clear()
	p.body.hammer = true
	check(not op.operator.plan(teams,p,op,defend),"carrier cannot cast")
	p.body.hammer = false
	teams.settings.abilities = false
	check(not op.operator.plan(teams,p,op,defend),"abilities disabled")
	teams.settings.abilities = true
	deck.free()
	reset("hill")
	p.body.position.z = 25.
	check(not op.operator.plan(teams,p,op,{}),"touch the hill first")
	return true

func mobile_fight() -> bool:
	reset("deathmatch")
	var mark := HERE+Vector3.FORWARD*20.
	var order := {"context":{"contacts":{enemy.id:{"at":mark,"tick":teams.sight_tick-30}}}}
	check(not Bot.Operator.new().plan(teams,p,op,order),"stale radar does not strand minigun")
	order.context.contacts[enemy.id].tick = teams.sight_tick
	var preview := Bot.Operator.new().plan(teams,p,op,order)
	check(preview.claim.focus==mark,"a fresh team contact sets the actual firing lane")
	order.context.contacts[enemy.id].at = Vector3(0,1,-65)
	check(not Bot.Operator.new().plan(teams,p,op,order),"avoid distant setup in mobile fight")
	teams.action(1,"slot_2",{})
	enemy.body.position = mark
	teams.before_tick()
	teams.after_tick()
	op.seen = 60
	op.target = enemy.id
	op.contact = mark
	op.observed_velocity = Vector3.BACK*25.
	check(not op.operator.plan(teams,p,op,{}),"keep the minigun against a close rush")
	op.observed_velocity = Vector3.ZERO
	ally.body.position = HERE+Vector3.FORWARD*8.
	check(not op.operator.plan(teams,p,op,{}),"do not fire a sentry through a teammate")
	ally.body.position = Vector3(80,1,20)
	op.skill = op.operator.plan(teams,p,op,{})
	check(op.skill.get("action")=="ability2","deploy on a sustained exposed lane")
	op.use_skill(teams,p,true)
	for i in 36:
		teams.before_tick()
		teams.after_tick()
	check(teams.combat.sentries.size()==1 and enemy.body.hp<100,"live lane placement converts to damage")
	return true

func contact():
	reset("deathmatch")
	op.target = enemy.id
	op.tick = 60
	op.seen = 60
	op.react_at = 52
	op.sampled_at = 60
	op.contact = Vector3(0,4,-30)
	op.observed_velocity = Vector3.RIGHT*12.
	enemy.body.position = op.contact
	enemy.body.velocity = op.observed_velocity
	enemy.body.ground = true
	p.cooldown = 25
	teams.before_tick()
	teams.after_tick()

func cast():
	op.skill = op.operator.plan(teams,p,op,{})
	if op.skill.has("aim"):
		var aim: Vector3 = op.skill.aim
		teams.aim(p.id,atan2(-aim.x,-aim.z),asin(aim.y))
	op.use_skill(teams,p,true)
	teams.before_tick()
	teams.after_tick()
	op.tick += 1
	enemy.body.position += enemy.body.velocity/60.
	if op.tick%6==0:
		op.contact = enemy.body.position
		op.sampled_at = op.tick

func lock() -> bool:
	contact()
	op.seen = 10
	check(not op.operator.plan(teams,p,op,{}),"respect reaction delay")
	op.seen = 60
	var planned := op.operator.plan(teams,p,op,{})
	check(planned.get("action")=="ability1","track lateral crossing during launcher recovery")
	enemy.blocking = true
	enemy.look = Vector3.BACK
	check(not op.operator.plan(teams,p,op,{}),"hold against a visible frontal guard")
	op.image = {"owner":enemy.id}
	p.ready_target = 0
	var double := op.operator.plan(teams,p,op,{})
	enemy.blocking = false
	check(double.has("aim") and not double.has("action") and op.operator.plan(teams,p,op,{})==double,"a double never reveals whether its hidden owner guards")
	op.image = {}
	p.ready_target = enemy.id
	var claim: Dictionary = planned.claim.duplicate()
	claim.owner = ally.id
	check(not op.operator.plan(teams,p,op,{"context":{"claims":[claim]}}),"avoid duplicating an ally's Lock-on")
	check(not op.operator.plan(teams,p,op,{"wait":true}),"avoid exposing a staged attack")
	op.observed_velocity = Vector3.ZERO
	p.cooldown = 0
	check(not op.operator.plan(teams,p,op,{}),"ordinary rocket wins against a slow single target")
	check(op.operator.plan(teams,p,op,{"stage":"commit"}).get("action")=="ability1","pressure during a coordinated push")
	p.cooldown = 24
	op.observed_velocity = Vector3.RIGHT*12.
	ally.body.position = planned.claim.at
	check(not op.operator.plan(teams,p,op,{}),"hold for friendly in predicted blast")
	ally.body.position = Vector3(65,1,0)
	var beacon := {"position":Vector3(0,2,-10),"team":enemy.team,"discovery":{}}
	teams.combat.beacons.append(beacon)
	check(op.operator.plan(teams,p,op,{})==planned,"undiscovered beacon confers no knowledge")
	beacon.discovery[p.id] = Combat.BEACON_REVEAL
	check(not op.operator.plan(teams,p,op,{}),"known hostile interference saves the rocket")
	teams.combat.beacons.clear()
	var wall := box(Vector3(2.7,3,-28),Vector3(1.,8,1))
	await physics_frame
	check(not op.operator.plan(teams,p,op,{}),"predict lost sight before windup completes")
	wall.free()
	var ammo: int = p.ammo[0]
	cast()
	check(p.casting=="Lock","real lock acquired")
	for i in Combat.LOCK_TICKS: cast()
	check(p.missile==Combat.MISSILE_COOLDOWN and p.ammo[0]==ammo-1,"sustain through launch and spend one rocket")
	for i in 36:
		teams.before_tick()
		teams.after_tick()
		enemy.body.position += enemy.body.velocity/60.
	check(enemy.body.hp<100,"guided rocket catches a moving pilot")
	contact()
	cast()
	ally.body.position = planned.claim.at
	cast()
	check(not p.casting and p.missile==15 and p.ammo[0]==ammo,"late ally crossing aborts a real lock")
	cast()
	check(not p.charging,"release interrupted charge")
	return true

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
	var other: int = teams.players.keys()[1]
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Operator"})
	teams.action(1,"settings",{"mode":"hill"})
	teams.action(1,"start",{})
	p = teams.players[1]
	p.body.position = Vector3(18,.904,8)
	op = Bot.new(true)
	for i in 160:
		var cmd := op.think(teams,1,{"job":"anchor","lane":1.})
		game.step_roster(cmd,{other:[PI,0.,Vector2.ZERO,0]})
		if teams.combat.sentries: break
	check(teams.combat.sentries.size()==1 and not op.last_contact,"quiet deployment on Overcharge")
	check(teams.hill_ticks[0]==op.tick,"hold Overcharge during setup")
	game.free()
	await process_frame
	return true

func _initialize():
	await physics_frame
	var floor_body := box(Vector3(0,-.5,0),Vector3(240,1,260))
	teams.action(1,"sandbox",{})
	for id in [1,2,3]:
		var body := Pilot.new()
		root.add_child(body)
		teams.join(id,body,"")
		teams.action(id,"team",{"team":int(id==2)})
	teams.action(1,"class",{"role":"Operator"})
	p = teams.players[1]
	enemy = teams.players[2]
	ally = teams.players[3]
	await physics_frame
	for test: String in ["deployment","legality","mobile_fight","lock"]:
		check(await call(test)==true,test+" completed")
	for q in teams.players.values(): q.body.free()
	floor_body.free()
	check(await overcharge()==true,"completed Overcharge")
	print("BOT OPERATOR COMPLETE checks=",checks," failures=",failures)
	quit(int(failures>0))
