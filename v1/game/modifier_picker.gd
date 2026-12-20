extends MenuButton

const Pilot = preload("res://pilot.gd")
const LABELS := {
	Pilot.Modifier.LOW_GRAVITY:"Low gravity",
	Pilot.Modifier.UNLIMITED_BOOST:"Unlimited boost",
	Pilot.Modifier.PERMANENT_WINGS:"Permanent wings",
	Pilot.Modifier.GRAPPLE_ONLY:"Grapple only",
	Pilot.Modifier.FRIENDLY_FIRE:"Friendly fire",
	Pilot.Modifier.NO_IMPACT:"No impact damage",
}

signal changed(mask: int)
var mask := 0

func _init():
	flat = false
	focus_mode = Control.FOCUS_ALL
	var menu := get_popup()
	menu.hide_on_checkable_item_selection = false
	for flag in LABELS:
		menu.add_check_item(LABELS[flag],flag)
	menu.add_separator()
	menu.add_item("Reset to standard",0)
	menu.id_pressed.connect(toggle_rule)
	display(0)

static func describe(value: int) -> String:
	var labels := PackedStringArray()
	for flag in LABELS:
		if value & flag: labels.append(LABELS[flag])
	return ", ".join(labels) if labels else "Standard"

func display(value: int, editable := true):
	mask = value
	var menu := get_popup()
	for flag in LABELS:
		var index := menu.get_item_index(flag)
		menu.set_item_checked(index,bool(mask & flag))
		menu.set_item_disabled(index,not editable)
	menu.set_item_disabled(menu.get_item_index(0),not editable or mask == 0)
	tooltip_text = describe(mask)
	var count := tooltip_text.count(",")+1 if mask else 0
	text = "Modifiers   /   "+(tooltip_text if count < 2 else "%d active"%count)+"   ▾"

func toggle_rule(flag: int):
	if get_popup().is_item_disabled(get_popup().get_item_index(flag)): return
	display(mask ^ flag if flag else 0)
	changed.emit(mask)
