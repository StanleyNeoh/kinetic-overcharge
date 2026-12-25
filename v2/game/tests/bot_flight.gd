extends SceneTree

const Flight = preload("res://bot_flight.gd")
const Pilot = preload("res://pilot.gd")
const Bot = preload("res://practice_bot.gd")
const IDLE := [0.,0.,Vector2.ZERO,0]
var teams := preload("res://team_match.gd").new()
var pilot := Pilot.new()
var rival := Pilot.new()
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func start(at: Vector3, velocity: Vector3, ground: bool, mode := "hill"):
	teams.action(1,"sandbox",{})
	teams.action(1,"class",{"role":"Rogue"})
	if mode != "sandbox":
		teams.action(1,"settings",{"mode":mode})
		teams.action(1,"start",{})
	rival.position = Vector3(400,500,400)
	pilot.position = at
	pilot.ground = ground
	pilot.velocity = velocity
	pilot.modifier_id = Pilot.Modifier.STANDARD

func advance(cmd: Array):
	teams.aim(1,cmd[0],cmd[1])
	teams.before_tick()
	pilot.step(cmd)
	rival.step(IDLE)
	teams.after_tick()

func drop(at: Vector3, velocity: Vector3, ground: bool, level: int, modifier := 0, combat := false, heading := 0., hp := 100.) -> bool:
	start(at,velocity,ground)
	var p: Dictionary = teams.players[1]
	var body: Pilot = p.body
	body.modifier_id = modifier
	body.hp = hp
	var control := Flight.new()
	var cmd := [heading if at.z>=0 else PI+heading,0.,Vector2.UP,0]
	var label := "start=%s difficulty=%d modifier=%d combat=%s yaw=%s hp=%d"%[at,level,modifier,combat,heading,hp]
	var fell := false
	var boosts := 0
	var wings := 0
	var turn: float = Bot.TURN[level]
	var max_turn := 0.
	var minimum := at.y
	# The unobstructed drop has six seconds. A climb out from under
	# the deck or off the barrier gets twelve, including the detour.
	for i in (720 if at.y<0 else 360):
		var yaw: float = cmd[0]
		var pitch: float = cmd[1]
		cmd = control.steer(p,yaw,pitch,Vector2.ZERO,0,Vector3(13,4,44),Vector3(10,1,12),{"mode":"hill"},turn,combat)
		max_turn = maxf(max_turn,maxf(absf(angle_difference(yaw,cmd[0])),absf(pitch-cmd[1])))
		advance(cmd)
		if body.deployed: wings += 1
		if body.boosted: boosts += 1
		minimum = minf(minimum,body.position.y)
		if body.position.y < body.lower_limit+2.: fell = true
		if "--trace" in OS.get_cmdline_user_args() and (body.boosted or i%30==0):
			print(i," ",control.phase," pos=",body.position," v=",body.velocity," pitch=",snappedf(cmd[1],.01)," move=",cmd[2]," flags=",cmd[3])
		if (teams.wins[0] and (not ground or body.ground)) or not p.alive: break
	print("DROP ",label," score=",teams.wins[0]," low=",snappedf(minimum,.1)," end=",body.position," boosts=",boosts," wings=",wings)
	check(teams.wins[0]>0 and p.alive and (body.ground if ground else not fell),label+" did not recover")
	check(max_turn<=turn+.0001,label+" turned too quickly")
	check(wings>0 and boosts>0,label+" used flight")
	return true

