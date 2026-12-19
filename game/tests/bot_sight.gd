extends SceneTree
const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
const Bot = preload("res://practice_bot.gd")
var failures := 0

func check(ok: bool, message: String):
	if not ok:
		printerr("FAIL ",message)
		failures += 1

func equipment_sight(teams, bot, p: Dictionary, q: Dictionary):
	var combat = teams.combat
	var eye: Vector3 = p.body.position + p.body.eye_offset
	var gun := {"kind":"Sentry","position":eye+Vector3.FORWARD*30,"team":q.team,"owner":q.id,"hp":75,"ammo":80}
	var beacon := {"position":eye+Vector3.FORWARD*16,"team":q.team,"owner":q.id,"hp":45}
	var disc := {"kind":"Disc","position":eye+Vector3.FORWARD*27,"team":q.team,"owner":q.id,"hp":30,"normal":Vector3.UP}
	combat.sentries.append(gun)
	combat.beacons.append(beacon)
	combat.orbs.append(disc)
	p.look = Vector3.FORWARD
	bot.target = q.id
	bot.goal = eye + Vector3.FORWARD*35
	bot.consider_equipment(teams,p,0)
	check(is_same(bot.core,gun),"loaded gun outranks ordinary pilot and closer beacon")
	disc.position = eye+Vector3.FORWARD*10
	bot.consider_equipment(teams,p,0)
	check(is_same(bot.core,disc),"disarm nearby disc")
	bot.consider_equipment(teams,p,q.id)
	check(not bot.core,"visible hammer thief takes priority")
	bot.goal = eye + Vector3.FORWARD*6
	bot.consider_equipment(teams,p,0)
	check(not bot.core,"close rush takes priority")
	q.casting = ""
	combat.orbs.clear()
	bot.target = 0
	gun.ammo = 0
	bot.consider_equipment(teams,p,0)
	check(is_same(bot.core,beacon),"live scan before empty gun")
	combat.clouds.append({"position":eye+Vector3.FORWARD*8,"radius":3.})
	bot.think(teams,p.id)
	check(not bot.core,"drop equipment target through smoke")
	combat.clouds.clear()
	p.look = Vector3.FORWARD
	bot.consider_equipment(teams,p,0)
	check(bot.still_visible(teams,p),"reacquire after smoke")
	combat.beacons[0] = beacon.duplicate()
	check(not bot.still_visible(teams,p),"replacement is a new target even in the same spot")
	combat.beacons[0] = beacon
	p.look = Vector3.BACK
	bot.consider_equipment(teams,p,0)
	check(not bot.core,"no rear vision for equipment")
	p.look = Vector3.FORWARD
	beacon.team = p.team
	combat.sentries.clear()
	bot.consider_equipment(teams,p,0)
	check(not bot.core,"ignore allied equipment")
	combat.beacons.clear()

