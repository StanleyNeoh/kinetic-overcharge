extends PanelContainer

const PATH := "user://graphics.cfg"
var game
var callsign := LineEdit.new()
var saved_name := ""
var window_rect := Rect2i()
const GRAPHICS := ["msaa","fps","scale","fullscreen"]
var choices := {}
var cards: HBoxContainer
var tabs := {}
var pages := {}
var current := "Pilot"
var preview_index := 0
var back: Button
var controls: Button
var opener: Control
var editing := false
var from_home := false

func setup(main):
	game = main
	hide()
	var panel = game.panel
	theme = panel.theme
	add_theme_stylebox_override("panel",panel.surface(panel.INK,28))
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation",14)
	add_child(page)
	panel.text(page,"SETTINGS",30,panel.WHITE)
	var layout = panel.row(page)
	var nav := VBoxContainer.new()
	nav.custom_minimum_size.x = 176
	nav.add_theme_constant_override("separation",8)
	layout.add_child(nav)
	cards = panel.row(layout)
	cards.custom_minimum_size = Vector2(490,386)
	for title in ["Pilot","Graphics","Audio","Comfort"]:
		var tab = panel.button(nav,title,select_page.bind(title))
		tab.toggle_mode = true
		tab.add_theme_stylebox_override("pressed",panel.surface(panel.ICE,7))
		tab.add_theme_color_override("font_pressed_color",panel.INK)
		tabs[title] = tab
	controls = panel.button(nav,"Controls",func(): hide(); game.bindings.open())
	var graphics = panel.card(cards,"GRAPHICS",panel.LIME)
	var play = panel.card(cards,"PILOT",panel.ICE)
	pages.Pilot = play.get_parent()
	pages.Graphics = graphics.get_parent()
	option(graphics,"fullscreen","Display",["Windowed","Fullscreen"])
	var name_row = panel.row(play)
	panel.text(name_row,"Callsign",17).custom_minimum_size.x = 210
	name_row.add_child(callsign)
	tabs.Pilot.focus_neighbor_right = tabs.Pilot.get_path_to(callsign)
	callsign.max_length = 16
	callsign.placeholder_text = "Pilot"
	callsign.custom_minimum_size = Vector2(206,42)
	callsign.text_submitted.connect(func(_value): back.grab_focus())
	option(graphics,"msaa","Anti-aliasing",["Off","2x MSAA","4x MSAA","8x MSAA"])
	option(graphics,"fps","Frame limit",["Unlimited","60 FPS","120 FPS","144 FPS"])
	option(graphics,"scale","3D resolution",["100%","85%","70%"])
	var angles := []
	for degree in range(60,111): angles.append("%d°"%degree)
	option(play,"fov","Field of view",angles)
	option(play,"reduced","Reduced effects",["Off","On"])
	var zoom := []
	for n in range(2,11): zoom.append("%dx"%n)
	option(play,"scope","Sniper zoom",zoom)
	panel.text(play,"Reduced effects hide trails and outlines.",15)
	var sound = panel.card(cards,"AUDIO",panel.LIME)
	var access = panel.card(cards,"COMFORT",panel.ICE)
	pages.Audio = sound.get_parent()
	pages.Comfort = access.get_parent()
	var levels := []
	for i in 11: levels.append("%d%%"%(i*10))
	for key in ["master","cues","wind","voice"]:
		option(sound,key,{"master":"Master","cues":"Effects","wind":"Wind and ambience","voice":"Incoming voice"}[key],levels)
	panel.button(sound,"Preview effects",preview_effect)
	panel.text(sound,"Cycle through boost, shotgun, sniper and revolver.",15)
	for key in ["steady","dim","numbers","minimal","weapon"]:
		option(access,key,{"steady":"Reduced shake","dim":"Reduced flashes","numbers":"Damage numbers","minimal":"Minimal HUD","weapon":"Show weapon"}[key],["Off","On"])
	back = panel.button(page,"Done",close.bind(true),true)
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	callsign.text = str(cfg.get_value("pilot","name",""))
	saved_name = callsign.text
	var defaults := {"scale":1} if OS.has_feature("web") else {"msaa":2}
	for key in GRAPHICS:
		var value = cfg.get_value("graphics",key,defaults.get(key,0))
		if value is int: choices[key].select(clampi(value,0,choices[key].item_count-1))
	apply_graphics()
	if OS.has_feature("web"):
		# Fullscreen needs a fresh browser gesture on every visit.
		choices.fullscreen.select(0)
	elif choices.fullscreen.selected: apply_display()

