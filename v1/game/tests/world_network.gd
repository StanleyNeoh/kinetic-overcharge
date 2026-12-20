extends "res://tests/team_network.gd"

func _initialize():
	await physics_frame
	var host = session()
	host.select_arena(7)
	var rules: int = host.Pilot.Modifier.LOW_GRAVITY | host.Pilot.Modifier.NO_IMPACT | host.Pilot.Modifier.UNLIMITED_BOOST
	host.modifier_id = rules
	host.host()
	host.team_action("sandbox")
	var guest = session()
	guest.select_arena(3)
	guest.modifier_id = guest.Pilot.Modifier.GRAPPLE_ONLY
	guest.join_room()
	for i in 180:
		await physics_frame
		if guest.connected and guest.team_state.get("active",false): break
	var id: int = guest.multiplayer.get_unique_id()
	if not guest.connected or guest.arena_id != 7 or guest.modifier_id != rules or not host.roster.has(id):
		fail("welcome")
		return
	if guest.pilot.channels != host.roster[id].channels or guest.pilot.gravity != 15 or host.roster[id].gravity != 15:
		fail("replicated rules")
		return
	for body in [guest.pilot,host.roster[id]]:
		if not body.safe or body.boost_cost != 0.:
			fail("combined modifiers")
			return
	guest.team_action("class",{"role":"Rogue"})
	for i in 18: await physics_frame
	guest.pitch = 0.5
	guest.team_action("ability1")
	for i in 15: await physics_frame
	if guest.team_state.me.charges != 2 or guest.pilot.velocity.length() < 29 or host.roster[id].velocity.length() < 29:
		fail("guest dash")
		return
	guest.offline("")
	if guest.arena_id != 3 or guest.modifier_id != guest.Pilot.Modifier.GRAPPLE_ONLY or not guest.pilot.utility_only:
		fail("restore")
		return
	host.offline("")
	print("WORLD NETWORK passed")
	quit()

func fail(reason: String):
	printerr("WORLD NETWORK failed ",reason)
	quit(1)
