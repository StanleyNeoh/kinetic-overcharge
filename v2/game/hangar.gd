extends Control

const Style = preload("res://ui_style.gd")
const Assets = preload("res://assets.gd")
const LIME = Style.GOLD
const WHITE = Style.PAPER
const DIM = Style.MUTED
const INK = Style.INK
const ORANGE = Style.CORAL
const MODES := {
	"solo":["Practice","Start with First flight, visit School or choose a training map, aim drill or combat time trial."],
	"explore":["Explore","Fly solo, explore the interiors and look for hidden rooms at your own pace."],
	"create":["Create lobby","Choose a mode and map, add bots or invite friends with a room code."],
	"ctf":["Capture the hammer","Carry or throw their hammer into your home ring to score. If locked, recover your hammer first. First to 3 or most at time wins."],
	"deathmatch":["Deathmatch","Most enemy kills when time runs out wins. Respawn after 3 seconds."],
	"hill":["King of the Hill","Hold the center alone as a team to score a point per second. Contested time scores nothing. Most points at time wins."],
	"trial":["Time trial","Choose one of five routes on each map. Move to start the clock and follow the lime gates."],
	"pursuit":["Pursuit","Two pilots with full loadouts. Only catches score. The host can swap roles and reset the count."],
	"sandbox":["Team sandbox","Try both teams and class abilities. Use Esc to open Match rules."],
	"lts":["Last team standing","Share respawns. Set the pool to zero for elimination. Eliminate the other team to win."],
	"elimination":["Elimination series","One life per round. First to five rounds wins."],
	"join":["Join lobby","Enter the 8-character room code."]
}
const Pilot = preload("res://pilot.gd")
const MIRAGE_HINT := "Hold Fire for full auto. Ability creates a clone for 15 s. Only you fire. Press Aim to swap every 0.5 s. Dying or stowing Mirage ends the clone."
const CANNON_HINT := "Hold Fire for explosive shells. Deploy a 250 HP dome. Recall after 10 s to repair 12.5 HP/s. Rebuilds in 30 s if destroyed."
const PRIMARY_MODES := {"Sniper":"BEACON ROUND","Marksman rifle":"MARK FOR DEATH","Katana":"GUARD","Twin Fang":"VAULTING CUT","Rocket launcher":"LOCK-ON","Demolisher":"PROXIMITY MINE"}
const PRIMARY_HINTS := {
	"Sniper":"Unlimited range. Aim to charge up to 100 damage. Ability loads a lethal Beacon Round that reveals enemies near the impact to your team.",
	"Marksman rifle":"Tap Fire for 70 damage or 210 on a headshot. Press Ability and track for 0.5 s to reveal a foe for 20 s. Mark another after 8 s.",
	"Katana":"Tap Fire for 55 or hold for 110 and a wave. Hold Aim to reflect, then block half damage. Lower guard to refill. Ability dashes.",
	"Twin Fang":"Hold Fire for 45 per slash. Hold Aim to catch shots. Release to refill. Ability vaults for 60, plus 45 after a catch. Three charges.",
	"Rocket launcher":"Hold Fire for a salvo. Hold Aim to steer a rocket. Track an enemy with Ability for a homing missile.",
	"Demolisher":"Tap Fire for up to five grenades in rapid succession. Tap Ability to launch a mine. Hold to detonate all five. A sixth pops the oldest."
}

const PROFILE := {
	"Hacker":["Mark targets and pick your shot.","Beacon round","Hit a pilot to kill and plant a beacon, even midair. Or shoot a surface. Recall after 15 s.","Smoke decoy","Hide in a 15 m cloud for 6 s while your decoy escapes.",Color("54ebff")],
	"Operator":["Launch enemies and punish airborne targets.","Lock-on","Track for 0.2 s to fire a homing missile. 45 damage, one round, 4 s cooldown.","Deploy sentry","Covers 65 m with one magazine. Select slot 2 within 3 m to recover. Rebuilds in 30 s if destroyed.",Color("ff9656")],
	"Rogue":["Revolver shots deal 45 damage. Direct headshots deal triple damage.","Dash slash","Dash forward through enemies. Hold Aim with the katana to halve frontal damage.","Ricochet Coin","Track the blue ring. Shots refund and redirect to a visible enemy within 28 m. Singles crit for 90. Fan rounds deal 35.",Color("c89bff")]
}

