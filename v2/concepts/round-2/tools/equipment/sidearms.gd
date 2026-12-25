extends SceneTree

const PAIRS := {"sidearms":["frontier","revolver"],"ordnance":["grenade","web"],"mobility":["wings","winch"]}
var pair := "sidearms"
const PANEL := Vector2i(960,560)
var sheet := Control.new()
var shots: Array[SubViewport] = []
var folder: String

func _initialize():
	call_deferred("render")

func prop(key: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var error := doc.append_from_file(folder.path_join(key+".glb"),state)
	assert(error == OK)
	return doc.generate_scene(state)

func photograph(key: String):
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.size = PANEL*2
	viewport.msaa_3d = Viewport.MSAA_4X
	root.add_child(viewport)
	shots.append(viewport)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = {"grenade":.57,"web":.57,"wings":1.19,"winch":.67}.get(key,.307)
	cam.position.z = 2.
	cam.environment = Environment.new()
	cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color = Color("fff4fa")
	cam.environment.ambient_light_energy = .95
	viewport.add_child(cam)
	for position in [Vector3(-1,3,2),Vector3(2,2,-3),Vector3(-3,-1,1)]:
		var light := DirectionalLight3D.new()
		viewport.add_child(light)
		light.position = position
		light.look_at(Vector3.ZERO)
		light.light_energy = 1.35 if position.y > 0 else .35
	var gun := prop(key)
	viewport.add_child(gun)
	if pair != "sidearms":
		gun.rotation = Vector3(.27,.5,-.32) if pair == "ordnance" else Vector3(.28,.22,-.08)
		if pair == "mobility": gun.position.y = -.095 if key == "wings" else -.05
		return
	gun.rotation = Vector3(.24,.3,-.09)
	gun.position = Vector3(.122 if key == "frontier" else .099,.053,0.)
	if key != "frontier": return
	var token := prop("coin")
	viewport.add_child(token)
	token.position = Vector3(-.138,-.068,0)
	token.rotation = Vector3(-.32,.47,.31)
	token.scale *= 1.38

func paint():
	for i in 2:
		sheet.draw_set_transform(Vector2(PANEL.x*i,0))
		var rect := Rect2(Vector2.ZERO,PANEL)
		var ink := Color("241c34")
		var accent := Color("eaa34e") if not i else Color("8075ba")
		sheet.draw_rect(rect,Color("fae7ca") if not i else Color("e2ddf6"))
		for n in 44:
			for m in 25:
				var p := Vector2(n*22+8,m*22+10)
				var r := (p.x-p.y-380.)*.009
				if r>0: sheet.draw_circle(p,r,Color(accent,.45),true,-1.,true)
		for n in 6:
			var x := 395.+n*25
			sheet.draw_line(Vector2(x,554),Vector2(x+22,516),accent,10,true)
		var shot := shots[i].get_texture()
		sheet.draw_texture_rect(shot,Rect2(Vector2(11,19),PANEL),false,Color(ink,.23))
		for d in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			sheet.draw_texture_rect(shot,Rect2(d*2.5,PANEL),false,Color.BLACK)
		sheet.draw_texture_rect(shot,rect,false)
		if i or pair != "sidearms": continue
		var star := PackedVector2Array()
		for n in 8:
			var radius := 9. if n%2 else 43.
			star.append(Vector2(181,345)+Vector2.UP.rotated(n*PI/4+.22)*radius)
		sheet.draw_colored_polygon(star,Color("fffef3"))

func render():
	folder = OS.get_cmdline_user_args()[0]
	assert(root.size == Vector2i(PANEL.x*2,PANEL.y))
	if OS.get_cmdline_user_args().size()>1: pair = OS.get_cmdline_user_args()[1]
	for key in PAIRS[pair]: photograph(key)
	root.add_child(sheet)
	sheet.draw.connect(paint)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	for shot in shots:
		assert(shot.get_texture().get_image().get_used_rect().size.x > PANEL.x*.65)
	var art := root.get_texture().get_image()
	art.convert(Image.FORMAT_RGB8)
	var result := art.save_png(folder.path_join(pair+".png"))
	print(pair," sheet ",art.get_size()," ",error_string(result))
	quit(result)
