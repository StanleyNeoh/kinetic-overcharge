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
var layout := DEFAULTS.duplicate()
var inverted := false
var draft: Dictionary
var listening := ""
var hint := Label.new()
var lock_option := CheckBox.new()
var labels := {}

func _ready():
	hide()
	var config := ConfigFile.new()
	if config.load(FILE) == OK:
		for action in DEFAULTS:
			layout[action] = config.get_value("keys", action, DEFAULTS[action])
		inverted = config.get_value("options", "inverted", false)
	apply_layout()
	var box := VBoxContainer.new()
	add_child(box)
	var grid := GridContainer.new()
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

func apply_layout():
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

func describe(code: int) -> String:
	if code > 0: return OS.get_keycode_string(code)
	if code == -MOUSE_BUTTON_XBUTTON1: return "Mouse 4"
	if code == -MOUSE_BUTTON_XBUTTON2: return "Mouse 5"
	return "Mouse %d" % -code

func open():
	draft = layout.duplicate()
	lock_option.button_pressed = inverted
	refresh()
	show()

func refresh():
	for action in draft:
		labels[action].text = describe(draft[action])
	hint.text = "Select an action, then press a key or mouse button. Esc cancels."

func listen(action: String):
	listening = action
	hint.text = "Press a key or mouse button for " + action.capitalize() + " (Esc cancels)"

func _input(event: InputEvent):
	if not visible or listening.is_empty(): return
	get_viewport().set_input_as_handled()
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
	for other in draft:
		if other == action or draft[other] != code: continue
		if action in ["slide","air_brake"] and other in ["slide","air_brake"]: continue
		hint.text = describe(code) + " already controls " + other.capitalize()
		return
	draft[action] = code
	refresh()

func defaults():
	draft = DEFAULTS.duplicate()
	lock_option.button_pressed = false
	refresh()

func save():
	var config := ConfigFile.new()
	for action in draft:
		config.set_value("keys", action, draft[action])
	config.set_value("options", "inverted", lock_option.button_pressed)
	if config.save(FILE) != OK:
		hint.text = "Could not save controls"
		return
	layout = draft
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
