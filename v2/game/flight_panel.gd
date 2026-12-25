extends PanelContainer

const Assets = preload("res://assets.gd")
const Style = preload("res://ui_style.gd")
const ICE = Color("65e5ff")
const GOLD = Color("ffc536")
const DIM = Color("cccadb")
const MODES = {"lts":"Last team standing","elimination":"Elimination series","ctf":"Capture the hammer","deathmatch":"Deathmatch","hill":"King of the Hill"}
const OPTIONS = {"abilities":"Class abilities","balance":"Auto balance","contact":"Contact","knockback":"Pulse push","protection":"Pulse shield","continuous":"Continuous healing"}
var boards := []
var headings := []
var switch_class := Button.new()
var body := VBoxContainer.new()
var view
var game
var title := Label.new()
var hint := Label.new()
var host := []
var values := {}
var settings := {}
var start := Button.new()
var back := Button.new()
var result_options := Button.new()
var return_lobby := Button.new()
var expanded := false
var start_pending_until := 0
var voice_menu := MenuButton.new()
var team_buttons := []
var sandbox := Button.new()
var pursuit := Button.new()
var rules: VBoxContainer

func style(tint: Color, border := 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = tint
	box.border_color = ICE
	box.set_border_width_all(border)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box

func label(parent, text: String, size := 15, color := DIM, existing := Label.new()):
	parent.add_child(existing)
	existing.text = text
	existing.add_theme_font_size_override("font_size",size)
	existing.add_theme_color_override("font_color",color)

func button(parent, text: String, action: Callable, existing := Button.new()) -> Button:
	parent.add_child(existing)
	existing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	existing.text = text
	existing.pressed.connect(action)
	game.sounds.bind_button(existing)
	return existing

func row(parent) -> HBoxContainer:
	var line := HBoxContainer.new()
	parent.add_child(line)
	return line

func column(parent, text: String, width: int) -> VBoxContainer:
	var group := VBoxContainer.new()
	group.custom_minimum_size.x = width
	group.add_theme_constant_override("separation",6)
	parent.add_child(group)
	label(group,text,18,ICE)
	return group

func setup(owner_view):
	view = owner_view
	game = view.game
	theme = Style.theme()
	theme.default_font_size = 15
	for key in ["normal","hover","pressed","disabled","focus"]:
		var color := Color("343347")
		if key in ["hover","pressed"]: color = Color("484760")
		if key == "disabled": color = Color("222132")
		if key == "focus": color = Color.TRANSPARENT
		theme.set_stylebox(key,"Button",style(color,2 if key == "focus" else 0))
	add_theme_stylebox_override("panel",style(Color("141322fa")))
	visibility_changed.connect(func():
		var selector = game.panel.selector
		if not visible and selector.visible and selector.backing == body: selector.close())
	add_child(body)
	body.add_theme_constant_override("separation",13)
	label(game.panel.branded_header(body,26),"",22,GOLD,title)
	var columns := row(body)
	columns.add_theme_constant_override("separation",24)
	var pilots := VBoxContainer.new()
	pilots.add_theme_constant_override("separation",14)
	columns.add_child(pilots)
	var board := row(pilots)
	board.add_theme_constant_override("separation",18)
	for side in 2:
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel",style(Color("2d2c40")))
		board.add_child(panel)
		var group := column(panel,"",406)
		var heading: Label = group.get_child(0)
		heading.add_theme_color_override("font_color",ICE if side == 0 else Color("ff9965"))
		headings.append(heading)
		var grid := GridContainer.new()
		grid.columns = 6
		grid.add_theme_constant_override("v_separation",6)
		grid.custom_minimum_size.y = 180
		group.add_child(grid)
		var rows := []
		for i in 5:
			var cells := []
			for width in [114,74,30,30,78,52]:
				if i and cells.size() == 1:
					var pilot := Style.PilotCell.new(width)
					grid.add_child(pilot)
					cells.append(pilot)
					continue
				var cell := Label.new()
				label(grid,"",15,DIM,cell)
				cell.custom_minimum_size.x = width
				cell.clip_text = true
				cell.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				cells.append(cell)
			rows.append(cells)
		boards.append(rows)
	var teams := row(pilots)
	for t in 2:
		team_buttons.append(button(teams,game.TeamMatch.TEAM_NAMES[t],game.team_action.bind("team",{"team":t})))
	button(pilots,"Character select",func(): game.panel.selector.open(body,switch_class,game.panel.choose),switch_class)
	rules = column(columns,"MATCH RULES",326)
	host.append(button(rules,"",change.bind("mode",1)))
	values.mode = host.back()
	for key in ["size","respawns","duration"]:
		var line := row(rules)
		host.append(button(line,"−",change.bind(key,-1)))
		var value := Label.new()
		value.custom_minimum_size.x = 211
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label(line,"",15,Color.WHITE,value)
		values[key] = value
		host.append(button(line,"+",change.bind(key,1)))
	for key in OPTIONS:
		values[key] = button(rules,"",change.bind(key,1))
		host.append(values[key])
	label(body,"",15,GOLD,hint)
	var footer := row(body)
	voice_menu.about_to_popup.connect(voice_choices)
	voice_menu.get_popup().id_pressed.connect(game.chat.toggle_mute)
	footer.add_child(voice_menu)
	button(footer,"Back",view.toggle,back).name = "Back"
	button(footer,"Options",toggle_options,result_options)
	button(footer,"Return to lobby",func(): game.panel.request_exit(return_lobby,true),return_lobby)
	button(footer,"Pursuit",game.team_action.bind("pursuit",{}),pursuit)
	button(footer,"Team sandbox",game.team_action.bind("sandbox",{}),sandbox)
	button(footer,"Start match",start_match,start)
	start.add_theme_color_override("font_color",GOLD)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_MINSIZE)
	hide()

