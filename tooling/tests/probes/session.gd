extends SceneTree
var g
func snap(label):
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_png("user://"+label+".png")
	print(label," phase=",g.teams.phase," menu=",g.menu," roster=",g.team_view.open," focus=",root.gui_get_focus_owner())
func _initialize():
	await process_frame
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.go_home()
	g.hangar.select_role("Operator")
	await snap("operator")
	g.hangar.select_role("Rogue")
	await snap("rogue")
	g.hangar.deploy()
	g.team_action("select_room",{"mode":"pursuit","map":0})
	await snap("chase")
	g.team_action("select_room",{"mode":"lts","map":0})
	g.add_bot(1,"Operator")
	g.add_bot(1,"Hacker")
	g.add_bot(1,"Rogue")
	g.publish_lobby()
	await snap("uneven")
	g.panel.launch.pressed.emit()
	await snap("spawn")
	g.pilot.hp=0
	await snap("respawn")
	g.teams.pool=[0,0]
	g.teams.players[1].respawn=0
	await snap("result")
	g.team_view.toggle()
	await snap("rematch")
	g.team_view.sheet.start.pressed.emit()
	await snap("restart")
	if g.team_view.open: g.team_view.toggle()
	g.team_action("lobby")
	g.team_action("select_room",{"mode":"ctf","map":0})
	g.panel.launch.pressed.emit()
	await snap("ctf")
	g.show_menu(true)
	await snap("pause")
	g.go_home()
	g.queue_free()
	await create_timer(.3).timeout
	quit()
