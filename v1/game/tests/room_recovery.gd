extends "res://tests/public_room.gd"

# Exercise the real Invite friends transition with a local PeerJS fixture.
var game
var guest
var late

func _initialize():
	OS.set_environment("KO_ICE_SERVERS","[]")
	if server.listen(0,"127.0.0.1") != OK:
		quit(1)
		return
	OS.set_environment("KO_PEER_SERVER","ws://127.0.0.1:%s"%server.get_local_port())
	create_timer(25).timeout.connect(func(): quit(1))
	run.call_deferred()

func _process(_dt):
	if rooms: relay()
	return false

func session():
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var player = preload("res://main.tscn").instantiate()
	branch.add_child(player)
	player.go_home()
	return player

func join_room():
	var player = session()
	player.hangar.modes.join.pressed.emit()
	player.hangar.code.text = game.room
	player.hangar.launch.pressed.emit()
	return player

func wait_for(label: String, condition: Callable):
	var end := Time.get_ticks_msec()+5000
	while not condition.call():
		if Time.get_ticks_msec() > end:
			push_error("Timed out waiting for "+label)
			quit(1)
			return
		await physics_frame
	print("PASS ",label)

func run():
	game = session()
	game.hangar.launch.pressed.emit()
	game.team_action("select_room",{"mode":"lts","map":2,"modifier":1})
	game.panel.bot_rows[1].pressed.emit()
	var bot_id = game.bots.keys()[0]
	var bot = game.bots[bot_id]
	reject_open = true
	game.invite()
	rooms.assign([game.rtc])
	assert(game.panel.invite.disabled and game.panel.launch.disabled)
	await wait_for("failed invite restores local play",func(): return game.rtc == null)
	assert(game.in_lobby and game.local_room and game.room.is_empty())
	assert(not game.panel.invite.disabled and not game.panel.launch.disabled)
	assert(game.bots[bot_id] == bot and game.lobby_map == 2 and game.modifier_id == 1)
	reject_open = false
	game.invite()
	rooms.assign([game.rtc])
	await wait_for("retry publishes lobby",game.can_share_room_code)
	var code: String = game.room
	assert(game.bots[bot_id] == bot and game.lobby_map == 2 and game.modifier_id == 1)
	var broker = game.rtc.broker
	routes[broker.host].close()
	await wait_for("empty room hides code",func(): return broker.offline)
	await wait_for("empty room recovers",game.can_share_room_code)
	assert(game.room == code and game.in_lobby)
	guest = join_room()
	await wait_for("guest connected",func(): return guest.in_lobby)
	assert(guest.lobby_map == 2 and guest.modifier_id == 1 and guest.lobby_bots == 1)
	var first_id: int = guest.multiplayer.get_unique_id()
	routes[broker.host].send_text('{"type":"ERROR"}')
	await wait_for("occupied room hides code",func(): return broker.offline)
	assert(game.rtc.channels_open(first_id) and not game.can_share_room_code())
	game.team_action("select_room",{"mode":"sandbox","map":1})
	await wait_for("existing guest receives changes during outage",func(): return guest.lobby_map == 1)
	await wait_for("host restores invites",game.can_share_room_code)
	assert(game.room == code and game.rtc.channels_open(first_id))
	late = join_room()
	await wait_for("late guest joins same code",func(): return late.in_lobby and game.lobby_size==4)
	assert(first_id != late.multiplayer.get_unique_id() and game.rtc.channels_open(first_id))
	game.team_action("launch_room")
	await wait_for("guests enter sandbox",func(): return not guest.in_lobby and not late.in_lobby)
	guest.show_menu(true)
	guest.settings.open()
	game.rtc.drop(first_id)
	await wait_for("disconnect returns to join screen",func(): return guest.hangar.is_visible_in_tree() and guest.hangar.choices.visible)
	assert(not guest.settings.visible and not guest.panel.visible)
	assert(guest.hangar.code.text == code and guest.hangar.mode == "join")
	assert(late.connected and not late.in_lobby)
	game.team_action("lobby")
	guest.hangar.launch.pressed.emit()
	await wait_for("retry with retained code",func(): return guest.in_lobby and game.lobby_size==4)
	late.go_home()
	guest.go_home()
	await wait_for("guests released",func(): return game.rtc.connections.is_empty())
	game.go_home()
	rooms.clear()
	for socket in sockets: socket.close()
	server.stop()
	await create_timer(.3).timeout
	print("ROOM RECOVERY OK")
	quit()
