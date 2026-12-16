extends Control

const LIME := Color("ccff47")
const WHITE := Color("f1f8ff")
const DIM := Color("b5c7df")
const INK := Color("081321")
const ORANGE := Color("ff7845")
const MODES := {
	"solo":["Solo training","Try your class abilities on two practice targets. Switch classes at any time."],
	"bots":["Bot match","Fight alongside a bot in a 2v2 match. Each team shares two respawns."],
	"trial":["Time trial","Follow the lime gates in order. Move to start the clock."],
	"pursuit":["Pursuit","Tag the other pilot to reverse the chase. Two pilots, movement tools only."],
	"sandbox":["Team sandbox","Try both teams and class abilities. Press Tab for match settings."],
	"lts":["Last team standing","Share a pool of respawns. Eliminate the other team to win."],
	"elimination":["Elimination","One life per round. Stay alive and win the series."],
	"join":["Join room","Type or paste the 8-character code from your host."]
}
const PROFILE := {
	"Hacker":["Break up enemy flight and control the airspace.","Stall","Lock on to freeze a rival’s movement.","EMP","Force nearby pilots to fold their wings.",Color("54ebff")],
	"Operator":["Hold the front line with armor and sustained pressure.","Overcharge","Gain armor. Use again for lightning.","Lock-on","Track a target to launch a missile.",Color("ff9656")],
	"Rogue":["Turn mid-flight and hide your outline.","Redirect","Dash at 35 m/s or faster. Hide your outline for 3 s.","Smoke","Spend all charges on a smoke cloud.",Color("c89bff")]
}
const Catalog = preload("res://arena_catalog.gd")
const ARENA_PATH := "user://arena.cfg"
const MODIFIERS := ["Standard","Low gravity","Unlimited boost","Permanent wings","Grapple only","Launcher only"]
var gallery := Control.new()
var destinations := []
var arena_card: Button
var preview := TextureRect.new()
var waiting: Label
var arena_title: Label
var arena_action: Label
var arena_note: Label
var gallery_note: Label
var modifier: Button
var private_rule := 0
var game
var kit
var stage := Control.new()
var choices := Control.new()
var brief := Control.new()
var mode := "solo"
var code := LineEdit.new()
var host_note: Label
var summary: Label
var description: Label
var launch: Button
var enter: Button
var modes := {}
var courses := Control.new()
var course_buttons := []
var records := []
var course := 0
var classes := {}
var slots := []
var tools := []
var pilot_name: Label
var heading: Label
var profile_note: Label
var abilities := []
var keys: Label
var room_label: Label
var copy_code: Button
var back: Button
var briefing_note: Label
var ability_heading: Label
var model
var accent := LIME
var display_font := FontVariation.new()
var strong := FontVariation.new()

func place(parent: Control, item: Control, x: int, y: int, w: int, h: int):
	parent.add_child(item)
	item.position = Vector2(x,y)
	item.size = Vector2(w,h)

func label(parent: Control, words: String, x: int, y: int, width: int, px := 16, tint := WHITE, bold := false) -> Label:
	var node := Label.new()
	node.text = words
	node.add_theme_color_override("font_color",tint)
	node.add_theme_font_size_override("font_size",px)
	if bold: node.add_theme_font_override("font",strong)
	place(parent,node,x,y,width,0)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node

func button(parent: Control, words: String, x: int, y: int, width: int, height: int, action: Callable, px := 16) -> Button:
	var node := Button.new()
	node.text = words
	node.pressed.connect(action)
	node.add_theme_font_size_override("font_size",px)
	place(parent,node,x,y,width,height)
	return node

func highlight(node: Button, on: bool, tint := LIME):
	node.add_theme_stylebox_override("normal",game.panel.surface(tint if on else Color("192d45"),6))
	for key in ["font_color","font_focus_color"]:
		node.add_theme_color_override(key,INK if on else WHITE)

