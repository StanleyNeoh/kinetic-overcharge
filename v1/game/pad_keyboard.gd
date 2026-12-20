extends PanelContainer

signal closed

const LETTERS := "1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ.-_:"
const SYMBOLS := "!@#$%^&*()[]{}<>?+=~|/\\`'\",;"
var field: LineEdit
var display := Label.new()
var title := Label.new()
var grid := GridContainer.new()
var lower := false
var clear_button: Button

func _ready():
	hide()
	Input.joy_connection_changed.connect(func(_device,connected):
		if visible and not connected: finish(false))
	var box := VBoxContainer.new()
	add_child(box)
	box.add_child(title)
	display.clip_text = true
	box.add_child(display)
	var tools := HBoxContainer.new()
	box.add_child(tools)
	clear_button = key(tools, "Clear", func(): edit(""))
	key(tools, "Delete", func(): edit(display.text.left(-1)))
	key(tools, "Aa", toggle_case)
	key(tools, "Space", func(): append(" "))
	key(tools, "Done", finish.bind(true))
	grid.columns = 10
	box.add_child(grid)
	for letter in LETTERS + SYMBOLS:
		var button := key(grid,letter,Callable())
		button.pressed.connect(func(): append(button.text))
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)

func key(parent: Control, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(58,38)
	parent.add_child(button)
	if callback.is_valid(): button.pressed.connect(callback)
	return button

func toggle_case():
	lower = not lower
	for button in grid.get_children():
		button.text = button.text.to_lower() if lower else button.text.to_upper()

func open(target: LineEdit, caption := ""):
	field = target
	field.unedit()
	title.text = (field.placeholder_text if caption.is_empty() else caption) + "   /   Cancel to discard"
	edit(field.text)
	field.get_parent().hide()
	show()
	clear_button.grab_focus()

func append(letter: String):
	if not field.max_length or display.text.length() < field.max_length:
		edit(display.text + letter)

func edit(value: String):
	display.text = value
	display.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func finish(save: bool):
	if save: field.text = display.text
	hide()
	field.get_parent().show()
	closed.emit()
	if field.is_visible_in_tree(): field.grab_focus()
	field = null
