extends PanelContainer
# The menu never reads clipboard contents or starts discovery on its own.
const Style = preload("res://ui_style.gd")
const INK = Style.INK
const LIME = Style.GOLD
const ICE = Style.CYAN
const DIM = Style.MUTED
const SOFT = Style.SLATE
const WHITE = Style.PAPER
var game
var status := Label.new()
var online := Label.new()
const Hangar = preload("res://hangar.gd")
var heading: Label
var session: HBoxContainer
var lobby_note: Label
var lobby_button: Button
var home_button: Button
var exit_dialog := ConfirmationDialog.new()
var exit_source: Button
var exit_to_lobby := false
var lobby_card: PanelContainer
var lobby_arena := OptionButton.new()
var lobby_mode := OptionButton.new()
var preview := TextureRect.new()
var invite: Button
var bot_rows := []
var side_buttons := []
var side_row: HBoxContainer
const ModifierPicker = preload("res://modifier_picker.gd")
var modifier := ModifierPicker.new()
var course_pick := OptionButton.new()
const Bot = preload("res://practice_bot.gd")
var tables := []
var team_titles := []
var observers: Label
var observer_row: HBoxContainer
var menus := {}
var kit_heading: Label
var launch: Button
var controls: Button
var resume: Button
var restart: Button
const Clues = preload("res://district/clues.gd")
var clue_button: Button
var hint: Label
var clue_index := -1
var practice_maps: Button
var teams: Button
var share: Button
var class_card: PanelContainer
var trial_card: PanelContainer
var route: Label
var route_note: Label
var record: Label
var classes := {}
var change_class: Button
var match_rules: Button
var picking := false
var picks: HBoxContainer
var class_status: Label
var description: Label
var equipment: Label
var abilities: Label
func surface(tint: Color, margin: int, edge := Color.TRANSPARENT) -> StyleBoxFlat:
	return Style.surface(tint,margin,edge)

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

func brand_icon(parent: Control, pixels: int) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = preload("res://kinetic.svg")
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2.ONE*pixels
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(icon)
	return icon

func branded_header(parent: Control, pixels := 34) -> HBoxContainer:
	var header := row(parent)
	brand_icon(header,pixels)
	return header

func card(parent, heading: String, accent: Color) -> VBoxContainer:
	var slab := PanelContainer.new()
	parent.add_child(slab)
	var stock := surface(SOFT,18)
	stock.border_width_top = 3
	stock.border_color = accent
	stock.border_width_right = 0
	stock.border_width_left = 0
	stock.border_width_bottom = 0
	slab.add_theme_stylebox_override("panel",stock)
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
		control.add_theme_stylebox_override("hover",surface(Color("ffe190"),6))
		control.add_theme_color_override("font_hover_color",INK)
	control.pressed.connect(action)
	game.sounds.bind_button(control)
	parent.add_child(control)
	return control

