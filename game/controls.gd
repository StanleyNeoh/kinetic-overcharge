extends PanelContainer

signal closed

const FILE := "user://controls.cfg"
# Positive values are keyboard codes, negative values are mouse buttons.
const DEFAULTS := {
	"forward": KEY_W, "left": KEY_A, "back": KEY_S, "right": KEY_D,
	"jump": KEY_SPACE, "walk": KEY_CAPSLOCK, "slide": KEY_CTRL, "air_brake": KEY_CTRL,
	"wings": KEY_SHIFT, "wing_lock": KEY_ALT, "boost": KEY_V, "invert": KEY_B,
	"boost_alt": -MOUSE_BUTTON_XBUTTON1, "invert_alt": -MOUSE_BUTTON_XBUTTON2,
	"hold_invert": KEY_C, "rear_blast": KEY_Q, "forward_blast": KEY_E,
	"reset": KEY_R, "training": KEY_T, "field_of_view": KEY_F,
	"help": KEY_H, "tag": KEY_G, "swap": KEY_X, "menu": KEY_ESCAPE,
}
# Axis bindings use signed (axis + 1), buttons start at 100.
const PAD := {
	"forward":-2, "back":2, "left":-1, "right":1,
	"look_up":-4, "look_down":4, "look_left":-3, "look_right":3,
	"jump":100+JOY_BUTTON_A, "walk":100+JOY_BUTTON_LEFT_STICK,
	"slide":100+JOY_BUTTON_B, "air_brake":100+JOY_BUTTON_B,
	"wings":100+JOY_BUTTON_RIGHT_SHOULDER, "wing_lock":100+JOY_BUTTON_LEFT_SHOULDER,
	"rear_blast":6, "forward_blast":5,
	"reset":100+JOY_BUTTON_Y, "help":100+JOY_BUTTON_BACK,
	"menu":100+JOY_BUTTON_START, "ui_accept":100+JOY_BUTTON_A,
	"ui_cancel":100+JOY_BUTTON_B, "ui_up":100+JOY_BUTTON_DPAD_UP,
	"ui_down":100+JOY_BUTTON_DPAD_DOWN, "ui_left":100+JOY_BUTTON_DPAD_LEFT,
	"ui_right":100+JOY_BUTTON_DPAD_RIGHT,
}
var pad := PAD.duplicate()
var sensitivity := 360.0
var dead_zone := 0.2
var layout := DEFAULTS.duplicate()
var inverted := false
var draft: Dictionary
var listening := ""
var hint := Label.new()
var lock_option := CheckBox.new()
var labels := {}
var grid := GridContainer.new()
var pad_grid := GridContainer.new()
var switcher := Button.new()
var turn := Button.new()
var zone_button := Button.new()
var pad_labels := {}
var pad_draft: Dictionary
var turn_rate: int
var zone: int

func conflict(bindings: Dictionary, action: String, code: int) -> String:
	for other in bindings:
		if other == action or bindings[other] != code: continue
		if action in ["slide","air_brake"] and other in ["slide","air_brake"]: continue
		if action != "menu" and other != "menu" and action.begins_with("ui_") != other.begins_with("ui_"): continue
		return other
	return ""

func load_bindings(config: ConfigFile, device: String, standard: Dictionary) -> Dictionary:
	var loaded := {}
	for action in standard:
		var code = config.get_value(device, action, standard[action])
		if not code is int: return standard.duplicate()
		if device == "pad":
			if not ((-6 <= code and code <= 6 and code != 0) or (100 <= code and code < 100 + JOY_BUTTON_MAX)):
				return standard.duplicate()
		elif code <= 0:
			if code not in [-1,-2,-3,-8,-9]: return standard.duplicate()
		elif code >= KEY_UNKNOWN or OS.get_keycode_string(code).is_empty():
			return standard.duplicate()
		if not conflict(loaded, action, code).is_empty(): return standard.duplicate()
		loaded[action] = code
	return loaded