static func revolver_hint(weapon: String) -> String:
	if weapon == "Frontier": return "Ability tosses a coin. Track the blue ring. Tap Fire for a 90 crit or hold Aim and release to fan for 35 per hit without a kick."
	return "Tap Fire to shoot. Press Ability to blind foes facing you within 15 m. Tap Aim to dash up to 9 m and leave an image for flashed foes."

const Catalog = preload("res://arena_catalog.gd")
var game
var archive := preload("res://archive.gd").new()
var gallery: Button
var showcase: Button
var lineup: Texture2D
var kit
var stage := Control.new()
var choices := Control.new()
var brief := Control.new()
var mode := "create"
var code := LineEdit.new()
var paste_callback
var host_note: Label
var summary: Label
var description: Label
var launch: Button
var enter: Button
var modes := {}
var practice := preload("res://practice_menu.gd").new()
var explorer := Control.new()
var destinations := []
var destination := 0
var art_view := TextureRect.new()
var destination_title: Label
var destination_note: Label
var pilot_name: Label
var pilot_class: Label
var heading: Label
var profile_note: Label
var abilities := []
var keys: Label
var room_label: Label
var copy_code: Button
var back: Button
var briefing_note: Label
var ability_heading: Label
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
	game.sounds.bind_button(node)
	node.add_theme_font_size_override("font_size",px)
	place(parent,node,x,y,width,height)
	return node

func mark_selection(node: Button, selected: bool, tint := LIME):
	var style = game.panel.surface(Color("403848") if selected else Style.SLATE,6)
	if selected:
		style.border_color = tint
		style.set_border_width_all(0)
		style.border_width_left = 6
	node.add_theme_stylebox_override("normal",style)
	for key in ["font_color","font_focus_color"]:
		node.add_theme_color_override(key,tint if selected else WHITE)

func keep_units(text: String) -> String:
	var pattern := RegEx.create_from_string("(\\d\\+?) (m/s|HP|m|s)\\b")
	return pattern.sub(text,"$1\u00a0$2",true).replace("m/s","m/\u2060s")

func highlight(node: Button, on: bool, tint := LIME):
	node.add_theme_stylebox_override("normal",game.panel.surface(tint if on else Style.SLATE,6))
	node.add_theme_stylebox_override("hover",game.panel.surface(tint.lightened(.35),6))
	for key in ["font_color","font_focus_color","font_hover_color"]:
		node.add_theme_color_override(key,INK if on else WHITE)