func setup(main):
	game = main
	hide()
	add_theme_stylebox_override("panel",surface(INK,24))
	theme = Style.theme()
	var body := VBoxContainer.new()
	add_child(body)
	body.add_theme_constant_override("separation",15)
	var header := branded_header(body)
	heading = text(header,"",30,WHITE)
	var strong := FontVariation.new()
	strong.base_font = ThemeDB.fallback_font
	strong.variation_embolden = 0.9
	heading.add_theme_font_override("font",Style.display())
	text(header,"",15,LIME,online).size_flags_horizontal = SIZE_EXPAND_FILL
	online.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	online.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	session = row(body)
	session.add_theme_constant_override("separation",14)
	var nav := VBoxContainer.new()
	session.add_child(nav)
	nav.custom_minimum_size.x = 195
	nav.add_theme_constant_override("separation",10)
	lobby_note = text(nav,"",17,ICE)
	lobby_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resume = button(nav,"Resume",game.show_menu.bind(false),true)
	resume.custom_minimum_size.y = 54
	resume.add_theme_font_override("font",strong)
	resume.add_theme_font_size_override("font_size",21)
	change_class = button(nav,"Change class",func():
		picking = not picking
		refresh()
		if picking: classes[game.inventory.role].grab_focus())
	match_rules = button(nav,"Match rules",func():
		game.team_view.toggle()
		game.team_view.sheet.toggle_options())
	restart = button(nav,"Restart training",restart_training)
	clue_button = button(nav,"Show a clue",next_clue)
	practice_maps = button(nav,"Quit to Practice",func(): game.training_menu())
	teams = button(nav,"Teams",func(): game.team_view.toggle())
	invite = button(nav,"Invite friends",game.invite)
	share = button(nav,"",game.copy_room_code)
	lobby_button = button(nav,"Return to lobby",func(): request_exit(lobby_button,true))
	controls = button(nav,"Settings",game.settings.open)
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	nav.add_child(spacer)
	home_button = button(nav,"Quit to Home",func(): request_exit(home_button,false))
	game.add_child(exit_dialog)
	exit_dialog.confirmed.connect(confirm_exit)
	exit_dialog.canceled.connect(cancel_exit)
	for control in [exit_dialog.get_cancel_button(),exit_dialog.get_ok_button()]:
		control.gui_input.connect(func(event: InputEvent):
			if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
				control.accept_event()
				exit_dialog.hide()
				cancel_exit())
	var lobby := card(session,"ROOM SETTINGS",WHITE)
	lobby_card = lobby.get_parent()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	lobby_card.custom_minimum_size.x = 298
	preview.custom_minimum_size.y = 133
	lobby.add_child(preview)
	for mode in game.ROOM_MODES: lobby_mode.add_item(Hangar.MODES[mode][0])
	for arena in Hangar.Catalog.NAMES: lobby_arena.add_item(arena)
	for pick in [lobby_mode,lobby_arena]:
		lobby.add_child(pick)
		pick.custom_minimum_size.y = 40
		pick.item_selected.connect(select_room)
	lobby.add_child(modifier)
	modifier.custom_minimum_size.y = 40
	modifier.changed.connect(select_room)
	lobby.add_child(course_pick)
	course_pick.custom_minimum_size.y = 40
	course_pick.item_selected.connect(select_room)
	launch = button(lobby,"Launch game",game.team_action.bind("launch_room"),true)
	lobby_card.hide()
	var kit := card(session,"PILOT CLASS",WHITE)
	class_card = kit.get_parent()
	class_card.custom_minimum_size.x = 666
	kit_heading = kit.get_child(0)
	picks = row(kit)
	for role in game.inventory.ROLES:
		var pick := button(picks,role,choose.bind(role))
		pick.toggle_mode = true
		pick.tooltip_text = Hangar.PROFILE[role][0]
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
	hint = text(kit,"",17,LIME)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_row = row(kit)
	for side in 2:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation",6)
		side_row.add_child(column)
		var accent := ICE if side == 0 else Color("ff925f")
		team_titles.append(text(column,"",19,accent))
		var table := GridContainer.new()
		column.add_child(table)
		table.columns = 4
		table.add_theme_constant_override("v_separation",3)
		table.add_theme_constant_override("h_separation",4)
		table.custom_minimum_size.y = 196
		tables.append(table)
		var actions := row(column)
		side_buttons.append(button(actions,"Join",game.team_action.bind("team",{"team":side})))
		var plus := button(actions,"+ Add bot",game.team_action.bind("add_bot",{"team":side}))
		plus.add_theme_color_override("font_color",accent)
		bot_rows.append(plus)
	observer_row = row(kit)
	observers = text(observer_row,"",15,DIM)
	observers.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	observers.size_flags_horizontal = SIZE_EXPAND_FILL
	var watch := button(observer_row,"Spectate",game.team_action.bind("team",{"team":-1}))
	watch.size_flags_horizontal = SIZE_SHRINK_END
	watch.custom_minimum_size.x = 150
	side_buttons.append(watch)
	var course := card(session,"COURSE",WHITE)
	trial_card = course.get_parent()
	trial_card.custom_minimum_size.x = 434
	route = text(course,"",20,LIME)
	route_note = text(course,"",16,WHITE)
	route_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	record = text(course,"",17,ICE)
	text(course,"Return to the lobby to switch courses.")
	text(body,"",16,LIME,status)
	status.clip_text = true
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	minimum_size_changed.connect(reset_size)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH

func cell(table: GridContainer, words: String, width: int, tint: Color):
	var label := text(table,words,13,tint)
	label.tooltip_text = words
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.custom_minimum_size = Vector2(width,32)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func bot_options(table: GridContainer, id: int):
	var menu := MenuButton.new()
	menus[id] = menu
	table.add_child(menu)
	menu.text = "\u22ef"
	menu.tooltip_text = "Bot options"
	menu.focus_mode = FOCUS_ALL
	menu.flat = false
	menu.custom_minimum_size.x = 36
	var popup := menu.get_popup()
	popup.add_separator("Class")
	for i in game.TeamMatch.ROLES.size():
		var role: String = game.TeamMatch.ROLES[i]
		popup.add_radio_check_item(role,i)
		popup.set_item_checked(popup.item_count-1,role == game.lobby_roles[id])
	popup.add_separator("Difficulty")
	for i in Bot.LEVELS.size():
		popup.add_radio_check_item(Bot.LEVELS[i],10+i)
		popup.set_item_checked(popup.item_count-1,i == game.bot_levels[id])
	popup.add_separator()
	popup.add_item("Move to "+game.TeamMatch.TEAM_NAMES[1-game.lobby_teams[id]],20)
	popup.add_item("Remove bot",21)
	popup.id_pressed.connect(func(choice):
		var data := {"id":id}
		if choice < 10: data["role"] = game.TeamMatch.ROLES[choice]
		elif choice < 20: data["difficulty"] = choice-10
		elif choice == 20: data["team"] = 1-game.lobby_teams[id]
		else: data["remove"] = true
		game.team_action("edit_bot",data))

func refresh_roster():
	var mine := multiplayer.get_unique_id()
	var versus: bool = game.lobby_mode in game.BOT_MODES
	var focus = menus.find_key(get_viewport().gui_get_focus_owner())
	menus.clear()
	var watching := []
	var humans := {}
	for id in game.lobby_roles:
		if id in game.bot_levels: continue
		humans[id] = game.pilot_name(id,humans.size()+1)
		if game.lobby_teams[id] == -1: watching.append(humans[id]+(" (You)" if id == mine else ""))
	observers.text = "SPECTATORS    /    "+(",  ".join(watching) if watching else "None")
	side_buttons[2].disabled = game.spectating
	for side in 2:
		var table: GridContainer = tables[side]
		for child in table.get_children():
			table.remove_child(child)
			child.queue_free()
		var count: int = game.lobby_teams.values().count(side)
		team_titles[side].text = "%s    /    %d"%[game.TeamMatch.TEAM_NAMES[side].to_upper(),count] if versus else ("PILOTS" if side == 0 else "")
		bot_rows[side].visible = game.lobby_manager and versus
		bot_rows[side].disabled = count >= game.lobby_capacity
		side_buttons[side].visible = versus or side == 0
		side_buttons[side].text = "Join "+game.TeamMatch.TEAM_NAMES[side] if versus else ("Play" if game.spectating else "Playing")
		side_buttons[side].disabled = (game.lobby_teams[mine] == side or count >= game.lobby_capacity) if versus else not game.spectating
		if not versus and side == 1 and count == 0: continue
		cell(table,"PILOT",122,DIM)
		cell(table,"CLASS",66,DIM)
		cell(table,"TYPE" if versus else "",61,DIM)
		cell(table,"",36,DIM)
		for id in game.lobby_roles:
			if game.lobby_teams[id] != side: continue
			var bot: bool = id in game.bot_levels
			cell(table,"Bot %d"%(id-2147483647) if bot else humans[id],122,LIME if id == mine else WHITE)
			cell(table,game.lobby_roles[id],66,WHITE)
			cell(table,Bot.LEVELS[game.bot_levels[id]] if bot else ("You" if id == mine else "Human"),61,DIM)
			if bot and game.lobby_manager: bot_options(table,id)
			else: cell(table,"",36,DIM)
	if menus.has(focus): menus[focus].grab_focus()

