extends RefCounted

const PATH := "user://inventory.cfg"
const ROLES := preload("res://team_match.gd").ROLES
const KITS := preload("res://team_combat.gd").KITS
var role := "Hacker"
var slots := {}

func restore():
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	var selected = cfg.get_value("pilot","class",role)
	if selected in ROLES: role = selected
	for name in ROLES:
		var slot = cfg.get_value(name,"slot",1)
		slots[name] = slot if slot is int and slot in [1,2,3] else 1

func choose(game, selected: String):
	if selected not in ROLES: return
	if role != selected:
		role = selected
		if save() != OK: game.tell("Inventory could not be saved")
	if game.team_state.get("active",false):
		game.team_action("class",{"role":role})
	else:
		game.equip(role,false)

func save() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("pilot","class",role)
	for name in ROLES:
		cfg.set_value(name,"slot",slots[name])
	return cfg.save(PATH)

func equipment(index: int, selected: String = role) -> String:
	if index == 3: return "Grapple"
	return KITS[selected][index-1].name