func setup(main):
	game = main
	kit = game.inventory
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = game.panel.theme.duplicate()
	strong.base_font = ThemeDB.fallback_font
	strong.variation_embolden = 0.7
	display_font.base_font = ThemeDB.fallback_font
	display_font.variation_transform = Transform2D(Vector2(0.92,0.18),Vector2(0,1),Vector2.ZERO)
	display_font.variation_embolden = 1.2
	theme.set_font("font","Button",strong)
	theme.set_stylebox("normal","Button",game.panel.surface(Color("192d45"),6))
	theme.set_stylebox("focus","Button",game.panel.surface(Color.TRANSPARENT,6,ORANGE))
	place(self,stage,0,0,1280,720)
	stage.draw.connect(backdrop)
	resized.connect(layout)
	layout()
	portrait()
	for page in [choices,brief]:
		place(stage,page,0,0,1280,720)
	pilot_name = label(stage,"",385,430,510,42,WHITE)
	pilot_name.add_theme_font_override("font",display_font)
	pilot_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label(choices,"KINETIC",94,20,232,34,WHITE).add_theme_font_override("font",display_font)
	label(choices,"OVERCHARGE",247,20,345,34,LIME).add_theme_font_override("font",display_font)
	button(choices,"Controls",983,24,135,39,controls)
	button(choices,"Quit",1126,24,106,39,get_tree().quit)
	label(choices,"01     /     GAME MODE",48,105,340,15,ORANGE,true)
	for id in MODES:
		var n := modes.size()
		var y := 143+n*42+(9 if n>=3 else 0)
		var row := button(choices,"   0%d      %s"%[n+1,MODES[id][0]],48,y,324,37,select_mode.bind(id),17)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		modes[id] = row
	summary = label(choices,"",48,498,322,17,DIM)
	place(choices,courses,48,493,324,139)
	label(courses,"COURSE",0,0,155,14,ORANGE,true)
	label(courses,"PERSONAL BEST",168,0,156,14,ORANGE,true).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in game.DEFAULT_NAMES.size():
		var pick := button(courses,"",0,26+i*39,324,34,select_course.bind(i),15)
		pick.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var record := label(pick,"",214,6,96,15,DIM,true)
		record.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		records.append(record)
		course_buttons.append(pick)
	code.placeholder_text = "Room code"
	code.max_length = 32
	code.text_submitted.connect(func(_value): deploy())
	code.text_changed.connect(func(_value): summary.text = MODES.join[1])
	place(choices,code,48,568,324,52)
	launch = button(choices,"",48,643,324,54,deploy,21)
	highlight(launch,true)
	modifier = button(choices,"",48,586,324,44,cycle_modifier)
	label(choices,"02     /     PILOT CLASS",907,105,325,15,ORANGE,true)
	for role in kit.ROLES:
		classes[role] = button(choices,role,907+111*classes.size(),143,103,46,select_role.bind(role))
	description = label(choices,"",907,206,325,17,DIM)
	label(choices,"03     /     INVENTORY",907,288,325,15,ORANGE,true)
	label(choices,"Select your starting slot",907,319,325,16,DIM)
	for i in 3:
		var slot := button(choices,"",907,355+i*55,325,48,select_slot.bind(i+1),17)
		slot.alignment = HORIZONTAL_ALIGNMENT_LEFT
		slots.append(slot)
	label(choices,"Movement tool    /    Slot 3",907,546,325,16,DIM)
	for tool in ["Launcher","Grapple"]:
		tools.append(button(choices,tool,907+166*tools.size(),580,159,46,select_hook.bind(tool=="Grapple")))
	host_note = label(choices,"",907,644,325,15,DIM)
	build_brief()
	build_gallery()
	var cfg := ConfigFile.new()
	if cfg.load(ARENA_PATH) == OK and game.arena_id == 0:
		var saved = cfg.get_value("home","arena",0)
		if saved is int: game.select_arena(saved)

func thumbnail(parent: Control, id: int, w: int, h: int, item := TextureRect.new()):
	item.mouse_filter = MOUSE_FILTER_IGNORE
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	item.texture = load("res://previews/%d.jpg"%id)
	place(parent,item,5,5,w-10,h)

