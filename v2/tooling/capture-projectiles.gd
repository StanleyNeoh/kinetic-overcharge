extends SceneTree

# Compare the same ten frames across two game trees with the same renderer.
func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].is_absolute_path() or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		printerr("Pass an absolute capture directory after --")
		quit(1)
		return
	var dir := args[0]
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.arena.hide()
	game.hud.hide()
	game.panel.hide()
	var view = game.team_view
	view.set_process(false)
	view.emitter.hide()
	view.legs.hide()
	view.post.hide()
	var lamp := DirectionalLight3D.new()
	game.add_child(lamp)
	lamp.rotation=Vector3(-.8,-.5,.25)
	lamp.light_energy=1.75
	game.camera.position = Vector3(0,1.6,0)
	game.camera.rotation = Vector3.ZERO
	game.camera.fov = 56.
	await process_frame
	for step in 10:
		var items := []
		var kinds := ["Mine","Grenade","Disc","Sentry","Mine","Disc","Grenade","Mine","Shell","Mine","Mine","Missile"]
		for i in kinds.size():
			var index := (i+step)%kinds.size()
			if step==3 or (step in [1,6,7] and index<4): continue
			var at := Vector3((index%6-2.5)*1.02,1.02+int(index/6)*1.16,-4.)
			var kind: String = kinds[index]
			var velocity := Vector3(.45,-.2,-.8).normalized()*5.
			var entry := {"kind":kind,"team":index%2,"position":at,"velocity":velocity,
				"landed":kind=="Mine" and (index!=0 or step%4>0),"normal":Vector3.UP if step==4 else Vector3(step*.018,1.,.15).normalized(),"armed":step%3==1,
				"yaw":step*.07,"age":step*.08,"spin":step*.4,"trail":PackedVector3Array([at-velocity*.09])}
			if kind=="Disc" and step in [6,8]:
				entry.rest_normal = Vector3.UP
			items.append(entry)
		if step==9: items.clear()
		view.fx.begin(view)
		view.volumes(view.orbs,items,step%2,false)
		view.fx.finish(1./60.)
		await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var path := dir.path_join("image%d.png"%step)
		if img.save_png(path)!=OK:
			quit(1)
			return
		print("FRAME ",step," models ",view.orbs.size(),
			" draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			" png ",FileAccess.get_sha256(path))
	game.free()
	await process_frame
	print("DISPLAY CHECK COMPLETE")
	quit()
