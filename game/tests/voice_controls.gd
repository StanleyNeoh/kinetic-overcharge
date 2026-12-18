extends SceneTree
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	# Feed silent PCM locally, without a peer, listener or capture device.
	game.connected = true
	game.pilot_names = {1:"Local",7:"Echo",8:"Delta"}
	var chat = game.chat
	var raw := PackedByteArray()
	raw.resize(chat.FRAMES*2)
	chat.receive_voice(7,raw,false)
	check(chat.voice_until.has(7),"speaker playing before mute")
	chat.voice_gain = 0.
	check(chat.streams[7].volume_linear < .001,"existing speaker muted by voice volume")
	chat.receive_voice(8,raw,false)
	check(chat.streams[8].volume_linear < .001,"new speaker inherits voice volume")
	chat.voice_gain = .25
	check(is_equal_approx(chat.streams[7].volume_linear,.25),"speaker volume restored")
	var sheet = game.team_view.sheet
	check(sheet.has_method("voice_choices"),"roster offers playback controls")
	if sheet.has_method("voice_choices"):
		sheet.voice_choices()
		var menu: PopupMenu = sheet.voice_menu.get_popup()
		check(menu.get_item_count() == 3,"master plus two remote speakers")
		menu.id_pressed.emit(7)
		check(not chat.voice_until.has(7) and not chat.streams[7].playing,"mute stops queued audio")
		chat.receive_voice(7,raw,false)
		chat.receive_voice(8,raw,false)
		check(not chat.voice_until.has(7) and chat.voice_until.has(8),"independent speakers")
		menu.id_pressed.emit(0)
		chat.receive_voice(8,raw,false)
		check(chat.voice_until.is_empty(),"mute all")
		menu.id_pressed.emit(0)
		chat.open_voice(7,raw,false)
		check(not chat.voice_until.has(7),"master preserves individual mute")
		menu.id_pressed.emit(7)
		chat.receive_voice(7,raw,false)
		check(chat.voice_until.has(7),"explicit unmute")
		chat.held = true
		chat.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(not chat.held,"focus loss releases talk")
		game.spectating = true
		chat.receive_voice(8,raw,true)
		check(not chat.voice_until.has(8),"spectator cannot receive team audio")
	game.queue_free()
	await create_timer(.3).timeout
	print("VOICE COMPLETE failures=",failures)
	quit(1 if failures else 0)
