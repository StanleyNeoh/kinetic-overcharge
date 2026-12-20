extends SceneTree

const Pilot = preload("res://pilot.gd")
var failures := 0
var checks := 0
var game
var bot: int

# Exercise recap typography at both extremes without changing player preferences.
class RecapProbe extends "res://hud.gd":
	var factor := 1.
	var boxes: Array[Rect2] = []
	func caption(at: Vector2, text: String, color := W, px := 15):
		var scaled := roundi(px*factor)
		var extent := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,scaled)+Vector2(20,8)
		boxes.append(Rect2(at-extent/2,extent))
		super.caption(at,text,color,scaled)
	func _draw():
		boxes.clear()
		super._draw()

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func tick(flags := 0):
	game.teams.before_tick()
	game.pilot.step([0.,0.,Vector2.ZERO,flags])
	game.roster[bot].step([0.,0.,Vector2.ZERO,0])
	game.teams.after_tick()

func recap() -> String:
	return " ".join(game.hud.recap_lines(game.view_for(1),game.team_view))

func capture(label: String):
	if DisplayServer.get_name() == "headless": return
	var state: Dictionary = game.view_for(1)
	state.me.warning = "Missile"
	state.me.incoming = Vector3.FORWARD
	game.apply_team_state(state)
	var hud: RecapProbe = game.hud
	for factor in [1.,.8,1.25]:
		hud.factor = factor
		game.team_view.injury = .8
		hud.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		if label != "roster":
			check(hud.boxes.size() == 5,label+" header and three recap lines")
			for i in hud.boxes.size():
				check(Rect2(Vector2.ZERO,hud.size).encloses(hud.boxes[i]),label+" in bounds")
				for j in i: check(not hud.boxes[i].intersects(hud.boxes[j]),label+" no overlap")
		var suffix := "" if factor == 1. else "-%d"%roundi(factor*100)
		check(root.get_texture().get_image().save_png("user://recap-"+label+suffix+".png") == OK,"save frame")

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	if DisplayServer.get_name() != "headless":
		game.hud.radar.free()
		game.hud.free()
		game.hud = RecapProbe.new()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1,"Hacker")
	game.teams.settings.respawns = 0
	game.publish_lobby()
	game.panel.launch.pressed.emit()
	bot = game.bots.keys()[0]
	var teams = game.teams
	var foe: Dictionary = teams.players[bot]
	for side in [-1,1]:
		game.pilot.position = Vector3(0,35,0)
		foe.body.position = Vector3(0,35,20*side)
		foe.body.ground = true
		foe.look = (foe.body.position+foe.body.eye_offset).direction_to(game.pilot.position+Vector3.UP*.75)
		teams.action(bot,"fire",{})
		tick()
		check(game.pilot.hp == -155 and teams.phase == "result","lethal sniper critical retains raw HP")
		await capture("rear" if side > 0 else "front")
		var death: Dictionary = game.view_for(1).me.get("death",{})
		check(death.get("cause") == "Sniper" and death.get("source") == bot and death.get("overkill") == 155 and death.get("multiplier") == 3.,"private lethal hit attribution")
		check(not teams.state_for(bot).me.has("death"),"survivor has no victim recap")
		if game.hud.has_method("recap_lines"):
			var text := recap()
			check("Ember wins" in text and "Bot 1" in text and "Sniper" in text and "Super Crit" in text and "155 overkill" in text,"outcome and overkill share recap")
			check("RETURN" not in text and "−" not in text,"no live warnings after loss")
		teams.action(1,"start",{})
		check(not game.view_for(1).me.has("death"),"new match clears recap")
	check(game.hud.has_method("recap_lines"),"HUD has dedicated recap")
	if game.hud.has_method("recap_lines"):
		check(recap().is_empty(),"no recap during play")
		game.pilot.safe = false
		game.pilot.hp = 5
		game.pilot.position = Vector3(0,13.2,92)
		game.pilot.velocity = Vector3.FORWARD*200
		tick()
		check(game.pilot.hp == 1 and recap().is_empty(),"terrain impact cannot cause a death recap")
		tick(Pilot.BOOST)
		check("Boost" in recap(),"fatal cost after wall impact attributed to Boost")
		await capture("impact-boost")
		teams.action(1,"start",{})
		game.pilot.hp = Pilot.BOOST_COST
		tick(Pilot.BOOST)
		check("Boost" in recap() and "Bot" not in recap(),"own Boost at exact cost")
		await capture("boost")
		teams.action(1,"settings",{"respawns":1})
		teams.action(1,"start",{})
		game.pilot.outside = 3.
		game.pilot.position = Vector3(0,Pilot.Arena.CEILING+10,0)
		tick()
		check("Out of bounds" in recap() and "RETURN" in recap(),"boundary and reservation")
		await capture("boundary")
		for i in 180: tick()
		check(recap().is_empty() and not game.view_for(1).me.has("death"),"respawn clears recap")
		game.pilot.hp = 1
		var me: Dictionary = teams.players[1]
		me.burn_owner = bot
		me.burn_until = teams.combat.combat_tick+1+teams.combat.BURN_TICKS-teams.combat.BURN_INTERVAL
		tick()
		check("Burn" in recap() and "Bot 1" in recap(),"burn retains source after weapon change")
		await capture("burn")
	if DisplayServer.get_name() != "headless":
		game.team_view.toggle()
		await capture("roster")
	game.queue_free()
	await create_timer(.3).timeout
	print("DEATH RECAP %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