func build_gallery():
	arena_card = button(stage,"",410,499,460,161,open_gallery)
	thumbnail(arena_card,0,460,108,preview)
	waiting = label(arena_card,"AWAITING HOST",20,39,420,25,DIM,true)
	waiting.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arena_title = label(arena_card,"",16,119,256,21,WHITE,true)
	arena_action = label(arena_card,"CHOOSE ARENA   >",256,123,188,16,LIME,true)
	arena_action.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	arena_note = label(stage,"",402,670,476,16,DIM)
	arena_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place(stage,gallery,0,0,1280,720)
	var background := ColorRect.new()
	background.color = INK
	place(gallery,background,0,0,1280,720)
	label(gallery,"CHOOSE ARENA",48,30,560,39,LIME).add_theme_font_override("font",display_font)
	label(gallery,"Your selection applies to local play and rooms you host.",48,91,850,17,DIM)
	button(gallery,"Back to home",1032,39,200,44,close_gallery)
	for id in Catalog.NAMES.size():
		var tile := button(gallery,"",48+(id%5)*239,154+int(id/5)*216,227,197,choose_arena.bind(id))
		thumbnail(tile,id,227,132)
		label(tile,"%02d"%(id+1),13,151,31,16,Catalog.COLORS[id],true)
		label(tile,Catalog.NAMES[id],48,148,174,19,WHITE,true)
		tile.mouse_entered.connect(describe.bind(id))
		tile.focus_entered.connect(describe.bind(id))
		destinations.append(tile)
	gallery_note = label(gallery,"",48,605,1184,23,WHITE,true)
	gallery.hide()

func open_gallery():
	choices.hide()
	gallery.show()
	for id in destinations.size():
		var edge: Color = Catalog.COLORS[id] if game.arena_id == id else Color.TRANSPARENT
		destinations[id].add_theme_stylebox_override("normal",game.panel.surface(Color("192d45"),6,edge))
	destinations[game.arena_id].grab_focus()

func describe(id: int):
	gallery_note.text = "%s     /     %s"%[Catalog.NAMES[id].to_upper(),Catalog.DESCRIPTIONS[id]]
	gallery_note.add_theme_color_override("font_color",Catalog.COLORS[id])

func choose_arena(id: int):
	if game.arena_id != id: course = 0
	game.select_arena(id)
	var cfg := ConfigFile.new()
	cfg.set_value("home","arena",id)
	if cfg.save(ARENA_PATH) != OK: host_note.text = "Could not save arena"
	close_gallery()

func close_gallery():
	gallery.hide()
	choices.show()
	select_mode(mode)
	arena_card.grab_focus()

func cycle_modifier():
	private_rule = (private_rule+1)%MODIFIERS.size()
	update_rules()

func update_rules():
	modifier.visible = not game.host_mode.is_empty()
	game.modifier_id = private_rule if modifier.visible else 0
	modifier.text = "Modifier    /    "+MODIFIERS[private_rule]+"    >"
	update_card()

func update_card():
	var id: int = game.arena_id
	preview.texture = destinations[id].get_child(0).texture
	arena_card.disabled = brief.visible or mode == "join"
	arena_title.text = Catalog.NAMES[id].to_upper()
	arena_title.add_theme_color_override("font_color",Catalog.COLORS[id])
	arena_action.text = "CHOOSE ARENA   >"
	arena_note.text = Catalog.DESCRIPTIONS[id]
	waiting.visible = mode == "join" and not game.connected
	if waiting.visible:
		arena_action.text = "HOST SELECTS"
		arena_title.text = "ARENA"
		preview.visible = false
		arena_note.text = "The host sets the arena and match rules."
	else:
		preview.visible = true
		if brief.visible: arena_action.text = MODIFIERS[game.modifier_id].to_upper()

func layout():
	stage.position = (size-stage.size)/2
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),INK)

