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

func check_display(settings):
	# An off-tree window lets headless runs exercise the display changes on any host.
	var window := Window.new()
	var screen := Rect2i(1920,120,2560,1440)
	var original := Rect2i(2100,240,1280,720)
	window.size = original.size
	window.position = original.position
	settings.set_display(window,true,screen,2)
	check(window.borderless and window.mode == Window.MODE_MAXIMIZED,"Mac with two displays uses borderless maximization")
	check(window.size != screen.size,"do not force the screen-sized frame that Godot hides on focus loss")
	check(settings.is_fullscreen(window,true),"F11 recognizes a maximized borderless window")
	# Simulate the desktop bounds macOS supplies when the window is maximized.
	window.position = screen.position + Vector2i(0,48)
	window.size = screen.size - Vector2i(0,160)
	settings.set_display(window,true,screen,2)
	settings.set_display(window,false,screen,2)
	check(window.mode == Window.MODE_WINDOWED and not window.borderless and Rect2i(window.position,window.size) == original,
		"restore the window on the second display")
	settings.set_display(window,true,screen)
	check(window.mode == Window.MODE_WINDOWED and window.borderless,"Mac avoids native fullscreen")
	check(Rect2i(window.position,window.size) == screen,"borderless fills the current display")
	check(settings.is_fullscreen(window,true),"F11 recognizes borderless fullscreen")
	settings.set_display(window,true,screen)
	settings.set_display(window,false,screen)
	check(not window.borderless and Rect2i(window.position,window.size) == original,"restore the original Mac window after reapplying fullscreen")
	settings.set_display(window,true,Rect2i(),2)
	check(window.mode == Window.MODE_FULLSCREEN,"other platforms still use native fullscreen")
	check(settings.is_fullscreen(window,true),"F11 recognizes native fullscreen from the Mac window button")
	settings.set_display(window,false)
	check(window.mode == Window.MODE_WINDOWED,"leave native fullscreen")
	window.free()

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
	check_display(game.settings)
	check(not chat.mic_enabled and chat.mic.stream == null,"display changes leave microphone input off")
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
