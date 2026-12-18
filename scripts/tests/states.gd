# Render synthetic HUD states under X11. Flight physics is checked separately.
extends SceneTree
var game

func snap(label: String):
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png("user://"+label+".png")
	assert(result == OK)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.create_lobby()
	game.add_bot(1,"Hacker")
	game.team_action("select_room",{"mode":"ctf","map":0})
	game.panel.launch.pressed.emit()
	for i in 6: await physics_frame
	game.set_physics_process(false)
	var p = game.pilot
	var state: Dictionary = game.team_state
	var mine: Dictionary = state.players[1]
	var view = game.team_view
	state.carriers = [game.bots.keys()[0],1]
	mine.burning = 1./60
	mine.shield = 1./60
	p.hp = p.boost_cost
	state.me.warning = "Missile"
	for mode in ["normal","reduced","minimal"]:
		view.options.reduced = mode == "reduced"
		view.options.minimal = mode == "minimal"
		await snap("warning-"+mode)
	view.options.minimal = false
	mine.erase("burning")
	mine.shield = 0.
	state.me.warning = ""
	p.hp = 100
	for label in ["jump","fall","glide","brake","fold","wall","land"]:
		p.ground = label == "land"
		p.deployed = label in ["glide","brake"]
		p.wall_normal = Vector3.RIGHT if label == "wall" else Vector3.ZERO
		p.velocity = Vector3(0,10 if label == "jump" else -3, -10 if label == "brake" else -20)
		if p.ground: p.velocity = Vector3.ZERO
		for stamina in [p.STAMINA_MAX,45]:
			p.stamina = stamina
			await snap(label+"-"+str(stamina))
	game.queue_free()
	await create_timer(.3).timeout
	print("STATES COMPLETE")
	quit()