func tracking(teams, p: Dictionary, q: Dictionary):
	var bot := Bot.new(true)
	bot.reset_life(p)
	var here: Vector3 = p.body.position
	q.body.position = here+Vector3.BACK*22
	bot.perceive(p,teams.players)
	check(not bot.target,"cannot see a pilot behind the camera")
	p.incoming = Vector3.BACK
	p.incoming_seq += 1
	var turn: Array = bot.think(teams,p.id)
	check(not bot.target and absf(turn[0]) <= bot.TURN[1]+.0001 and bot.goal == here+Vector3.BACK*18,"turn toward hit cue without reading range")
	for i in 36: bot.think(teams,p.id)
	print("TURN target=",bot.target," seen=",bot.seen," commands=",p.commands," goal=",bot.goal," yaw=",bot.yaw)
	check(bot.target == q.id and bot.seen < bot.REACTION[1] and not p.commands,"turn first, then react")
	bot.reset_life(p)
	q.body.position = here+Vector3.FORWARD*20
	for i in 6: bot.think(teams,p.id)
	q.body.position.x += 1
	for i in 6: bot.think(teams,p.id)
	check(bot.observed_velocity.is_equal_approx(Vector3.RIGHT*10),"velocity from two samples")
	var lead: Vector3 = bot.lead(p,20.)
	check(lead.x > 0 and lead.length() < 2.,"bounded rocket lead")
	q.body.position.x -= 9.
	bot.think(teams,p.id)
	check(bot.goal.x == here.x+1. and bot.observed_velocity.x > 0,"no live tracking between samples")
	var last_pitch: float = bot.pitch
	q.body.position = here+Vector3(0,30,-20)
	for i in 8:
		var cmd: Array = bot.think(teams,p.id)
		check(absf(cmd[1]-last_pitch) <= bot.TURN[1]+.0001,"bounded vertical turn")
		last_pitch = cmd[1]
	p.smoked = [q.id]
	p.ammo[0] = 1
	for i in 30: bot.think(teams,p.id)
	check(p.commands.has("reload") and not p.commands.has("fire"),"reload after losing contact")
	p.smoked.clear()
	p.commands.clear()

func _initialize():
	await physics_frame
	var teams := Teams.new()
	var bot := Bot.new(true)
	for id in [1,2]:
		var body := Pilot.new()
		root.add_child(body)
		teams.join(id,body,str(id))
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Operator"})
	var pilot: Dictionary = teams.players[1]
	pilot.body.position = Vector3(0,100,30)
	tracking(teams,pilot,teams.players[2])
	teams.action(1,"settings",{"mode":"ctf"})
	teams.action(1,"start",{})
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.body.position = Vector3(0,100,30)
	q.body.position = Vector3(0,100,15)
	teams.carriers[0] = 2
	for i in 12: bot.think(teams,1)
	check(bot.target == 2,"observable thief")
	q.hidden = 240
	p.obscured = [2]
	for i in 12: bot.think(teams,1)
	check(bot.target == 2,"outline suppression preserves direct sight")
	q.hidden = 0
	p.smoked = [2]
	q.body.position = Vector3(80,100,-35)
	bot.think(teams,1)
	check(not bot.target and not bot.seen,"loss of contact stops shooting")
	for i in 12: bot.think(teams,1)
	check(bot.goal != q.body.position,"no tracking inside smoke")
	p.obscured.clear()
	p.smoked.clear()
	p.blind = 60
	q.body.position = Vector3(0,100,16)
	for i in 12: bot.think(teams,1)
	check(not bot.target and bot.goal != q.body.position,"blind bot cannot acquire")
	p.blind = 0
	for i in 12: bot.think(teams,1)
	check(bot.target == 2,"reacquire visible carrier")
	equipment_sight(teams,bot,p,q)
	teams.leave(2)
	bot.think(teams,1)
	check(not bot.target,"disconnect clears contact")
	teams.phase = "break"
	var cmd := bot.think(teams,1)
	check(cmd[2] == Vector2.ZERO and not cmd[3],"neutral input through round break")
	teams.phase = "sandbox"
	for id in [4,3]:
		var foe := Pilot.new()
		root.add_child(foe)
		teams.join(id,foe,str(id))
		teams.players[id].team = 1
		teams.players[id].slot_id = id
		foe.position = p.body.position + Vector3(5 if id == 4 else -5,0,-15)
	bot.perceive(p,teams.players)
	check(bot.target == 3,"equal range ties use slot")
	teams.players[4].body.position.z += .5
	bot.seen = 32
	bot.perceive(p,teams.players)
	check(bot.target == 3 and bot.seen == 32,"small distance change preserves focus")
	teams.players[4].body.position.z += 7.
	bot.perceive(p,teams.players)
	check(bot.target == 4 and not bot.seen,"nearer threat restarts reaction delay")
	print("SIGHT COMPLETE failures=",failures)
	quit(1 if failures else 0)
