extends SceneTree
# Run with isolated user data.

func capture(page: String):
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+page+".png")

func tap(code: Key):
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()

var signaling := preload("res://rtc_signaling.gd").new()

func session():
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var game = preload("res://main.tscn").instantiate()
	branch.add_child(game)
	game.room_service = "ws://127.0.0.1:%d"%signaling.listener.get_local_port()
	game.go_home()
	return game

func _initialize():
	await process_frame
	OS.set_environment("KO_ICE_SERVERS","[]")
	root.add_child(signaling)
	var error := signaling.listener.listen(0,"127.0.0.1")
	assert(error == OK)
	var game = session()
	var ui = game.hangar
	await process_frame
	assert(root.gui_get_focus_owner() == ui.modes.create)
	await capture("home")
	var initial: String = ui.model.suit.role
	for role in ui.classes:
		ui.classes[role].pressed.emit()
		await process_frame
		assert(ui.model.suit.role == role and ui.model.get_child_count() == 1)
		await capture("home_"+role)
	ui.select_role(initial)
	if "--portraits" in OS.get_cmdline_user_args():
		signaling.stop()
		game.queue_free()
		# Let the audio thread retire the menu loops before the capture process exits.
		await create_timer(.25).timeout
		quit()
		return
	ui.modes.join.pressed.emit()
	var fields := root.find_children("*","LineEdit",true,false).filter(func(field): return field.is_visible_in_tree())
	assert(fields == [ui.code] and root.gui_get_focus_owner() == ui.code)
	await process_frame
	await capture("join")
	ui.code.text = "wrong"
	ui.launch.pressed.emit()
	assert(ui.choices.visible and "8" in ui.summary.text)
	ui.modes.solo.pressed.emit()
	ui.modes.join.grab_focus()
	tap(KEY_UP)
	tap(KEY_ENTER)
	assert(ui.mode == "create")
	ui.controls()
	assert(game.bindings.visible)
	tap(KEY_ESCAPE)
	assert(ui.choices.visible and not game.bindings.visible)
	ui.classes.Operator.pressed.emit()
	ui.classes.Rogue.pressed.emit()
	assert(ui.mode == "create" and ui.choices.is_visible_in_tree())
	await capture("rogue")
	ui.classes.Operator.pressed.emit()
	game.inventory.restore()
	assert(game.inventory.role == "Operator")
	ui.modes.create.pressed.emit()
	assert(game.local_room and game.in_lobby and game.lobby_mode == "lts")
	game.panel.bot_rows[1].pressed.emit()
	var bot: int = game.bots.keys()[0]
	game.panel.menus[bot].get_popup().id_pressed.emit(2)
	game.panel.menus[bot].get_popup().id_pressed.emit(12)
	await process_frame
	assert(game.lobby_roles[bot] == "Rogue" and game.bots[bot].difficulty == 2)
	game.panel.modifier.get_popup().id_pressed.emit(1)
	game.panel.modifier.get_popup().id_pressed.emit(2)
	game.panel.invite.pressed.emit()
	for tick in 180:
		await physics_frame
		if game.can_share_room_code(): break
	assert(game.panel.share.visible and game.room.length() == 8 and game.modifier_id == 3)
	assert(game.lobby_bots == 1 and game.lobby_roles[1] == "Operator")
	assert(game.lobby_roles[bot] == "Rogue" and game.bot_levels[bot] == 2)
	await process_frame
	assert(game.panel.size.x <= 1280 and game.panel.size.y <= 720)
	game.panel.menus[game.bots.keys()[0]].get_popup().id_pressed.emit(21)
	await capture("lobby")
	var guest = session()
	var join = guest.hangar
	join.modes.join.pressed.emit()
	join.classes.Rogue.pressed.emit()
	join.code.text = "AAAA2222" if game.room != "AAAA2222" else "BBBB3333"
	join.launch.pressed.emit()
	for i in 150:
		await physics_frame
		if join.choices.visible: break
	assert(join.choices.visible and "unavailable" in join.summary.text)
	join.code.text = " " + game.room.to_lower() + " "
	join.code.grab_focus()
	join.code.edit()
	tap(KEY_ENTER)
	for i in 150:
		await physics_frame
		if guest.in_lobby: break
	assert(guest.connected and guest.in_lobby and guest.modifier_id == 3)
	assert(not guest.panel.launch.visible and guest.panel.lobby_mode.disabled)
	assert(guest.spectating and game.roster.size() == 1)
	game.panel.bot_rows[1].pressed.emit()
	game.panel.launch.pressed.emit()
	for tick in 20: await physics_frame
	assert(guest.spectating and guest.team_view.follow_slot > 0 and guest.team_state.players.size() == 2)
	game.team_action("lobby")
	game.panel.menus[game.bots.keys()[0]].get_popup().id_pressed.emit(21)
	for tick in 12: await physics_frame
	guest.panel.side_buttons[1].pressed.emit()
	for tick in 10: await physics_frame
	assert(not guest.spectating and game.teams._counts().size == [1,1])
	guest.panel.classes.Hacker.pressed.emit()
	for tick in 10: await physics_frame
	assert(game.lobby_roles[guest.multiplayer.get_unique_id()] == "Hacker")
	guest.panel.classes.Rogue.pressed.emit()
	for tick in 10: await physics_frame
	game.panel.launch.pressed.emit()
	for tick in 25: await physics_frame
	assert(game.team_state.phase == "live" and game.team_state.me.slot == 0)
	assert(guest.team_state.phase == "live" and guest.team_state.me.slot == 0)
	guest.show_menu(true)
	assert(guest.panel.teams.visible and not guest.panel.share.visible)
	guest.panel.classes.Hacker.pressed.emit()
	var guest_id: int = guest.multiplayer.get_unique_id()
	for tick in 80:
		await physics_frame
		if guest.team_state.players[guest_id].next == "Hacker": break
	guest.panel.refresh()
	assert(game.team_state.players[guest_id].next == "Hacker" and guest.team_state.players[guest_id].role == "Rogue")
	assert("Rogue" in guest.panel.class_status.text and "Hacker" in guest.panel.class_status.text)
	await capture("queued")
	game.team_action("lobby")
	game.team_action("select_room",{"mode":"trial","map":10})
	game.team_action("launch_room")
	for tick in 20: await physics_frame
	assert(guest.trial_index == 0 and guest.arena_id == 10 and guest.team_state.race.size() == 2)
	assert(guest.team_view.suits.size() == 1)
	game.pilot.position += Vector3.FORWARD*3
	for tick in 12: await physics_frame
	assert(guest.team_state.race[1].ticks > 0)
	game.team_action("lobby")
	for tick in 12: await physics_frame
	assert(guest.in_lobby and game.in_lobby)
	guest.go_home()
	guest.get_parent().queue_free()
	await process_frame
	game.camera.current = true
	game.show_menu(true)
	game.go_home()
	assert(game.solo and game.menu and ui.visible)
	ui.modes.solo.pressed.emit()
	ui.launch.pressed.emit()
	for tick in 4: await process_frame
	tap(KEY_ESCAPE)
	assert(ui.choices.visible)
	for id in ["pursuit","sandbox","elimination","ctf","hill","deathmatch"]:
		if ui.mode != "create": ui.modes.create.pressed.emit()
		ui.launch.pressed.emit()
		game.team_action("select_room",{"mode":id,"map":0})
		if id != "pursuit": game.panel.bot_rows[1].pressed.emit()
		game.panel.launch.pressed.emit()
		for tick in 10: await physics_frame
		assert(game.connected and not game.in_lobby)
		if id == "pursuit": assert(game.tag and not game.teams.active)
		else: assert(game.teams.active and (id == "sandbox" or game.teams.settings.mode == id))
		game.go_home()
	ui.modes.solo.pressed.emit()
	ui.launch.pressed.emit()
	for tick in 4: await process_frame
	await capture("practice")
	assert(ui.practice.visible and ui.practice.selected==0)
	ui.practice.launch.pressed.emit()
	assert(game.practice_mode == "solo" and game.solo and not game.connected)
	for tick in 5: await physics_frame
	await capture("solo-hud")
	game.pilot.hp = 69
	tap(KEY_BACKSPACE)
	for tick in 2: await physics_frame
	assert(game.pilot.hp == 100 and game.practice_mode == "solo")
	tap(KEY_ESCAPE)
	for tick in 4: await physics_frame
	var panel = game.panel
	assert(panel.visible and root.gui_get_focus_owner() == panel.resume)
	assert(game.clock == 0 and not game.address.is_visible_in_tree())
	assert(not panel.teams.is_visible_in_tree() and not panel.share.is_visible_in_tree())
	await capture("solo-menu")
	tap(KEY_DOWN)
	assert(panel.change_class.has_focus())
	tap(KEY_ENTER)
	assert(root.gui_get_focus_owner() == panel.classes[game.inventory.role])
	for step in 2:
		if not panel.classes.Rogue.has_focus(): tap(KEY_RIGHT)
	tap(KEY_ENTER)
	assert(game.active_role == "Rogue" and game.equipped_slot == 1)
	assert("Rogue" in panel.class_status.text)
	assert(panel.practice_maps.visible and not panel.home_button.visible)
	assert(not game.pilot.safe)
	await capture("changed")
	panel.restart.pressed.emit()
	assert(not game.menu and not game.running and not game.pilot.safe)
	game.go_home()
	if ui.mode != "create": ui.modes.create.pressed.emit()
	ui.launch.pressed.emit()
	assert(panel.launch.disabled)
	for i in 4: panel.bot_rows[1].pressed.emit()
	assert(panel.side_buttons[1].disabled and panel.bot_rows[1].disabled)
	for id in game.bots.keys(): game.team_action("edit_bot",{"id":id,"remove":true})
	assert(not panel.side_buttons[1].disabled)
	for i in 3: panel.bot_rows[1-i%2].pressed.emit()
	assert(not panel.launch.disabled)
	var before = game.bot_setup()
	game.team_action("select_room",{"mode":"trial","map":0})
	game.team_action("select_room",{"mode":"pursuit","map":0})
	game.team_action("select_room",{"mode":"lts","map":0})
	assert(game.bot_setup() == before)
	assert(game.lobby_size == 4)
	panel.launch.pressed.emit()
	for tick in 30: await physics_frame
	assert(game.bots.size() == 3 and game.team_state.phase == "live")
	await capture("bot-hud")
	game.team_action("lobby")
	game.team_action("select_room",{"mode":"trial","map":0,"course":1})
	assert(game.bots.is_empty() and panel.course_pick.selected == 1)
	panel.launch.pressed.emit()
	assert(game.trial_index == 1)
	for tick in 5: await physics_frame
	await capture("trial-hud")
	tap(KEY_BACKSPACE)
	for tick in 2: await physics_frame
	assert(game.gate == 0 and game.trial_index == 1)
	tap(KEY_ESCAPE)
	await process_frame
	assert(panel.trial_card.visible and not panel.class_card.visible)
	panel.controls.pressed.emit()
	assert(game.settings.visible)
	game.settings.close()
	assert(panel.visible)
	game.go_home()
	assert(game.trial_index == -1 and game.rtc == null)
	if ui.mode != "create": ui.modes.create.pressed.emit()
	ui.launch.pressed.emit()
	game.team_action("select_room",{"mode":"ctf","map":0})
	panel.side_buttons[2].pressed.emit()
	for side in 2: panel.bot_rows[side].pressed.emit()
	var first: int = game.bots.keys()[0]
	panel.menus[first].get_popup().id_pressed.emit(20)
	assert(game.lobby_teams[first] == 1)
	panel.menus[first].get_popup().id_pressed.emit(20)
	assert(game.lobby_teams[first] == 0)
	panel.launch.pressed.emit()
	for i in 10: await physics_frame
	assert(game.spectating and game.team_view.follow_slot and not game.roster.has(1))
	var watched: int = game.team_view.follow_slot
	game.team_view.cycle = true
	for i in 4: await process_frame
	assert(game.team_view.follow_slot != watched)
	game.set_physics_process(false)
	# Require an early attack on a base even if defenders stop the first run.
	var reached_ramp := false
	for i in 120*60:
		game.host_tick([0.,0.,Vector2.ZERO,0])
		if i < 40*60 and not reached_ramp:
			for player in game.teams.players.values():
				if player.alive and player.body.position.distance_to(game.TeamMatch.BASES[1-player.team]) < 35:
					reached_ramp = true
		if game.teams.carriers.max() > 0: break
	assert(reached_ramp and game.teams.carriers.max() > 0)
	game.team_action("lobby")
	panel.side_buttons[1].pressed.emit()
	assert(not game.spectating and game.lobby_teams[1] == 1)
	game.go_home()
	ui.modes.solo.pressed.emit()
	ui.classes.Hacker.pressed.emit()
	ui.launch.pressed.emit()
	for i in 4: await process_frame
	ui.practice.launch.pressed.emit()
	game.team_action("ability")
	game.team_view.select_slot(2)
	game._physics_process(game.Pilot.DT)
	var held := InputEventKey.new()
	held.keycode = KEY_E
	held.pressed = true
	Input.parse_input_event(held)
	Input.flush_buffered_events()
	held = held.duplicate()
	held.pressed = false
	Input.parse_input_event(held)
	Input.flush_buffered_events()
	for i in 330: game._physics_process(game.Pilot.DT)
	assert(game.teams.players[1].smoke_cd > 0 and game.teams.combat.clouds.size() == 1)
	game.go_home()
	signaling.stop()
	print("HANGAR OK")
	quit()
