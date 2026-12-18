extends "res://tests/hud_accessibility.gd"

class FlightRecorder extends Recorder:
	var paths := 0
	var aft := false
	var point := Vector2.ZERO

	func flight_path(velocity: Vector3):
		super.flight_path(velocity)
		paths += 1
		aft = (game.camera.basis.inverse()*velocity).z >= 0
		if not aft:
			point = game.camera.unproject_position(game.camera.position+velocity)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	game.hud.radar.free()
	game.hud.free()
	var marker := FlightRecorder.new()
	hud = marker
	game.hud = hud
	root.add_child(game)
	game.set_physics_process(false)
	game.offline("")
	game.show_menu(false)
	var view = game.team_view
	view.options.merge({"reduced":true,"dim":true,"numbers":false,"master":0,
		"weapon":false,"help":false,"steady":true,"minimal":false},true)
	view.apply()
	var p = game.pilot
	p.position = Vector3(0,50,70)
	p.deployed = true
	p.ground = false
	p.stamina = 130
	for direction in [Vector3(-60,0,-80),Vector3(60,0,-80),Vector3(0,0,100)]:
		p.velocity = direction
		for frame in 24:
			p.position += direction/60.0
			game.camera.position = p.position+p.eye_offset
			game.camera.rotation = Vector3(-.12,0,0)
			var before := marker.paths
			hud.queue_redraw()
			await RenderingServer.frame_post_draw
			check(marker.paths > before,"velocity marker drawn")
			check(marker.aft == (direction.z > 0),"rear indication")
			if not marker.aft:
				check(signf(marker.point.x-hud.size.x/2) == signf(direction.x),"lateral indication")
		var labels := ["100","GLIDE","HP","m/s"]
		if direction.z > 0: labels.append("AFT")
		await capture("drift-"+str(int(direction.x)),labels)
	game.queue_free()
	await create_timer(.3).timeout
	print("FLIGHT MARKERS COMPLETE failures=",failures)
	quit(int(failures>0))
