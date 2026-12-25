extends SceneTree

var game
var passed := 0
var failed := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL ",label)

func press(action: String, down := true):
	var event := InputEventAction.new()
	event.action = action
	event.pressed = down
	game.team_view._input(event)

func advance(frames := 1):
	for i in frames: game._physics_process(1./60.)

func choose_sidearm(weapon: String):
	var entry: Button = game.panel.character_select if game.in_lobby else game.hangar.practice.character_select
	var picker = game.panel.selector
	var old: String = game.inventory.role
	entry.pressed.emit()
	check(picker.is_visible_in_tree() and not entry.is_visible_in_tree(),"open Character select")
	picker.tabs.Operator.mouse_entered.emit()
	check(picker.role=="Operator" and picker.key=="launcher" and game.inventory.role==old,"hover previews only")
	check(picker.nameplate.text == "BRAM WARD" and picker.class_label.text == "OPERATOR","hover previews Bram with his class")
	check(picker.class_label.position.y > picker.nameplate.position.y and picker.class_label.get_theme_font_size("font_size") < picker.nameplate.get_theme_font_size("font_size"),"class is a smaller subtitle")
	picker.tabs.Hacker.grab_focus()
	check(picker.key=="sniper","keyboard focus updates equipment")
	check(picker.nameplate.text == "IRIS VALE" and picker.class_label.text == "HACKER","keyboard previews Iris with her class")
	picker.tabs.Rogue.pressed.emit()
	check(picker.key=="revolver" and picker.variants.size()==2,"two Rogue revolvers")
	check(picker.nameplate.text == "REN CALDER" and picker.class_label.text == "ROGUE" and "Ren" in picker.confirm.text,"select Ren and keep Rogue loadout")
	picker.variants[1].button.pressed.emit()
	var previous: Dictionary = game.inventory.loadout.duplicate()
	picker.close()
	check(game.inventory.loadout==previous and root.gui_get_focus_owner()==entry,"cancel drops changes and restores focus")
	entry.pressed.emit()
	picker.tabs.Rogue.pressed.emit()
	picker.weapons[0].button.pressed.emit()
	picker.variants[1].button.pressed.emit()
	picker.weapons[1].button.pressed.emit()
	picker.variants[1 if weapon=="Frontier" else 0].button.pressed.emit()
	picker.confirm.pressed.emit()
	var saved = preload("res://inventory.gd").new()
	saved.restore()
	check(saved.role=="Rogue" and saved.revolver()==weapon and saved.loadout.katana=="Twin Fang","persist "+weapon)
	for old_name in ["Twin Fangs","Plasma Whip"]:
		check(saved.valid_loadout({"katana":old_name}) == {"katana":"Twin Fang"},"migrate "+old_name)
	check(saved.Assets.gear_options("katana") == ["Katana","Twin Fang"] and "whip" not in saved.Assets.ITEMS,"retired Whip is absent from loadouts and exports")
	for old_choice in ["Wings","Grapple"]:
		check(saved.valid_loadout({"mobility":old_choice,"katana":"Twin Fang"}) == {"katana":"Twin Fang"},"discard old "+old_choice+" choice and keep weapons")
	check(saved.valid_loadout({"revolver":"Ember","other":"Frontier","grapple":"Glacier"}) == {"grapple":"Glacier"},"reject unknown models")
	check(entry.is_visible_in_tree() and not picker.visible,"return to caller")

func check_sidearm(mode: String):
	var weapon: String = game.inventory.revolver()
	press("ability")
	advance()
	var orbs: Array = game.team_state.orbs.filter(func(orb): return orb.kind=="Disc")
	check(orbs.size()==1,mode+" single coin "+weapon)
	press("ability",false)
	advance(35)
	check(game.team_state.me.skin == weapon and game.team_state.me.coins == 2,mode+" equipped "+weapon)
	var remaining: int = game.team_state.me.ammo
	press("aim")
	advance(17)
	check(game.team_state.me.fan == 3 and game.team_state.me.ammo == remaining,mode+" fan waits for release")
	check(game.team_view.look_scale() == 1. and not game.pilot.scoped,mode+" full movement and turn speed")
	press("fire",false)
	advance()
	check(game.team_state.me.ammo == remaining,mode+" releasing Fire cannot trigger the fan")
	press("aim",false)
	advance(11)
	check(game.team_state.me.ammo == remaining-3 and not game.team_state.me.fan,mode+" release Aim fires the queued rounds")