func backdrop():
	var center := Vector2(640,269)
	var ink := Color("233752")
	for x in range(406,884,32):
		stage.draw_line(Vector2(x,95),Vector2(x,672),Color("122339"))
	for y in range(96,676,32):
		stage.draw_line(Vector2(402,y),Vector2(878,y),Color("122339"))
	stage.draw_circle(center,163,Color("152a40"))
	stage.draw_circle(center,163,ink,false,2,true)
	stage.draw_circle(center,145,accent.darkened(0.66),false,1,true)
	for i in 96:
		var dir := Vector2.RIGHT.rotated(i*TAU/96)
		stage.draw_line(center+dir*166,center+dir*(177 if i%4==0 else 169),accent.darkened(0.3),2,true)
	for i in 3:
		var x := 554+i*72
		stage.draw_colored_polygon([Vector2(x,95),Vector2(x+60,95),Vector2(x-40,426),Vector2(x-100,426)],accent.darkened(0.43+i*0.10))
		x = 50+i*10
		stage.draw_colored_polygon([Vector2(x+11,29),Vector2(x+17,29),Vector2(x+6,59),Vector2(x,59)],LIME)
	stage.draw_line(Vector2(48,83),Vector2(1232,83),ink,2)
	stage.draw_line(Vector2(48,83),Vector2(373,83),LIME,3)
	stage.draw_line(Vector2(907,266),Vector2(1232,266),ink,2)
	stage.draw_set_transform(Vector2(640,418),0,Vector2(1,0.1))
	stage.draw_circle(Vector2.ZERO,180,Color("060d19"))
	stage.draw_circle(Vector2.ZERO,177,accent,false,3,true)
	stage.draw_set_transform(Vector2.ZERO)

func portrait():
	var frame := SubViewportContainer.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	place(stage,frame,420,62,440,390)
	frame.stretch = true
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_4X
	frame.add_child(viewport)
	var camera := Camera3D.new()
	viewport.add_child(camera)
	camera.fov = 30
	camera.position = Vector3(0,1.25,4.45)
	camera.look_at(Vector3(0,1,0))
	for dir in [Vector3(-1,2,3),Vector3(2,1,-2),Vector3(1,-1,1)]:
		var light := DirectionalLight3D.new()
		viewport.add_child(light)
		light.position = dir
		light.look_at(Vector3.ZERO)
		light.light_color = Color("a1defd") if dir.z < 0 else Color.WHITE
		light.light_energy = 1.6 if dir.y > 0 else 0.45
	model = preload("res://hero_pose.gd").new()
	viewport.add_child(model)

func home():
	show()
	brief.hide()
	gallery.hide()
	choices.show()
	select_mode(mode)
	select_role(kit.role)
	modes[mode].grab_focus()

func select_mode(id: String):
	mode = id
	game.host_mode = "" if mode in ["solo","bots","trial","join"] else mode
	update_rules()
	for entry in modes: highlight(modes[entry],mode == entry)
	summary.visible = mode != "trial"
	courses.visible = mode == "trial"
	if courses.visible:
		select_course(mini(course,game.trial_names.size()-1))
		course_buttons[course].grab_focus()
	summary.text = MODES[id][1]
	code.visible = mode == "join"
	if code.visible: code.grab_focus()
	launch.text = "HOST ROOM   >"
	if mode == "solo": launch.text = "START TRAINING   >"
	if mode == "bots": launch.text = "START BOT MATCH   >"
	if mode == "trial": launch.text = "START TRIAL   >"
	if mode == "join": launch.text = "JOIN ROOM   >"

static func record_text(best: float) -> String:
	return "%.2f s"%best if best > 0 else "—"

func select_course(index: int):
	course = index
	for i in course_buttons.size():
		var pick: Button = course_buttons[i]
		pick.visible = i < game.trial_names.size()
		if not pick.visible: continue
		pick.text = "   %s    /    %s"%[game.trial_names[i],game.trial_difficulties[i]]
		highlight(pick,i == course,accent)
		records[i].text = record_text(game.trial_best(i))
		records[i].add_theme_color_override("font_color",INK if i == course else WHITE)

