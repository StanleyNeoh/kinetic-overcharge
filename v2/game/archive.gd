extends Control

const Assets = preload("res://assets.gd")
const Style = preload("res://ui_style.gd")
const GalleryPilot = preload("res://hero_pose.gd")
const STANCES := ["Portrait","Standing","Wings"]
const UNIFORMS := ["Original","Blue","Red"]
const MOTIVES := {"Hacker":"JUSTICE","Operator":"ORDER","Rogue":"FREEDOM"}
const BIOS := {
	"Hacker":"An experimental scientist who challenges protocol. She marks threats with beacons and misdirects rivals with smoke or a switching clone.",
	"Operator":"The safety engineer behind the containment system. He brings heavy firepower and a deployable sentry.",
	"Rogue":"A test pilot who pushes past flight limits. He turns a thrown coin into a second shot."
}
var ui
var opener: Button
var art := Control.new()
var pilots := Control.new()
var sections := {}
var section := "Pilots"
var index := 0
var picture := TextureRect.new()
var title: Label
var counter: Label
var full := TextureRect.new()
var expand: Button
var roles := {}
var uniforms := []
var poses := []
var role := "Hacker"
var team := 2
var stance := 0
var profile: Label
var nameplate: Label
var bio: Label
var equipment := []
var frame := SubViewportContainer.new()
var camera := Camera3D.new()
var model := GalleryPilot.new()
var dragging := false

func setup(hangar):
	ui = hangar
	ui.place(ui.stage,self,0,0,1280,720)
	draw.connect(Style.header.bind(self))
	for page in [art,pilots]:
		ui.place(self,page,0,0,1280,720)
		ui.button(page,"Back to home",1066,26,170,43,close)
	ui.label(art,"CONCEPT ART",44,19,380,37,Style.PAPER).add_theme_font_override("font",Style.display())
	for key in ["Pilots","Arenas","Equipment"]:
		sections[key] = ui.button(art,key,410+sections.size()*154,25,143,44,browse.bind(key,0),17)
	ui.place(art,picture,40,112,1200,494)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	picture.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: enlarge())
	counter = ui.label(art,"",45,638,110,20,Style.GOLD,true)
	title = ui.label(art,"",168,633,465,26,Style.PAPER,true)
	expand = ui.button(art,"Full view",693,631,157,48,enlarge)
	ui.button(art,"<   Previous",880,631,169,48,step.bind(-1))
	ui.button(art,"Next   >",1060,631,176,48,step.bind(1))
	art.draw.connect(func(): art.draw_line(Vector2(42,617),Vector2(1238,617),Style.SLATE,2))
	ui.place(self,full,0,0,1280,720)
	full.draw.connect(func():
		if not picture.texture: return
		full.draw_rect(Rect2(Vector2.ZERO,full.size),Color("090912"),true)
		var scale := minf(full.size.x/picture.texture.get_width(),full.size.y/picture.texture.get_height())
		var fit := picture.texture.get_size()*scale
		full.draw_texture_rect(picture.texture,Rect2((full.size-fit)*.5,fit),false))
	full.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	full.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: collapse())
	full.hide()
	build_pilots()
	hide()

func show_art(button: Button):
	opener = button
	pilots.hide()
	art.show()
	show()
	browse(section,index)
	sections[section].grab_focus()

func browse(key: String, n: int):
	section = key
	var items := Assets.collection(section)
	index = posmod(n,items.size())
	for tab in sections: ui.mark_selection(sections[tab],tab==section)
	counter.text = "%02d   /   %02d"%[index+1,items.size()]
	var item: String = items.keys()[index]
	title.text = Assets.PILOT_NAMES[item]+"   /   "+item if item in Assets.ROLES else item
	picture.texture = Assets.painting(items[item])
	if full.visible: full.queue_redraw()

func step(direction: int):
	browse(section,index+direction)

func enlarge():
	art.hide()
	full.show()
	full.queue_redraw()

func collapse():
	full.hide()
	art.show()
	expand.grab_focus()

func _input(event: InputEvent):
	if not is_visible_in_tree(): return
	if full.visible:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
			collapse()
		elif event.is_action_pressed("ui_left"): step(-1)
		elif event.is_action_pressed("ui_right"): step(1)
		else: return
		get_viewport().set_input_as_handled()
	elif art.visible and event is InputEventKey and event.pressed and event.keycode in [KEY_LEFT,KEY_RIGHT]:
		step(-1 if event.keycode==KEY_LEFT else 1)
		get_viewport().set_input_as_handled()

