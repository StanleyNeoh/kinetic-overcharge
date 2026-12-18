extends "package_recovery.gd"

# Other peers must not draw their copy of the guest in its own camera.
func background_peer():
	var branch := SubViewport.new()
	branch.size = root.size
	branch.own_world_3d = true
	branch.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var game = load("res://main.tscn").instantiate()
	branch.add_child(game)
	game.address.text = "127.0.0.1"
	return game

func _initialize():
	await physics_frame
	var host = background_peer()
	var guest = client()
	var second = background_peer()
	var code := Crypto.new().generate_random_bytes(8).hex_encode()
	for game in [host,guest,second]:
		game.code.text = code
		# A rendered process shares one profile. Give each peer its own
		# temporary room identity, just as independent profiles would.
		var key: String = (game.address.text+"|"+code).sha256_text()
		game.credentials[key] = Crypto.new().generate_random_bytes(32).hex_encode()
		game.team_view.options.master = 0
		game.team_view.apply()
	host.host()
	host.team_action("sandbox")
	guest.join_room()
	if not await wait_for_state(func(): return guest.team_state.get("players",{}).size() == 2,"first guest"): return
	second.join_room()
	if not await wait_for_state(func(): return second.team_state.get("players",{}).size() == 3,"second guest"): return
	guest.camera.make_current()
	var id: int = guest.multiplayer.get_unique_id()
	var ally: int = second.multiplayer.get_unique_id()
	var pilot: Dictionary = host.teams.players[id]
	if pilot.team != 1 or host.teams.players[ally].team != 0:
		quit(1)
		return
	host.pilot.position = Vector3(0,12.903,-88.5)
	host.roster[ally].position = Vector3(0,12.903,-95)
	host.teams._death(pilot)
	if not await wait_for_state(func(): return not guest.team_state.players[id].alive,"death received"): return
	pilot.respawn = 1
	if not await wait_for_state(func(): return guest.team_state.players[id].alive and guest.pilot.position.y < 1. and guest.pilot.position.distance_to(pilot.body.position)<.1,"return reconciled"): return
	var at: Vector3 = guest.pilot.position
	if absf(at.x) < 20 or absf(at.z+96) > .1 or guest.pilot.hp != 100.:
		printerr("FAIL unexpected return ",at)
		quit(1)
		return
	guest.yaw = PI
	guest.pitch = 0.
	for i in 10: await physics_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://reserve-%d.png"%host.arena_id)
	Input.action_press("forward")
	for i in 110: await physics_frame
	Input.action_release("forward")
	if not await wait_for_state(func(): return guest.pilot.position.z > -82 and pilot.body.position.z > -82,"clear exit"): return
	for game in [guest,second,host]: game.offline("")
	await create_timer(.3).timeout
	print("PACKAGED SPAWN passed at=",at)
	quit()
