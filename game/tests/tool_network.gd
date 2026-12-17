extends SceneTree

const Shot = preload("res://team_combat.gd").Shot
const Pilot = preload("res://pilot.gd")
var failures := 0
var host
var guest

func session():
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var game = preload("res://main.tscn").instantiate()
	branch.add_child(game)
	return game

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)

# Drive the ordinary prediction and submission stream without sharing Input.
func send(flags := 0):
	var cmd := [0.0,-0.035,Vector2.ZERO,flags]
	var batch: Array = guest.prediction.predict(guest.pilot,cmd)
	guest.submit.rpc_id(1,guest.prediction.tick,batch)
	await physics_frame

func line_up(remote: Pilot):
	host.pilot.position = Vector3(0,100,-16)
	host.pilot.velocity = Vector3.ZERO
	remote.position = Vector3(0,100,0)
	remote.velocity = Vector3.ZERO

func check_cable(game,id: int,label: String):
	game.tool_view.draw_tools(game,0.)
	check(game.tool_view.used==2,label+" draws cable and hook")
	if game.tool_view.used<2: return
	var cable = game.tool_view.get_child(0)
	var anchor: Vector3 = game.team_state.players[id].anchor
	check(cable.visible and (cable.position+cable.basis.z*.5).distance_to(anchor)<.01,label+" renders remote anchor")

func _initialize():
	await physics_frame
	host = session()
	host.host()
	guest = session()
	guest.address.text = "127.0.0.1"
	guest.join_room()
	for i in 240:
		await physics_frame
		if guest.have_other: break
	if not guest.have_other:
		push_error("Missing Pursuit peer")
		quit(1)
		return
	guest.set_physics_process(false)
	var id: int = guest.multiplayer.get_unique_id()
	var remote: Pilot = host.roster[id]
	line_up(remote)
	await send(Pilot.UTILITY | Pilot.USE_TOOL)
	for i in 18: await send()
	check(remote.anchor_id == 1 and guest.pilot.anchor_id == 1,"Host and guest latch")
	host.pilot.velocity.x = 6
	for i in 8: await send()
	check(guest.pilot.tethered and guest.pilot.anchor.x > 0.2,"Moving player anchor")
	check(host.team_state.players[id].has("anchor"),"Observer tether")
	check_cable(host,id,"Pursuit host")
	for i in 13: await send(Pilot.UTILITY | Pilot.REEL)
	check(host.pilot.velocity.z > 10 and remote.velocity.z < -10, "Host pulls both moving endpoints")
	check(guest.pilot.velocity.z < -10 and guest.pilot.rope_length < 14, "Guest predicts shared reel")
	for i in 8: await send()
	var released := remote.rope_length
	for i in 4: await send()
	check(released == remote.rope_length and is_equal_approx(released,guest.pilot.rope_length),
		"Reel stops at replicated length")
	host.team_action("sandbox")
	var observer = session()
	observer.address.text = "127.0.0.1"
	observer.join_room()
	for i in 12: await send()
	check(not guest.pilot.tethered,"Mode switch detaches")
	guest.team_action("class",{"role":"Operator"})
	guest.team_action("slot_2")
	guest.team_action("ability")
	for i in 10: await send()
	var before_flame: int = host.teams.players[id].shot_seq
	for i in 20: await send(Pilot.AUTO_FIRE)
	check(guest.team_state.me.weapon == "Flamethrower" and observer.team_state.players[id].armor>29,"armor kit and remote state")
	check(host.teams.players[id].shot_seq > before_flame and observer.team_state.players[id].get("shot",[]).size() > Shot.CHARGED and observer.team_state.players[id].shot[Shot.CHARGED],"observer receives Overcharge flame")
	guest.team_action("slot_1")
	for i in 30:
		await send()
		if guest.team_state.me.slot == 0: break
	check(guest.team_state.me.slot == 0 and guest.team_state.me.weapon == "Flamethrower","Direct slot replicated")
	guest.team_action("ability")
	guest.team_action("slot_1")
	for i in 20: await send()
	check(guest.team_state.me.weapon == "Rocket launcher" and not observer.team_state.players[id].armor,"manual armor exit synced")
	line_up(remote)
	guest.yaw = 0.
	guest.pitch = -.035
	guest.team_action("fire")
	var seen := false
	for i in 24:
		await send()
		if observer.team_state.get("players",{}).get(id,{}).has("pulses"): seen = true
	check(seen,"Observer pulse")
	check(host.teams.players[1].cause == id,"Impact attribution")
	check(host.pilot.velocity.length() > 13 and host.pilot.hp == 10,"Airshot pushes and deals 90 damage")
	check(guest.pilot.rockets.is_empty(),"Predicted pulse clears on impact")
	check(guest.team_state.me.ammo == 5 and host.teams.players[id].ammo[0] == 5,"Operator magazine agrees with host")
	for i in 10: await send()
	line_up(remote)
	host.pilot.position = Vector3(3,100,-8)
	host.pilot.hp = 100.
	var before: float = host.pilot.hp
	guest.team_action("fire")
	for i in 4: await send()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	guest.team_view._input(click)
	for i in 10: await send()
	check(not guest.team_view.aim_latched and remote.rockets.is_empty() and guest.pilot.rockets.is_empty(),"right click detonates without zoom")
	check(host.pilot.hp < before and host.pilot.velocity.x > 5,"remote airburst splash and knockback")
	check(guest.team_state.me.ammo == 4,"detonation costs no extra round")
	check(observer.team_state.players[id].bursts.any(func(b): return b[2] == "Rocket" and b[1].z > -14),"observer receives airburst")
	line_up(remote)
	host.pilot.position.x = 10
	var target: Pilot = host.roster[observer.multiplayer.get_unique_id()]
	target.position = Vector3(0,100,-16)
	target.velocity = Vector3.ZERO
	await send(Pilot.UTILITY | Pilot.USE_TOOL)
	for i in 15: await send()
	check(observer.team_state.players[id].has("anchor"),"Remote tether replicated")
	check_cable(observer,id,"Team guest")
	check(guest.pilot.anchor_id == target.tool_id,"Guest latches onto another guest")
	observer.offline("")
	for i in 15: await send()
	check(not remote.tethered and not guest.pilot.tethered,"Disconnect detaches")
	host.tool_view.draw_tools(host,0.)
	check(host.tool_view.used==0,"disconnect clears rendered cable")
	line_up(remote)
	remote.hp = 100.
	for i in 10: await send(Pilot.DETONATE)
	guest.team_action("fire")
	for i in 6: await send(Pilot.DETONATE)
	check(remote.rockets.is_empty() and remote.hp == 91. and remote.velocity.z > 30. and host.teams.players[id].ammo[0] == 3,"held detonation pushes guest backward at launch")
	guest.team_action("slot_2")
	for i in 25: await send()
	var first: int = host.teams.players[id].shot_seq
	for i in 60: await send(Pilot.AUTO_FIRE)
	for i in 15: await send()
	check(guest.team_state.me.weapon == "Flamethrower" and host.teams.players[id].shot_seq >= first+9 and not guest.team_state.me.reload,"guest sustains flame on host without reload")
	for i in Pilot.Utility.MAX_PULSES:
		remote.rockets.append([Vector3.ZERO,Vector3.FORWARD,3])
		remote.rocket_ticks.append(60)
	check(var_to_bytes(remote.snapshot()).size() < 950,"Pilot snapshot budget")
	print("TOOL NETWORK failures=",failures)
	quit(int(failures > 0))
