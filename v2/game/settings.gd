extends PanelContainer

const Style = preload("res://ui_style.gd")
const Assets = preload("res://assets.gd")
var backdrop := Control.new()
var painting: Texture2D
var page_number: Label
const PATH := "user://graphics.cfg"
var game
var callsign := LineEdit.new()
var saved_name := ""
var window_rect := Rect2i()
const Graphics = preload("res://graphics.gd")
var graphics_keys := ["fullscreen","fps","vsync"] + Graphics.QUALITY.keys()
var choices := {}
var cards: HBoxContainer
var tabs := {}
var pages := {}
var current := "Pilot"
const AUDIO := {"master":"Master","cues":"Effects","wind":"Wind and ambience","music":"Music",
	"pilots":"Pilot and announcer","voice":"Incoming voice chat"}
const PREVIEWS := {"pulse":"Boost","Shotgun":"Shotgun","Sniper":"Sniper","Revolver":"Revolver",
	"Strike":"Melee contact","Redirect":"Dash slash","Parry":"Parry","Rocket":"Rocket",
	"Grapple":"Grapple","Fang strike":"Twin Fang strike","Fang guard":"Twin Fang guard",
	"Fang catch":"Twin Fang catch","Vaulting Cut":"Vaulting Cut","Beacon":"Beacon","ready":"Standing by","backup":"Need backup",
	"headshot":"Headshot","objective":"Objective complete","monster":"Monster kill"}
var sample := OptionButton.new()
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
	backdrop.hide()
	game.hud.add_child(backdrop)
	game.hud.move_child(backdrop,get_index())
	backdrop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	backdrop.draw.connect(func(): Style.poster(backdrop,painting))
	visibility_changed.connect(func():
		if visible and not painting:
			painting = Assets.painting("maps/overcharge/study-01.png")
		backdrop.visible = visible)
	var stock = panel.surface(panel.INK,26)
	stock.border_width_top = 6
	stock.border_color = Style.GOLD
	stock.shadow_size = 20
	stock.shadow_color = Color("0b091d66")
	add_theme_stylebox_override("panel",stock)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation",14)
	add_child(page)
	var header = panel.branded_header(page,42)
	var title_label = panel.text(header,"SETTINGS",35,Style.PAPER)
	title_label.add_theme_font_override("font",Style.display())
	page_number = panel.text(header,"",16,Style.GOLD)
	page_number.size_flags_horizontal = SIZE_EXPAND_FILL
	page_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var layout = panel.row(page)
	var nav := VBoxContainer.new()
	nav.custom_minimum_size.x = 196
	nav.add_theme_constant_override("separation",8)
	layout.add_child(nav)
	cards = panel.row(layout)
	cards.custom_minimum_size = Vector2(490,386)
	for title in ["Pilot","Graphics","Audio","Comfort"]:
		var tab = panel.button(nav,title,select_page.bind(title))
		tab.custom_minimum_size.y = 52
		tab.add_theme_font_size_override("font_size",18)
		tab.toggle_mode = true
		tab.add_theme_stylebox_override("pressed",panel.surface(Style.GOLD,7))
		tab.add_theme_stylebox_override("hover_pressed",panel.surface(Style.GOLD.lightened(.3),7))
		tab.add_theme_color_override("font_pressed_color",panel.INK)
		tab.add_theme_color_override("font_hover_pressed_color",panel.INK)
		tabs[title] = tab
	controls = panel.button(nav,"Controls",func(): hide(); game.bindings.open())
	var graphics = panel.card(cards,"GRAPHICS",panel.LIME)
	var play = panel.card(cards,"PILOT",panel.ICE)
	pages.Pilot = play.get_parent()
	pages.Graphics = graphics.get_parent()
	build_graphics(graphics)
	var name_row = panel.row(play)
	panel.text(name_row,"Callsign",17).custom_minimum_size.x = 210
	name_row.add_child(callsign)
	tabs.Pilot.focus_neighbor_right = tabs.Pilot.get_path_to(callsign)
	callsign.max_length = 16
	callsign.placeholder_text = "Pilot"
	callsign.custom_minimum_size = Vector2(206,42)
	callsign.text_submitted.connect(func(_value): back.grab_focus())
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
	sound.add_theme_constant_override("separation",4)
	for key in AUDIO: option(sound,key,AUDIO[key],levels)
	if OS.has_feature("macos"):
		option(sound,"microphone","Microphone",["Off","Push to talk"])
		choices.microphone.select(int(game.chat.mic_enabled))
		panel.text(sound,"Restart the game after changing the microphone.",15)
	var audition = panel.row(sound)
	panel.button(audition,"Preview effects",preview_effect)
	sample.custom_minimum_size = Vector2(206,42)
	audition.add_child(sample)
	for key in PREVIEWS:
		if key in game.sounds.Library.PILOTS and not game.sounds.library.data.has(key): continue
		sample.add_item(PREVIEWS[key])
		sample.set_item_metadata(sample.item_count-1,key)
	for key in ["steady","dim","numbers","minimal","weapon"]:
		option(access,key,{"steady":"Reduced shake","dim":"Reduced flashes","numbers":"Damage numbers","minimal":"Minimal HUD","weapon":"Show weapon"}[key],["Off","On"])
	back = panel.button(page,"Done",close.bind(true),true)
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	callsign.text = str(cfg.get_value("pilot","name",""))
	saved_name = callsign.text
	for key in graphics_keys:
		var fallback: int = preset_value(key,1) if key in Graphics.QUALITY else int(key == "vsync")
		var value = cfg.get_value("graphics",key,fallback)
		choices[key].select(value if value is int and value >= 0 and value < choices[key].item_count else fallback)
	# Preserve existing presets when upgrading a profile without render distance.
	if not cfg.has_section_key("graphics","distance"):
		for i in 4:
			if Graphics.QUALITY.keys().all(func(key): return key == "distance" or choices[key].selected == preset_value(key,i)):
				choices.distance.select(preset_value("distance",i))
				break
	apply_graphics()
	if OS.has_feature("web"):
		# Fullscreen needs a fresh browser gesture on every visit.
		choices.fullscreen.select(0)
	elif choices.fullscreen.selected: apply_display()