func select_room(_index: int):
	var mode: String = game.ROOM_MODES[lobby_mode.selected]
	var map := lobby_arena.selected
	if mode != "trial" and map >= Hangar.Catalog.NAMES.size(): map = 0
	var index := course_pick.selected if mode == "trial" and map == game.lobby_map and course_pick.visible else 0
	game.team_action("select_room",{"mode":mode,"map":map,"course":index,"modifier":modifier.mask})

func reset_clues():
	clue_index = -1
	clue_button.text = "Show a clue"
	hint.text = ""

func next_clue():
	var list: Array = Clues.BY_ARENA[Hangar.Catalog.FOLDERS[game.arena_id]]
	clue_index += 1
	if clue_index == list.size():
		reset_clues()
		return
	hint.text = "CLUE   %02d / %02d      %s"%[clue_index+1,list.size(),list[clue_index]]
	clue_button.text = "Next clue" if clue_index+1<list.size() else "Hide clues"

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

func choose(role: String):
	if game.in_lobby:
		game.inventory.role = role
		if game.inventory.save() != OK: game.tell("Could not save inventory")
		game.team_action("class",{"role":role})
	else: game.inventory.choose(game,role)
	refresh()

# A dedicated server's manager can move the group, but leaving only closes
# the whole room when the departing pilot actually hosts it.
func request_exit(source: Button, to_lobby: bool):
	if exit_dialog.visible or not source.is_visible_in_tree(): return
	if to_lobby and (game.in_lobby or not game.can_manage()): return
	exit_source = source
	exit_to_lobby = to_lobby
	if game.local_room or not game.connected or (not to_lobby and not multiplayer.is_server()):
		confirm_exit()
		return
	exit_dialog.title = "Return to lobby?" if to_lobby else "Close this room?"
	if to_lobby:
		exit_dialog.dialog_text = "Return everyone to the lobby? This ends the match."
		if game.team_state.get("phase") in ["live","break","sudden","result"]:
			exit_dialog.dialog_text += "\nMatch scores reset. The room keeps its rules.\nChanging competitive modes resets the time limit."
	else:
		exit_dialog.dialog_text = "Quitting closes this room and disconnects all other pilots and spectators."
	exit_dialog.ok_button_text = "Return everyone" if to_lobby else "Close room"
	exit_dialog.popup_centered()
	exit_dialog.get_cancel_button().grab_focus()

func confirm_exit():
	if not exit_source or not exit_source.is_visible_in_tree(): return
	exit_source = null
	if exit_to_lobby:
		if not game.in_lobby and game.can_manage(): game.team_action("lobby")
	else:
		game.go_home()

func cancel_exit():
	if is_instance_valid(exit_source) and exit_source.is_visible_in_tree():
		exit_source.grab_focus.call_deferred()
	exit_source = null

func open():
	picking = false
	show()
	refresh()
	reset_size()
	if game.in_lobby:
		if game.lobby_manager: lobby_mode.grab_focus()
		else: classes[game.inventory.role].grab_focus()
	else: resume.grab_focus()

func cancel():
	game.show_menu(false)