func setup(main):
	game = main
	kit = game.inventory
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = game.panel.theme.duplicate()
	strong.base_font = ThemeDB.fallback_font
	strong.variation_embolden = .75
	display_font = Style.display()
	lineup = Assets.painting(Assets.ART.Pilots["The lineup"])
	place(self,stage,0,0,1280,720)
	resized.connect(layout)
	layout()
	for page in [choices,brief]: place(stage,page,0,0,1280,720)
	choices.draw.connect(backdrop)
	brief.draw.connect(Style.header.bind(brief))
	game.panel.brand_icon(brief,38).position = Vector2(46,25)
	game.panel.brand_icon(choices,56).position = Vector2(42,44)
	label(choices,"KINETIC",108,22,267,60,WHITE).add_theme_font_override("font",Style.display(.94))
	label(choices,"OVERCHARGE",38,88,395,44,LIME).add_theme_font_override("font",Style.display(.90))
	label(choices,"PLAY",45,182,230,16,LIME,true)
	for id in ["create","join","solo","explore"]:
		var n := modes.size()
		var row := button(choices,"   0%d       %s"%[n+1,MODES[id][0]],44,211+n*44,290,39,activate_mode.bind(id),17)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		modes[id] = row
	summary = label(choices,"",45,383,300,16,DIM)
	code.placeholder_text = "Room code"
	code.max_length = 32
	if OS.has_feature("web"):
		var bridge = JavaScriptBridge.get_interface("koRoomCode")
		if bridge:
			paste_callback = JavaScriptBridge.create_callback(paste_room_code)
			code.focus_entered.connect(func(): bridge.onPaste = paste_callback)
			code.focus_exited.connect(func(): bridge.onPaste = null)
	code.text_submitted.connect(func(_value): deploy())
	code.text_changed.connect(func(_value):
		summary.position.y = 389
		summary.text = MODES.join[1]
		summary.add_theme_color_override("font_color",DIM))
	place(choices,code,44,424,290,43)
	launch = button(choices,"",44,481,274,56,deploy,20)
	highlight(launch,true)
	code.focus_neighbor_bottom = code.get_path_to(launch)
	launch.focus_neighbor_top = launch.get_path_to(code)
	showcase = button(choices,"Pilot showcase",44,575,168,43,open_pilots)
	gallery = button(choices,"Concept art",222,575,147,43,open_art)
	button(choices,"Settings",44,630,168,43,game.settings.open)
	if OS.has_feature("web"):
		button(choices,"Fullscreen",222,630,147,43,game.settings.toggle_fullscreen)
	else:
		button(choices,"Quit",222,630,147,43,get_tree().quit)
	label(choices,"CURRENT PILOT",436,573,204,14,LIME,true)
	pilot_name = label(choices,"",433,592,342,33,WHITE)
	pilot_name.add_theme_font_override("font",display_font)
	pilot_class = label(choices,"",436,635,334,16,WHITE,true)
	description = label(choices,"",436,662,536,16,DIM)
	label(choices,"CHARACTER SELECT",802,579,390,15,LIME,true)
	label(choices,"",802,607,406,17,WHITE).text = "Choose your pilot, weapons and skins in the lobby or Practice."
	host_note = label(choices,"",951,657,270,15,ORANGE)
	build_brief()
	practice.setup(self)
	archive.setup(self)
	build_explorer()

func build_explorer():
	place(stage,explorer,0,0,1280,720)
	explorer.draw.connect(Style.header.bind(explorer))
	label(explorer,"EXPLORE",44,20,270,36,WHITE).add_theme_font_override("font",display_font)
	label(explorer,"SOLO    /    FREE FLIGHT",327,37,440,15,LIME,true)
	button(explorer,"Back to home",1064,26,171,43,home)
	for id in Catalog.NAMES.size():
		var dest := button(explorer,"   %02d     %s"%[id+1,Catalog.NAMES[id]],44,117+id*53,284,46,choose_destination.bind(id),18)
		dest.alignment = HORIZONTAL_ALIGNMENT_LEFT
		destinations.append(dest)
	place(explorer,art_view,362,115,873,421)
	art_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	destination_title = label(explorer,"",361,549,560,32,LIME)
	destination_title.add_theme_font_override("font",display_font)
	destination_note = label(explorer,"",363,602,538,17,WHITE)
	highlight(button(explorer,"ENTER ARENA   >",939,579,295,61,explore,19),true)
	label(explorer,"ARENA VIEW",1110,539,140,13,DIM,true)
	explorer.hide()

func choose_destination(id: int):
	destination = id
	if explorer.is_visible_in_tree(): destinations[id].grab_focus()
	for i in destinations.size(): mark_selection(destinations[i],i==id)
	destination_title.text = Catalog.NAMES[id].to_upper()
	destination_note.text = Catalog.DESCRIPTIONS[id]
	art_view.texture = Assets.preview(id)

func explore():
	hide()
	art_view.texture = null
	game.explore(destination)

func open_art():
	choices.hide()
	archive.show_art(gallery)

func open_pilots():
	choices.hide()
	archive.show_pilots(showcase)

func layout():
	stage.position = (size-stage.size)/2
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),INK)

func backdrop():
	choices.draw_texture_rect(lineup,Rect2(314,0,980,552),false)
	Style.stripe(choices,-168,0,501,556,103,INK)
	Style.stripe(choices,327,0,9,554,103,LIME)
	Style.stripe(choices,343,0,4,554,103,INK)
	choices.draw_rect(Rect2(0,550,1280,170),Color("201e2f"))
	choices.draw_line(Vector2(0,550),Vector2(1280,550),INK,8)
	choices.draw_line(Vector2(341,553),Vector2(1280,553),LIME,5)
	choices.draw_line(Vector2(400,575),Vector2(400,674),Color("494356"),2)
	choices.draw_line(Vector2(105,195),Vector2(345,195),Color("4e465a"),2)
	Style.bars(choices,44,153,5)
	Style.bars(choices,296,187,4,Color("59546a"))
	Style.stripe(choices,1033,696,278,24,13,LIME)
	Style.bars(choices,949,700,6,Color("65556a"))