func safety():
	var control := Flight.new()
	start(Vector3(0,5,62),Vector3(0,-6,0),false)
	var p: Dictionary = teams.players[1]
	var body: Pilot = p.body
	body.hp = body.boost_cost
	var lethal := false
	for i in 32:
		var cmd := control.steer(p,0.,0.,Vector2.UP,Pilot.BOOST,Flight.HILL,Flight.HILL,{},.1,false)
		if cmd[3] & Pilot.BOOST: lethal = true
	check(not lethal and control.recovering,"lethal recovery")
	body.hammer = true
	var carry := control.steer(p,0.,0.,Vector2.UP,Flight.WINGS|Flight.PULSE|Pilot.USE_TOOL,Flight.HILL,Flight.HILL,{},.1,false)
	check(not control.recovering and not carry[3] & (Pilot.BOOST|Pilot.WING|Pilot.USE_TOOL),"carrier got illegal controls")
	body.hammer = false
	body.position = Vector3(0,-12,62)
	var gate := Vector3(0,-35,30)
	control.steer(p,0.,0.,Vector2.UP,0,gate,gate,{},.1,false)
	check(not control.recovering,"planned descent interrupted")
	control.reset()
	body.position = Vector3(0,-97.1,0)
	body.ground = true
	body.hp = 100
	var escape := control.steer(p,0.,0.,Vector2.UP,0,Flight.HILL,Flight.HILL,{},.1,false)
	check(not escape[3] & Pilot.BOOST and escape[2]!=Vector2.ZERO,"boosted into ceiling")
	check(control.phase=="Clear ceiling","failed to choose exit")
	control.reset()
	start(Vector3(0,5,62),Vector3(0,-6,0),false)
	var channels := pilot.channels
	pilot.channels = [Vector3(0,0,62)]
	var launch := control.steer(p,0.,0.,Vector2.UP,0,Flight.HILL,Flight.HILL,{},.1,false)
	advance(launch)
	check(control.phase=="Launch" and not pilot.boosted and pilot.velocity.y>=60.,"ignored free lift")
	pilot.channels = channels
	control.reset()
	start(Vector3(0,9,69),Vector3.BACK*34.,false)
	pilot.deployed = true
	var avoid := control.steer(p,PI,0.,Vector2.UP,0,Vector3(0,13,90),Vector3(0,13,90),{},.1,true)
	check(control.guiding and avoid[3] & Pilot.BRAKE,"did not yield aim before impact")
	control.reset()
	start(Vector3(0,-97.1,62),Vector3.ZERO,true)
	pilot.hp = 8.
	pilot.heal = 3.
	var reeled := false
	for i in 90:
		var cmd := control.steer(p,0.,0.,Vector2.ZERO,0,Flight.HILL,Flight.HILL,{},.1,false)
		advance(cmd)
		if pilot.tethered and cmd[3]&Pilot.REEL: reeled = true
	check(reeled and pilot.position.y> -94. and pilot.hp>0,"no grapple recovery while healing delayed")

func crossing():
	start(Vector3(0,.91,25),Vector3.ZERO,true)
	var p: Dictionary = teams.players[1]
	var control := Flight.new()
	var destination := Vector3(0,1,-21)
	var cmd := IDLE
	var wings := 0
	var airborne := false
	var landed := false
	for i in 240:
		var waypoint := pilot.position.move_toward(destination,12.)
		cmd = control.steer(p,cmd[0],cmd[1],Vector2.UP,0,waypoint,destination,{"air":true},Bot.TURN[1],false)
		advance(cmd)
		if pilot.deployed: wings += 1
		if not pilot.ground: airborne = true
		elif airborne:
			landed = true
			break
	print("FLIGHT end=",pilot.position," wings=",wings)
	check(wings>30,"short waypoints prevented glide")
	check(landed and pilot.position.distance_to(destination)<10.,"missed landing")
	control.reset()
	start(Vector3(0,.91,25),Vector3.FORWARD*18.,true)
	cmd = control.steer(p,0.,0.,Vector2.UP,Pilot.SPRINT,Flight.HILL,destination,{"ground":true},.08,false)
	check(not control.guiding and cmd[3]==Pilot.SPRINT,"ground route replaced by flight")
	pilot.ground = false
	pilot.position = Vector3(0,6,25)
	pilot.deployed = true
	cmd = control.steer(p,PI,0.,Vector2.DOWN,Flight.WINGS,Flight.HILL,destination,{"evade":true},.08,true)
	check(not control.guiding and cmd[0]==PI and not cmd[3]&Pilot.WING and cmd[2]==Vector2.DOWN,"fold wings to cover a retreat")
	cmd = control.steer(p,PI,0.,Vector2.DOWN,0,Flight.HILL,destination,{"air":true},.08,true)
	check(not cmd[3]&Pilot.WING,"an air route cannot glide away from the pilot's aim")
	cmd = control.steer(p,PI,0.,Vector2.DOWN,0,Flight.HILL,destination,{"brake":true},.08,true)
	check(not control.guiding and cmd[3]&Pilot.BRAKE,"ignored combat brake")

