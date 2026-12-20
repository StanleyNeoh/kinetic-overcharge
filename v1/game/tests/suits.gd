extends SceneTree

const Suit = preload("res://flight_suit.gd")

func _initialize():
	await process_frame
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.85
	camera.position = Vector3(0,0,-6)
	camera.rotation.y = PI
	var light := DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees = Vector3(-35,155,0)
	light.light_energy = 1.3
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("263347")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = .65
	camera.environment = env
	for side in 2:
		for i in 3:
			var p := {"role":["Hacker","Operator","Rogue"][i],"team":side,
				"position":Vector3((1-i)*2,1.32-side*2.28,0),"velocity":Vector3.ZERO,
				"axis":Vector3.FORWARD,"yaw":side*(PI+.58),"deployed":false,"ground":true,
				"freeze":0.,"pulse_seq":0,"redirect_seq":0,"armor":0.,"shield":0.,"recovery":0.}
			var suit := Suit.new(p)
			root.add_child(suit)
			suit.pose(p,1.,true,false)
			for panel in suit.panels:
				assert(panel.material_overlay == suit.outline)
			suit.pose(p,1.,false,false,true)
			for panel in suit.panels: assert(panel.material_overlay == suit.highlight)
			suit.pose(p,1.,false,false)
			for panel in suit.panels: assert(panel.material_overlay == null)
			assert(suit.spine.transform.is_finite())
			p.deployed = true
			p.ground = false
			suit.pose(p,1.,false,false)
			for wing in suit.wings: assert(wing.scale.x > 1.4)
			p.deployed = false
			p.ground = true
			suit.pose(p,1.,false,false)
			for wing in suit.wings: assert(wing.scale.is_equal_approx(Vector3.ONE))
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://suits.png")
	print("SUITS OK")
	quit()
