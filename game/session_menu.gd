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
var instruction := Label.new()
var online := Label.new()
const Hangar = preload("res://hangar.gd")
var heading: Label
var session: HBoxContainer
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
var invites: HBoxContainer
var lan_panel: PanelContainer
var back: Button
var create: Button
var join: Button
var copy: Button
var accept: Button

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
	resume = button(nav,"Resume",game.show_menu.bind(false),true)
	resume.custom_minimum_size.y = 54
	resume.add_theme_font_override("font",strong)
	resume.add_theme_font_size_override("font_size",21)
	restart = button(nav,"Restart training",restart_training)
	damage = button(nav,"",toggle_damage)
	teams = button(nav,"Teams   /   Tab",func(): game.team_view.toggle())
	share = button(nav,"",share_invite)
	button(nav,"Controls",func(): hide(); game.bindings.open())
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	nav.add_child(spacer)
	button(nav,"Home",game.go_home)
	button(nav,"Quit",get_tree().quit)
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
	invites = row(body)
	build_invites()
	back = button(header,"Back",cancel)
	back.size_flags_horizontal = SIZE_SHRINK_END
	back.custom_minimum_size.x = 150
	back.focus_neighbor_bottom = game.address.get_path()
	game.address.focus_neighbor_top = back.get_path()
	text(body,"",16,LIME,status)
	status.clip_text = true
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	minimum_size_changed.connect(reset_size)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BOTH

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

func share_invite():
	if game.rtc.manual: open(true)
	else: game.copy_invite()

func open(network := false):
	session.visible = not network
	invites.visible = network
	back.visible = network
	show()
	refresh()
	reset_size()
	if network: back.grab_focus()
	else: resume.grab_focus()

func cancel():
	if session.visible: game.show_menu(false)
	elif game.solo: game.go_home()
	else: open()

func build_invites():
	var lan := card(invites,"LAN   /   Direct",ICE)
	lan_panel = lan.get_parent()
	text(lan,"Enter the host address to join over UDP 39125.\nWhen hosting, share your address and optional code.")
	game.address.text = "127.0.0.1"
	game.address.placeholder_text = "Host IP, hostname or WebRTC signaling URL"
	game.code.placeholder_text = "Room code   /   Optional for direct play"
	game.code.max_length = 32
	lan.add_child(game.address)
	lan.add_child(game.code)
	var direct := row(lan)
	var connect_button := button(direct,"Join room",game.join_room)
	button(direct,"Host on this PC",game.host)
	text(lan,"WebRTC   /   LAN or signaling server",16,ICE)
	text(lan,"For LAN, leave 127.0.0.1 and create a room.\nOpen Esc to copy the invite. Use 6–12 letters or digits\nfor a custom room code, or leave it blank to create.")
	var rtc := row(lan)
	button(rtc,"WebRTC Create",game.start_rtc.bind(true))
	button(rtc,"WebRTC Join",game.start_rtc.bind(false))
	var actions := row(lan)
	button(actions,"Paste LAN invite",game.join_invite)
	var net := card(invites,"Internet   /   Private invite",LIME)
	text(net,"Use one invite per friend on a different network.\nExchange the codes in a private chat.")
	text(net,"Privacy   /   Uses Cloudflare STUN. Invites and replies\ncontain network addresses. Only share these codes\nwith trusted friends.",15,Color("ffcf9c"))
	text(net,"01    Host sends an invite. Guest pastes it.",16,WHITE)
	var begin := row(net)
	create = button(begin,"Create invite",Callable(game,"host_internet"))
	join = button(begin,"Paste invite",Callable(game,"join_internet"))
	text(net,"02    Guest sends a reply. Host pastes it.",16,WHITE)
	var finish := row(net)
	copy = button(finish,"Copy code",Callable(game,"copy_internet"))
	accept = button(finish,"Paste reply",Callable(game,"accept_internet"))
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instruction.custom_minimum_size.y = 66
	text(net,"",15,LIME,instruction)
	game.code.focus_neighbor_bottom = connect_button.get_path()
	connect_button.focus_neighbor_top = game.code.get_path()

