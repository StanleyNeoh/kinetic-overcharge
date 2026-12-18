extends SceneTree
# Freeze authoritative CTF snapshots at the exact lock, missile and return ticks.
class Recorder extends "res://hud.gd":
	var words := []
	func _draw():
		words.clear()
		super._draw()
	func word(at: Vector2, text: String, px := 15, color := W, heavy := false):
		var face := bold if heavy else font
		var extent := face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
		words.append([text,Rect2(at-Vector2(0,face.get_ascent(px)),extent)])
		super.word(at,text,px,color,heavy)

var failures := 0
var game
var hud: Recorder
var match_state
var enemy: Dictionary
var ally: Dictionary

func check(valid: bool, note: String):
	if not valid:
		failures += 1
		printerr("FAIL ",note)

func tick(count := 1):
	for i in count:
		match_state.before_tick()
		match_state.after_tick()
	game.apply_team_state(game.view_for(1))

func capture(label: String, expected: Array):
	game.camera.position = game.pilot.position+game.pilot.eye_offset
	game.camera.rotation = Vector3(-.12,PI if game.pilot.position.y > 50 else 0.,0.)
	game.team_view.refresh(.016)
	hud.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://"+label+".png")
	for text in expected:
		check(hud.words.any(func(item): return text in item[0]),label+" missing "+text)
	for i in hud.words.size():
		var item: Array = hud.words[i]
		check(Rect2(Vector2.ZERO,hud.size).encloses(item[1]),label+" clipped "+item[0])
		for j in i:
			var other: Array = hud.words[j]
			check(not item[1].intersects(other[1]),label+" overlap "+item[0]+" vs "+other[0])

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
	game.add_bot(1,"Operator")
	game.add_bot(0,"Rogue")
	game.add_bot(1,"Operator")
	game.publish_lobby()
	await process_frame
	await process_frame
	check(game.panel.size.x <= 1280 and game.panel.size.y <= 720,"lobby rules fit")
	game.panel.launch.pressed.emit()
	match_state = game.teams
	enemy = match_state.players[game.bots.keys()[0]]
	ally = match_state.players[game.bots.keys()[1]]
	game.team_view.options.master = 0
	game.team_view.apply()
	var long_keys := {"boost":KEY_SCROLLLOCK,"fire":KEY_KP_MULTIPLY,"aim":KEY_PAGEDOWN,
		"slot_1":KEY_CAPSLOCK,"slot_2":KEY_PAGEUP,"slot_3":KEY_INSERT,
		"reload":KEY_DELETE,"ability":KEY_KP_SUBTRACT,"help":KEY_NUMLOCK}
	game.bindings.layout.merge(long_keys,true)
	game.bindings.apply_layout()
	ally.body.position = Vector3(70,0,60)
	game.pilot.position = match_state.BASES[1]
	tick()
	check(match_state.carriers == [0,1],"steal")
	await capture("eligible",["Return to base","SWING","LAND TO JUMP" if not game.pilot.ground else "SUPER JUMP","THROW"])
	for action in ["fire","aim","ability"]:
		var press := InputEventAction.new()
		press.action = action
		press.pressed = true
		game.team_view._input(press)
		check(match_state.players[1].commands.has({"fire":"fire","aim":"super_jump","ability":"throw_hammer"}[action]),action+" hammer binding")
		match_state.players[1].commands.clear()
	enemy.body.position = match_state.BASES[0]
	game.pilot.position = match_state.BASES[0]+Vector3.RIGHT*3
	tick()
	check(match_state.carriers == [enemy.id,1] and match_state.wins == [0,0],"same-tick denial")
	await capture("blocked",["CAPTURE LOCKED","Recover your hammer"])
	var zone: Node3D = game.team_view.capture_zones[0]
	check(zone.visible and "LOCKED" in zone.get_node("Objective").text,"visible locked home ring")
	var shooter: Dictionary = match_state.players[game.bots.keys()[2]]
	shooter.body.position = Vector3(0,80,0)
	enemy.body.position = Vector3(6,80,0)
	game.pilot.position = Vector3(0,80,-36)
	match_state.aim(1,PI,-.12)
	match_state.aim(shooter.id,0.,0.)
	match_state.action(shooter.id,"ability1",{})
	tick()
	check(game.team_state.me.warning == "Lock","real lock")
	await capture("lock",["MISSILE LOCK","Recover"])
	tick(12)
	check(game.team_state.me.warning == "Missile","real missile")
	check(enemy.id in game.team_state.sightings,"visible carrier on radar")
	var center := hud.missile_anchor("MISSILE INBOUND",[])
	var obstruction := Rect2(center-Vector2(90,15),Vector2(180,30))
	var shifted := hud.missile_anchor("MISSILE INBOUND",[obstruction])
	check(absf(shifted.x-center.x)>210 and shifted.y == center.y,"missile clears a centered pilot")
	for mode in ["standard","reduced","minimal"]:
		game.team_view.options.minimal = mode == "minimal"
		game.team_view.options.reduced = mode == "reduced"
		await capture(mode,["MISSILE INBOUND","Recover","HP",game.team_state.me.weapon])
	match_state.combat._damage(ally,enemy,200.)
	tick()
	check(match_state.carriers == [0,1],"home flag recovered")
	await capture("recovered",["Return to base","Hammer returned"])
	check("CAPTURE" in zone.get_node("Objective").text,"ring unlocks on return")
	game.team_view.present_flags(game.team_state,2.1)
	check(game.team_view.flag_returns[0] == 0.,"return cue expires")
	match_state.timer = 1
	game.pilot.position = match_state.BASES[0]
	tick()
	check(game.team_state.final_score == [1,0],"score on final tick")
	await capture("score",["Victory","captures"])
	check(not zone.visible,"hide ring at results")
	var view = game.team_view
	check(view.flag_returns == [0.,0.] and view.flag_holders == [0,0],"result clears cues")
	game.team_action("rematch")
	enemy.body.position = match_state.BASES[0]
	tick()
	view.present_flags(game.team_state,.016)
	check(view.flag_holders[0] == enemy.id,"new theft")
	match_state.leave(enemy.id)
	tick()
	view.present_flags(game.team_state,.016)
	check(view.flag_returns[0] > 0,"disconnect returns flag")
	view.clear()
	view.present_flags(game.team_state,.016)
	check(view.flag_returns == [0.,0.] and view.flag_holders == [0,0],"fresh client cannot replay returns")
	game.queue_free()
	await process_frame
	await create_timer(.3).timeout
	print("HUD ACCESSIBILITY COMPLETE failures=",failures)
	quit(1 if failures else 0)
