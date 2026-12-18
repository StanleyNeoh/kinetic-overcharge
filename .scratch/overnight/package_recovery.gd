extends SceneTree

func client(previous := false):
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(), branch.get_path())
	var game = load("res://main.tscn").instantiate()
	if previous:
		branch.multiplayer.connected_to_server.connect(func():
			game.register.rpc_id(1, "ko-26", game.code.text, game.rejoin_key()))
	branch.add_child(game)
	game.address.text = "127.0.0.1"
	game.code.text = "fixture-only-local"
	return game

func wait_for_state(predicate: Callable, label: String) -> bool:
	var deadline := Time.get_ticks_msec() + 5000
	while not predicate.call():
		if Time.get_ticks_msec() > deadline:
			printerr("FAIL ", label)
			quit(1)
			return false
		await physics_frame
	print("PASS ", label)
	return true

func _initialize():
	await physics_frame
	var first = client()
	first.code.text = "fixture-wrong"
	first.join_room()
	if not await wait_for_state(func(): return first.menu and first.message == "Incorrect room code", "incorrect code"): return
	var old = client(true)
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client("127.0.0.1", old.PORT) != OK:
		quit(1)
		return
	old.multiplayer.multiplayer_peer = peer
	if not await wait_for_state(func(): return old.menu and old.message == "Incompatible game version", "ko-26 registration refused"): return
	var second = client()
	first.code.text = second.code.text
	first.join_room()
	second.join_room()
	if not await wait_for_state(func(): return first.have_other and second.have_other, "both pilots joined"): return
	var extra = client()
	extra.join_room()
	if not await wait_for_state(func(): return extra.menu and extra.message == "Room full", "full room"): return
	for cycle in 3:
		Input.action_press("forward")
		for frame in 15: await physics_frame
		Input.action_release("forward")
		if first.pilot.velocity.length() < 1:
			quit(1)
			return
		first.offline("Solo training")
		if not await wait_for_state(func(): return not second.have_other, "departure %d" % cycle): return
		first.join_room()
		if not await wait_for_state(func(): return first.have_other and second.have_other, "rejoin %d" % cycle): return
		for frame in 15: await physics_frame
		if first.pilot.velocity.length() > 0.1:
			printerr("FAIL retained motion")
			quit(1)
			return
	first.offline("Solo training")
	second.offline("Solo training")
	print("PACKAGED RECOVERY PASSED ", first.VERSION)
	quit()
