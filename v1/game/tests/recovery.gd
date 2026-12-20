extends SceneTree

# Independent scene multiplayer roots share a clock but talk over real ENet sockets.
func session(old_build := false):
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(), branch.get_path())
	var game = preload("res://main.tscn").instantiate()
	if old_build:
		branch.multiplayer.connected_to_server.connect(func(): game.register.rpc_id(1,"old",game.code.text))
	branch.add_child(game)
	game.code.text = "private-test-code"
	return game

func _initialize():
	await physics_frame
	var host = session()
	host.dedicated = "--dedicated-test" in OS.get_cmdline_user_args()
	host.host()
	var guest = session()
	guest.code.text = "incorrect-test-code"
	guest.join_room()
	for i in 30: await physics_frame
	if guest.message != "Incorrect room code" or not guest.menu:
		print("Expected incorrect code at menu, got ",guest.message)
		quit(1)
		return
	guest.code.text = host.code.text
	var probe = session(true)
	var peer := ENetMultiplayerPeer.new()
	peer.create_client("127.0.0.1",host.PORT)
	probe.multiplayer.multiplayer_peer = peer
	for i in 30: await physics_frame
	if probe.message != "Incompatible game version" or not probe.menu:
		print("Missing version rejection: ",probe.message)
		quit(1)
		return
	var stalled = session()
	var silent_peer := ENetMultiplayerPeer.new()
	silent_peer.create_client("127.0.0.1",host.PORT)
	stalled.multiplayer.multiplayer_peer = silent_peer
	for i in 10: await physics_frame
	if not host.dedicated:
		host.change_mode(false)
		for i in 10: await physics_frame
		if not stalled.events.is_empty():
			print("Unregistered peer received private chase events")
			quit(1)
			return
	await create_timer(3.5).timeout
	if stalled.message != "Join timed out":
		print("Abandoned handshake did not time out")
		quit(1)
		return
	var second = session()
	var extra = session()
	guest.join_room()
	if host.dedicated: second.join_room()
	for i in 30: await physics_frame
	extra.join_room()
	for i in 30: await physics_frame
	if not guest.have_other or extra.message != "Room full" or not extra.menu:
		print("Expected full room rejection, got ", extra.message)
		quit(1)
		return
	for round_index in 3:
		Input.action_press("forward")
		Input.action_press("invert")
		for i in 12: await physics_frame
		Input.action_release("forward")
		Input.action_release("invert")
		if not guest.pilot.forward_blast or guest.pilot.velocity.length() < 1:
			print("Expected movement and inverted blast")
			quit(1)
			return
		guest.offline("Solo training")
		if guest.pilot.forward_blast or guest.pilot.velocity.length()>0.1:
			print("Input leaked into solo training")
			quit(1)
			return
		if host.dedicated: second.offline("Solo training")
		for i in 10: await physics_frame
		guest.join_room()
		if host.dedicated: second.join_room()
		for i in 30: await physics_frame
		if not guest.have_other or guest.pilot.forward_blast or guest.pilot.velocity.length() > 0.1:
			print("Rejoin failed or retained input")
			quit(1)
			return
	host.offline("Solo training")
	for i in 30: await physics_frame
	if not guest.menu or guest.message != "Host disconnected" or (host.dedicated and not second.menu):
		print("Host departure did not reopen menu")
		quit(1)
		return
	guest.host()
	if not guest.connected or guest.menu:
		print("Cannot host after departure")
		quit(1)
		return
	print("RECOVERY passed")
	quit(0)