func exercise(mode: String):
	var p: Dictionary = game.teams.players[1]
	check(game.team_view.active and game.team_state.armed and not game.team_state.active,mode+" own HUD")
	for role in game.TeamMatch.ROLES:
		game.show_menu(true)
		var picker = game.panel.selector
		var entry: Button = game.panel.change_class
		check(entry.is_visible_in_tree(),mode+" pause menu offers Character select")
		entry.pressed.emit()
		check(game.menu and picker.is_visible_in_tree() and "immediately" in picker.hint.text,mode+" browse from pause")
		picker.tabs[role].pressed.emit()
		check(picker.weapons.size()==2 and not picker.draft.has("mobility"),"only primary and secondary are selectable")
		picker.confirm.pressed.emit()
		check(game.menu and not picker.visible and entry.has_focus(),mode+" return to pause")
		game.show_menu(false)
		advance()
		check(p.role==role and game.active_role==role,mode+" "+role)
		press("slot_3")
		advance()
		check(game.pilot.tool_equipped and game.equipped_slot==3 and not game.pilot.fang_drawn,mode+" "+role+" draws Grapple")
		check(game.inventory.equipment_name(3)=="Grapple" and not p.loadout.has("mobility"),mode+" shared Grapple")
		for slot in 2:
			press("slot_"+str(slot+1))
			advance(55)
			var weapon: String = game.inventory.equipment_name(slot+1,role) if slot == 0 or role != "Rogue" else game.inventory.equipment(slot+1,role)
			var label: String = mode+" "+weapon
			check(game.equipped_slot==slot+1 and game.team_state.me.weapon==weapon and not game.pilot.tool_equipped,label+" equip")
			var ammo: int = p.ammo[slot]
			game.pitch = .65
			if weapon == "Twin Fang":
				check(game.pilot.fang_drawn,label+" returns from Grapple")
				press("aim")
				press("aim",false)
			else:
				press("fire")
			advance()
			if weapon in ["Marksman rifle","Autocannon"]:
				Input.action_press("fire")
				advance(31)
				Input.action_release("fire")
				var spent := 1 if weapon == "Marksman rifle" else 3
				check(ammo-p.ammo[slot] == spent,label+" held trigger")
			if weapon=="Minigun":
				for i in 18:
					press("fire")
					advance()
			press("fire",false)
			advance()
			check(p.swing>0 if weapon in ["Katana","Twin Fang"] else p.ammo[slot]<ammo,label+" fired")
			if role=="Rogue" and slot==1: check_sidearm(mode)
	check(game.count==0,mode+" no catches from weapon use")
	print("LOADOUT ",mode," complete")

func run():
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var original := preload("res://inventory.gd").new()
	original.restore()
	game.go_home()
	game.hangar.select_mode("solo")
	game.hangar.deploy()
	choose_sidearm("Frontier")
	game.hangar.cancel()
	game.hangar.explore()
	await physics_frame
	exercise("Explore")
	game.go_home()
	game.create_lobby()
	game.choose_side(1,-1)
	choose_sidearm("Flashpoint")
	check(game.spectators[1].loadout.revolver=="Flashpoint","spectator can choose equipment")
	game.choose_side(1,0)
	check(game.teams.players[1].loadout.revolver=="Flashpoint","seat retains the secondary weapon")
	game.panel.character_select.pressed.emit()
	var picker = game.panel.selector
	picker.tabs.Operator.pressed.emit()
	picker.weapons[0].button.pressed.emit()
	picker.variants[1].button.pressed.emit()
	picker.weapons[1].button.pressed.emit()
	picker.variants[1].button.pressed.emit()
	picker.tabs.Hacker.pressed.emit()
	picker.weapons[0].button.pressed.emit()
	picker.variants[1].button.pressed.emit()
	picker.weapons[1].button.pressed.emit()
	picker.variants[1].button.pressed.emit()
	picker.confirm.pressed.emit()
	var saved = preload("res://inventory.gd").new()
	saved.restore()
	check(saved.role == "Hacker" and saved.equipment_name(2) == "Mirage","save Hacker SMG")
	check(game.teams.players[1].loadout.shotgun == "Mirage","host equips Mirage")
	check(saved.equipment_name(1,"Operator")=="Demolisher","save Demolisher across class choices")
	check(saved.equipment_name(1)=="Marksman rifle" and saved.equipment_name(2,"Operator")=="Autocannon","both alternate slots persist")
	check(game.teams.players[1].loadout.sniper=="Marksman rifle" and game.teams.players[1].loadout.minigun=="Autocannon","alternate weapons reach host")
	choose_sidearm("Frontier")
	check(game.teams.players[1].loadout.revolver=="Frontier","host changes equipped revolver")
	for mode in ["pursuit","trial"]:
		game.team_action("select_room",{"mode":mode,"map":0})
		game.team_action("launch_room")
		await physics_frame
		check(not game.in_lobby and game.teams.phase==mode,"launch "+mode)
		exercise(mode)
		if mode=="trial":
			game.gate = 1
			game.running = true
			advance(3)
			check(game.gate==1 and game.clock>0,"local trial clock preserved")
		game.team_action("lobby")
	game.offline("")
	game.show_menu(false)
	game.start_trial(0)
	exercise("Solo trial")
	original.save()
	game.free()
	print("FREE LOADOUTS COMPLETE ",passed," passed, ",failed," failed")
	quit(int(failed>0))
