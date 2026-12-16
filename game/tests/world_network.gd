extends "res://tests/team_network.gd"

func _initialize():
	await physics_frame
	var host = session()
	host.select_arena(7)
	host.modifier_id = 1
	host.host()
	host.team_action("sandbox")
	var guest = session()
	guest.select_arena(3)
	guest.modifier_id = 5
	guest.join_room()
	for i in 180:
		await physics_frame
		if guest.connected and guest.team_state.get("active",false): break
	var id: int = guest.multiplayer.get_unique_id()
	if not guest.connected or guest.arena_id != 7 or guest.modifier_id != 1 or not host.roster.has(id):
		fail("welcome")
		return
	if guest.pilot.channels != host.roster[id].channels or guest.pilot.gravity != 15 or host.roster[id].gravity != 15:
		fail("replicated rules")
		return
	guest.team_action("class",{"role":"Rogue"})
	for i in 18: await physics_frame
	guest.pitch = 0.5
	guest.team_action("ability1")
	for i in 15: await physics_frame
	if guest.team_state.me.charges != 2 or guest.pilot.velocity.length() < 29 or host.roster[id].velocity.length() < 29:
		fail("guest redirect")
		return
	guest.offline("")
	if guest.arena_id != 3 or guest.modifier_id != 5 or not guest.pilot.utility_only or guest.using_grapple():
		fail("restore")
		return
	host.offline("")
	print("WORLD NETWORK passed")
	quit()

func fail(reason: String):
	printerr("WORLD NETWORK failed ",reason)
	quit(1)