func _ready():
	hide()
	var config := ConfigFile.new()
	if config.load(FILE) == OK:
		pad = load_bindings(config, "pad", PAD)
		layout = load_bindings(config, "keys", DEFAULTS)
		var rate = config.get_value("options","turn",360)
		var percent = config.get_value("options","zone",20)
		var invert = config.get_value("options","inverted",false)
		if rate is int and rate in range(90,721,90): sensitivity = rate
		if percent is int and percent in range(5,51,5): dead_zone = percent / 100.0
		if invert is bool: inverted = invert
	apply_layout()
	Input.joy_connection_changed.connect(connection_changed)
	var box := VBoxContainer.new()
	add_child(box)
	switcher.text = "Gamepad"
	switcher.pressed.connect(toggle_pad)
	box.add_child(switcher)
	box.add_child(pad_grid)
	pad_grid.hide()
	pad_grid.columns = 4
	for action in PAD:
		add_button(pad_grid, action.capitalize(), listen.bind(action))
		var value := Label.new()
		value.custom_minimum_size.x = 160
		pad_grid.add_child(value)
		pad_labels[action] = value
	pad_grid.add_child(turn)
	pad_grid.add_child(zone_button)
	turn.pressed.connect(cycle_turn)
	zone_button.pressed.connect(cycle_zone)
	grid.columns = 4
	box.add_child(grid)
	for action in DEFAULTS:
		add_button(grid, action.capitalize(), listen.bind(action))
		var value := Label.new()
		value.custom_minimum_size.x = 160
		value.clip_text = true
		grid.add_child(value)
		labels[action] = value
	lock_option.text = "Invert wing lock (hold to release)"
	box.add_child(lock_option)
	box.add_child(hint)
	var row := HBoxContainer.new()
	box.add_child(row)
	add_button(row, "Save", save)
	add_button(row, "Defaults", defaults)
	add_button(row, "Cancel", close)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)

func add_button(parent: Control, title: String, callback: Callable):
	var button := Button.new()
	button.text = title
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)

func connection_changed(_device: int, connected: bool):
	if not connected:
		for action in pad:
			Input.action_release(action)

func apply_layout():
	for action in pad:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				InputMap.action_erase_event(action,event)
	for action in layout:
		if not InputMap.has_action(action): InputMap.add_action(action)
		InputMap.action_erase_events(action)
		if layout[action] > 0:
			var key := InputEventKey.new()
			key.keycode = layout[action]
			InputMap.action_add_event(action, key)
		else:
			var mouse := InputEventMouseButton.new()
			mouse.button_index = -layout[action]
			InputMap.action_add_event(action, mouse)
	for action in pad:
		var code: int = pad[action]
		InputMap.action_set_deadzone(action, dead_zone)
		if code >= 100:
			var button := InputEventJoypadButton.new()
			button.button_index = code - 100
			InputMap.action_add_event(action, button)
		else:
			var motion := InputEventJoypadMotion.new()
			motion.axis = absi(code)-1
			motion.axis_value = signi(code)
			InputMap.action_add_event(action, motion)


func describe(code: int) -> String:
	if code > 0: return OS.get_keycode_string(code)
	if code == -MOUSE_BUTTON_XBUTTON1: return "Mouse 4"
	if code == -MOUSE_BUTTON_XBUTTON2: return "Mouse 5"
	return "Mouse %d" % -code

func open():
	pad_draft = pad.duplicate()
	turn_rate = int(sensitivity)
	zone = roundi(dead_zone * 100)
	grid.show()
	pad_grid.hide()
	switcher.text = "Gamepad"
	draft = layout.duplicate()
	lock_option.button_pressed = inverted
	refresh()
	show()
	switcher.grab_focus()

func refresh():
	if pad_grid.visible:
		for action in pad_draft:
			pad_labels[action].text = describe_pad(pad_draft[action])
		turn.text = "Turn %d°/s" % turn_rate
		zone_button.text = "Dead zone %d%%" % zone
		hint.text = "Select an action and press a button or move a stick."
		return
	for action in draft:
		labels[action].text = describe(draft[action])
	hint.text = "Select an action, then press a key or mouse button. Esc cancels."

