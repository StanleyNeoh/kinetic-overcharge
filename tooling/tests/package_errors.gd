extends SceneTree

# Exercise recovery UI with fixed messages. No connection or signaling needed.
const ERRORS := [
	"Connection failed", "Host disconnected", "Signaling port 9080 unavailable",
	"Join timed out", "Incorrect room code", "Incompatible game version",
	"Invalid pilot identity", "Time trial in progress", "Room full", "Slot in use",
	"Match in progress", "Room service unavailable. Try again.",
	"Room code taken. Create a new room.", "Room not found. Check the code.",
	"WebRTC extension unavailable", "WebRTC client unavailable", "Cannot start WebRTC",
	"Enter the 8-character room code", "Invalid KO_ICE_SERVERS", "Invalid signaling URL",
	"Invalid signaling reply", "Signaling server unavailable", "Signaling send failed",
	"Unexpected WebRTC pairing", "Room unavailable", "Unknown signaling reply",
	"WebRTC timed out. Check server and ICE.", "Exchange failed. Try a new invite.",
	"Connection timed out. Check the room code and network.",
	"No direct link or relay. Try another network or configure TURN."
]
var failures := 0
var cases := 0

func verify(home, message: String, target: Control):
	await process_frame
	await process_frame
	var label: Label = home.summary
	var bounds := label.get_global_rect()
	# Autowrap leaves extra empty space when text shrinks. Test the
	# actual line block and verify the field still receives clicks below.
	bounds.size.y = label.get_minimum_size().y
	var next: Control = home.code if home.code.visible else home.launch
	cases += 1
	if not label.is_visible_in_tree() or label.text != message or not target.has_focus() or not target.is_visible_in_tree() or bounds.end.y > next.global_position.y or not root.get_visible_rect().encloses(bounds) or label.get_visible_line_count() < label.get_line_count():
		failures += 1
		printerr("FAIL ",home.mode," ",message," lines=",label.get_line_count()," visible=",label.get_visible_line_count()," bounds=",bounds," focus=",target.has_focus())

func _initialize():
	await physics_frame
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.go_home()
	var home = game.hangar
	home.select_mode("join")
	home.code.text = "BAD"
	home.deploy()
	await verify(home,"!   Use 8 letters or numbers.",home.code)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://error-invalid-%d.png"%root.size.x)
	home.launch.grab_focus()
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = home.code.global_position+Vector2(20,6)
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)
	await process_frame
	if not home.code.has_focus():
		failures += 1
		printerr("FAIL click at top of code field")
	for mode in ["join","create"]:
		home.select_mode(mode)
		home.code.text = ""
		for reason in ERRORS:
			home.choices.hide()
			home.brief.show()
			game.return_to_menu(reason)
			await verify(home,reason,home.code if mode == "join" else home.launch)
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://error-%s-%d.png"%[mode,root.size.x])
	game.queue_free()
	await create_timer(.3).timeout
	print("ROOM ERRORS cases=",cases," failures=",failures)
	quit(1 if failures else 0)
