extends SceneTree

var game
var failures := 0

func check(ok: bool,reason: String):
	if not ok:
		failures += 1
		printerr("FAIL ",reason)

func step(n := 1):
	for i in n: game._physics_process(1./60)

func capture(page: String):
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://training-"+page+".png")

func check_swing(run):
	var corner: Dictionary = run.course.legs[1]
	var pilot = game.pilot
	pilot.position = corner.start+Vector3.UP*4
	var anchor: Vector3 = corner.start+Vector3(13,19,-22)
	var aim: Vector3 = (pilot.position+pilot.eye_offset).direction_to(anchor)
	for i in 6:
		var flags: int = pilot.UTILITY | (pilot.USE_TOOL if i==0 else 0)
		pilot.step([atan2(-aim.x,-aim.z),asin(aim.y),Vector2.ZERO,flags])
	check(pilot.tethered and pilot.anchor_id==0,"corner facade catches a real hook")
	pilot.velocity = Vector3.FORWARD*24
	for i in 24: pilot.step([0.,0.,Vector2.ZERO,pilot.UTILITY | pilot.REEL])
	check(pilot.velocity.x>0,"swing redirects velocity around tower")
	pilot.step([0.,0.,Vector2.ZERO,pilot.UTILITY | pilot.RELEASE_TOOL])
	check(not pilot.tethered and pilot.velocity.length()>10,"release carries speed")
	pilot.reset()

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.go_home()
	game.inventory.role = "Hacker"
	var h = game.hangar
	h.select_mode("solo")
	h.deploy()
	var ui = h.practice
	await capture("menu")
	ui.config.scored = false
	ui.start()
	await physics_frame
	step(4)
	check(game.bots.size()==32 and game.teams.players[2].alive,"target population")
	game.team_action("charge")
	game.team_action("release_charge")
	step()
	check(game.roster[2].hp==75,"first dummy takes real shot")
	var flyer = game.training.targets.paths[8]
	flyer.time = 2.4
	step()
	check(not game.teams.players[8].alive,"flyby exits")
	step(26)
	check(game.teams.players[8].alive,"flyby returns")
	game.toggle_training()
	game.restart_practice()
	check(not game.pilot.safe,"impact setting retained")
	game.training_menu()
	ui.config.count = 0
	ui.start()
	step()
	check(game.bots.is_empty(),"clear field")
	game.training_menu()
	for index in range(1,9):
		ui.choose(index)
		ui.config.scored = index==4
		ui.start()
		await physics_frame
		var run = game.training
		step(4)
		await capture(str(index))
		if index<4:
			step(150)
			run.ticks = run.limit-1
			step()
		else:
			check(run.course.legs.size()==(16 if index==8 else 10),"route length")
			if index==5: check_swing(run)
			for leg in run.course.legs:
				for pos in leg.path:
					check(game.pilot.ray(pos-Vector3.UP*.8,pos+Vector3.UP*.8).is_empty(),"clear marker "+leg.name)
			game.pilot.position.y -= 45
			step()
			check(run.retries==1,"fall resets")
			for leg in run.course.legs:
				for pos in leg.path:
					game.pilot.position = pos
					game.pilot.velocity = Vector3.ZERO
					step()
				check(run.recalled and not run.finished,"exit denied with enemies")
				for id in game.bots:
					var p = game.teams.players[id]
					game.teams.combat._damage(game.teams.players[1],p,200.)
				step()
			check(run.kills==run.course.legs.size()*3,"all kills counted")
		check(run.finished,"finish map %d"%index)
		await process_frame
		await process_frame
		check(game.training==null and ui.visible,"results and cleanup")
		if index==4:
			ui.start()
			check(game.training.best>0 and game.training.previous.size()==10,"saved record and splits")
			game.training_menu()
		if index==8: await capture("results")
		print("Checked map ",index)
	game.queue_free()
	await create_timer(.3).timeout
	print("TRAINING failures=",failures)
	quit(int(failures>0))
