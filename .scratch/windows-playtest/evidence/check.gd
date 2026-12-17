extends SceneTree
func shot(id):
	for i in 5: await process_frame
	print(id," focus ",root.gui_get_focus_owner())
	for c in root.find_children("*","Control",true,false):
		if not c.is_visible_in_tree() or not (c is Label or c is Button): continue
		if c.text.is_empty(): continue
		var r = c.get_global_rect()
		if not Rect2(0,0,1280,720).encloses(r): print("outside ",c.text," ",r)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		img.save_png("res://../build/qa-dec/"+id+".png")
func tap(k):
	for v in [true,false]:
		var e=InputEventKey.new()
		e.keycode=k
		e.pressed=v
		Input.parse_input_event(e)
		Input.flush_buffered_events()
func _initialize():
	await process_frame
	var g=load("res://main.tscn").instantiate()
	root.add_child(g); g.go_home()
	var u=g.hangar
	await shot("home")
	u.classes.Operator.pressed.emit()
	u.modes.join.pressed.emit()
	u.launch.pressed.emit()
	await shot("invalid")
	u.controls()
	await shot("controls")
	tap(KEY_ESCAPE)
	u.modes.solo.pressed.emit()
	u.launch.pressed.emit()
	await shot("brief")
	u.enter.pressed.emit()
	await shot("solo")
	tap(KEY_TAB)
	await shot("tab")
	if g.team_view.open: tap(KEY_TAB)
	if not g.menu: tap(KEY_ESCAPE)
	await shot("pause")
	g.go_home()
	u.modes.create.pressed.emit()
	u.launch.pressed.emit()
	await shot("lobby")
	for t in [0,0,0,1,1,1,1]: g.panel.bot_rows[t].pressed.emit()
	await shot("full")
	g.panel.launch.pressed.emit()
	await shot("match")
	g.go_home()
	u.modes.create.pressed.emit()
	u.launch.pressed.emit()
	g.team_action("select_room",{"mode":"trial","map":0})
	await shot("trialmenu")
	g.panel.launch.pressed.emit()
	await shot("trial")
	g.queue_free()
	await create_timer(.5).timeout
	print("QA DONE")
	quit()
