extends PanelContainer

signal closed

const FILE := "user://controls.cfg"
# Positive values are keyboard codes, negative values are mouse buttons.
const DEFAULTS := {
	"forward": KEY_W, "left": KEY_A, "back": KEY_S, "right": KEY_D,
	"jump": KEY_SPACE, "crouch": KEY_CTRL,
	"sprint": KEY_SHIFT, "boost": KEY_Q,
	"ability": KEY_E, "reload": KEY_R,
	"reset": KEY_BACKSPACE, "training": KEY_T, "field_of_view": KEY_F9,
	"help": KEY_H, "tag": KEY_G, "swap": KEY_X, "menu": KEY_ESCAPE,
	"fire": -MOUSE_BUTTON_LEFT, "aim": -MOUSE_BUTTON_RIGHT,
	"slot_1": KEY_1, "slot_2": KEY_2, "slot_3": KEY_3,
	"practice": KEY_P, "push_to_talk": KEY_V, "match_voice": KEY_B, "fullscreen": KEY_F11, "team_chat": KEY_Y, "match_chat": KEY_ENTER,
}
const TITLES := {
	"push_to_talk":"Team voice", "match_voice":"Match voice", "fullscreen":"Fullscreen",
	"jump":"Jump / hold wings",
	"back":"Back / glide brake", "aim":"Zoom",
	"ability":"Ability / melee", "reset":"Reset course", "slot_3":"Movement tool",
	"field_of_view":"Toggle FOV", "practice":"Practice hit",
}
# Axis bindings use signed (axis + 1), buttons start at 100.
const PAD := {
	"forward":-2, "back":2, "left":-1, "right":1,
	"look_up":-4, "look_down":4, "look_left":-3, "look_right":3,
	"jump":100+JOY_BUTTON_A, "crouch":100+JOY_BUTTON_LEFT_STICK,
	"air_brake":100+JOY_BUTTON_B,
	"sprint":100+JOY_BUTTON_RIGHT_SHOULDER,
	"rear_blast":6, "forward_blast":5,
	"reset":100+JOY_BUTTON_Y, "help":100+JOY_BUTTON_BACK,
	"menu":100+JOY_BUTTON_START, "ui_accept":100+JOY_BUTTON_A,
	"ui_cancel":100+JOY_BUTTON_B, "ui_up":100+JOY_BUTTON_DPAD_UP,
	"ui_down":100+JOY_BUTTON_DPAD_DOWN, "ui_left":100+JOY_BUTTON_DPAD_LEFT,
	"ui_right":100+JOY_BUTTON_DPAD_RIGHT,
	"fire":100+JOY_BUTTON_X, "aim":100+JOY_BUTTON_RIGHT_STICK,
	"slot_1":100+JOY_BUTTON_DPAD_LEFT, "slot_2":100+JOY_BUTTON_DPAD_UP,
	"slot_3":100+JOY_BUTTON_DPAD_RIGHT, "ability":100+JOY_BUTTON_DPAD_DOWN,
	# Last so an older profile with LB already assigned keeps that assignment.
	"roster":100+JOY_BUTTON_LEFT_SHOULDER,
}
var pad := PAD.duplicate()
var sensitivity := 360.0
var dead_zone := 0.2
var layout := DEFAULTS.duplicate()
var using_pad := false
var left_ctrl := false
var mouse_speed := 100
var invert_mouse := false
var speed_draft := 100
var speed_option := Button.new()
var speed_slider := HSlider.new()
var invert_option := CheckBox.new()
var toggle_aim := true
var aim_option := CheckBox.new()
var draft: Dictionary
var listening := ""
var hint := Label.new()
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
		if action != "menu" and other != "menu" and action.begins_with("ui_") != other.begins_with("ui_"): continue
		return other
	return ""

func valid_binding(code: int) -> bool:
	if code <= 0: return code in [-1,-2,-3,-8,-9]
	return code < KEY_UNKNOWN and not OS.get_keycode_string(code).is_empty()

func load_bindings(config: ConfigFile, device: String, standard: Dictionary) -> Dictionary:
	var loaded := {}
	for action in standard:
		var code = config.get_value(device, action, standard[action])
		if not code is int: return standard.duplicate()
		if device == "pad":
			if not ((-6 <= code and code <= 6 and code != 0) or (100 <= code and code < 100 + JOY_BUTTON_MAX)):
				return standard.duplicate()
		elif not valid_binding(code):
			return standard.duplicate()
		if not conflict(loaded, action, code).is_empty():
			if device != "pad" or config.has_section_key(device,action): return standard.duplicate()
			# Older layouts could bind a button now used for combat.
			for candidate in PAD.values():
				if candidate >= 100 and conflict(loaded,action,candidate).is_empty():
					code = candidate
					break
			if not conflict(loaded,action,code).is_empty(): return standard.duplicate()
		loaded[action] = code
	return loaded

