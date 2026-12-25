extends RefCounted

const PATH := "user://inventory.cfg"
const ROLES := preload("res://team_match.gd").ROLES
const Combat = preload("res://team_combat.gd")
const Assets = preload("res://assets.gd")
var role := "Hacker"
var loadout := {}

static func valid_loadout(choices: Dictionary) -> Dictionary:
	# Keep the alternate primary selected across both previous names.
	if choices.get("katana") in ["Twin Fangs","Plasma Whip"]:
		choices = choices.duplicate()
		choices.katana = "Twin Fang"
	return Assets.valid_loadout(choices)

func restore():
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	var selected = cfg.get_value("pilot","class",role)
	if selected in ROLES: role = selected
	var saved = cfg.get_value("pilot","loadout",{})
	loadout = valid_loadout(saved) if saved is Dictionary else {}
	var previous = cfg.get_value("Rogue","sidearm","")
	if not loadout.has("revolver") and previous in Assets.REVOLVERS: loadout.revolver = previous

func revolver() -> String:
	return loadout.get("revolver",Assets.REVOLVERS[0])

func choose(game, selected: String):
	if selected not in ROLES: return
	role = selected
	if save() != OK: game.tell("Inventory could not be saved")
	if game.in_lobby or game.team_state.get("armed",false):
		# Send the full selection so a default can replace a queued or loaned gun.
		var choices := Assets.valid_loadout(loadout,true)
		choices["role"] = role
		game.team_action("class",choices)
	else:
		game.equip(role)

func save() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("pilot","class",role)
	cfg.set_value("pilot","loadout",loadout)
	return cfg.save(PATH)

func equipment_name(index: int, selected: String = role) -> String:
	if index == 1: return Combat.primary_kit(selected,loadout).name
	if selected == "Rogue" and index == 2: return revolver()
	if index == 2: return Combat.secondary_kit(selected,loadout).name
	return Assets.mobility(selected,loadout)

func equipment(index: int, selected: String = role) -> String:
	if index == 3: return "Grapple"
	return Combat.KITS[selected][index-1].name
