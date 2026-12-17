extends "res://tests/public_room.gd"

# Exercise the public room protocol with the local PeerJS fixture by default.
var owner_game
var guest_game
var stage := "setup"
var started := 0

func session():
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(), branch.get_path())
	var game = preload("res://main.tscn").instantiate()
	branch.add_child(game)
	game.go_home()
	return game

func _initialize():
	if live:
		OS.unset_environment("KO_PEER_SERVER")
		OS.unset_environment("KO_ICE_SERVERS")
	else:
		if server.listen(0,"127.0.0.1") != OK:
			finish("local fixture")
			return
		OS.set_environment("KO_PEER_SERVER","ws://127.0.0.1:%d" % server.get_local_port())
		OS.set_environment("KO_ICE_SERVERS","[]")
	run.call_deferred()

func _process(_dt):
	if not live and rooms:
		# Forget the departing guest before the fixture forwards late messages.
		for id in routes.keys():
			if routes[id].get_ready_state()!=WebSocketPeer.STATE_OPEN:
				routes.erase(id)
		relay()
	return false

func wait_for(label: String, condition: Callable, limit := 25000) -> bool:
	stage = label
	var start := Time.get_ticks_msec()
	while not condition.call():
		if Time.get_ticks_msec()-start > limit:
			print("FAIL ",stage)
			return false
		await physics_frame
	print("PASS ",stage," ms=",Time.get_ticks_msec()-start)
	return true

func join_room():
	var ui = guest_game.hangar
	ui.modes.join.pressed.emit()
	ui.code.text = owner_game.room.to_lower()
	ui.launch.pressed.emit()

func run():
	started = Time.get_ticks_msec()
	var success = await play()
	if guest_game: guest_game.go_home()
	if owner_game: owner_game.go_home()
	rooms.clear()
	for socket in sockets: socket.close()
	server.stop()
	await create_timer(0.3).timeout
	print("RTC SESSION ", "PASS" if success else "FAIL at "+stage," live=", live," elapsed_ms=",Time.get_ticks_msec()-started)
	quit(0 if success else 1)

func play() -> bool:
	owner_game = session()
	guest_game = session()
	var h = owner_game
	var g = guest_game
	h.hangar.modes.create.pressed.emit()
	h.hangar.launch.pressed.emit()
	h.team_action("select_room",{"mode":"pursuit","map":0})
	h.panel.invite.pressed.emit()
	rooms.append(h.rtc)
	if not await wait_for("host ready",func(): return h.can_share_room_code() and h.room.length()==8): return false
	join_room()
	if not await wait_for("guest lobby",func(): return g.connected and g.in_lobby and g.spectating and g.lobby_mode=="pursuit"): return false
	g.panel.side_buttons[0].pressed.emit()
	if not await wait_for("guest seated",func(): return not g.spectating and h.roster.size()==2): return false
	h.panel.launch.pressed.emit()
	for attempt in 2:
		if not await wait_for("pursuit",func(): return h.have_other and g.have_other and g.tag and not g.menu and not h.menu): return false
		for i in 12: await physics_frame
		var a: Vector3 = g.other_pos
		var b: Vector3 = h.other_pos
		h.pending_boosts.append(h.Pilot.REAR)
		g.pending_boosts.append(g.Pilot.REAR)
		if not await wait_for("both moved",func(): return g.other_pos.distance_to(a)>1 and h.other_pos.distance_to(b)>1,4000): return false
		var before = h.hunter
		var swaps = g.events.count("swap")
		h.change_mode(true)
		if not await wait_for("swap replicated",func(): return h.hunter!=before and h.hunter==g.hunter and g.events.count("swap")>swaps,4000): return false
		if attempt == 0:
			g.go_home()
			if not await wait_for("guest left",func(): return h.roster.size()==1 and h.rtc.connections.is_empty()): return false
			join_room()
			if not await wait_for("rejoin",func(): return g.connected and g.hangar.enter.is_visible_in_tree() and not g.hangar.enter.disabled): return false
			g.hangar.enter.pressed.emit()
	h.team_action("lobby")
	if not await wait_for("return to lobby",func(): return h.in_lobby and g.in_lobby and h.lobby_size==2): return false
	h.team_action("select_room",{"mode":"trial","map":1})
	h.panel.launch.pressed.emit()
	if not await wait_for("switch arena and mode",func(): return g.arena_id==1 and g.trial_index==0 and g.team_state.get("race",{}).size()==2): return false
	return true
