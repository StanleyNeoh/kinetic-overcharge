extends "res://tests/bot_flight.gd"
# Use the real collision shapes and the same pilot commands as a match.
const Catalog = preload("res://arena_catalog.gd")
const Roster = preload("res://bot_roster.gd")

func travel(at: Vector3, mode: String, limit: int, level := 1, velocity := Vector3.ZERO) -> bool:
	start(at,velocity,velocity.y==0.,mode)
	var bot := Bot.new(true)
	bot.difficulty = level
	var roster := Roster.new()
	var p: Dictionary = teams.players[1]
	if mode=="ctf":
		teams.carriers[1] = p.id
		teams.combat.equip_hammer(p)
	var label := "%s %s from %s on %s"%[Catalog.NAMES[pilot.arena_id],mode,at,Bot.LEVELS[level]]
	var exit_tick := 0
	var arrived := false
	var last := at
	for i in limit:
		var cmd: Array = roster.commands(teams,{1:bot})[1]
		if not cmd or not p.alive: return false
		if mode=="ctf" and cmd[3] & (Pilot.WING|Pilot.BOOST|Pilot.UTILITY): return false
		advance(cmd)
		if not exit_tick and pilot.ground and pilot.position.y>.5: exit_tick = i+1
		if not exit_tick and at.y< -20. and (i+1)%120==0:
			if pilot.position.distance_to(last)<.5: return false
			last = pilot.position
		if mode=="deathmatch":
			arrived = exit_tick>0 and not bot.flight.recovering and absf(pilot.position.x)<35.
		else:
			arrived = teams.wins[0]>0
		if arrived: break
	print("ROUTE ",label," ticks=",bot.tick," deck=",exit_tick," end=",pilot.position)
	if at.y < -20.:
		# Allow the outer walkway a longer approach to the incline.
		var exit_limit := 1200 if absf(at.z)>39. else (420 if at.x==0. else 780)
		check(exit_tick>0 and exit_tick<=exit_limit,label+" leaves the wind tunnel")
	return p.alive and arrived

func wind_tunnel():
	for level in 3:
		check(travel(Vector3(0,-29.097,0),"hill",1350,level),"score from the crossover")
	check(travel(Vector3(-138,-29.097,21),"deathmatch",1500),"rejoin the hub from the west intake")
	check(travel(Vector3(70,-24,-21),"hill",1500,1,Vector3(4,-8,0)),"land in the east duct and return to the hill")
	check(travel(Vector3(79,-29.097,40.3),"hill",1800),"leave the walkway behind the outer duct blocks")
	check(travel(Vector3(146,-29.097,40.3),"hill",2100),"turn around the last block at the east intake")
	check(travel(Vector3(0,-29.097,0),"ctf",1800),"carry the hammer up the incline and score")
	# A real goal in the duct should not start a climb through its roof.
	start(Vector3(0,-29.097,0),Vector3.ZERO,true,"deathmatch")
	var bot := Bot.new(true)
	var order := {"point":Vector3(18,-29.,0),"ground":true}
	for i in 90: advance(bot.think(teams,1,order))
	check(not bot.flight.recovering and pilot.position.x>8. and pilot.position.y< -28.,"respect an underground assignment")

# The first edge is beyond the flight controller's 70 m search. Cross
# under the landing point without reversing the exploratory heading.
func wide_roof() -> bool:
	var structure := StaticBody3D.new()
	for y in [-30.5,-.5]:
		var box := CollisionShape3D.new()
		box.shape = BoxShape3D.new()
		box.shape.size = Vector3(200,1,200)
		box.position.y = y
		structure.add_child(box)
	root.add_child(structure)
	await physics_frame
	pilot.arena_id = Catalog.ORBIT
	pilot.lower_limit = -30.
	pilot.channels = []
	start(Vector3(1,-29.097,0),Vector3.ZERO,true)
	var bot := Bot.new(true)
	for i in 360:
		advance(bot.think(teams,1))
		if pilot.position.x< -99.: break
	structure.free()
	return pilot.position.x< -99. and teams.players[1].alive

func _initialize():
	await physics_frame
	for body in [pilot,rival]:
		root.add_child(body)
		body.tool_id = teams.players.size()+1
		teams.join(body.tool_id,body,"")
	for map in [Catalog.OVERCHARGE,Catalog.VERTIGO,Catalog.VELOCITY,Catalog.UNDERTOW,Catalog.NEON_DISTRICT]:
		var world = load("res://district/worlds/"+Catalog.FOLDERS[map]+".gd").new()
		root.add_child(world)
		world.assemble(false)
		for body in [pilot,rival]:
			body.arena_id = map
			body.channels = world.channels
			body.lower_limit = world.floor_limit
		await physics_frame
		await physics_frame
		match map:
			Catalog.OVERCHARGE:
				wind_tunnel()
				check(travel(Vector3(8,.903,57.1),"hill",600),"clear the low apron")
				check(travel(Vector3(-28,.94,-91),"hill",900),"clear a launch deck buttress")
				check(travel(Vector3(-24,.94,56),"hill",900),"back away from the freight stacks")
			Catalog.VERTIGO:
				check(travel(Vector3(-66,-8.06,24),"hill",720),"climb from the lower tram stop")
			Catalog.VELOCITY:
				check(travel(Vector3(0,.94,64),"hill",1200),"leave the cross passage under the freight bank")
			Catalog.UNDERTOW:
				check(travel(Vector3(0,-4.06,64),"hill",720),"recover from the waterline between the ramps")
				check(travel(Vector3(76,.94,43),"hill",1200),"round a door post and leave the ship")
			Catalog.NEON_DISTRICT:
				check(travel(Vector3(-28,.94,-91),"hill",1800),"leave the space underneath the approach ramps")
		world.free()
		await physics_frame
	check(await wide_roof(),"continue past the centre of a wide roof")
	pilot.free()
	rival.free()
	print("BOT NAVIGATION COMPLETE ",checks," checks, ",failures," failures")
	quit(int(failures>0 or checks==0))
