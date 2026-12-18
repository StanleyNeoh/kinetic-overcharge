extends "package_recovery.gd"

var host
var guest
var remote: int
var checks := 0

func show_pose(mode: String, wall := Vector3.ZERO) -> bool:
	for id in host.roster:
		var body = host.roster[id]
		body.position = Vector3(0,80,6 if id == 1 else -6)
		host.headings[id] = 0. if id == 1 else PI
		body.ground = mode == "crouch"
		body.crouched = body.ground
		body.deployed = mode == "glide"
		body.velocity = Vector3.FORWARD*(4 if body.ground else 16)
		body.wall_normal = wall
		body.wall_grace = .1 if mode == "release" else 0.
	host.apply_team_state(host.view_for(1))
	for i in 60:
		if i % 3 == 0:
			host.chase_ticks += 3
			host.send_team_state(remote,host.view_for(remote))
		await physics_frame
		if guest.last_team_tick >= host.chase_ticks: break
	if guest.last_team_tick < host.chase_ticks: return false
	for game in [host,guest]:
		var id := remote if game == host else 1
		game.team_view.refresh(.016)
		var model = game.team_view.suits[id]
		var start: float = model.stride
		for i in 15: game.team_view.refresh(1./60.)
		var up: Vector3 = model.transform.basis*model.spine.transform.basis.y
		var distance: float = model.spine.position.y
		if model.role != host.teams.players[id].role: return false
		if mode == "wall":
			if up.dot(wall) < .4 or model.stride <= start: return false
		elif model.wall_lean != Vector3.ZERO: return false
		if mode == "crouch" and (distance > -.45 or model.knees[0].rotation.x > -2.): return false
		if absf(model.spread-float(mode == "glide")) > .001: return false
		checks += 1
	print("PASS ",mode)
	return true

func _initialize():
	await physics_frame
	host = client()
	guest = client()
	host.code.text = Crypto.new().generate_random_bytes(8).hex_encode()
	guest.code.text = host.code.text
	host.host()
	host.team_action("sandbox")
	guest.join_room()
	if not await wait_for_state(func(): return guest.team_state.get("players",{}).size() == 2,"pair"): return
	remote = guest.multiplayer.get_unique_id()
	for game in [host,guest]:
		game.set_physics_process(false)
		game.team_view.refresh(.016)
	for role in ["Hacker","Operator","Rogue"]:
		for id in host.roster:
			host.teams.action(id,"class",{"role":role})
			if host.teams.players[id].role != role:
				quit(1)
				return
		for entry in [["glide"],["fold"],["crouch"],["wall",Vector3.LEFT],["wall",Vector3.RIGHT],["release",Vector3.RIGHT]]:
			if not await show_pose(entry[0],entry[1] if entry.size() > 1 else Vector3.ZERO):
				printerr("FAIL ",role," ",entry[0])
				quit(1)
				return
	guest.offline("")
	host.offline("")
	await create_timer(.3).timeout
	print("PACKAGED MOTION passed checks=",checks)
	quit()