func voice_choices():
	var menu := voice_menu.get_popup()
	menu.clear()
	menu.add_check_item("Mute all incoming voice",0)
	menu.set_item_checked(0,game.chat.mute_all)
	for id in game.pilot_names:
		if id == multiplayer.get_unique_id(): continue
		menu.add_check_item("Mute " + game.pilot_names[id],id)
		menu.set_item_checked(menu.item_count-1,game.chat.muted.has(id))

func change(key: String, direction: int):
	var value = settings[key]
	match key:
		"mode": value = MODES.keys()[(MODES.keys().find(value)+1)%MODES.size()]
		"size": value = clampi(value+direction,1,4)
		"respawns": value = clampi(value+direction,0,20)
		"duration": value = clampi(value+30*direction,10,3600)
		_: value = not value
	game.team_action("settings",{key:value})

func draw_teams(players: Dictionary, id: int, captures: bool):
	for side in 2:
		var ids := []
		var alive := 0
		for key in players:
			var p: Dictionary = players[key]
			if p.team != side: continue
			ids.append(key)
			if p.online and p.alive: alive += 1
		headings[side].text = "%s     %d / %d alive"%[game.TeamMatch.TEAM_NAMES[side].to_upper(),alive,ids.size()]
		for i in 5:
			var cells: Array = boards[side][i]
			var words := ["PLAYER","PILOT","K","D","CAP" if captures else "STATUS","K/D"]
			var tint := DIM
			if i > 0:
				words = ["","","","","",""]
				if i <= ids.size():
					var key = ids[i-1]
					var p: Dictionary = players[key]
					var status := "Alive" if p.alive else ("%.1f s"%p.respawn if p.respawn > 0 else "Out")
					if not p.online: status = "Offline"
					tint = GOLD if key == id else (Color.WHITE if p.online and p.alive else DIM)
					words = [("• " if key == id else "")+game.pilot_name(key,p.slot_id),p.role,str(p.kills),str(p.deaths),str(p.captures) if captures else status,"%.2f"%(float(p.kills)/p.deaths) if p.deaths else "—"]
			for j in cells.size():
				if i and j == 1:
					cells[j].display(words[j],tint)
					continue
				cells[j].text = words[j]
				if cells[j].get_theme_color("font_color") != tint: cells[j].add_theme_color_override("font_color",tint)

func toggle_options():
	expanded = not expanded
	refresh()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_MINSIZE)

func show_sheet():
	expanded = false
	refresh()
	show()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_MINSIZE)
	if game.team_state.get("phase","") == "result" and not start.disabled:
		start.grab_focus()
	else:
		back.grab_focus()