func _process(_delta):
	if visible: refresh()

func refresh():
	if not visible: return
	status.text = game.message if game.notice > 0 else ""
	if invites.visible:
		refresh_invites()
		return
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
	teams.visible = game.connected
	share.visible = game.rtc != null and (host or (game.rtc.manual and not game.connected))
	if share.visible:
		share.text = "Internet invites" if game.rtc.manual else "Copy LAN invite"
		share.disabled = not game.rtc.manual and game.rtc.deadline != 0
	class_card.visible = not trial
	trial_card.visible = trial
	if trial:
		var i: int = game.trial_index
		route.text = "%s    /    %s"%[game.trial_names[i],game.trial_difficulties[i]]
		route_note.text = game.trial_descriptions[i]
		record.text = "Personal best    /    "+Hangar.record_text(game.best)
		status.text = "Assisted runs cannot set a personal best." if game.pilot.safe or game.assisted else Hangar.MODES.trial[1]
		return
	var inventory = game.inventory
	var role: String = inventory.role
	for key in classes: classes[key].set_pressed_no_signal(key == role)
	var profile: Array = Hangar.PROFILE[role]
	class_status.text = "Current    /    " + role
	var mine: Dictionary = state.get("players",{}).get(multiplayer.get_unique_id(),{})
	if active and mine:
		class_status.text = "Current    /    " + mine.role
		if mine.next != mine.role:
			class_status.text += "      Next    /    " + mine.next
	description.text = profile[0]
	equipment.text = "Starting slot    /    " + inventory.equipment(inventory.slots[role])
	equipment.text += "\nMovement tool    /    " + inventory.equipment(3)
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

func refresh_invites():
	heading.text = "ROOM INVITES"
	lan_panel.visible = game.solo
	back.text = "Back to home" if game.solo else "Back to menu"
	back.focus_neighbor_bottom = game.address.get_path() if game.solo else NodePath()
	online.text = ""
	if game.solo and game.host_mode:
		online.text = "HOST MODE   /   "+Hangar.MODES[game.host_mode][0].to_upper()
	var enabled: bool = game.has_method("host_internet")
	var room = game.rtc
	var manual: bool = enabled and room != null and room.manual
	var hosting: bool = manual and room.hosting
	var ready: bool = manual and not room.exchange_text.is_empty()
	copy.disabled = not ready
	copy.text = "Copy reply" if manual and not hosting else "Copy invite"
	accept.disabled = not hosting or not ready
	create.text = "Replace invite" if hosting and ready else "Create invite"
	create.visible = game.solo or hosting
	accept.visible = create.visible
	join.visible = game.solo
	create.disabled = not enabled
	join.disabled = not enabled
	instruction.text = "Choose Create invite to host. To join, copy your friend’s invite and choose Paste invite."
	if ready and (hosting or not game.connected):
		var seconds := maxi(0,ceili((room.expires-Time.get_ticks_msec())/1000.0))
		online.text = "PRIVATE EXCHANGE    /    %02d:%02d"%[int(seconds/60),seconds%60]
	if not enabled: instruction.text = "Internet invites are unavailable in this build."
	elif hosting:
		if ready: instruction.text = "Copy the invite and send it privately. Copy your friend’s reply and choose Paste reply before time runs out."
		elif room.pending_id: instruction.text = "Preparing invite…"
		elif not room.negotiating.is_empty(): instruction.text = "Connecting to your friend…"
		else: instruction.text = "Create a fresh invite for the next friend."
	elif manual:
		if game.connected: instruction.text = "Connected. Resume to fly or open Tab for teams."
		elif ready: instruction.text = "Copy the reply and send it to the host. Stay here until the host accepts."
		else: instruction.text = "Preparing reply…"