func option(config: ConfigFile, name_: String, fallback := false) -> bool:
	var value = config.get_value("options", name_, fallback)
	return value if value is bool else fallback

const SessionMenu := preload("res://session_menu.gd")

func surface(color: Color, padding: int, border := Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_content_margin_all(padding)
	style.border_color = border
	style.set_border_width_all(2)
	return style

func keyboard_layout(config: ConfigFile) -> Dictionary:
	if not config.has_section_key("keys","crouch"):
		var previous = config.get_value("keys","walk",KEY_CAPSLOCK)
		var taken := false
		for action in DEFAULTS:
			if config.get_value("keys",action,0) == KEY_CTRL: taken = true
		config.set_value("keys","crouch",KEY_CTRL if previous == KEY_CAPSLOCK and not taken else previous)
	# Earlier versions saved every default, even if only one action changed.
	if config.has_section_key("keys", "sprint"):
		return load_bindings(config, "keys", DEFAULTS)
	var old := {"boost":KEY_V, "field_of_view":KEY_F}
	if config.has_section_key("options", "tool_slots"):
		old = {}
	elif config.has_section_key("options", "context_keys"):
		old = {"boost":-MOUSE_BUTTON_RIGHT, "aim":KEY_Z}
	elif config.has_section_key("options", "toggle_steering"):
		old = {"boost":KEY_SHIFT,
			"aim":-MOUSE_BUTTON_RIGHT}
	if not config.has_section_key("options", "tool_slots"): old.reset = KEY_R
	var saved := {}
	for action in DEFAULTS:
		var code = config.get_value("keys", action, 0)
		if code is int and valid_binding(code) and code != old.get(action, DEFAULTS[action]):
			# A partial or damaged profile cannot claim another unsaved action.
			var owner = DEFAULTS.find_key(code)
			if owner in ["forward","left","right","back","jump","menu"] and not config.has_section_key("keys", owner): continue
			if code != KEY_TAB and not saved.values().has(code): saved[action] = code
	var result := DEFAULTS.duplicate()
	for action in DEFAULTS:
		var code: int = saved.get(action, DEFAULTS[action])
		if not saved.has(action) and saved.values().has(code):
			for replacement in range(KEY_F1,KEY_F35 + 1):
				if not saved.values().has(replacement) and not result.values().has(replacement):
					code = replacement
					break
		result[action] = code
	return result

func _ready():
	hide()
	var config := ConfigFile.new()
	if config.load(FILE) == OK:
		if config.has_section_key("pad","walk") and not config.has_section_key("pad","crouch"):
			config.set_value("pad","crouch",config.get_value("pad","walk"))
		if config.has_section_key("pad","wings") and not config.has_section_key("pad","sprint"):
			config.set_value("pad","sprint",config.get_value("pad","wings"))
		pad = load_bindings(config, "pad", PAD)
		layout = keyboard_layout(config)
		var speed = config.get_value("options","mouse_speed",100)
		if speed is int and speed in range(25,301): mouse_speed = speed
		invert_mouse = option(config, "invert_mouse")
		toggle_aim = option(config, "toggle_aim", true)
		var rate = config.get_value("options","turn",360)
		var percent = config.get_value("options","zone",20)
		if rate is int and rate in range(90,721,90): sensitivity = rate
		if percent is int and percent in range(5,51,5): dead_zone = percent / 100.0
	apply_layout()
	Input.joy_connection_changed.connect(connection_changed)
	add_theme_stylebox_override("panel",surface(SessionMenu.INK,20))
	theme = Theme.new()
	theme.default_font_size = 16
	theme.set_stylebox("normal","Button",surface(Color("2b425e"),5))
	theme.set_stylebox("hover","Button",surface(Color("425e7c"),5))
	theme.set_stylebox("pressed","Button",surface(Color("24364d"),5))
	theme.set_stylebox("focus","Button",surface(Color.TRANSPARENT,5,SessionMenu.ICE))
	theme.set_color("font_color","Label",SessionMenu.LIME)
	hint.add_theme_color_override("font_color",SessionMenu.ICE)
	var box := VBoxContainer.new()
	add_child(box)
	switcher.text = "Gamepad"
	switcher.pressed.connect(toggle_pad)
	var header := HBoxContainer.new()
	box.add_child(header)
	var title := Label.new()
	title.text = "CONTROLS    /    KEYBOARD AND MOUSE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var change := Label.new()
	change.text = "Switch to   "
	change.add_theme_color_override("font_color",SessionMenu.DIM)
	header.add_child(change)
	switcher.custom_minimum_size.x = 210
	header.add_child(switcher)
	grid.visibility_changed.connect(func():
		title.text = "CONTROLS    /    " + ("KEYBOARD AND MOUSE" if grid.visible else "GAMEPAD"))
	box.add_child(pad_grid)
	pad_grid.hide()
	pad_grid.columns = 6
	for action in PAD:
		var title_text: String = {"reset":"Retry / reload","rear_blast":"Boost forward","forward_blast":"Boost back","jump":"Jump / hold wings"}.get(action,action.capitalize())
		add_button(pad_grid, title_text, listen.bind(action))
		var value := Label.new()
		value.custom_minimum_size.x = 115
		pad_grid.add_child(value)
		pad_labels[action] = value
	pad_grid.add_child(turn)
	pad_grid.add_child(zone_button)
	turn.pressed.connect(cycle_turn)
	zone_button.pressed.connect(cycle_zone)
	grid.add_theme_constant_override("h_separation",10)
	grid.columns = 6
	box.add_child(grid)
	# Keep related actions in adjacent rows regardless of saved key order.
	var order := [
		"forward","back","sprint",
		"left","right","crouch",
		"jump","boost","reset",
		"fire","aim","reload",
		"slot_1","slot_2","slot_3",
		"ability","practice","training",
		"push_to_talk","match_voice","tag",
		"team_chat","match_chat","swap",
		"field_of_view","help","fullscreen","menu",
	]
	for action in order:
		add_button(grid, TITLES.get(action, action.capitalize()), listen.bind(action))
		var value := Label.new()
		value.custom_minimum_size.x = 117
		value.clip_text = true
		grid.add_child(value)
		labels[action] = value
	var choices := HBoxContainer.new()
	box.add_child(choices)
	aim_option.text = "Tap to zoom"
	choices.add_child(aim_option)
	add_button(choices,"−",func(): speed_slider.value -= 1)
	choices.add_child(speed_option)
	add_button(choices,"+",func(): speed_slider.value += 1)
	speed_slider.custom_minimum_size.x = 160
	speed_slider.min_value = 25
	speed_slider.max_value = 300
	speed_slider.step = 1
	speed_slider.value_changed.connect(func(value):
		speed_draft = roundi(value)
		speed_option.text = "Mouse speed %d%%" % speed_draft
		update_hint())
	choices.add_child(speed_slider)
	speed_option.pressed.connect(func():
		speed_draft = 25 if speed_draft >= 300 else mini(300,speed_draft + 25)
		refresh())
	invert_option.text = "Invert mouse Y"
	choices.add_child(invert_option)
	for toggle in [aim_option,invert_option]:
		toggle.toggled.connect(func(_pressed): update_hint())
	grid.visibility_changed.connect(func(): choices.visible = grid.visible)
	box.add_child(hint)
	var row := HBoxContainer.new()
	box.add_child(row)
	add_button(row, "Save", save)
	add_button(row, "Defaults", defaults)
	add_button(row, "Cancel", close)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH

func add_button(parent: Control, title: String, callback: Callable):
	var button := Button.new()
	button.text = title
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)

