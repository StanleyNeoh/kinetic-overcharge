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
	assert(root.gui_get_focus_owner() == ui.modes.solo)
	await capture("home")
	ui.modes.join.pressed.emit()
	var fields := root.find_children("*","LineEdit",true,false).filter(func(field): return field.is_visible_in_tree())
	assert(fields == [ui.code] and root.gui_get_focus_owner() == ui.code)
	await process_frame
	await capture("join")
	ui.code.text = "wrong"
	ui.launch.pressed.emit()
	assert(ui.choices.visible and "8" in ui.summary.text)
	ui.modes.solo.pressed.emit()
	ui.modes.solo.grab_focus()
	tap(KEY_DOWN)
	tap(KEY_ENTER)
	assert(ui.mode == "bots")
	ui.controls()
	assert(game.bindings.visible)
	tap(KEY_ESCAPE)
	assert(ui.choices.visible and not game.bindings.visible)
	ui.classes.Operator.pressed.emit()
	ui.slots[1].pressed.emit()
	ui.tools[1].pressed.emit()
	ui.classes.Rogue.pressed.emit()
	ui.slots[2].pressed.emit()
	ui.tools[0].pressed.emit()
	ui.modes.lts.pressed.emit()
	await capture("rogue")
	ui.classes.Operator.pressed.emit()
	game.inventory.restore(false)
	assert(game.inventory.role == "Operator" and game.inventory.slots.Rogue == 3)
	ui.modifier.pressed.emit()
	signaling.set_process(false)
	ui.launch.pressed.emit()
	for tick in 5: await process_frame
	assert(ui.enter.disabled and not ui.copy_code.is_visible_in_tree())
	tap(KEY_ESCAPE)
	assert(ui.choices.visible and game.rtc == null)
	signaling.set_process(true)
	ui.launch.pressed.emit()
	for tick in 180:
		await process_frame
		if not ui.enter.disabled: break
	assert(ui.copy_code.is_visible_in_tree() and game.room.length() == 8)
	assert(game.room in ui.room_label.text and game.modifier_id == 1)
	for tick in 6: await physics_frame
	assert(game.connected and game.teams.active and game.teams.settings.mode == "lts")
	assert(game.team_state.players[1].role == "Operator")
	assert(game.team_state.me.slot == 1 and game.bindings.grapple)
	await capture("brief")
	ui.enter.pressed.emit()
	assert(not game.menu and not ui.visible)
	tap(KEY_ESCAPE)
	await process_frame
	assert(game.panel.teams.is_visible_in_tree() and not game.panel.restart.is_visible_in_tree())
	assert(game.panel.share.is_visible_in_tree() and game.room in game.panel.share.text)
	await capture("team-menu")
	game.panel.classes.Hacker.pressed.emit()
	for tick in 4: await physics_frame
	assert(game.team_state.players[1].role == "Hacker")
	game.panel.classes.Operator.pressed.emit()
	for tick in 4: await physics_frame
	assert(game.team_state.players[1].role == "Operator")
	tap(KEY_ESCAPE)
	var guest = session()
	var join = guest.hangar
	join.modes.join.pressed.emit()
	join.classes.Rogue.pressed.emit()
	join.slots[1].pressed.emit()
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
		if guest.team_state.get("me",{}).get("slot") == 1: break
	assert(guest.connected and not join.enter.disabled and guest.modifier_id == 1)
	assert(not join.copy_code.is_visible_in_tree())
	assert(guest.team_state.players[guest.multiplayer.get_unique_id()].role == "Rogue")
	assert(guest.team_state.me.slot == 1 and not guest.bindings.grapple)
	game.team_action("start")
	for tick in 25: await physics_frame
	assert(game.team_state.phase == "live" and game.team_state.me.slot == 1)
	assert(guest.team_state.phase == "live" and guest.team_state.me.slot == 1)
	join.enter.pressed.emit()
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
	for id in ["pursuit","sandbox","elimination"]:
		ui.modes[id].pressed.emit()
		ui.launch.pressed.emit()
		for tick in 180:
			await process_frame
			if not ui.enter.disabled: break
		assert(game.connected and not ui.enter.disabled)
		if id == "pursuit": assert(game.tag and not game.teams.active)
		else: assert(game.teams.active and (id == "sandbox" or game.teams.settings.mode == id))
		if id == "sandbox":
			game.rtc.broker = preload("res://peer_signaling.gd").new()
			game.rtc.broker.close(false)
			game.rtc.progress.emit(game.rtc.OFFLINE_NOTICE)
			assert("offline" in ui.briefing_note.text and not ui.copy_code.visible and not ui.room_label.visible)
			ui.enter.pressed.emit()
			game.show_menu(true)
			assert(not game.panel.share.visible and "offline" in game.panel.status.text)
			game.copy_room_code()
			assert("offline" in game.message)
			game.notice = 0
			game.panel.refresh()
			assert("offline" in game.panel.status.text)
			game.go_home()
			continue
		if id == "elimination":
			ui.enter.pressed.emit()
			game.show_menu(true)
			assert(game.panel.share.visible)
			game.rtc.broker = preload("res://peer_signaling.gd").new()
			game.rtc.broker.close(false)
			game.rtc.progress.emit(game.rtc.OFFLINE_NOTICE)
			assert(not game.panel.share.visible and "offline" in game.panel.status.text)
			game.go_home()
			continue
		ui.cancel()
	ui.modes.solo.pressed.emit()
	ui.launch.pressed.emit()
	for tick in 4: await process_frame
	await capture("solo-brief")
	ui.enter.pressed.emit()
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
	tap(KEY_RIGHT)
	assert(root.gui_get_focus_owner() == panel.classes.Hacker)
	tap(KEY_RIGHT)
	tap(KEY_RIGHT)
	tap(KEY_ENTER)
	assert(game.active_role == "Rogue" and game.equipped_slot == 3 and not game.bindings.grapple)
	assert("Rogue" in panel.class_status.text)
	assert(game.pilot.safe)
	panel.damage.pressed.emit()
	assert(not game.pilot.safe)
	await capture("changed")
	panel.restart.pressed.emit()
	assert(not game.menu and not game.running and not game.pilot.safe)
	game.go_home()
	ui.modes.bots.pressed.emit()
	ui.launch.pressed.emit()
	for tick in 4: await process_frame
	await capture("bot-brief")
	ui.enter.pressed.emit()
	assert(game.practice_mode == "bots" and game.solo and not game.connected)
	for tick in 30: await physics_frame
	await capture("bot-hud")
	tap(KEY_ESCAPE)
	await process_frame
	assert(panel.restart.text == "Rematch" and not panel.damage.visible)
	assert(not panel.teams.visible and not panel.share.visible)
	await capture("bot-menu")
	panel.restart.pressed.emit()
	assert(game.practice_mode == "bots" and not game.menu)
	game.go_home()
	ui.modes.trial.pressed.emit()
	tap(KEY_DOWN)
	tap(KEY_ENTER)
	assert(ui.course == 1)
	await capture("courses")
	ui.launch.pressed.emit()
	for tick in 4: await process_frame
	await capture("trial-brief")
	ui.enter.pressed.emit()
	assert(game.trial_index == 1 and game.solo and not game.connected)
	for tick in 5: await physics_frame
	await capture("trial-hud")
	game.gate = 1
	game.running = true
	tap(KEY_BACKSPACE)
	for tick in 2: await physics_frame
	assert(game.gate == 0 and not game.running and game.trial_index == 1)
	tap(KEY_ESCAPE)
	await process_frame
	assert(panel.trial_card.visible and not panel.class_card.visible)
	assert(not panel.share.visible and panel.restart.text == "Restart trial")
	await capture("trial-menu")
	panel.restart.pressed.emit()
	assert(game.trial_index == 1 and not game.menu and not game.running)
	game.go_home()
	assert(game.trial_index == -1 and ui.course == 1)
	ui.modes.elimination.pressed.emit()
	ui.launch.pressed.emit()
	tap(KEY_ESCAPE)
	for tick in 4: await process_frame
	assert(ui.choices.visible and not game.connected and game.rtc == null)
	signaling.stop()
	print("HANGAR OK")
	quit()