func select_role(role: String):
	kit.role = role
	accent = PROFILE[role][5]
	stage.queue_redraw()
	model.pose(role)
	pilot_name.text = role.to_upper()
	description.text = PROFILE[role][0]
	for entry in classes: highlight(classes[entry],role == entry,accent)
	if courses.visible: select_course(course)
	update_inventory()

func select_slot(index: int):
	kit.slots[kit.role] = index
	update_inventory()

func select_hook(hook: bool):
	kit.hooks[kit.role] = hook
	update_inventory()

func key(action: String) -> String:
	return game.bindings.describe(game.bindings.layout[action])

func update_inventory():
	game.equip(kit.role,false)
	for i in 3:
		var selected: bool = kit.slots[kit.role] == i+1
		slots[i].text = "   %s     %s"%[key("slot_%d"%(i+1)),kit.equipment(i+1)]
		if selected: slots[i].text += "    /    Start"
		highlight(slots[i],selected,accent)
	for i in 2: highlight(tools[i],kit.hooks[kit.role] == bool(i),accent)
	host_note.text = "Saved for "+kit.role if kit.save() == OK else "Could not save inventory"

func controls():
	choices.hide()
	game.bindings.open()

func build_brief():
	heading = label(brief,"",94,20,790,34,WHITE)
	profile_note = label(brief,"",907,16,325,16,DIM)
	heading.add_theme_font_override("font",display_font)
	label(brief,"FLIGHT CONTROLS",48,110,324,17,ORANGE,true)
	keys = label(brief,"",48,163,340,17,WHITE)
	briefing_note = label(brief,"",48,460,324,17,DIM)
	room_label = label(brief,"",48,507,208,24,LIME,true)
	copy_code = button(brief,"Copy code",258,502,114,46,copy_room_code,17)
	enter = button(brief,"ENTER ARENA   >",48,580,324,58,play,21)
	highlight(enter,true)
	back = button(brief,"Back to home",48,647,324,38,cancel)
	ability_heading = label(brief,"CLASS ABILITIES",907,110,325,17,ORANGE,true)
	for i in 3:
		var y := 157+i*125
		abilities.append(label(brief,"",907,y,325,17,WHITE,true))
		abilities.append(label(brief,"",907,y+36,325,16,DIM))
	abilities.append(label(brief,"",907,557,325,16,WHITE))
	abilities.append(label(brief,"",907,630,325,16,DIM))

func class_brief(profile: Array):
	ability_heading.text = "CLASS ABILITIES"
	keys.text += "\n\n%s     Ability"%key("ability")
	if mode in ["solo","bots"]: keys.text += "      %s     Classes"%key("menu")
	else: keys.text += "      Tab     Teams"
	for i in 3:
		var title: String = profile[i*2+1] if i<2 else "Melee"
		abilities[i*2].text = "%s    %s    /    %s"%[key("slot_%d"%(i+1)),kit.equipment(i+1),title]
		abilities[i*2+1].text = profile[i*2+2] if i<2 else "Strike a nearby rival with "+key("ability")+"."
	if kit.hooks[kit.role]: abilities[5].text += " Hold "+key("aim")+" to reel in."
	abilities[6].text = "Starting slot    /    "+kit.equipment(kit.slots[kit.role])
	abilities[7].text = MODES[mode][1]
	if mode == "join": abilities[7].text = "The host selects the mode and arena."
	elif mode in ["lts","elimination"]: abilities[7].text = "Once a rival joins, press Tab in the arena to start the match."

