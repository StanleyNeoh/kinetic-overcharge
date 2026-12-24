extends SceneTree

# Exercise microphone activation without opening an audio device.
var failures := 0
var checks := 0

func check(ok: bool, reason: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",reason)

func key(chat, code: Key, down: bool, command := false):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	event.meta_pressed = command
	chat.handle(event)

func _initialize():
	await physics_frame
	var defaults := ConfigFile.new()
	check(defaults.load("res://project.godot") == OK,"read platform defaults")
	check(defaults.get_value("audio","driver/enable_input.macos",defaults.get_value("audio","driver/enable_input")) == false,
		"Mac starts without initializing the input driver")
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var chat = game.chat
	var startup: bool = ProjectSettings.get_setting_with_override("audio/driver/enable_input")
	check(chat.mic_enabled == startup,"chat follows the startup input driver")
	check(game.settings.choices.has("microphone") == OS.has_feature("macos"),"Mac-only microphone choice")
	if OS.has_feature("macos"):
		check(game.settings.choices.microphone.selected == int(startup),"show the current microphone setting")
		check(ProjectSettings.get_setting_with_override("application/config/project_settings_override") == "user://voice-input.cfg",
			"Mac reads the voice preference at startup")
	game.begin_host()
	game.teams.active = true
	game.team_state = game.teams.state_for(1)
	chat.mic_enabled = false
	for code in [KEY_V,KEY_B]:
		key(chat,code,true)
		check(not chat.held and not chat.can_use_mic(),"disabled microphone ignores voice keys")
		key(chat,code,false)
	key(chat,KEY_C,true)
	check(chat.radio.visible,"radio still works with microphone off")
	key(chat,KEY_C,false)
	key(chat,KEY_C,true)
	key(chat,KEY_C,false)
	var packet := PackedByteArray()
	packet.resize(chat.FRAMES*2)
	chat.receive_voice(1,packet,false)
	check(chat.streams.has(1),"incoming voice still works with microphone off")
	chat.mic_enabled = true
	for code in [KEY_V,KEY_B]:
		key(chat,code,true,true)
		check(not chat.held,"Command shortcuts cannot arm voice while connected")
		key(chat,code,false,true)
		key(chat,code,true)
		check(chat.held and chat.team_voice == (code == KEY_V),"plain talk key selects the right channel")
		key(chat,code,false)
		check(not chat.held,"releasing the talk key clears voice")
	key(chat,KEY_V,true)
	chat.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not chat.held,"focus loss clears voice")
	key(chat,KEY_V,false)
	if DisplayServer.get_name() == "headless":
		for i in 2:
			game.settings.toggle_fullscreen()
			check(not chat.held and chat.mic.stream == null,"fullscreen leaves the microphone alone")
	key(chat,KEY_B,true)
	check(chat.held,"voice is held before entering a lobby")
	game.publish_lobby()
	check(game.in_lobby and not chat.held and not chat.transmitting,"lobby clears held voice")
	for code in [KEY_V,KEY_B]:
		key(chat,code,true)
		check(not chat.held and chat.capture_bus.is_empty(),"voice cannot start in a lobby")
		key(chat,code,false)
	check(not chat.mic.playing and chat.mic.stream == null,"no microphone stream on join")
	game.queue_free()
	await process_frame
	print("MICROPHONE ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
