extends SceneTree
var failures := 0
var checks := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func key(dialog: Window, code: Key):
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		dialog.push_input(event)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var view = game.team_view
	view.options.fov = 88
	view.toggle_fov()
	game.settings.choices.fov.item_selected.emit(30)
	check(not view.preview and game.camera.fov == 90,"FOV adjustment commits over preview")
	game.create_lobby()
	game.add_bot(1)
	game.teams.action(1,"settings",{"duration":90,"respawns":2,"abilities":false})
	game.publish_lobby()
	game.panel.launch.pressed.emit()
	var custom: Dictionary = game.teams.settings.duplicate()
	game.teams.players[1].kills = 3
	var menu = game.panel
	game.show_menu(true)
	# Exercise online host UI without binding a public or loopback socket.
	game.local_room = false
	menu.lobby_button.pressed.emit()
	check(not game.in_lobby and menu.visible,"no lobby return before confirmation")
	var dialog: ConfirmationDialog = menu.exit_dialog
	await process_frame
	check(dialog.visible and dialog.get_cancel_button().has_focus(),"cancel initially focused")
	check("everyone" in dialog.dialog_text,"explain group impact")
	check("scores" in dialog.dialog_text and "time limit" in dialog.dialog_text,"explain score and time limit resets")
	key(dialog,KEY_ESCAPE)
	await process_frame
	await process_frame
	check(not dialog.visible and menu.lobby_button.has_focus(),"restore lobby opener")
	check(not game.in_lobby and game.roster.size() == 2,"cancel retains match")
	menu.lobby_button.pressed.emit()
	key(dialog,KEY_ENTER)
	await process_frame
	check(not game.in_lobby and not dialog.visible,"Enter defaults to cancel")
	game.show_menu(false)
	game.teams.timer = 1
	game.teams.pool = [1,0]
	game.teams.before_tick()
	game.teams.after_tick()
	game.apply_team_state(game.view_for(1))
	view.toggle()
	view.sheet.return_lobby.pressed.emit()
	await process_frame
	check(not game.in_lobby and dialog.visible,"results lobby action protected")
	dialog.get_cancel_button().pressed.emit()
	await process_frame
	check(view.sheet.return_lobby.has_focus(),"results opener restored")
	view.sheet.return_lobby.pressed.emit()
	dialog.get_ok_button().pressed.emit()
	check(game.in_lobby and game.roster.size() == 2,"confirmed lobby return preserves roster")
	check(game.teams.settings == custom and game.teams.players[1].kills == 0,"lobby keeps custom rules and clears scores")
	game.team_action("select_room",{"mode":"ctf","map":0})
	game.team_action("launch_room")
	check(game.teams.settings.duration == 180 and game.teams.settings.respawns == 2 and not game.teams.settings.abilities,"mode switch resets time limit and keeps custom rules")
	game.team_action("lobby")
	menu.home_button.pressed.emit()
	await process_frame
	check(dialog.visible and dialog.get_cancel_button().has_focus() and game.connected,"room remains until confirm")
	check("disconnect" in dialog.dialog_text,"warn before disconnect")
	dialog.get_cancel_button().pressed.emit()
	await process_frame
	check(menu.home_button.has_focus() and game.connected,"cancel restores Quit focus")
	menu.home_button.pressed.emit()
	dialog.get_ok_button().pressed.emit()
	check(not game.connected and game.hangar.visible,"host exits after confirmation")
	game.create_lobby()
	game.local_room = false
	menu.home_button.pressed.emit()
	game.go_home()
	await process_frame
	await process_frame
	check(not dialog.visible,"stale prompt closes on room loss")
	game.create_lobby()
	menu.home_button.pressed.emit()
	check(not game.connected and not dialog.visible,"local exit remains direct")
	game.queue_free()
	await process_frame
	print("HOST EXIT COMPLETE %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