func build_pilots():
	ui.label(pilots,"PILOT SHOWCASE",44,19,370,37,Style.PAPER).add_theme_font_override("font",Style.display())
	for key in Assets.ROLES:
		roles[key] = ui.button(pilots,Assets.first_name(key),410+roles.size()*154,25,143,44,inspect.bind(key),17)
		roles[key].accessibility_name = Assets.PILOT_NAMES[key]+", "+key
	pilots.draw.connect(draw_stage)
	ui.place(pilots,frame,25,100,678,501)
	frame.stretch = true
	frame.mouse_default_cursor_shape = CURSOR_DRAG
	frame.gui_input.connect(rotate_pilot)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_4X
	frame.add_child(viewport)
	viewport.add_child(camera)
	camera.fov = 30
	viewport.add_child(model)
	for dir in [Vector3(-1,2,3),Vector3(2,1,-2),Vector3(1,-1,1)]:
		var light := DirectionalLight3D.new()
		viewport.add_child(light)
		light.position = dir
		light.look_at(Vector3.ZERO)
		light.light_color = Color("98deff") if dir.z < 0 else Style.PAPER
		light.light_energy = 1.32 if dir.y>0 else .45
	var rim := MeshInstance3D.new()
	rim.mesh = QuadMesh.new()
	rim.mesh.size = Vector2(2,2)
	rim.extra_cull_margin = 10
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://contour.gdshader")
	rim.material_override = shader
	camera.add_child(rim)
	rim.position.z = -1.
	ui.button(pilots,"<",72,320,44,54,turn.bind(-PI/4),22)
	ui.button(pilots,">",612,320,44,54,turn.bind(PI/4),22)
	for i in 3:
		poses.append(ui.button(pilots,STANCES[i],104+i*180,622,163,48,pose.bind(i)))
		uniforms.append(ui.button(pilots,UNIFORMS[i],736+164*i,523,151,44,uniform.bind(posmod(i-1,3))))
	profile = ui.label(pilots,"",736,181,460,17,Style.GOLD,true)
	nameplate = ui.label(pilots,"",730,112,485,50,Style.PAPER)
	nameplate.add_theme_font_override("font",Style.display())
	bio = ui.label(pilots,"",736,215,474,17,Style.MUTED)
	for i in 2:
		equipment.append(ui.label(pilots,"",736,324+i*54,486,19,Style.PAPER,true))
	ui.label(pilots,"03     GRAPPLE",736,432,480,19,Style.MUTED,true)
	ui.label(pilots,"UNIFORM",736,489,480,15,Style.GOLD,true)
	ui.label(pilots,"Choose your pilot in the lobby or Practice.",736,630,482,17,Style.MUTED)

func draw_stage():
	Style.stripe(pilots,68,116,478,476,114,Color("252538"))
	for i in 3: Style.stripe(pilots,88+i*54,116,38,476,114,Color("393546"))
	pilots.draw_circle(Vector2(365,352),202,Color("4f495b"),false,2.,true)
	pilots.draw_circle(Vector2(365,352),183,Color("443f52"),false,1.,true)
	Style.bars(pilots,491,576,5,Style.GOLD)
	for y in [308,362,416,470]: pilots.draw_line(Vector2(736,y),Vector2(1214,y),Style.SLATE,2)

func show_pilots(button: Button):
	opener = button
	art.hide()
	pilots.show()
	show()
	inspect(ui.kit.role)
	roles[role].grab_focus()

func inspect(key: String):
	role = key
	for tab in roles: ui.mark_selection(roles[tab],tab==key)
	nameplate.text = Assets.PILOT_NAMES[role].to_upper()
	profile.text = role.to_upper()+"    /    "+MOTIVES[key]
	profile.add_theme_color_override("font_color",ui.PROFILE[role][5])
	bio.text = BIOS[role]
	for i in 2:
		equipment[i].text = "0%d     %s    /    %s"%[i+1,ui.kit.equipment_name(i+1,role),ui.PROFILE[role][1+i*2]]
		equipment[i].add_theme_color_override("font_color",ui.PROFILE[role][5])
		if i == 0 and ui.kit.equipment_name(1,role) == "Demolisher": equipment[i].text = "01     Demolisher    /    Proximity Mine"
		if i == 0 and ui.kit.equipment_name(1,role) == "Marksman rifle": equipment[i].text = "01     Marksman rifle    /    Mark for Death"
		if i == 1 and ui.kit.equipment_name(2,role) == "Autocannon": equipment[i].text = "02     Autocannon    /    Barrier dome"
		if i == 0 and ui.kit.equipment_name(1,role) == "Twin Fang": equipment[i].text = "01     Twin Fang    /    Vaulting Cut"
		if i == 1 and role == "Rogue":
			var sidearm: String = ui.kit.revolver()
			equipment[i].text = "02     %s    /    %s"%[sidearm,Assets.SIDEARM_ABILITIES[sidearm]]
		if i == 1 and ui.kit.equipment_name(2,role) == "Mirage":
			equipment[i].text = "02     Mirage SMG    /    Body switch"
	model.turn = -.24
	pose(stance)

func uniform(value: int):
	team = value
	pose(stance)

func pose(i: int):
	stance = i
	for n in 3:
		ui.mark_selection(uniforms[n],n==(team+1)%3)
		ui.mark_selection(poses[n],n==stance)
	model.pose(role,team,STANCES[i])
	var head: float = {"Hacker":1.4,"Operator":1.71,"Rogue":1.54}[role]
	camera.position = Vector3(0,head,1.72) if i==0 else Vector3(0,1.1,5.3 if i==2 else 4.37)
	camera.look_at(Vector3(0,head if i==0 else 1.,0))

func rotate_pilot(event: InputEvent):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT: dragging = event.pressed
	if event is InputEventMouseMotion and dragging: turn(event.relative.x*.012)

func turn(angle: float):
	model.turn += angle
	model.rotation.y = model.turn

func close():
	if full.visible:
		collapse()
		return
	picture.texture = null
	hide()
	ui.choices.show()
	opener.grab_focus()
