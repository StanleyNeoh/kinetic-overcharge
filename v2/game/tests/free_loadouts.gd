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

func exercise(mode: String):
	var p: Dictionary = game.teams.players[1]
	check(game.team_view.active and game.team_state.armed and not game.team_state.active,mode+" own HUD")
	for role in game.TeamMatch.ROLES:
		game.inventory.choose(game,role)
		advance()
		check(p.role==role and game.active_role==role,mode+" "+role)
		press("slot_3")
		advance()
		check(game.pilot.tool_equipped and game.equipped_slot==3,mode+" grapple")
		for slot in 2:
			press("slot_"+str(slot+1))
			advance(55)
			var weapon: String = game.inventory.equipment(slot+1,role)
			var label: String = mode+" "+weapon
			check(game.equipped_slot==slot+1 and game.team_state.me.weapon==weapon and not game.pilot.tool_equipped,label+" equip")
			var ammo: int = p.ammo[slot]
			game.pitch = .65
			press("fire")
			advance()
			if weapon=="Minigun":
				for i in 18:
					press("fire")
					advance()
			press("fire",false)
			advance()
			check(p.swing>0 if weapon=="Katana" else p.ammo[slot]<ammo,label+" fired")
	check(game.count==0,mode+" no catches from weapon use")
	print("LOADOUT ",mode," complete")

func run():
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.explore(0)
	await physics_frame
	exercise("Explore")
	game.create_lobby()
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
	game.free()
	print("FREE LOADOUTS COMPLETE ",passed," passed, ",failed," failed")
	quit(int(failed>0))
