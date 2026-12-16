extends PanelContainer
# The menu never reads clipboard contents or starts discovery on its own.
const INK := Color("081322fa")
const LIME := Color("ccff47")
const ICE := Color("52f8ff")
const DIM := Color("bbcbdf")
const SOFT := Color("132236")
const WHITE := Color("f1f8ff")
var game
var status := Label.new()
var online := Label.new()
const Hangar = preload("res://hangar.gd")
var heading: Label
var session: HBoxContainer
var lobby_note: Label
var lobby_button: Button
var lobby_card: PanelContainer
var lobby_arena := OptionButton.new()
var lobby_mode := OptionButton.new()
var preview := TextureRect.new()
var launch: Button
var controls: Button
var resume: Button
var restart: Button
var damage: Button
var teams: Button
var share: Button
var class_card: PanelContainer
var trial_card: PanelContainer
var route: Label
var route_note: Label
var record: Label
var classes := {}
var class_status: Label
var description: Label
var equipment: Label
var abilities: Label
func surface(tint: Color, margin: int, edge := Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.border_color = edge
	style.set_border_width_all(2)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin
	style.content_margin_bottom = margin
	return style

func text(parent, words: String, px := 15, tint := DIM, node := Label.new()) -> Label:
	parent.add_child(node)
	node.text = words
	node.add_theme_font_size_override("font_size",px)
	node.add_theme_color_override("font_color",tint)
	return node

func row(parent) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",10)
	parent.add_child(line)
	return line

func card(parent, heading: String, accent: Color) -> VBoxContainer:
	var slab := PanelContainer.new()
	parent.add_child(slab)
	slab.add_theme_stylebox_override("panel",surface(SOFT,18))
	slab.size_flags_horizontal = SIZE_EXPAND_FILL
	slab.custom_minimum_size.x = 488
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",10)
	slab.add_child(content)
	text(content,heading,21,accent)
	return content

func button(parent, title: String, action: Callable, highlight := false) -> Button:
	var control := Button.new()
	control.text = title
	control.size_flags_horizontal = SIZE_EXPAND_FILL
	control.custom_minimum_size.y = 39
	if highlight:
		control.add_theme_stylebox_override("normal",surface(LIME,6))
		control.add_theme_color_override("font_color",INK)
		control.add_theme_color_override("font_focus_color",INK)
		control.add_theme_stylebox_override("hover",surface(Color("e2ff99"),6))
		control.add_theme_color_override("font_hover_color",INK)
	control.pressed.connect(action)
	parent.add_child(control)
	return control

func setup(main):
	game = main
	hide()
	add_theme_stylebox_override("panel",surface(INK,24))
	theme = Theme.new()
	theme.default_font_size = 16
	theme.set_stylebox("normal","Button",surface(Color("2b425e"),7))
	theme.set_stylebox("hover","Button",surface(Color("425e7c"),7))
	theme.set_stylebox("pressed","Button",surface(Color("24364d"),7))
	theme.set_stylebox("disabled","Button",surface(Color("1a2b42"),7))
	theme.set_stylebox("focus","Button",surface(Color.TRANSPARENT,7,ICE))
	theme.set_stylebox("normal","LineEdit",surface(Color("091729"),9))
	theme.set_stylebox("focus","LineEdit",surface(Color.TRANSPARENT,9,ICE))
	var body := VBoxContainer.new()
	add_child(body)
	body.add_theme_constant_override("separation",15)
	var header := row(body)
	heading = text(header,"",30,WHITE)
	var strong := FontVariation.new()
	strong.base_font = ThemeDB.fallback_font
	strong.variation_embolden = 0.9
	heading.add_theme_font_override("font",strong)
	text(header,"",15,LIME,online).size_flags_horizontal = SIZE_EXPAND_FILL
	online.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	session = row(body)
	session.add_theme_constant_override("separation",22)
	var nav := VBoxContainer.new()
	session.add_child(nav)
	nav.custom_minimum_size.x = 251
	nav.add_theme_constant_override("separation",10)
	lobby_note = text(nav,"",17,ICE)
	lobby_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resume = button(nav,"Resume",game.show_menu.bind(false),true)
	resume.custom_minimum_size.y = 54
	resume.add_theme_font_override("font",strong)
	resume.add_theme_font_size_override("font_size",21)
	restart = button(nav,"Restart training",restart_training)
	damage = button(nav,"",toggle_damage)
	teams = button(nav,"Teams   /   Tab",func(): game.team_view.toggle())
	share = button(nav,"",game.copy_room_code)
	lobby_button = button(nav,"Return to lobby",game.team_action.bind("lobby"))
	controls = button(nav,"Controls",func(): hide(); game.bindings.open())
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	nav.add_child(spacer)
	button(nav,"Home",game.go_home)
	button(nav,"Quit",get_tree().quit)
	var lobby := card(session,"ROOM SETTINGS",WHITE)
	lobby_card = lobby.get_parent()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.custom_minimum_size.y = 148
	lobby.add_child(preview)
	for mode in game.ROOM_MODES: lobby_mode.add_item(Hangar.MODES[mode][0])
	for arena in Hangar.Catalog.NAMES: lobby_arena.add_item(arena)
	for pick in [lobby_mode,lobby_arena]:
		lobby.add_child(pick)
		pick.custom_minimum_size.y = 40
		pick.item_selected.connect(select_room)
	launch = button(lobby,"Launch game",game.team_action.bind("launch_room"),true)
	lobby_card.hide()
	var kit := card(session,"PILOT CLASS",WHITE)
	class_card = kit.get_parent()
	var picks := row(kit)
	for role in game.inventory.ROLES:
		var pick := button(picks,role,choose.bind(role))
		pick.toggle_mode = true
		pick.custom_minimum_size.y = 48
		pick.add_theme_font_override("font",strong)
		var color: Color = Hangar.PROFILE[role][5]
		pick.add_theme_stylebox_override("pressed",surface(color,7))
		pick.add_theme_stylebox_override("hover_pressed",surface(color.lightened(0.2),7))
		pick.add_theme_color_override("font_pressed_color",INK)
		pick.add_theme_color_override("font_hover_pressed_color",INK)
		classes[role] = pick
	class_status = text(kit,"",17,LIME)
	description = text(kit,"",16,WHITE)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size.y = 51
	equipment = text(kit,"",16,DIM)
	abilities = text(kit,"",15,DIM)
	var course := card(session,"COURSE",WHITE)
	trial_card = course.get_parent()
	route = text(course,"",20,LIME)
	route_note = text(course,"",16,WHITE)
	record = text(course,"",17,ICE)
	text(course,"Choose Home to switch courses.")
	text(body,"",16,LIME,status)
	status.clip_text = true
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	minimum_size_changed.connect(reset_size)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH

func select_room(_index: int):
	game.team_action("select_room",{"mode":game.ROOM_MODES[lobby_mode.selected],"map":lobby_arena.selected})

func restart_training():
	if game.trial_index >= 0:
		game.restart_trial()
	elif game.practice_mode:
		game.restart_practice()
	else:
		game.pilot.reset()
		game.reset_course()
		game.yaw = 0
		game.pitch = -0.16
	game.show_menu(false)

func toggle_damage():
	game.toggle_training()
	refresh()

func choose(role: String):
	game.inventory.choose(game,role)
	refresh()

func open():
	show()
	refresh()
	reset_size()
	if game.in_lobby:
		if game.lobby_manager: lobby_mode.grab_focus()
	else: resume.grab_focus()

func cancel():
	game.show_menu(false)

func _process(_delta):
	if visible: refresh()

func refresh():
	if not visible: return
	status.text = game.message if game.notice > 0 else ""
	var state: Dictionary = game.team_state
	var active: bool = state.get("active",false)
	var host: bool = game.connected and multiplayer.is_server()
	heading.text = "SOLO TRAINING" if game.solo else "PURSUIT"
	var trial: bool = game.trial_index >= 0
	var bots: bool = game.practice_mode == "bots"
	if trial: heading.text = "TIME TRIAL"
	elif bots: heading.text = "BOT MATCH"
	elif active and not game.solo:
		var mode: String = "sandbox" if state.phase == "sandbox" else state.settings.mode
		heading.text = Hangar.MODES[mode][0].to_upper()
	online.text = "PAUSED"
	if not game.solo:
		online.text = ("HOST" if host else "GUEST") + "    /    MATCH CONTINUES" if game.connected else "CONNECTING"
	online.text = "%s   /   %s     •     %s"%[Hangar.Catalog.NAMES[game.arena_id],Hangar.MODIFIERS[game.modifier_id],online.text]
	restart.visible = game.solo
	restart.text = "Restart trial" if trial else ("Rematch" if bots else "Restart training")
	damage.visible = game.solo and not bots
	damage.text = "Impact damage    /    " + ("Off" if game.pilot.safe else "On")
	lobby_card.visible = game.in_lobby
	lobby_note.visible = game.in_lobby
	lobby_button.visible = not game.in_lobby and game.can_manage()
	resume.visible = not game.in_lobby
	controls.visible = not game.in_lobby
	teams.visible = game.connected and not game.in_lobby
	share.visible = game.can_share_room_code()
	if share.visible: share.text = "Copy code    /    "+game.room
	if host and game.rtc and game.rtc.broker and game.rtc.broker.offline and not status.text:
		status.text = game.rtc.OFFLINE_NOTICE
	class_card.visible = not trial and not game.in_lobby
	trial_card.visible = trial
	if game.in_lobby:
		heading.text = "ROOM LOBBY"
		online.text = "%d %s    /    %s"%[game.lobby_size,"PILOT" if game.lobby_size == 1 else "PILOTS","HOST" if game.lobby_manager else "GUEST"]
		lobby_note.text = "Choose a mode and arena for everyone in the room." if game.lobby_manager else "The host is choosing the next game."
		lobby_note.text += "\n\nModifier\n" + Hangar.MODIFIERS[game.modifier_id]
		lobby_mode.disabled = not game.lobby_manager
		lobby_arena.disabled = not game.lobby_manager
		lobby_mode.select(game.ROOM_MODES.find(game.lobby_mode))
		if preview.get_meta("arena",-1) != game.lobby_map:
			preview.texture = load("res://previews/%d.jpg"%game.lobby_map)
			preview.set_meta("arena",game.lobby_map)
		lobby_arena.select(game.lobby_map)
		launch.visible = game.lobby_manager
		if not status.text:
			status.text = Hangar.MODES[game.lobby_mode][1] if game.lobby_manager else "Waiting for the host to launch the game."
		return
	if trial:
		var i: int = game.trial_index
		route.text = "%s    /    %s"%[game.trial_names[i],game.trial_difficulties[i]]
		route_note.text = game.trial_descriptions[i]
		record.text = "Personal best    /    "+Hangar.record_text(game.best)
		status.text = "Assisted runs cannot set a personal best." if game.pilot.safe or game.assisted else Hangar.MODES.trial[1]
		return
	var inventory = game.inventory
	var mine: Dictionary = state.get("players",{}).get(multiplayer.get_unique_id(),{})
	var role: String = mine.next if active and mine else inventory.role
	for key in classes: classes[key].set_pressed_no_signal(key == role)
	var profile: Array = Hangar.PROFILE[role]
	class_status.text = "Current    /    " + role
	if active and mine:
		class_status.text = "Current    /    " + mine.role
		if mine.next != mine.role:
			class_status.text += "      Next    /    " + mine.next
	description.text = profile[0]
	equipment.text = "Starting slot    /    " + inventory.equipment(inventory.slots[role],role)
	equipment.text += "\nSlot 3    /    Grapple"
	abilities.text = "Class abilities    /    %s   +   %s"%[profile[1],profile[3]]
	if game.pilot.utility_only:
		equipment.text = "Slot 3 locked    /    "+Hangar.MODIFIERS[game.modifier_id]
		abilities.text = "Host rules override your inventory."
	if not status.text:
		status.text = "Esc    Resume     /     Class abilities are available in team modes."
		if game.practice_mode == "solo":
			status.text = "Choose a class to switch immediately. Resume to test your abilities."
		elif active:
			status.text = "Class changes take effect immediately in the sandbox." if state.phase == "sandbox" else "Class changes apply on your next spawn."
			if state.phase == "result": status.text = "Class changes apply on rematch."
			elif state.phase == "break" or state.settings.mode == "elimination" and state.phase != "sandbox":
				status.text = "Class changes apply next round."
