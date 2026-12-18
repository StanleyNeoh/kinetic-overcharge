extends PanelContainer

const ICE = Color("52f8ff")
const LIME = Color("ccff47")
const DIM = Color("b6c9e0")
const MODES = {"lts":"Last team standing","elimination":"Elimination","ctf":"Capture the flag"}
const OPTIONS = {"friendly":"Friendly fire","impact":"Impact damage","abilities":"Class abilities","balance":"Auto balance","contact":"Contact","knockback":"Pulse push","protection":"Pulse shield","continuous":"Continuous healing"}
const COMFORT = {"steady":"Reduced shake","dim":"Reduced flashes","numbers":"Damage numbers","minimal":"Minimal HUD","reduced":"Reduced effects"}
var view
var game
var title := Label.new()
var roster := Label.new()
var stats := Label.new()
var hint := Label.new()
var host := []
var values := {}
var settings := {}
var start := Button.new()
var back := Button.new()
var result_options := Button.new()
var return_lobby := Button.new()
var expanded := false
var settings_box: VBoxContainer
var kit_hint := Label.new()
var start_pending_until := 0
var voice_menu := MenuButton.new()
var pilot_buttons := []
var team_buttons := []
var sandbox := Button.new()
var pursuit := Button.new()
var rules: VBoxContainer
var comfort_title: Label
var switch_hint := Label.new()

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
	theme = Theme.new()
	theme.default_font_size = 15
	for key in ["normal","hover","pressed","disabled","focus"]:
		var color := Color("23374f")
		if key in ["hover","pressed"]: color = Color("425b7d")
		if key == "disabled": color = Color("152238")
		if key == "focus": color = Color.TRANSPARENT
		theme.set_stylebox(key,"Button",style(color,2 if key == "focus" else 0))
	add_theme_stylebox_override("panel",style(Color("081322fa")))
	var body := VBoxContainer.new()
	add_child(body)
	body.add_theme_constant_override("separation",13)
	label(body,"",22,LIME,title)
	var columns := row(body)
	columns.add_theme_constant_override("separation",24)
	var pilots := column(columns,"01   /   FLIGHT ROSTER",350)
	var board := row(pilots)
	roster.custom_minimum_size = Vector2(183,221)
	label(board,"",15,Color.WHITE,roster)
	label(board,"",15,DIM,stats)
	stats.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var teams := row(pilots)
	for t in 2:
		team_buttons.append(button(teams,game.TeamMatch.TEAM_NAMES[t],game.team_action.bind("team",{"team":t})))
	var roles := row(pilots)
	for role in game.inventory.ROLES:
		pilot_buttons.append(button(roles,role,game.inventory.choose.bind(game,role)))
	label(pilots,"Hacker     Beacon round  /  Smoke decoy\nOperator   Lock-on  /  Overcharge\nRogue       Dash slash  /  Blink arrow",15,DIM,kit_hint)
	label(pilots,"Switch now in sandbox or on next spawn.",14,LIME,switch_hint)
	rules = column(columns,"02   /   MATCH RULES",326)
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
	settings_box = column(columns,"03   /   COMFORT",288)
	comfort_title = settings_box.get_child(0)
	for key in ["fov","scope","wind","cues"]:
		var line := row(settings_box)
		button(line,"−",adjust.bind(key,-1))
		var value := Label.new()
		value.custom_minimum_size.x = 174
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label(line,"",15,Color.WHITE,value)
		values[key] = value
		button(line,"+",adjust.bind(key,1))
	for key in COMFORT:
		values[key] = button(settings_box,"",adjust.bind(key,1))
	label(settings_box,"Reduced effects hide outlines through\ncover. Minimal HUD keeps critical\nalerts, health and match state.",14)
	label(body,"",15,LIME,hint)
	var footer := row(body)
	voice_menu.about_to_popup.connect(voice_choices)
	voice_menu.get_popup().id_pressed.connect(game.chat.toggle_mute)
	footer.add_child(voice_menu)
	button(footer,"Back",view.toggle,back).name = "Back"
	button(footer,"Options",toggle_options,result_options)
	button(footer,"Return to lobby",func(): game.panel.request_exit(return_lobby,true),return_lobby)
	button(footer,"Unarmed pursuit",game.team_action.bind("pursuit",{}),pursuit)
	button(footer,"Team sandbox",game.team_action.bind("sandbox",{}),sandbox)
	button(footer,"Start match",start_match,start)
	start.add_theme_color_override("font_color",LIME)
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

