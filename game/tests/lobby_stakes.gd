extends SceneTree
var failures := 0

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	for seats in [[1,1],[1,3],[2,2],[4,4]]:
		for reserves in [0,5]:
			game.create_lobby()
			for side in 2:
				for index in seats[side]-int(side == 0):
					game.add_bot(side)
			game.teams.settings.respawns = reserves
			game.publish_lobby()
			var hint: String = game.panel.status.text
			game.panel.launch.pressed.emit()
			var lives: Array = game.team_state.effective
			var expected := "%d vs %d" % seats
			var totals := "%d vs %d lives" % lives
			if expected not in hint or totals not in hint or ("Uneven" in hint) != (seats[0] != seats[1]):
				printerr("FAIL ",hint," expected ",expected," with ",totals)
				failures += 1
			await process_frame
	game.queue_free()
	await process_frame
	print("LOBBY COMPLETE failures=",failures)
	quit(1 if failures else 0)
