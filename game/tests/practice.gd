extends SceneTree

var game
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func advance(count: int):
	for i in count:
		game._physics_process(1.0/60)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	game.inventory.role = "Hacker"
	game.inventory.slots.Hacker = 1
	game.inventory.slots.Operator = 2
	game.inventory.slots.Rogue = 1
	game.offline("")
	game.start_practice(false)
	advance(10)
	await process_frame
	await process_frame
	check(game.solo and not game.connected and game.team_view.suits.size() == 2,"two offline targets")
	check(not game.arena.gates[0].visible,"gates hidden")
	var target = game.teams.players[2]
	game.team_action("fire")
	advance(25)
	check(target.body.hp == 45,"primary hits starting target")
	game.team_action("ability2")
	advance(1)
	game.team_action("ability")
	advance(10)
	check(target.slow == 10,"stall")
	game.team_view.select_slot(2)
	advance(13)
	game.team_action("ability")
	game.team_action("fire")
	advance(25)
	check(2 in game.team_state.contacts and target.body.hp == 17,"beacon and secondary hit")
	for i in 5:
		game.team_action("fire")
		advance(6)
	check(not target.alive and target.respawn > 0,"elimination")
	advance(180)
	check(target.alive and target.body.hp == 100 and game.pilot.hp == 100,"passive respawn")
	game.team_action("class",{"role":"Operator"})
	advance(13)
	check(game.team_state.me.slot == 1 and game.equipped_slot == 2,"saved secondary")
	game.team_action("ability")
	advance(31)
	check(game.teams.combat.orbs.size() == 1,"missile lock")
	game.team_view.select_slot(1)
	game.team_action("ability")
	advance(1)
	game.team_action("lightning")
	advance(1)
	check(game.pilot.armored and game.team_state.me.lightning == 1,"armor and lightning")
	game.team_action("class",{"role":"Rogue"})
	game.team_action("ability")
	advance(1)
	check(game.team_state.clouds[0].has("decoy"),"sniper smoke decoy")
	advance(8)
	await process_frame
	await process_frame
	var cloud: Dictionary = game.team_state.clouds[0]
	check(not cloud.decoy.flying and cloud.position.distance_to(cloud.decoy.position)>1.,"ground decoy runs away")
	check(game.team_view.decoys.size() == 1,"decoy suit rendered")
	advance(235)
	await process_frame
	await process_frame
	check(game.team_view.decoys.is_empty() and game.team_state.clouds.size() == 1,"decoy expires independently")
	game.restart_practice()
	await process_frame
	game.team_action("class",{"role":"Rogue"})
	game.team_view.select_slot(2)
	game.team_action("ability")
	advance(1)
	check(game.teams.players[1].hidden > 0,"dash slash")
	game.toggle_training()
	game.restart_practice()
	check(not game.pilot.safe and game.teams.settings.impact,"restart preserves training impact preference")
	check(game.team_state.clouds.is_empty() and game.pilot.hp == 100,"clean restart")
	game.offline("")
	game.start_practice(true)
	var enemy = game.teams.players[2]
	var start: Vector3 = enemy.body.position
	game.show_menu(true)
	advance(12)
	check(game.teams.timer == 7200 and start == enemy.body.position,"paused")
	game.show_menu(false)
	advance(30)
	check(start.distance_to(enemy.body.position) > 1 and game.pilot.hp == 100,"advance before firing")
	advance(100)
	check(enemy.ammo[0] < 8,"bot fires")
	for i in 9000:
		if game.teams.phase == "result": break
		advance(1)
	check(game.teams.players[1].incoming_seq > 0,"bot hit")
	print(game.teams.result," ",game.team_state.effective)
	check(game.teams.phase == "result" and game.team_state.effective.min() == 0,"bot match finishes")
	game.team_action("rematch")
	check(game.teams.phase == "live" and game.teams.timer == 7200,"fresh match")
	game.go_home()
	await process_frame
	await process_frame
	check(game.roster.is_empty() and game.team_view.suits.is_empty() and not game.pilot.team_mode,"clean home")
	print("OFFLINE COMPLETE %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
