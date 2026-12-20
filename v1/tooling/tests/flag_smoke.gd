extends "res://tests/hud_accessibility.gd"

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	game.hud.radar.free()
	game.hud.free()
	hud = Recorder.new()
	game.hud = hud
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.team_action("select_room",{"mode":"ctf","map":0})
	game.add_bot(1,"Rogue")
	game.add_bot(0,"Rogue")
	game.publish_lobby()
	await process_frame
	await process_frame
	game.panel.launch.pressed.emit()
	match_state = game.teams
	enemy = match_state.players[game.bots.keys()[0]]
	ally = match_state.players[game.bots.keys()[1]]
	game.team_view.options.master = 0
	game.team_view.apply()
	ally.body.position = match_state.BASES[0]+Vector3.LEFT*2
	game.pilot.position = match_state.BASES[1]
	tick()
	enemy.body.position = match_state.BASES[0]
	game.pilot.position = match_state.BASES[0]+Vector3.RIGHT*2
	for pilot in [ally,enemy]:
		pilot.charges = 1
		pilot.recharge = 100
	match_state.action(ally.id,"ability1",{})
	tick()
	check(match_state.carriers == [enemy.id,1],"mutual steal")
	check(not ally.blind and enemy.blind and game.team_state.me.blind,"friendly smoke")
	await capture("friendly",["SMOKE","Recover"])
	match_state.action(ally.id,"ability2",{})
	tick()
	check(not ally.dash and not ally.redirect_seq,"no dash after spending the last charge")
	tick(59)
	match_state.action(enemy.id,"ability1",{})
	tick()
	check(match_state.combat.clouds.size()==2 and ally.blind and enemy.blind,"overlapping clouds")
	check(not ally.charges and not enemy.charges,"both dashes spent")
	for minimal in [false,true]:
		game.team_view.options.minimal = minimal
		await capture("chained-"+str(minimal),["SMOKE","Recover"])
		check(game.team_view.haze.visible and match_state.wins == [0,0],"blocked under haze")
	match_state.combat._damage(ally,enemy,200.)
	game.pilot.position = match_state.BASES[0]+Vector3.RIGHT*5
	tick()
	check(match_state.carriers == [0,1],"return under smoke")
	await capture("smoke-return",["SMOKE","Return to base","Flag returned"])
	tick(179-62)
	check(not ally.charges and ally.recharge == 1,"one tick until recharge")
	tick()
	match_state.action(ally.id,"ability2",{})
	tick()
	check(ally.redirect_seq == 1 and not ally.charges,"dash on first available charge in smoke")
	game.pilot.position = match_state.BASES[0]
	tick()
	check(match_state.wins == [1,0],"capture under smoke")
	game.queue_free()
	await process_frame
	await create_timer(.3).timeout
	print("FLAG SMOKE COMPLETE failures=",failures)
	quit(1 if failures else 0)