func option(parent, key: String, title: String, items: Array):
	var line = game.panel.row(parent)
	game.panel.text(line,title,17).custom_minimum_size.x = 210
	var pick := OptionButton.new()
	line.add_child(pick)
	pick.custom_minimum_size = Vector2(206,42)
	for item in items: pick.add_item(item)
	choices[key] = pick
	pick.item_selected.connect(func(index):
		if key not in GRAPHICS:
			var view = game.team_view
			if key == "fov":
				view.preview = false
				view.options.fov = 60+index
			elif key == "scope": view.options.scope = index+2
			elif key in ["master","cues","wind","voice"]: view.options[key] = index*10
			else: view.options[key] = bool(index)
			game.team_view.persist()
		else:
			apply_graphics()
			if key == "fullscreen": apply_display()
			save_settings())

func save_settings():
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	for field in GRAPHICS: cfg.set_value("graphics",field,choices[field].selected)
	if saved_name != callsign.text:
		saved_name = callsign.text
		cfg.set_value("pilot","name",saved_name)
		if game.connected:
			if multiplayer.is_server(): game.assign_name(1,callsign.text)
			elif game.can_send(1): game.rename_pilot.rpc_id(1,callsign.text)
	if cfg.save(PATH) != OK: game.tell("Could not save settings")

func toggle_fullscreen():
	# Escape can leave browser fullscreen without changing the option.
	choices.fullscreen.select(0 if get_window().mode == Window.MODE_FULLSCREEN else 1)
	apply_display()
	save_settings()

func apply_display():
	if DisplayServer.get_name() == "headless": return
	var window := get_window()
	if choices.fullscreen.selected:
		window_rect = Rect2i(window.position,window.size)
		window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = Window.MODE_WINDOWED
		if window_rect.has_area():
			window.size = window_rect.size
			window.position = window_rect.position

func apply_graphics():
	get_viewport().msaa_3d = choices.msaa.selected
	get_viewport().scaling_3d_scale = [1.0,0.85,0.70][choices.scale.selected]
	Engine.max_fps = [0,60,120,144][choices.fps.selected]

func edit_callsign():
	hide()
	game.pad_keyboard.closed.connect(func():
		if editing: show(), CONNECT_ONE_SHOT)
	game.pad_keyboard.open(callsign,"Callsign")

func select_page(title: String):
	current = title
	for key in tabs:
		tabs[key].set_pressed_no_signal(key == title)
		pages[key].visible = key == title
	tabs.Pilot.focus_neighbor_right = tabs.Pilot.get_path_to(callsign) if title == "Pilot" else NodePath()
	if title == "Audio": choices.master.grab_focus()
	elif title == "Comfort": choices.steady.grab_focus()
	elif title == "Graphics": choices.fullscreen.grab_focus()
	else: callsign.grab_focus()

func preview_effect():
	var cues := ["pulse","Shotgun","Sniper","Revolver"]
	game.sounds.play(cues[preview_index])
	preview_index = (preview_index+1)%cues.size()

func open():
	var returning := editing
	if not editing:
		opener = get_viewport().gui_get_focus_owner()
		from_home = game.hangar != null and game.hangar.visible
	editing = true
	game.panel.hide()
	if game.hangar: game.hangar.hide()
	var opts: Dictionary = game.team_view.options
	choices.fov.select(clampi(opts.fov-60,0,50))
	choices.fov.text = str(opts.fov)+"°"
	for key in choices:
		if key in GRAPHICS or key in ["fov","scope"]: continue
		choices[key].select(int(opts[key]) if opts[key] is bool else roundi(opts[key]/10.))
	choices.scope.select(opts.scope-2)
	show()
	select_page("Pilot")
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	if returning: controls.grab_focus()
	else: tabs.Pilot.grab_focus()

func close(leaving_room := false):
	if current != "Pilot" and not leaving_room:
		var previous = tabs[current]
		select_page("Pilot")
		previous.grab_focus()
		return
	save_settings()
	hide()
	editing = false
	if from_home:
		game.hangar.home()
	else: game.show_menu(true)
	if is_instance_valid(opener) and opener.is_visible_in_tree(): opener.grab_focus()
	opener = null