func build_graphics(card: VBoxContainer):
	option(card,"preset","Graphics quality",Graphics.PRESETS)
	choices.preset.set_item_disabled(4,true)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 250
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	card.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",8)
	scroll.add_child(list)
	var toggle := ["Off","On"]
	option(list,"fullscreen","Display",["Windowed","Borderless fullscreen" if OS.has_feature("macos") else "Fullscreen"])
	option(list,"fps","Frame limit",["Unlimited","60 FPS","120 FPS","144 FPS","30 FPS","45 FPS","90 FPS","165 FPS","240 FPS"])
	option(list,"vsync","VSync",toggle)
	choices.vsync.disabled = OS.has_feature("web")
	option(list,"scale","3D resolution",["100%","85%","70%","50%","125%","150%"])
	option(list,"msaa","Anti-aliasing",["Off","2x MSAA","4x MSAA","8x MSAA"])
	game.panel.text(list,"SURFACES & LIGHTING",16,game.panel.LIME)
	var distances := Graphics.RENDER_DISTANCES.map(func(m): return "%d m"%m)
	option(list,"distance","Render distance",distances)
	game.panel.text(list,"Shorter distances can hide faraway pilots and gates.",15)
	option(list,"detail","Surface detail",["Basic","Outlines + textures","Full materials"])
	option(list,"decor","Architecture",["Basic","Detailed","Detailed + skyline"])
	option(list,"filtering","Anisotropic filtering",["Off","2x","4x","8x","16x"])
	option(list,"lights","Local lights",["Off","Nearby","Full"])
	option(list,"shadows","Sun shadows",["Off","Near","Far"])
	option(list,"reflections","Reflections",["Off","Sky","Sky + local"])
	choices.reflections.set_item_disabled(2,OS.has_feature("web"))
	option(list,"water","Water animation",toggle)
	option(list,"glow","Glow",toggle)
	game.panel.text(list,"ATMOSPHERE",16,game.panel.LIME)
	option(list,"fog","Distance fog",toggle)
	option(list,"weather","Weather particles",["Off","Reduced","Full"])
	option(list,"clouds","Ambient clouds",toggle)
	option(list,"smoke","Volumetric smoke",["Simple","Low","High","Ultra"])
	game.panel.text(list,"Simple smoke keeps combat cover intact.",15)

func option(parent, key: String, title: String, items: Array):
	var line = game.panel.row(parent)
	game.panel.text(line,title,17).custom_minimum_size.x = 210
	var pick := OptionButton.new()
	line.add_child(pick)
	pick.custom_minimum_size = Vector2(206,42)
	for item in items: pick.add_item(item)
	choices[key] = pick
	pick.item_selected.connect(func(index):
		if key == "microphone":
			set_microphone(bool(index))
			return
		if key == "preset":
			if index >= Graphics.PRESETS.size()-1: return
			for field in Graphics.QUALITY: choices[field].select(preset_value(field,index))
		elif key not in graphics_keys:
			var view = game.team_view
			if key == "fov":
				view.preview = false
				view.options.fov = 60+index
			elif key == "scope": view.options.scope = index+2
			elif key in AUDIO: view.options[key] = index*10
			else: view.options[key] = bool(index)
			game.team_view.persist()
			return
		apply_graphics()
		if key == "fullscreen": apply_display()
		save_settings())

