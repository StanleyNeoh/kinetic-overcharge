extends SceneTree

class Recorder extends "res://effects.gd":
	var calls := []
	func play(key: String):
		calls.append(key)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1,"Hacker")
	game.teams.action(1,"sandbox",{})
	game.in_lobby = false
	game.show_menu(false)
	var view = game.team_view
	var recorder := Recorder.new()
	game.sounds = recorder
	var combat = game.teams.combat
	var victim: Dictionary = game.teams.players[1]
	var enemy: Dictionary = game.teams.players[game.bots.keys()[0]]
	game.teams.before_tick()
	game.apply_team_state(game.view_for(1))
	view.refresh(.016)
	for kind in ["impact","PROTECTED","impact"]:
		combat._damage(enemy,victim,2.,false,kind=="PROTECTED",kind=="impact" and victim.incoming_seq>0)
		game.apply_team_state(game.view_for(1))
		for frame in 4: view.refresh(.016)
		assert(recorder.calls == [kind])
		recorder.calls.clear()
	for pellet in 5: combat._damage(victim,enemy,2.)
	game.apply_team_state(game.view_for(1))
	for frame in 4: view.refresh(.016)
	assert(recorder.calls == ["HIT"] and view.popups.size() == 5)
	assert(view.injury > 0 and view.marker > 0)
	for factor in [1.5,2.,3.,1.]:
		combat._damage(victim,enemy,10.,factor > 1.,false,false,"Sniper" if factor == 3. else "Revolver",factor == 1.5)
		game.apply_team_state(game.view_for(1))
		view.refresh(.016)
		assert(view.popups.back().multiplier == factor and game.team_state.me.hit_multiplier == factor)
		assert(view.popups.back().amount == roundi(10.*factor))
		var tint: Color = game.hud.damage_color(factor)
		if factor == 1.5: assert(tint.r > .9 and tint.g > .8 and tint.b < .3)
		elif factor == 2.: assert(tint.r > .9 and tint.g < .4 and tint.b < .4)
		elif factor == 3.: assert(tint.b > .9 and tint.r > .6 and tint.g < .55)
		else: assert(tint == Color.WHITE)
	combat._damage(victim,enemy,7.,true,false,false,"Minigun")
	game.apply_team_state(game.view_for(1))
	view.refresh(.016)
	assert(view.popups.back().amount == 10.5 and view.popups.back().multiplier == 1.5)
	view.options.dim = true
	view.options.numbers = false
	recorder.calls.clear()
	combat._damage(enemy,victim,0.,false,true)
	game.apply_team_state(game.view_for(1))
	view.refresh(.016)
	assert(recorder.calls == ["PROTECTED"] and view.injury > .8)
	game.queue_free()
	await process_frame
	recorder.free()
	print("HIT CUES COMPLETE")
	quit()
