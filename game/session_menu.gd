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
var resume: Button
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
	text(header,"KINETIC   /   OVERCHARGE",24,LIME)
	text(header,"",15,DIM,online).size_flags_horizontal = SIZE_EXPAND_FILL
	online.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var nav := row(body)
	resume = button(nav,"Resume",game.show_menu.bind(false),true)
	button(nav,"Teams   /   Tab",func(): game.team_view.toggle())
	button(nav,"Controls",func(): hide(); game.bindings.open())
	button(nav,"Solo training",func(): game.offline("Solo training"); game.show_menu(false))
	button(nav,"Home",game.go_home)
	button(nav,"Quit",get_tree().quit)
	var cards := row(body)
	var lan := card(cards,"LAN   /   Direct",ICE)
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
	var invites := row(lan)
	button(invites,"Copy LAN invite",game.copy_invite)
	button(invites,"Paste LAN invite",game.join_invite)
	var net := card(cards,"Internet   /   Private invite",LIME)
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
	text(body,"",16,LIME,status)
	status.clip_text = true
	set_anchors_and_offsets_preset(PRESET_CENTER,PRESET_MODE_MINSIZE)
	resume.focus_neighbor_bottom = game.address.get_path()
	game.address.focus_neighbor_top = resume.get_path()
	game.code.focus_neighbor_bottom = connect_button.get_path()
	connect_button.focus_neighbor_top = game.code.get_path()
	visibility_changed.connect(refresh)

func _process(_delta):
	if visible: refresh()

func refresh():
	if not visible: return
	online.text = "SOLO TRAINING" if game.solo else ("CONNECTED" if game.connected else "CONNECTING")
	if game.solo and game.hangar and game.host_mode:
		online.text = "HOST MODE   /   "+game.hangar.MODES[game.host_mode][0].to_upper()
	status.text = game.message if game.notice>0 else "Press Tab for teams and rules. The host should enable Team sandbox before adding a third pilot."
	var enabled: bool = game.has_method("host_internet")
	var room = game.rtc
	var manual: bool = enabled and room != null and room.manual
	var hosting: bool = manual and room.hosting
	var ready: bool = manual and not room.exchange_text.is_empty()
	copy.disabled = not ready
	copy.text = "Copy reply" if manual and not hosting else "Copy invite"
	accept.disabled = not hosting or not ready
	create.text = "Replace invite" if hosting and ready else "Create invite"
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