func connection_changed(_device: int, connected: bool):
	if not connected:
		using_pad = false
		if visible and pad_grid.visible and not listening.is_empty():
			listening = ""
			refresh()
			switcher.grab_focus()
		for action in pad:
			Input.action_release(action)

func apply_layout():
	# Kept for movement replay and reconnect tests. Keyboard boosts specify their direction.
	if not InputMap.has_action("invert"): InputMap.add_action("invert")
	for action in pad:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				InputMap.action_erase_event(action,event)
	for action in layout:
		if not InputMap.has_action(action): InputMap.add_action(action)
		InputMap.action_erase_events(action)
		# Godot matches both Ctrl keys in InputMap even when location is set.
		if action == "crouch" and layout[action] == KEY_CTRL: continue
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
	if code == -MOUSE_BUTTON_LEFT: return "LMB"
	if code == -MOUSE_BUTTON_RIGHT: return "RMB"
	if code == -MOUSE_BUTTON_MIDDLE: return "MMB"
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
	speed_draft = mouse_speed
	invert_option.button_pressed = invert_mouse
	aim_option.button_pressed = toggle_aim
	refresh()
	show()
	switcher.grab_focus()

func update_hint():
	var dirty := draft != layout or pad_draft != pad or speed_draft != mouse_speed or (
		invert_option.button_pressed != invert_mouse or aim_option.button_pressed != toggle_aim or
		turn_rate != int(sensitivity) or zone != roundi(dead_zone*100))
	if dirty:
		hint.text = "Unsaved changes    /    Save to apply or Cancel to discard."
	elif pad_grid.visible:
		hint.text = "Select an action and press a button or move a stick."
	else:
		hint.text = "Select an action, then press a key or mouse button. Esc cancels."

