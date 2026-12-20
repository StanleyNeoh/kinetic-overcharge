extends "package_recovery.gd"

var pilots := []
var deliveries := 0

func received(sender: int, packet: PackedByteArray):
	if sender == 1 and packet.size() > 16 and packet.decode_u32(0) == 0x4b4f5253:
		deliveries += 1

func agrees() -> bool:
	var expected: Dictionary = pilots[0].team_state.get("players",{})
	if expected.size() != pilots.size(): return false
	var slots := {}
	for pilot in pilots:
		if not pilot.connected: return false
		var id = pilot.multiplayer.get_unique_id()
		if not expected.has(id) or slots.has(expected[id].slot_id): return false
		slots[expected[id].slot_id] = true
		var rows: Dictionary = pilot.team_state.get("players",{})
		if rows.size() != expected.size(): return false
		for key in expected:
			if not rows.has(key) or not rows[key].online or rows[key].team != expected[key].team or rows[key].slot_id != expected[key].slot_id:
				return false
	return true

func _initialize():
	await physics_frame
	for i in 8:
		var pilot = client()
		if not i: pilot.multiplayer.peer_packet.connect(received)
		pilots.append(pilot)
		pilot.join_room()
		if not await wait_for_state(agrees,"roster %d" % pilots.size()): return
	for i in 3:
		var last = pilots.pop_back()
		last.offline("")
		if not await wait_for_state(agrees,"departure %d" % i): return
		pilots.append(last)
		last.join_room()
		if not await wait_for_state(agrees,"return %d" % i): return
	if not await wait_for_state(func(): return deliveries >= 14,"reliable changes"): return
	var observer = pilots[0]
	observer.team_action("class",{"role":"Operator"})
	if not await wait_for_state(func(): return observer.team_state.me.weapon == "Rocket launcher","Operator equipped"): return
	observer.team_action("slot_1")
	if not await wait_for_state(func(): return observer.team_state.me.weapon == "Rocket launcher" and observer.team_state.me.cooldown <= 0 and observer.team_state.me.ammo == 6,"full magazine"): return
	var before := deliveries
	var partial := PackedByteArray()
	partial.resize(observer.PART_BYTES)
	observer.sync_teams(observer.last_team_tick+600,2048,2,0,partial)
	observer.team_action("fire")
	if not await wait_for_state(func(): return deliveries > before and observer.team_state.me.ammo == 5 and observer.fragments.size() == 1,"lost fragment recovery"): return
	for pilot in pilots: pilot.offline("")
	await create_timer(.4).timeout
	print("PACKAGED ROSTER passed deliveries=",deliveries)
	quit()
