extends CanvasLayer

signal changed(options: Dictionary)
var path := "user://arena-graphics.cfg"
const FEATURES := {
	"detail":"Architectural detail", "background":"Distant scenery",
	"surfaces":"Scanned materials", "motion":"Animated surfaces",
	"lights":"Local lighting", "shadows":"Cast shadows",
	"haze":"Distance haze", "volumes":"Volume smoke and mist",
	"weather":"Weather and particles", "sky":"Detailed sky",
	"occlusion":"Contact shading", "ink":"Ink outlines",
	"bloom":"Bloom", "reflections":"Screen reflections", "msaa":"4× anti-aliasing"
}
const MEDIUM := ["detail","surfaces","background","haze","sky","ink","lights"]
const ACCENT := Color("81eee2")
var options := {}
var buttons := {}
var preset_buttons := {}
var toggle := Button.new()
var curtain := ColorRect.new()
var status: Label
var restored_mouse := Input.MOUSE_MODE_VISIBLE
var persistent := true

static func preset(key: String) -> Dictionary:
	var result := {}
	for feature in FEATURES:
		result[feature] = key=="High" or (key=="Medium" and feature in MEDIUM)
	return result

func load_options() -> void:
	options = preset("High")
	var file := ConfigFile.new()
	if persistent and file.load(path)==OK:
		for key in FEATURES:
			options[key] = bool(file.get_value("arena",key,true))

func save_options() -> void:
	if not persistent: return
	var file := ConfigFile.new()
	for key in FEATURES: file.set_value("arena",key,options[key])
	if file.save(path)!=OK: push_warning("Cannot save arena graphics settings")

func label(text: String, size: int, tint := Color.WHITE) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",tint)
	return node

func action(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 36
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_color_override("font_pressed_color",ACCENT)
	return b

func _ready():
	layer = 12
	load_options()
	add_child(toggle)
	toggle.text = "  F3   Graphics  "
	toggle.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	toggle.offset_top=18
	toggle.offset_left=-170
	toggle.offset_right=-20
	toggle.offset_bottom=54
	toggle.pressed.connect(open_menu)
	add_child(curtain)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.color = Color("0307169e")
	curtain.hide()
	var center := CenterContainer.new()
	curtain.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color=Color("0c1626fa")
	style.set_corner_radius_all(12)
	style.set_content_margin_all(24)
	style.border_color=Color("35506a")
	style.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel",style)
	var column := VBoxContainer.new()
	panel.add_child(column)
	column.add_theme_constant_override("separation",12)
	column.add_child(label("KINETIC OVERCHARGE     /     V2",13,ACCENT))
	column.add_child(label("Arena graphics",27))
	var presets := HBoxContainer.new()
	column.add_child(presets)
	for name in ["Low","Medium","High"]:
		var b := action(name)
		b.toggle_mode=true
		presets.add_child(b)
		preset_buttons[name]=b
		b.pressed.connect(apply.bind(preset(name)))
	var grid := GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",22)
	column.add_child(grid)
	for key in FEATURES:
		var b := CheckButton.new()
		b.text = FEATURES[key]
		b.custom_minimum_size = Vector2(260,32)
		b.add_theme_font_size_override("font_size",15)
		grid.add_child(b)
		buttons[key]=b
		b.toggled.connect(change_one.bind(key))
	status = label("",14,ACCENT)
	column.add_child(status)
	var done := action("Return to flight     Esc")
	column.add_child(done)
	done.pressed.connect(close_menu)
	reflect()

func change_one(value: bool,key: String) -> void:
	var next := options.duplicate()
	next[key]=value
	apply(next)

func apply(next: Dictionary) -> void:
	options=next.duplicate()
	reflect()
	save_options()
	changed.emit(options)

func reflect() -> void:
	var current := "Custom"
	for name in preset_buttons:
		var active := options==preset(name)
		preset_buttons[name].set_pressed_no_signal(active)
		if active: current=name
	for key in buttons: buttons[key].set_pressed_no_signal(options[key])
	status.text = current+"     /     Changes apply immediately across all ten maps"

func open_menu():
	if curtain.visible: return
	restored_mouse=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	curtain.show()
	toggle.hide()
	preset_buttons.High.grab_focus()

func close_menu():
	curtain.hide()
	toggle.show()
	Input.mouse_mode=restored_mouse

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F3 or (curtain.visible and event.keycode==KEY_ESCAPE):
			if curtain.visible: close_menu()
			else: open_menu()
			get_viewport().set_input_as_handled()