func refresh():
	update_hint()
	if pad_grid.visible:
		for action in pad_draft:
			pad_labels[action].text = describe_pad(pad_draft[action])
		turn.text = "Turn %d°/s" % turn_rate
		zone_button.text = "Dead zone %d%%" % zone
		return
	speed_slider.set_value_no_signal(speed_draft)
	speed_option.text = "Mouse speed %d%%" % speed_draft
	for action in draft:
		labels[action].text = binding_name(action,draft[action])

func listen(action: String):
	listening = action
	if pad_grid.visible:
		hint.text = "Move a stick or press a button for %s (%s cancels)" % [action.capitalize(),describe_pad(pad.ui_cancel)]
		return
	hint.text = "Press a key or mouse button for " + action.capitalize() + " (Esc cancels)"

func crouch_active() -> bool:
	return Input.is_action_pressed("crouch") or (layout.crouch == KEY_CTRL and left_ctrl)

func _notification(what: int):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT: left_ctrl = false

func _input(event: InputEvent):
	if event is InputEventKey and event.keycode == KEY_CTRL and event.location != KEY_LOCATION_RIGHT:
		left_ctrl = event.pressed
	if (event is InputEventJoypadButton and event.pressed) or (event is InputEventJoypadMotion and absf(event.axis_value) > dead_zone):
		using_pad = true
	elif (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
		using_pad = false
	if not visible or listening.is_empty(): return
	get_viewport().set_input_as_handled()
	# Use the active cancel binding even if a draft has freed its gameplay button.
	if event.is_action_pressed("ui_cancel"):
		listening = ""
		refresh()
		return
	if pad_grid.visible:
		capture_pad(event)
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
	if code == KEY_TAB:
		hint.text = "Tab opens teams. Escape opens settings."
		return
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
	speed_draft = 100
	invert_option.button_pressed = false
	aim_option.button_pressed = true
	refresh()

func save():
	var config := ConfigFile.new()
	for action in draft:
		config.set_value("keys", action, draft[action])
	config.set_value("options", "mouse_speed", speed_draft)
	config.set_value("options", "invert_mouse", invert_option.button_pressed)
	config.set_value("options", "toggle_aim", aim_option.button_pressed)
	config.set_value("options", "tool_slots", true)
	for action in pad_draft:
		config.set_value("pad", action, pad_draft[action])
	config.set_value("options","turn",turn_rate)
	config.set_value("options","zone",zone)
	if config.save(FILE) != OK:
		hint.text = "Could not save controls"
		return
	mouse_speed = speed_draft
	invert_mouse = invert_option.button_pressed
	toggle_aim = aim_option.button_pressed
	layout = draft
	pad = pad_draft
	sensitivity = turn_rate
	dead_zone = zone / 100.0
	apply_layout()
	close()

func close():
	listening = ""
	hide()
	closed.emit()

func binding_name(action: String, code: int) -> String:
	return "L Ctrl" if action == "crouch" and code == KEY_CTRL else describe(code)

func prompt(action: String) -> String:
	if using_pad:
		var mapped: String = {"boost":"rear_blast","reload":"reset"}.get(action,action)
		if pad.has(mapped):
			var name_text := describe_pad(pad[mapped])
			if name_text.begins_with("D-pad "): return name_text.trim_prefix("D-pad ").capitalize()
			return name_text.trim_suffix(" +")
	if action == "roster": return "Tab"
	return binding_name(action,layout[action])

func roster_pressed(event: InputEvent, navigating: bool) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo and event.keycode == KEY_TAB
	if not event.is_action_pressed("roster"): return false
	# A migrated or custom layout may share a gameplay binding with a UI action.
	if navigating:
		for action in ["ui_accept","ui_cancel","ui_up","ui_down","ui_left","ui_right"]:
			if event.is_action_pressed(action): return false
	return not event is InputEventJoypadMotion or Input.is_action_just_pressed_by_event("roster",event)

func help_keys() -> Array:
	if using_pad:
		return ["Left stick",prompt("jump"),prompt("sprint"),prompt("crouch"),prompt("air_brake"),
			prompt("boost"),"%s / %s / %s"%[prompt("slot_1"),prompt("slot_2"),prompt("slot_3")],
			prompt("fire")+" / "+prompt("aim"),prompt("reset"),prompt("ability"),prompt("help")+" / "+prompt("menu")]
	var rows := []
	for group in ["forward left back right", "jump", "sprint", "crouch", "back",
			"boost", "slot_1 slot_2 slot_3", "fire aim", "reset training", "tag swap", "field_of_view help menu"]:
		var names := PackedStringArray()
		for action in group.split(" "):
			names.append(prompt(action))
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