func match_drop(mode: String, at_bottom: bool, visible: bool, level := 1) -> bool:
	var at := Vector3(0,-97.1 if at_bottom else 5.,62)
	start(at,Vector3.ZERO if at_bottom else Vector3.DOWN*6.,at_bottom,mode)
	if visible: rival.position = Vector3(0,.91,26)
	var bot := Bot.new(true)
	bot.difficulty = level
	if mode=="sandbox" and teams.phase!="sandbox": return false
	if mode!="sandbox" and (teams.phase!="live" or teams.settings.mode!=mode): return false
	var airborne := false
	var recovered := false
	var seen := false
	var label := "mode=%s bottom=%s visible=%s level=%d"%[mode,at_bottom,visible,level]
	for i in (720 if at_bottom else 360):
		var cmd := bot.think(teams,1)
		if not cmd or not teams.players[1].alive: return false
		if bot.target: seen = true
		if bot.flight.recovering and cmd[3]&Pilot.AUTO_FIRE: return false
		advance(cmd)
		if pilot.deployed: airborne = true
		if not at_bottom and pilot.position.y<pilot.lower_limit+2.: return false
		if mode=="hill":
			recovered = teams.wins[0]>0
		else:
			recovered = pilot.ground and pilot.position.y>=.5 and not bot.flight.recovering
		if recovered: break
	print("MATCH ",label," ticks=",bot.tick," end=",pilot.position," seen=",seen)
	return recovered and (seen or not visible) and airborne and bot.stats.get("recovery_ticks",0)>0

func match_route(air: bool) -> bool:
	start(Vector3(13.5,12.91,91),Vector3.ZERO,true)
	var bot := Bot.new(true)
	var order := {"job":"air" if air else "entry","air":air,"ground":not air}
	var glide := 0
	for i in 780:
		var cmd := bot.think(teams,1,order)
		if not cmd: return false
		advance(cmd)
		if pilot.deployed and not bot.flight.recovering: glide += 1
		if teams.wins[0]: break
	print("ROUTE ",order.job," ticks=",bot.tick," end=",pilot.position," glide=",glide)
	return teams.wins[0]>0 and (glide>30 if air else glide==0)

func _initialize():
	await physics_frame
	var orbit := preload("res://district/worlds/orbit.gd").new()
	root.add_child(orbit)
	orbit.assemble(false)
	for body in [pilot,rival]:
		root.add_child(body)
		body.arena_id = Pilot.Arena.Catalog.ORBIT
		body.channels = orbit.channels
		body.lower_limit = orbit.floor_limit
		body.tool_id = teams.players.size()+1
		teams.join(body.tool_id,body,"")
	await physics_frame
	await physics_frame
	for level in 3:
		check(drop(Vector3(0,5,62),Vector3(0,-6,0),false,level),"airborne")
		check(drop(Vector3(0,-97.1,62),Vector3.ZERO,true,level),"grounded")
	check(drop(Vector3(0,5,-62),Vector3(3,-6,0),false,1,0,true),"mirrored")
	check(drop(Vector3(0,5,62),Vector3(0,-6,0),false,1,Pilot.Modifier.PERMANENT_WINGS),"permanent")
	check(drop(Vector3(0,-97.1,0),Vector3.ZERO,true,1),"blocked")
	check(drop(Vector3(13.5,-16,62),Vector3(0,-4,0),false,1),"under ramp")
	check(drop(Vector3(0,-97.1,62),Vector3.ZERO,true,1,0,false,PI,9.),"heal")
	check(drop(Vector3(0,5,62),Vector3(0,-6,0),false,0,0,true,PI),"turn")
	check(drop(Vector3(0,-97.1,62),Vector3.ZERO,true,1,Pilot.Modifier.PERMANENT_WINGS),"permanent bottom")
	check(drop(Vector3(0,-97.1,62),Vector3.ZERO,true,1,Pilot.Modifier.UNLIMITED_BOOST,false,0.,1.),"free boost")
	crossing()
	safety()
	for mode in ["hill","ctf","deathmatch","lts","elimination","sandbox"]:
		for bottom in [true,false]:
			for level in ([0,1,2] if mode=="hill" else [1]):
				check(match_drop(mode,bottom,false,level),mode+" "+("bottom" if bottom else "fall"))
	check(match_drop("hill",false,true),"visible enemy during fall")
	check(match_route(true),"air route")
	check(match_route(false),"ground route")
	orbit.queue_free()
	pilot.queue_free()
	rival.queue_free()
	await process_frame
	print("BOT FLIGHT COMPLETE ",checks," checks, ",failures," failures")
	quit(int(failures>0 or checks==0))
