extends SceneTree

const Pilot = preload("res://pilot.gd")
const Teams = preload("res://team_match.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func tick(teams):
	teams.before_tick()
	for p in teams.players.values():
		if p.body: p.body.step([0.,0.,Vector2.ZERO,0])
	teams.after_tick()

func series():
	var teams := Teams.new()
	for id in [1,2]:
		var body := Pilot.new()
		root.add_child(body)
		teams.join(id,body,str(id))
	teams.action(1,"sandbox",{})
	teams.action(1,"settings",{"mode":"elimination"})
	teams.action(1,"start",{})
	var guest := 2
	for round_number in range(1,6):
		var p: Dictionary = teams.players[guest]
		check(p.body.hp == 100 and not p.body.disabled and not p.body.healing_blocked,"fresh body")
		check(not p.armor_cd and not p.recovery and not p.missile,"cooldowns cleared")
		check(p.charges == 3 and not p.recharge and p.beacon_cd == 0,"abilities replenished")
		check(p.ammo == teams.combat.full_ammo(p.role) and not p.reload,"loaded magazines")
		p.charges = 0
		p.recharge = 180
		p.beacon_cd = 900
		p.armor_cd = 1800
		p.recovery = 240
		p.missile = 240
		p.ammo[0] = 0
		p.body.hp = 0
		tick(teams)
		check(teams.wins == [round_number,0],"round credited once")
		if round_number == 5: break
		var role: String = Teams.ROLES[round_number%3]
		teams.action(guest,"class",{"role":role})
		var old: Pilot = p.body
		teams.leave(guest)
		old.free()
		var delay := 150 if round_number%2 else 301
		for i in delay: tick(teams)
		guest += 1
		var replacement := Pilot.new()
		root.add_child(replacement)
		check(teams.join(guest,replacement,"2") == "","recover seat")
		if delay < 300:
			check(replacement.disabled,"still frozen in break")
			for i in 300-delay: tick(teams)
		check(teams.players[guest].role == role and teams.players[guest].slot_id == 2,"class and seat survive reconnect")
	check(teams.phase == "result" and teams.final_score == [5,0],"first to five")
	for p in teams.players.values(): p.body.free()

func _initialize():
	await physics_frame
	series()
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.team_action("select_room",{"mode":"ctf","map":0})
	game.add_bot(1,"Rogue")
	game.publish_lobby()
	var guest = game.panel.tables[1].get_child(5)
	check(guest.given.text == "Ren" and guest.subtitle.text == "Rogue","lobby pilot and class")
	game.panel.launch.pressed.emit()
	var teams = game.teams
	for i in 3:
		for side in [1,0]:
			game.pilot.position = Teams.BASES[side]
			tick(teams)
	game.apply_team_state(game.view_for(1))
	check(teams.phase == "result" and teams.final_score == [3,0],"three captures")
	check(game.team_state.players[1].get("captures") == 3,"captures credited to carrier")
	game.team_view.toggle()
	var sheet = game.team_view.sheet
	check("Victory" in sheet.title.text and "3–0" in sheet.title.text and "Capture limit" in sheet.title.text,"host summary")
	check(sheet.boards[0][0][4].text == "CAP" and not sheet.rules.visible,"compact objective roster")
	var pilot = sheet.boards[1][1][1]
	check(pilot.given.text == "Ren" and pilot.subtitle.text == "Rogue","scoreboard pilot and class")
	check(sheet.boards[1][1][0].text != "Ren","pilot does not replace the player callsign")
	check(sheet.start.visible and sheet.start.has_focus(),"rematch focus")
	await process_frame
	check(sheet.start.has_focus(),"focused rematch survives refresh")
	sheet.result_options.pressed.emit()
	check(sheet.rules.visible,"host can change match settings")
	sheet.result_options.pressed.emit()
	check(not sheet.rules.visible,"return to compact summary")
	game.team_action("settings",{"mode":"lts"})
	sheet.refresh()
	check(sheet.boards[0][0][4].text == "CAP" and "3–0" in sheet.title.text,"preserve finished objective")
	# Exercise the same presentation paths without opening a network listener.
	game.connected = false
	game.team_state.players[1].team = 1
	game.bindings.using_pad = true
	sheet.refresh()
	check("Defeat" in sheet.title.text and not sheet.start.visible and not sheet.return_lobby.visible,"guest sees no host actions")
	check("host" in sheet.hint.text and sheet.switch_class.visible,"guest can choose next class")
	game.spectating = true
	game.team_state.players.erase(1)
	sheet.refresh()
	check("Volt wins" in sheet.title.text and not sheet.switch_class.visible,"neutral observer")
	game.connected = true
	sheet.refresh()
	check(sheet.return_lobby.visible and not sheet.start.visible,"observer manager can return to lobby")
	game.bindings.using_pad = false
	game.apply_team_state(game.view_for(1))
	sheet.refresh()
	sheet.start.pressed.emit()
	check(teams.players[1].captures == 0,"reset personal totals")
	teams.timer = 1
	tick(teams)
	check(teams.phase == "sudden","equal lives at timeout")
	var bot: Dictionary = teams.players[game.bots.keys()[0]]
	teams.combat._damage(bot,teams.players[1],100.,false,false,false,"Revolver")
	tick(teams)
	game.apply_team_state(game.view_for(1))
	var feed: Array = game.team_view.death_feed
	check(feed.size() == 1 and feed[0].killer == game.pilot_name(bot.id,bot.slot_id)
		and feed[0].cause == game.team_state.me.death.cause,"finishing shot matches the private death recap")
	game.team_view.toggle()
	check("Sudden death" in sheet.title.text and "Defeat" in sheet.title.text,"sudden death reason")
	game.team_action("settings",{"respawns":0})
	sheet.start.pressed.emit()
	teams.combat._damage(teams.players[1],teams.players[1],100.,false,false,false,"Rocket launcher")
	bot.body.hp = 0
	tick(teams)
	game.apply_team_state(game.view_for(1))
	check(feed.size() == 2 and feed[0].victim == game.pilot_name(bot.id,bot.slot_id)
		and not feed[0].has("killer") and not feed[0].self_hit and feed[1].self_hit
		and not feed[1].has("killer"),"simultaneous deaths distinguish self hits from uncredited losses")
	game.team_view.toggle()
	check("Draw" in sheet.title.text,"simultaneous last lives")
	sheet.return_lobby.pressed.emit()
	check(game.in_lobby and game.roster.size() == 2,"lobby action preserves pilots")
	game.queue_free()
	await process_frame
	print("ROUND RESULTS COMPLETE %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
