extends SceneTree

var failures := 0
var game

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func fly():
	await create_timer(.1).timeout
	await process_frame
	await physics_frame
	var lesson = game.tutorial
	check(lesson.flight_step == 0 and not game.menu,"starts in sprint")
	Input.action_press("forward")
	Input.action_press("sprint")
	for i in 60:
		game._physics_process(1./60)
		if lesson.flight_step == 1: break
	check(lesson.flight_step == 1 and "16 HP" in lesson.flight_hint(),"warn before boost")
	game.pending_boosts.append(game.pilot.REAR)
	game._physics_process(1./60)
	check(lesson.flight_step == 2 and game.pilot.hp == 84,"charged launch")
	Input.action_press("jump")
	for i in 30:
		game._physics_process(1./60)
		if lesson.flight_step == 3: break
	check(lesson.flight_step == 3 and game.pilot.deployed,"wings deployed")
	for key in ["jump","forward","sprint"]: Input.action_release(key)
	for i in 240:
		game._physics_process(1./60)
		if game.menu: break
	check(game.menu and lesson.flight_finish.visible and game.pilot.ground,"land and offer next steps")
	check(root.gui_get_focus_owner() == lesson.retry_flight,"retry focused")

func capture(page: String):
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+page+".png")

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.go_home()
	var ui = game.hangar
	await process_frame
	check(ui.modes.create.get_theme_stylebox("focus").border_color == game.panel.ICE,"shared focus color")
	ui.select_role("Hacker")
	check("5\u00a0s" in ui.loadout[1].text,"beacon units")
	ui.select_mode("solo")
	ui.deploy()
	var selected = ui.practice.rows[0].get_theme_stylebox("normal")
	check(selected.bg_color != ui.practice.launch.get_theme_stylebox("normal").bg_color and selected.border_width_left > selected.border_width_top,"selected row differs from main action")
	var guided = ui.practice.find_child("FirstFlight",false,false)
	check(guided != null and guided.is_visible_in_tree(),"Practice offers guided First Flight")
	if guided:
		guided.pressed.emit()
		await fly()
		game.go_home()
		await process_frame
	ui.select_mode("create")
	ui.home()
	await capture("hangar")
	var button = ui.choices.find_child("FirstFlight",false,false)
	check(button != null,"optional first flight shortcut")
	if button:
		check(not button.get_rect().intersects(ui.modes.solo.get_rect()) and not button.get_rect().intersects(ui.summary.get_rect()),"shortcut fits")
		button.pressed.emit()
		game.hud.queue_redraw()
		await physics_frame
		await capture("flight-guide")
		await fly()
		await capture("landed")
		var lesson = game.tutorial
		lesson.retry_flight.pressed.emit()
		await fly()
		lesson.continue_school.pressed.emit()
		check("4\u00a0m/\u2060s" in lesson.objective.text,"school units")
		await capture("school")
		check(lesson.stage.visible and lesson.drill == null and game.menu,"continue to school")
		await process_frame
		game.go_home()
		await process_frame
		button.pressed.emit()
		await fly()
		await process_frame
		game.tutorial.play_bots.pressed.emit()
		check(not game.tutorial and game.practice_mode == "bots" and game.teams.phase == "live" and not game.menu,"direct bot practice")
		await process_frame
		game.go_home()
		await process_frame
	await process_frame
	ui.modes.create.pressed.emit()
	await process_frame
	check(game.in_lobby,"activate selected lobby")
	game.go_home()
	ui.modes.join.pressed.emit()
	check(ui.code.visible and root.gui_get_focus_owner()==ui.code,"friend access")
	await process_frame
	game.queue_free()
	await create_timer(.3).timeout
	print("FIRST FLIGHT COMPLETE failures=",failures)
	quit(int(failures>0))