func home():
	explorer.hide()
	art_view.texture = null
	archive.hide()
	practice.hide()
	show()
	brief.hide()
	choices.show()
	select_mode(mode)
	select_role(kit.role)
	modes[mode].grab_focus()

func start_flight():
	hide()
	game.start_tutorial()
	game.tutorial.first_flight()

func activate_mode(id: String):
	if id == mode and id != "join":
		deploy()
	else:
		select_mode(id)

func select_mode(id: String):
	mode = id
	for entry in modes:
		mark_selection(modes[entry],mode == entry)
	summary.position.y = 389
	summary.add_theme_color_override("font_color",DIM)
	summary.text = MODES[id][1]
	code.visible = mode == "join"
	launch.focus_neighbor_top = launch.get_path_to(code if code.visible else modes.explore)
	if code.visible: code.grab_focus()
	launch.text = "CREATE LOBBY   >"
	if mode == "solo": launch.text = "OPEN PRACTICE   >"
	if mode == "explore": launch.text = "CHOOSE ARENA   >"
	if mode == "join": launch.text = "JOIN LOBBY   >"

static func record_text(best: float) -> String:
	return "%.2f s"%best if best > 0 else "—"

func select_role(role: String):
	kit.role = role
	accent = PROFILE[role][5]
	stage.queue_redraw()
	pilot_name.text = Assets.PILOT_NAMES[role].to_upper()
	pilot_class.text = role.to_upper()
	pilot_class.add_theme_color_override("font_color",accent)
	description.text = "%s     /     %s     /     %s"%[kit.equipment_name(1),kit.equipment_name(2),kit.equipment_name(3)]
	update_inventory()

func key(action: String) -> String:
	return game.bindings.prompt(action)

func update_inventory():
	game.equip(kit.role)
	host_note.text = "" if kit.save() == OK else "Could not save inventory"

func controls():
	choices.hide()
	game.bindings.open()

func build_brief():
	var hero := TextureRect.new()
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hero.texture = lineup
	place(brief,hero,428,119,430,565)
	heading = label(brief,"",94,20,790,34,WHITE)
	profile_note = label(brief,"",907,16,325,16,DIM)
	heading.add_theme_font_override("font",display_font)
	label(brief,"FLIGHT CONTROLS",48,110,324,17,ORANGE,true)
	keys = label(brief,"",48,151,340,16,WHITE)
	keys.add_theme_constant_override("line_spacing",4)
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
	var primary: String = kit.equipment_name(1)
	if primary in PRIMARY_HINTS:
		profile = profile.duplicate()
		if primary == "Twin Fang": profile[1] = "Vaulting Cut"
		if primary == "Demolisher": profile[1] = "Proximity Mine"
		if primary == "Marksman rifle": profile[1] = "Mark for Death"
		profile[2] = PRIMARY_HINTS[primary]
	if kit.role == "Hacker" and kit.equipment_name(2) == "Mirage":
		profile = profile.duplicate()
		profile[3] = "Body switch"
		profile[4] = MIRAGE_HINT
	if kit.equipment_name(2) == "Autocannon":
		profile = profile.duplicate()
		profile[3] = "Barrier dome"
		profile[4] = CANNON_HINT
	if kit.role == "Rogue":
		profile = profile.duplicate()
		profile[3] = Assets.SIDEARM_ABILITIES[kit.revolver()]
		profile[4] = revolver_hint(kit.revolver())
	ability_heading.text = Assets.pilot_label(kit.role).to_upper()+"    /    ABILITIES"
	keys.text += "\n%s     Ability"%key("ability")
	keys.text += "      %s     Teams"%key("roster")
	for i in 2:
		abilities[i*2].text = "%s    %s    /    %s"%[key("slot_%d"%(i+1)),kit.equipment_name(i+1),profile[i*2+1]]
		abilities[i*2+1].text = keep_units(profile[i*2+2])
	abilities[4].text = "%s    Grapple"%key("slot_3")
	abilities[5].text = "Hold %s to hook and %s to reel. Hold %s to glide while tethered."%[key("fire"),key("aim"),key("jump")]
	abilities[6].text = ""
	abilities[7].text = MODES[mode][1]
	if mode == "join": abilities[7].text = "The host selects the mode and arena."
	elif mode in ["lts","elimination"]: abilities[7].text = "Once a rival joins, press %s in the arena to start the match."%key("roster")

