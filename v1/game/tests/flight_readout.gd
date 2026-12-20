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
	game.offline("")
	game.show_menu(false)
	var p = game.pilot
	game.team_view.options.minimal = false
	p.position = Vector3(0,40,96)
	p.outside = 3.-1./60
	for label in ["RISING","FREE FALL","GLIDE","AIR BRAKE","FOLDED","WALL RUN","GROUND"]:
		p.ground = label == "GROUND"
		p.deployed = label in ["GLIDE","AIR BRAKE"]
		p.motion_flags = p.BRAKE if label == "AIR BRAKE" else 0
		p.wall_normal = Vector3.RIGHT if label == "WALL RUN" else Vector3.ZERO
		p.velocity = Vector3(0,15 if label == "RISING" else -3,-200)
		if p.ground: p.velocity = Vector3.ZERO
		var expected: String = "FREE FALL" if label == "FOLDED" else label
		for stamina in [45,p.STAMINA_MAX]:
			p.stamina = stamina
			await capture(label+"-"+str(stamina),[expected,"STAMINA","RETURN   /   0.1","m/s"])
	game.queue_free()
	await create_timer(.3).timeout
	print("FLIGHT READOUT failures=",failures)
	quit(int(failures>0))