func trial_brief():
	ability_heading.text = "COURSE GUIDE"
	keys.text += "\n\n%s     Restart trial"%key("reset")
	abilities[0].text = "%s    /    %s"%[game.trial_names[course],game.trial_difficulties[course]]
	abilities[1].text = game.trial_descriptions[course]
	abilities[2].text = "Personal best"
	abilities[3].text = records[course].text
	abilities[4].text = "%s    /    %s"%[key("slot_3"),kit.equipment(3)]
	abilities[5].text = "Hold %s to reel in."%key("aim") if kit.hooks[kit.role] else "Fire at a nearby surface to propel yourself away."
	abilities[6].text = "Movement only. Class abilities are disabled."
	abilities[7].text = MODES[mode][1]

func copy_room_code():
	game.copy_room_code()
	briefing_note.text = game.message

func deploy():
	if mode == "join":
		var normalized := preload("res://rtc_room.gd").public_code(code.text)
		if normalized.is_empty():
			summary.text = "Check the code. Enter 8 letters or digits."
			code.grab_focus()
			code.select_all()
			return
		code.text = normalized
	choices.hide()
	brief.show()
	update_card()
	var profile: Array = PROFILE[kit.role]
	profile_note.text = profile[0]
	heading.text = "FLIGHT BRIEF    /    "+MODES[mode][0].to_upper()
	keys.text = "%s %s %s %s     Move\n\n%s     Hold to hop or steer in flight\n\n%s     Sprint  /  tap in air for wings\n\n%s     Boost      %s     Slide\n\n%s     Fire      %s     Aim      %s     Reload"%[
		key("forward"),key("left"),key("back"),key("right"),key("jump"),key("wings"),key("boost"),key("slide"),key("fire"),key("aim"),key("reload")]
	for i in 3: abilities[i*2].add_theme_color_override("font_color",accent)
	if mode == "trial": trial_brief()
	else: class_brief(profile)
	briefing_note.text = "Preparing arena…"
	enter.disabled = true
	copy_code.hide()
	room_label.hide()
	back.grab_focus()
	await get_tree().process_frame
	await get_tree().process_frame
	if not brief.visible: return
	if mode in ["solo","bots"]:
		game.offline("")
		game.start_practice(mode == "bots")
		ready_to_play("Last team standing wins. You have two minutes." if mode == "bots" else "Impact damage starts off. Press %s to restart."%key("reset"))
	elif mode == "trial":
		game.offline("")
		game.start_trial(course)
		ready_to_play("Pause with %s and choose Home to change courses."%key("menu"))
	else:
		var hosting := mode != "join"
		game.code.text = "" if hosting else code.text
		briefing_note.text = "Creating room..." if hosting else "Joining room..."
		game.start_rtc(hosting,game.room_service)

func failed(reason: String):
	game.go_home()
	summary.text = reason
	if mode == "join":
		code.grab_focus()
		code.select_all()
	else:
		launch.grab_focus()

func _process(_dt):
	if visible and brief.visible and mode == "join" and enter.disabled and game.connected:
		ready_to_play("Connected    /    Host rules apply.")

func ready_to_play(note: String):
	update_card()
	if game.pilot.utility_only or mode == "pursuit":
		ability_heading.text = "MOVEMENT TOOLS"
		for line in abilities: line.text = ""
		abilities[0].text = "Grapple" if game.using_grapple() else "Launcher"
		abilities[1].text = "Hold %s to reel in."%key("aim") if game.using_grapple() else "Fire at a nearby surface to propel yourself away."
		if mode == "pursuit":
			abilities[2].text = "Pursuit"
			abilities[3].text = MODES.pursuit[1]
		else:
			abilities[2].text = "Slot 3 locked"
			abilities[3].text = "Host rules override your inventory. Use %s to strike a nearby rival."%key("ability")
	update_room_code(note)
	enter.disabled = false
	enter.grab_focus()

func update_room_code(note: String):
	briefing_note.text = note
	copy_code.visible = game.can_share_room_code()
	room_label.visible = copy_code.visible
	room_label.text = game.room if copy_code.visible else ""

func play():
	hide()
	game.show_menu(false)

func cancel():
	if gallery.visible: close_gallery()
	elif brief.visible: game.go_home()
	else: modes[mode].grab_focus()