func _process(_delta):
	if exit_dialog.visible and (not game.connected or not is_instance_valid(exit_source) or not exit_source.is_visible_in_tree()):
		exit_dialog.hide()
		exit_source = null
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
	if game.local_room: online.text = "LOCAL    /    PAUSED"
	elif not game.solo:
		online.text = ("HOST" if host else "GUEST") + "    /    MATCH CONTINUES" if game.connected else "CONNECTING"
	online.text = "%s   /   %s     •     %s"%[Hangar.Catalog.title(game.arena_id),ModifierPicker.describe(game.modifier_id),online.text]
	restart.visible = game.solo or (trial and game.local_room)
	restart.text = "Restart trial" if trial else ("Rematch" if bots else "Restart training")
	clue_button.visible = game.exploring
	hint.visible = game.exploring and clue_index >= 0
	if game.exploring:
		heading.text = "EXPLORE"
		restart.text = "Return to spawn"
	practice_maps.visible = game.practice_mode != "" and not game.in_lobby
	home_button.visible = not practice_maps.visible
	if game.training:
		heading.text = game.training.title()
		online.text = ModifierPicker.describe(game.modifier_id)+"    /    PRACTICE    /    PAUSED"
	lobby_card.visible = game.in_lobby
	lobby_note.visible = game.in_lobby
	lobby_button.visible = not game.in_lobby and game.can_manage()
	resume.visible = not game.in_lobby
	controls.visible = true
	teams.visible = game.connected and not game.in_lobby
	teams.text = "Teams   /   "+game.bindings.prompt("roster")
	share.visible = game.can_share_room_code()
	if share.visible: share.text = "Copy code    /    "+game.room
	if host and game.rtc and game.rtc.broker and game.rtc.broker.offline and not status.text:
		status.text = game.rtc.OFFLINE_NOTICE
	match_rules.visible = teams.visible and game.can_manage() and not game.spectating and not trial
	change_class.visible = not game.in_lobby and not game.spectating
	class_card.visible = game.in_lobby or change_class.visible
	class_card.custom_minimum_size.x = 455 if trial else 666
	picks.visible = game.in_lobby or picking
	observer_row.visible = game.in_lobby
	kit_heading.text = "SELECT YOUR CLASS" if game.in_lobby else ("CHANGE CLASS" if picking else "LOADOUT")
	for detail in [description,equipment,abilities]: detail.visible = not game.in_lobby
	side_row.visible = game.in_lobby
	invite.visible = game.in_lobby and game.local_room
	invite.disabled = game.local_room and game.rtc != null
	invite.text = "Creating room..." if invite.disabled else "Invite friends"
	trial_card.visible = trial
	if game.in_lobby:
		heading.text = "ROOM LOBBY"
		online.text = "%d %s    /    %s"%[game.lobby_size,"PILOT" if game.lobby_size == 1 else "PILOTS","HOST" if game.lobby_manager else "GUEST"]
		lobby_note.text = "Choose a mode and arena for everyone in the room." if game.lobby_manager else "The host is choosing the next game."
		lobby_note.text += "\n\n" + ("Spectating" if game.spectating else ("Playing on "+game.TeamMatch.TEAM_NAMES[game.lobby_teams[multiplayer.get_unique_id()]] if game.lobby_mode in game.BOT_MODES else "Playing"))
		modifier.display(game.modifier_id,game.lobby_manager)
		lobby_mode.disabled = not game.lobby_manager
		lobby_arena.disabled = not game.lobby_manager
		lobby_mode.select(game.ROOM_MODES.find(game.lobby_mode))
		var racing: bool = game.lobby_mode == "trial"
		if preview.get_meta("arena",-1) != game.lobby_map:
			preview.visible = game.lobby_map < Hangar.Catalog.NAMES.size()
			if preview.visible: preview.texture = preload("res://assets.gd").preview(game.lobby_map)
			preview.set_meta("arena",game.lobby_map)
			course_pick.clear()
			for track in Hangar.Catalog.tracks(game.lobby_map):
				course_pick.add_item(track.name+"   /   "+track.difficulty)
				course_pick.set_item_tooltip(course_pick.item_count-1,track.description)
		course_pick.visible = racing
		course_pick.disabled = not game.lobby_manager or course_pick.item_count < 2
		course_pick.select(game.lobby_course)
		lobby_arena.select(game.lobby_map)
		launch.visible = game.lobby_manager
		var seats: Array = game.lobby_teams.values()
		var competitive: bool = game.lobby_mode in game.TeamMatch.MODES
		if competitive: lobby_note.text += "\n\n" + Hangar.MODES[game.lobby_mode][1]
		var missing := 1 if not seats.has(0) else (2 if not seats.has(1) else 0)
		var pilots := seats.count(0)+seats.count(1)
		launch.disabled = invite.disabled or pilots == 0 or (competitive and missing != 0) or (game.lobby_mode == "pursuit" and pilots > 2)
		launch.text = "Launch game"
		if invite.disabled: launch.text = "Preparing room…"
		elif pilots == 0: launch.text = "Select Play to launch"
		elif competitive and missing: launch.text = "Add a "+game.TeamMatch.TEAM_NAMES[missing-1]+" pilot"
		elif game.lobby_mode == "pursuit" and pilots > 2: launch.text = "Pursuit needs ≤ 2 pilots"
		if not status.text:
			status.text = Hangar.MODES[game.lobby_mode][1] if game.lobby_manager else "Waiting for the host to launch the game."
			if competitive and missing:
				status.text = game.TeamMatch.TEAM_NAMES[missing-1]+" needs a pilot. " + ("Add a bot or invite a friend." if game.lobby_manager else "Choose a team to play.")
			elif competitive:
				var a := seats.count(0)
				var b := seats.count(1)
				var bot_count: int = game.bot_levels.size()
				var label: String = "Uneven" if a != b else Hangar.MODES[game.lobby_mode][0]
				status.text = "%s   /   %d vs %d   •   %d human, %d AI"%[label,a,b,pilots-bot_count,bot_count]
				if game.lobby_mode == "lts":
					var lives: int = game.lobby_reserves+1
					status.text += "   /   %d vs %d lives"%[a*lives,b*lives]
			elif pilots == 0: status.text = "Select Play to enter the game."
			elif game.lobby_mode == "pursuit":
				if pilots > 2: status.text = "Pursuit has two seats. Extra pilots must spectate."
				elif pilots == 1: status.text = "Solo warm-up. Invite a friend before launching to play a chase."
		active = false
	if trial:
		var i: int = game.trial_index
		var track: Dictionary = Hangar.Catalog.tracks(game.arena_id)[i]
		route.text = "%s    /    %s"%[track.name,track.difficulty]
		route_note.text = track.description
		record.text = "Personal best    /    "+Hangar.record_text(game.best)
		status.text = "Assisted runs cannot set a personal best." if game.pilot.safe or game.assisted else Hangar.MODES.trial[1]
	var inventory = game.inventory
	var mine: Dictionary = state.get("players",{}).get(multiplayer.get_unique_id(),{})
	var role: String = mine.next if active and mine else inventory.role
	if game.in_lobby: role = game.lobby_roles.get(multiplayer.get_unique_id(),role)
	for key in classes: classes[key].set_pressed_no_signal(key == role)
	var profile: Array = Hangar.PROFILE[role]
	class_status.text = ("Selected    /    " + role + "      ·      " + inventory.equipment(1,role) + "   +   " + inventory.equipment(2,role)) if game.in_lobby else "Current    /    " + role
	if active and mine:
		class_status.text = "Current    /    " + mine.role
		if mine.next != mine.role:
			class_status.text += "      Next    /    " + mine.next
	description.text = profile[0]
	equipment.text = "%s    /    %s"%[inventory.equipment(1,role),profile[1]]
	abilities.text = "%s    /    %s"%[inventory.equipment(2,role),profile[3]]
	if not status.text:
		status.text = "Esc    Resume     /     Choose a class to switch immediately."
		if game.exploring:
			status.text = "Esc    Resume     /     Look for 30 hidden details. No timer or score."
		elif game.practice_mode == "solo":
			status.text = "Choose a class to switch immediately. Resume to test your abilities."
		elif active:
			status.text = "Class changes take effect immediately in the sandbox." if state.phase == "sandbox" else "Class changes apply on your next spawn."
			if state.phase == "result": status.text = "Class changes apply on rematch."
			elif state.phase == "break" or state.settings.mode == "elimination" and state.phase != "sandbox":
				status.text = "Class changes apply next round."
