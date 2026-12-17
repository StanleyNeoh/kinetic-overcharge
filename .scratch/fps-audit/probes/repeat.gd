extends SceneTree
func _initialize():
	await physics_frame
	var g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.create_lobby()
	g.add_bot(1,"Rogue")
	g.teams.settings.respawns=0
	g.publish_lobby()
	g.panel.launch.pressed.emit()
	var id=g.bots.keys()[0]
	for i in 5:
		await physics_frame
		await physics_frame
		if i>0:
			for frame in 10: await process_frame
		var p=g.teams.players[id]
		var aim=(p.body.position+p.body.eye_offset).direction_to(g.pilot.position+Vector3.UP*.75)
		p.look=aim
		g.teams.action(id,"fire",{})
		for j in 4: await physics_frame
		print("End ",i+1," ",g.teams.phase," ",g.teams.result," kills=",p.kills," pending=",g.teams.players[1].respawn)
		if i<=1:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://sniped.png" if i==0 else "user://sniped_late.png")
		g.team_view.toggle()
		await process_frame
		g.team_view.sheet.start.pressed.emit()
		for j in 6: await physics_frame
		print("After rematch ",g.teams.phase," timer=",g.teams.timer," view=",g.team_view.sheet.title.text," open=",g.team_view.open," score=",p.kills)
		if g.team_view.open: g.team_view.toggle()
	g.queue_free()
	await create_timer(.3).timeout
	quit()
