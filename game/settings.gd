extends PanelContainer

const PATH := "user://graphics.cfg"
var game
var callsign := LineEdit.new()
var saved_name := ""
var window_rect := Rect2i()
const GRAPHICS := ["msaa","fps","scale","fullscreen"]
var choices := {}
var back: Button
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
	var cards = panel.row(page)
	var graphics = panel.card(cards,"GRAPHICS",panel.LIME)
	var play = panel.card(cards,"PILOT",panel.ICE)
	option(graphics,"fullscreen","Display",["Windowed","Fullscreen"])
	var name_row = panel.row(play)
	panel.text(name_row,"Callsign",17).custom_minimum_size.x = 210
	name_row.add_child(callsign)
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
	panel.button(play,"Controls",func(): hide(); game.bindings.open())
	panel.text(play,"In game, press Tab for Comfort settings.\nAdjust audio, zoom, flashes and HUD.",15)
	back = panel.button(page,"Done",close,true)
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	callsign.text = str(cfg.get_value("pilot","name",""))
	saved_name = callsign.text
	for key in GRAPHICS:
		var value = cfg.get_value("graphics",key,2 if key == "msaa" else 0)
		if value is int: choices[key].select(clampi(value,0,choices[key].item_count-1))
	apply_graphics()
	if choices.fullscreen.selected: apply_display()

func option(parent, key: String, title: String, items: Array):
	var line = game.panel.row(parent)
	game.panel.text(line,title,17).custom_minimum_size.x = 210
	var pick := OptionButton.new()
	line.add_child(pick)
	pick.custom_minimum_size = Vector2(206,42)
	for item in items: pick.add_item(item)
	choices[key] = pick
	pick.item_selected.connect(func(index):
		if key in ["fov","reduced"]:
			game.team_view.options[key] = 60+index if key == "fov" else bool(index)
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
	choices.fullscreen.select(1-choices.fullscreen.selected)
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

func open():
	if not editing: from_home = game.hangar != null and game.hangar.visible
	editing = true
	game.panel.hide()
	if game.hangar: game.hangar.hide()
	var opts: Dictionary = game.team_view.options
	choices.fov.select(clampi(opts.fov-60,0,50))
	choices.fov.text = str(opts.fov)+"°"
	choices.reduced.select(int(opts.reduced))
	show()
	back.grab_focus()

func close():
	save_settings()
	hide()
	editing = false
	if from_home:
		game.hangar.home()
	else: game.show_menu(true)