func listen(action: String):
	listening = action
	if pad_grid.visible:
		hint.text = "Move a stick or press a button for " + action.capitalize()
		return
	hint.text = "Press a key or mouse button for " + action.capitalize() + " (Esc cancels)"

func _input(event: InputEvent):
	if not visible or listening.is_empty(): return
	get_viewport().set_input_as_handled()
	if pad_grid.visible:
		capture_pad(event)
		return
	if event.is_action_pressed("ui_cancel"):
		listening = ""
		refresh()
		return
	if not event.is_pressed() or event.is_echo(): return
	var code: int
	if event is InputEventKey:
		code = event.keycode
	elif event is InputEventMouseButton:
		if event.button_index in [4,5,6,7]: return
		code = -event.button_index
	else: return
	var action := listening
	listening = ""
	refresh()
	if code == KEY_ESCAPE or code == 0: return
	var other := conflict(draft, action, code)
	if not other.is_empty():
		hint.text = describe(code) + " already controls " + other.capitalize()
		return
	draft[action] = code
	refresh()

func defaults():
	pad_draft = PAD.duplicate()
	turn_rate = 360
	zone = 20
	draft = DEFAULTS.duplicate()
	lock_option.button_pressed = false
	refresh()

func save():
	var config := ConfigFile.new()
	for action in draft:
		config.set_value("keys", action, draft[action])
	config.set_value("options", "inverted", lock_option.button_pressed)
	for action in pad_draft:
		config.set_value("pad", action, pad_draft[action])
	config.set_value("options","turn",turn_rate)
	config.set_value("options","zone",zone)
	if config.save(FILE) != OK:
		hint.text = "Could not save controls"
		return
	layout = draft
	pad = pad_draft
	sensitivity = turn_rate
	dead_zone = zone / 100.0
	inverted = lock_option.button_pressed
	apply_layout()
	close()

func close():
	listening = ""
	hide()
	closed.emit()

func help_keys() -> Array:
	var rows := []
	for group in ["forward left back right", "jump walk", "wings wing_lock", "slide air_brake",
			"boost boost_alt", "invert invert_alt", "hold_invert", "rear_blast forward_blast",
			"reset training", "tag swap", "field_of_view help menu"]:
		var names := PackedStringArray()
		for action in group.split(" "):
			names.append(describe(layout[action]))
		rows.append(" / ".join(names))
	return rows

func toggle_pad():
	grid.visible = not grid.visible
	pad_grid.visible = not grid.visible
	switcher.text = "Keyboard and mouse" if pad_grid.visible else "Gamepad"
	refresh()

func cycle_turn():
	turn_rate = 90 if turn_rate >= 720 else turn_rate + 90
	refresh()

func cycle_zone():
	zone = 5 if zone >= 50 else zone + 5
	refresh()

func describe_pad(code: int) -> String:
	if code < 100:
		var axis := ["Left X","Left Y","Right X","Right Y","LT","RT"]
		return axis[absi(code)-1] + (" +" if code > 0 else " -")
	var names := ["A","B","X","Y","Back","Guide","Start","L3","R3","LB","RB",
		"D-pad up","D-pad down","D-pad left","D-pad right"]
	return names[code-100] if code-100 < names.size() else "Button %d" % (code-100)

func capture_pad(event: InputEvent):
	var code := 0
	if event is InputEventJoypadButton and event.pressed:
		code = 100 + event.button_index
	elif event is InputEventJoypadMotion and event.axis < 6 and absf(event.axis_value) > 0.7:
		code = (event.axis + 1) * signi(event.axis_value)
	elif event.is_action_pressed("ui_cancel"):
		listening = ""
		refresh()
		return
	else: return
	var action := listening
	listening = ""
	refresh()
	var other := conflict(pad_draft, action, code)
	if not other.is_empty():
		hint.text = describe_pad(code) + " already controls " + other.capitalize()
		return
	pad_draft[action] = code
	refresh()
