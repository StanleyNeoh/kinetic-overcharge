extends SceneTree

const Combat = preload("res://team_combat.gd")
const Shot = Combat.Shot

func capture(label: String):
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://fx_"+label+".png")

func _initialize():
	await physics_frame
	preload("res://billow.gdshader").get_shader_uniform_list()
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	game.inventory.role = "Hacker"
	game.inventory.slots.Hacker = 1
	game.offline("")
	game.start_practice(false)
	for i in 10: game._physics_process(1./60.)
	for i in 15: await process_frame
	game.team_action("fire")
	game._physics_process(1./60.)
	var shot: Array = game.team_state.players[1].shot
	assert(shot[Shot.HIT] and shot[Shot.END].distance_to(game.teams.players[2].body.position)<.9)
	for i in 3: await process_frame
	await capture("fire")
	for i in 30: game._physics_process(1./60.)
	assert(not game.team_state.players[1].has("shot"))
	game.team_view.pulse(Vector3(2,1,33),Color("79eafa"))
	for i in 8: await process_frame
	await capture("boost")
	game.teams.combat.clouds.append({"position":Vector3(4,1,28),"radius":6,"team":1,"time":240})
	game._physics_process(1./60.)
	assert(2 in game.team_state.me.obscured and 3 in game.team_state.me.obscured)
	for i in 30: await process_frame
	await capture("smoke")
	game.team_view.options.reduced = true
	game.team_view.options.dim = true
	game.teams.combat.clouds[0].position = game.pilot.position
	game._physics_process(1./60.)
	assert(game.team_state.me.blind > 0)
	await process_frame
	await capture("inside")
	game.teams.combat.clouds[0].team = 0
	game.teams.combat.clouds[0].position = Vector3(4,1,28)
	for i in 62: game._physics_process(1./60.)
	assert(game.team_state.me.obscured.is_empty())
	await process_frame
	await capture("friendly")
	if not check_bursts(game):
		quit(1)
		return
	check_packet_size(game)
	game.go_home()
	await process_frame
	print("FLIGHT FX COMPLETE")
	quit()

func check_bursts(game) -> bool:
	game.team_action("class",{"role":"Operator"})
	game.team_view.select_slot(1)
	for i in 3:
		game.team_action("ability")
		game._physics_process(1./60.)
	var armored: Dictionary = game.team_state.players[1]
	for i in 45:
		game._physics_process(1./60.)
		if game.team_state.players[1].has("bursts"): break
	var first: Dictionary = game.team_state.players[1]
	for i in 2: game._physics_process(1./60.)
	var next: Dictionary = game.team_state.players[1]
	var fx = preload("res://flight_fx.gd").new()
	fx.active = true
	# One guest snapshot spans both detonations. Repeat it and replay the older one.
	fx.combat(1,armored,true,false)
	var before: int = fx.events.size()
	fx.combat(1,next,true,false)
	fx.combat(1,next,true,false)
	fx.combat(1,first,true,false)
	var observed: int = fx.events.size() - before
	fx.free()
	if observed != 2:
		printerr("Expected two Lightning bursts, saw ",observed)
		return false
	for i in 10: game._physics_process(1./60.)
	if game.team_state.players[1].has("bursts"):
		printerr("Expired bursts remained in snapshot")
		return false
	return true

func check_packet_size(game):
	game.teams.settings.size = 4
	for id in range(4,9):
		var body = preload("res://pilot.gd").new()
		game.add_child(body)
		game.roster[id] = body
		game.teams.join(id,body,str(id))
	var state: Dictionary = game.view_for(1)
	assert(state.players.size() == 8)
	var before := var_to_bytes(state).compress(game.CODEC).size()
	for id in state.players:
		var p: Dictionary = state.players[id]
		var end: Vector3 = p.position+Vector3.FORWARD.rotated(Vector3.UP,id*.5)*75
		p.shot = [id,p.position,end,"Repeater",true]
		p.bursts = []
		for i in Combat.MAX_BURSTS:
			p.bursts.append([id+i,end+Vector3.UP*i,"Lightning"])
	var after := var_to_bytes(state).compress(game.CODEC).size()
	print("8 pilots, compressed bytes before/after simultaneous effects ",before," / ",after)
	assert(after < game.PART_BYTES*game.MAX_PARTS)