func set_microphone(enabled: bool):
	# CoreAudio initializes before scenes load. Save the Mac driver setting for next launch.
	var cfg := ConfigFile.new()
	cfg.set_value("audio","driver/enable_input.macos",enabled)
	if cfg.save("user://voice-input.cfg") != OK:
		choices.microphone.select(int(not enabled))
		game.tell("Could not save microphone settings")
		return
	game.chat.mic_enabled = enabled and ProjectSettings.get_setting_with_override("audio/driver/enable_input")
	if not game.chat.mic_enabled: game.chat.stop_mic()

func save_settings():
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	for field in graphics_keys: cfg.set_value("graphics",field,choices[field].selected)
	if saved_name != callsign.text:
		saved_name = callsign.text
		cfg.set_value("pilot","name",saved_name)
		if game.connected:
			if multiplayer.is_server(): game.assign_name(1,callsign.text)
			elif game.can_send(1): game.rename_pilot.rpc_id(1,callsign.text)
	if cfg.save(PATH) != OK: game.tell("Could not save settings")

func is_fullscreen(window: Window, use_borderless: bool) -> bool:
	return window.mode == Window.MODE_FULLSCREEN or (use_borderless and window.borderless)

func toggle_fullscreen():
	# Escape can leave browser fullscreen without changing the option.
	var active := is_fullscreen(get_window(),OS.has_feature("macos"))
	if DisplayServer.get_name() == "headless": active = bool(choices.fullscreen.selected)
	choices.fullscreen.select(0 if active else 1)
	apply_display()
	save_settings()

func apply_display():
	if DisplayServer.get_name() == "headless": return
	var window := get_window()
	var bounds := Rect2i()
	if OS.has_feature("macos"):
		# Native fullscreen can activate Game Mode and disrupt other apps' voice calls.
		var screen := window.current_screen
		bounds = Rect2i(DisplayServer.screen_get_position(screen),DisplayServer.screen_get_size(screen))
	set_display(window,bool(choices.fullscreen.selected),bounds,DisplayServer.get_screen_count())

func set_display(window: Window, fullscreen: bool, borderless_bounds := Rect2i(), screen_count := 1):
	var use_borderless := borderless_bounds.has_area()
	if fullscreen:
		if is_fullscreen(window,use_borderless): return
		window_rect = Rect2i(window.position,window.size)
		if use_borderless:
			window.mode = Window.MODE_WINDOWED
			window.borderless = true
			if screen_count > 1:
				# Godot hides screen-sized borderless Mac windows on app deactivation.
				# Let macOS maximize on this display without enabling that behavior.
				window.mode = Window.MODE_MAXIMIZED
			else:
				window.size = borderless_bounds.size
				window.position = borderless_bounds.position
		else:
			window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = Window.MODE_WINDOWED
		if use_borderless and window.borderless: window.borderless = false
		if window_rect.has_area():
			window.size = window_rect.size
			window.position = window_rect.position
			window_rect = Rect2i()

func preset_value(key: String, index: int) -> int:
	return Graphics.preset_value(key,index,OS.has_feature("web"))

func apply_graphics():
	if OS.has_feature("web"):
		choices.reflections.select(mini(1,choices.reflections.selected))
		choices.vsync.select(1)
	var values := {}
	for key in Graphics.QUALITY: values[key] = choices[key].selected
	choices.preset.select(4)
	for i in 4:
		if values.keys().all(func(key): return values[key] == preset_value(key,i)):
			choices.preset.select(i)
			break
	game.camera.far = Graphics.RENDER_DISTANCES[values.distance]
	get_viewport().anisotropic_filtering_level = values.filtering
	get_viewport().msaa_3d = values.msaa
	get_viewport().scaling_3d_scale = [1.0,0.85,0.70,0.50,1.25,1.50][values.scale]
	Engine.max_fps = [0,60,120,144,30,45,90,165,240][choices.fps.selected]
	if not OS.has_feature("web") and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if choices.vsync.selected else DisplayServer.VSYNC_DISABLED)
	Graphics.profile.apply(values)

func edit_callsign():
	hide()
	game.pad_keyboard.closed.connect(func():
		if editing: show(), CONNECT_ONE_SHOT)
	game.pad_keyboard.open(callsign,"Callsign")

func select_page(title: String):
	current = title
	page_number.text = "0%d    /    04      %s"%[tabs.keys().find(title)+1,title.to_upper()]
	for key in tabs:
		tabs[key].set_pressed_no_signal(key == title)
		pages[key].visible = key == title
	tabs.Pilot.focus_neighbor_right = tabs.Pilot.get_path_to(callsign) if title == "Pilot" else NodePath()
	if title == "Audio": choices.master.grab_focus()
	elif title == "Comfort": choices.steady.grab_focus()
	elif title == "Graphics": choices.preset.grab_focus()
	else: callsign.grab_focus()

func preview_effect():
	var key: String = sample.get_item_metadata(sample.selected)
	if key in game.sounds.Library.PILOTS:
		game.sounds.voice.stop()
		game.sounds.speak(key)
	else: game.sounds.play(key)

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
		if key in graphics_keys or key in ["preset","fov","scope","microphone"]: continue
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