func adjust(key: String, direction: int):
	var opts: Dictionary = view.options
	if key == "fov":
		view.preview = false
		opts[key] = clampi(opts[key]+direction*2,60,110)
	elif key == "scope": opts[key] = clampi(opts[key]+direction,2,10)
	elif key in ["wind","cues"]: opts[key] = clampi(opts[key]+direction*10,0,100)
	else: opts[key] = not opts[key]
	view.persist()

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
	rules.visible = game.practice_mode != "solo" and (not finished or expanded and editable)
	settings_box.visible = not finished or expanded
	kit_hint.visible = not finished
	result_options.visible = finished
	result_options.text = "Summary" if expanded else ("Match settings" if editable else "Comfort")
	return_lobby.visible = finished and manage
	comfort_title.text = "03   /   COMFORT" if rules.visible else "02   /   COMFORT"
	switch_hint.visible = rules.visible
	for button_node in [pursuit,sandbox]: button_node.visible = rules.visible
	start.visible = rules.visible if not finished else not game.spectating and (manage or game.practice_mode == "bots")
	for button_node in team_buttons: button_node.visible = rules.visible and not finished
	if game.practice_mode == "solo": title.text = "KINETIC    /    "+(game.training.title() if game.training else "TRAINING")
	hint.text = game.bindings.prompt("menu")+" → Home for online play." if game.solo else (
		"Choose Team sandbox to pick teams and classes before a match." if manage else "The host sets the rules. Choose Back to return to play.")
	if editable: hint.text = "Pick a class and a team. The host can start once both teams have pilots."
	if game.practice_mode:
		hint.text = "Bots paused. Change class for your next spawn." if game.practice_mode == "bots" else "Training paused. Choose a class to try it now."
	if phase == "result":
		hint.text = "Choose a class and start a rematch." if manage or game.practice_mode else "Choose a class while the host prepares a rematch."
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
	for b in pilot_buttons: b.visible = not finished or (not mine.is_empty() and not game.spectating)
	var show_captures: bool = finished and state.final_mode == "ctf"
	roster.text = "TEAM  /  PILOT    CLASS\n"
	stats.text = "K  /  D      CAP\n" if show_captures else "K  /  D       STATE\n"
	if players.is_empty(): roster.text += "\nWaiting for a private room"
	for p_id in players:
		if game.training and p_id>8:
			roster.text += "+ %d more targets"%(players.size()-8)
			break
		var p = players[p_id]
		var status := "YOU" if id==p_id else ""
		if not p.online: status = "%ds"%ceili(p.grace)
		elif not p.alive: status = "%.1fs"%p.respawn if p.respawn>0 else "OUT"
		if show_captures: status = str(p.captures) + ("  YOU" if p_id == id else "")
		roster.text += "%s / %s  %s\n"%[game.TeamMatch.TEAM_NAMES[p.team],game.pilot_name(p_id,p.slot_id).left(12),p.role]
		stats.text += "%d  /  %d        %s\n"%[p.kills,p.deaths,status]
	if mine and mine.next != mine.role: roster.text += "Next   /   "+mine.next
	for b in team_buttons: b.disabled = mine.is_empty() or phase != "sandbox" or game.practice_mode != ""
	for b in pilot_buttons: b.disabled = mine.is_empty() or not state.get("active",false)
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
				values[key].text = "Unlimited respawns" if settings.mode=="ctf" else "No respawns"
				if settings.mode=="lts": values[key].text = "1 respawn per pilot" if v == 1 else "%d respawns per pilot"%v
			"duration": values[key].text = "Timer    %02d:%02d"%[int(v/60),int(v)%60]
			_: values[key].text = OPTIONS[key] + ("    /    ON" if v else "    /    OFF")
	var opts: Dictionary = view.options
	values.fov.text = "Field of view    %d°"%opts.fov
	values.scope.text = "Sniper zoom    %dx"%opts.scope
	values.wind.text = "Wind    %d%%"%opts.wind
	values.cues.text = "Cues    %d%%"%opts.cues
	for key in COMFORT: values[key].text = COMFORT[key]+("    /    ON" if opts[key] else "    /    OFF")


func start_match():
	if start.disabled or not visible: return
	if not game.practice_mode and not multiplayer.is_server():
		# Allow a retry if the request was dropped by the host action budget.
		start_pending_until = Time.get_ticks_msec() + 3000
		start.disabled = true
	game.team_action("rematch" if game.practice_mode else "start")