func refresh():
	back.text = "Back   /   "+game.bindings.prompt("ui_cancel" if game.bindings.using_pad else "roster")
	var state: Dictionary = game.team_state
	var id: int = multiplayer.get_unique_id()
	var manage: bool = game.connected and game.can_manage()
	voice_menu.visible = game.chat.in_game()
	voice_menu.text = "Voice muted" if game.chat.mute_all else "Voice"
	if not game.chat.mute_all and game.chat.muted:
		voice_menu.text += " (%d muted)" % game.chat.muted.size()
	var phase: String = state.get("phase","pursuit")
	var finished := phase == "result"
	var editable: bool = manage and not game.spectating and phase in ["sandbox","result"]
	title.text = "KINETIC    /    %s      +      %s" % [phase.to_upper(), "HOST" if manage else ("SOLO" if game.solo else "GUEST")]
	rules.visible = expanded and manage
	result_options.visible = finished and editable
	result_options.text = "Summary" if expanded else "Match settings"
	return_lobby.visible = finished and manage
	for button_node in [pursuit,sandbox]: button_node.visible = rules.visible
	start.visible = rules.visible if not finished else not game.spectating and (manage or game.practice_mode == "bots")
	for button_node in team_buttons: button_node.visible = phase == "sandbox" and game.practice_mode == "" and not game.spectating
	if game.practice_mode == "solo": title.text = "KINETIC    /    "+(game.training.title() if game.training else "TRAINING")
	hint.text = "K   Kills      D   Deaths      •   Your pilot"
	if rules.visible: hint.text = "Set match rules in the sandbox before starting."
	if game.practice_mode:
		hint.text = "Bots paused. Change your loadout for your next spawn." if game.practice_mode == "bots" else "Training paused. Change your loadout here."
	if phase == "result":
		hint.text = "Choose a loadout and start a rematch." if manage or game.practice_mode else "Choose a loadout while the host prepares a rematch."
	if game.spectating:
		hint.text = "Return to the lobby to launch another match." if manage else "Waiting for the host."
	if game.notice>0: hint.text = game.message.left(110)
	pursuit.disabled = not manage or phase in ["pursuit","trial"] or game.lobby_bots > 0 or game.spectating
	sandbox.disabled = not manage or phase in ["sandbox","trial"] or game.spectating
	var pending := Time.get_ticks_msec() < start_pending_until
	if pending: hint.text = "Waiting for the host to start the match…"
	start.disabled = pending or game.spectating or (not editable and not (game.practice_mode == "bots" and phase == "result"))
	start.text = "Rematch" if phase == "result" else "Start match"
	var players: Dictionary = state.get("players",{})
	var mine: Dictionary = players.get(id,{})
	if finished:
		var outcome := "Draw"
		if state.winning_team >= 0:
			outcome = state.result if game.spectating or mine.is_empty() else ("Victory" if state.winning_team == mine.team else "Defeat")
		title.text = "%s    /    Volt %d–%d Ember    /    %s" % [outcome,state.final_score[0],state.final_score[1],state.end_reason]
	switch_class.visible = not mine.is_empty() and not game.spectating and state.get("armed",false)
	draw_teams(players,id,finished and state.final_mode == "ctf")
	if mine and (mine.next != mine.role or state.me.get("loadout_pending",false)):
		hint.text = "Queued    /    "+Assets.pilot_label(mine.next)+"    /    "+game.inventory.equipment_name(1,mine.next)+" + "+game.inventory.equipment_name(2,mine.next)
	for b in team_buttons: b.disabled = mine.is_empty() or phase != "sandbox" or game.practice_mode != ""
	for b in host: b.disabled = not editable
	settings = state.get("settings",{})
	for key in ["mode","size","respawns","duration"] + OPTIONS.keys():
		if settings.is_empty():
			values[key].text = OPTIONS.get(key,key.capitalize()) + "    /    —"
			if values[key] is Button: values[key].disabled = true
			continue
		var v = settings[key]
		match key:
			"mode": values[key].text = MODES[v]
			"size": values[key].text = "Up to %d per team"%v
			"respawns":
				values[key].text = "Unlimited respawns" if settings.mode in ["ctf","deathmatch","hill"] else "No respawns"
				if settings.mode=="lts": values[key].text = "Elimination (0)" if v == 0 else "1 respawn per pilot" if v == 1 else "%d respawns per pilot"%v
			"duration": values[key].text = "Timer    %02d:%02d"%[int(v/60),int(v)%60]
			_: values[key].text = OPTIONS[key] + ("    /    ON" if v else "    /    OFF")

func start_match():
	if start.disabled or not visible: return
	if not game.practice_mode and not multiplayer.is_server():
		# Allow a retry if the request was dropped by the host action budget.
		start_pending_until = Time.get_ticks_msec() + 3000
		start.disabled = true
	game.team_action("rematch" if game.practice_mode else "start")