func paste_room_code(args: Array):
	if not code.has_focus() or not code.is_visible_in_tree(): return
	var value := preload("res://rtc_room.gd").public_code(args[0])
	if value.is_empty():
		summary.text = "!   Paste 8 letters or numbers."
		summary.add_theme_color_override("font_color",ORANGE)
		return
	code.text = value
	code.caret_column = value.length()
	code.text_changed.emit(value)

func copy_room_code():
	game.copy_room_code()
	briefing_note.text = game.message

func deploy():
	if not choices.is_visible_in_tree(): return
	if mode == "explore":
		choices.hide()
		explorer.show()
		choose_destination(destination)
		destinations[destination].grab_focus()
		return
	if mode == "solo":
		practice.open()
		return
	if mode == "create":
		hide()
		game.create_lobby()
		return
	if mode == "join":
		var normalized := preload("res://rtc_room.gd").public_code(code.text)
		if normalized.is_empty():
			game.sounds.menu_cue("invalid")
			summary.position.y = 389
			summary.add_theme_color_override("font_color",ORANGE)
			summary.text = "!   Use 8 letters or numbers."
			code.grab_focus()
			code.select_all()
			return
		code.text = normalized
	choices.hide()
	brief.show()
	var profile: Array = PROFILE[kit.role]
	profile_note.text = revolver_hint(kit.revolver()) if kit.role == "Rogue" else profile[0]
	heading.text = "FLIGHT BRIEF    /    "+MODES[mode][0].to_upper()
	var pad: bool = game.bindings.using_pad
	var move := "Left stick" if pad else "%s %s %s %s"%[key("forward"),key("left"),key("back"),key("right")]
	var secondary := "Rocket cam" if kit.equipment_name(1) == "Rocket launcher" else "Zoom"
	if kit.equipment_name(2) == "Mirage": secondary = "Zoom / Body switch"
	if kit.role == "Rogue":
		secondary = "Hold to catch" if kit.equipment_name(1) == "Twin Fang" else "Guard"
		secondary += " / Fan fire" if kit.revolver()=="Frontier" else " / Afterimage"
	keys.text = move+"     Move\n"+key("jump")+"     Hop / wall run\n"
	keys.text += key("jump")+"     Hold to glide / release to fold\n"
	keys.text += key("sprint")+"     Sprint\n"
	keys.text += "%s     Boost      %s     Crouch\n%s     Fire      %s     %s\n%s     Reload"%[key("boost"),key("crouch"),key("fire"),key("aim"),secondary,key("reload")]
	for i in 3: abilities[i*2].add_theme_color_override("font_color",accent)
	class_brief(profile)
	briefing_note.text = "Preparing arena…"
	enter.disabled = true
	copy_code.hide()
	room_label.hide()
	back.grab_focus()
	await get_tree().process_frame
	await get_tree().process_frame
	if not brief.visible: return
	game.code.text = code.text
	briefing_note.text = "Joining room..."
	game.start_rtc(false,game.room_service)

func failed(reason: String):
	game.go_home()
	summary.position.y = 389
	summary.text = reason
	summary.add_theme_color_override("font_color",ORANGE)
	if mode == "join":
		code.grab_focus()
		code.select_all()
	else:
		launch.grab_focus()

func _process(_dt):
	if visible and brief.visible and mode == "join" and enter.disabled and game.connected:
		ready_to_play("Connected    /    Host rules apply.")

func ready_to_play(note: String):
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
	if archive.visible: archive.close()
	elif practice.visible or explorer.visible: home()
	elif brief.visible: game.go_home()
	else: modes[mode].grab_focus()
