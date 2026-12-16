extends Node3D

const Arena = preload("res://arena.gd")
const Pilot = preload("res://pilot.gd")
const Hud = preload("res://hud.gd")
const PORT = 39125
const VERSION = "ko-06"
var arena := Arena.new()
var pilot := Pilot.new()
var camera := Camera3D.new()
var hud := Hud.new()
var sounds := preload("res://effects.gd").new()
var yaw := 0.0
var pitch := -0.16
var gate := 0
var clock := 0.0
var running := false
var best := 0.0
var assisted := false
var message := ""
var notice := 0.0
var practice_tuning := "baseline"
var solo := true
var dedicated := false
var connected := false
var room := ""
var roster := {}
var pending := {}
const JOIN_MS := 3000
var inbox := {}
const Stream = preload("res://movement_stream.gd")
var prediction := Stream.new()
var opponent := Node3D.new()
var other_pos := Vector3.ZERO
var have_other := false
var tag := false
var hunter := 0
var touching := false
var count := 0
var events := []
var chase_ticks := 0

func record_event(kind: String, id: int):
	var slot := roster.keys().find(id) + 1
	chase_event(kind, slot, chase_ticks)
	for peer_id in roster:
		if peer_id != 1 and can_send(peer_id): chase_event.rpc_id(peer_id, kind, slot, chase_ticks)

@rpc("authority","call_remote","reliable")
func chase_event(kind: String, slot: int, ticks: int):
	print("CHASE %.2fs P%d %s" % [ticks*Pilot.DT, slot, kind])
	events.append(kind)
	if events.size() > 256: events.pop_front()

var remote_wings := false
var remote_yaw := 0.0
var headings := {}
var last_deaths := 0
var menu := false
var pad_keyboard := preload("res://pad_keyboard.gd").new()
var address := LineEdit.new()
var code := LineEdit.new()
var bindings := preload("res://controls.gd").new()
const RtcRoom = preload("res://rtc_room.gd")
const Signaling = preload("res://rtc_signaling.gd")
var rtc: RtcRoom
var signaling: Signaling
var panel := VBoxContainer.new()

func _ready():
	# All pilot state travels through the host. Guests never relay to each other.
	multiplayer.server_relay = false
	add_child(arena)
	add_child(sounds)
	add_child(pilot)
	add_child(camera)
	camera.current = true
	camera.fov = 78
	camera.near = 0.05
	camera.far = 650
	camera.position = pilot.position+Vector3.UP*0.6
	camera.rotation.x = pitch
	add_child(opponent)
	make_avatar()
	add_child(hud)
	hud.game = self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	setup_menu()
	multiplayer.connected_to_server.connect(func():
		if not solo and can_send(1): register.rpc_id(1,VERSION,room))
	multiplayer.connection_failed.connect(func(): return_to_menu("Connection failed"))
	multiplayer.server_disconnected.connect(func(): return_to_menu("Host disconnected"))
	multiplayer.peer_connected.connect(func(id):
		if multiplayer.is_server(): pending[id] = Time.get_ticks_msec()+JOIN_MS)
	multiplayer.peer_disconnected.connect(depart)
	var signal_url := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--signal="): signal_url = arg.trim_prefix("--signal=")
		if arg.begins_with("--tuning="):
			var requested := arg.trim_prefix("--tuning=")
			if requested in Pilot.TUNING:
				practice_tuning = requested
				pilot.tuning = requested
			else:
				push_warning("Unknown movement preset: " + requested)
		if arg.begins_with("--room="):
			code.text = arg.trim_prefix("--room=")
		if arg.begins_with("--join="):
			address.text = arg.trim_prefix("--join=")
	dedicated = "--server" in OS.get_cmdline_user_args()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var args := OS.get_cmdline_user_args()
	if "--rtc" in args:
		if dedicated or "--host" in args or "--join="+address.text in args:
			start_rtc(dedicated or "--host" in args,signal_url)
	elif dedicated or "--host" in args:
		host()
	elif "--join="+address.text in OS.get_cmdline_user_args():
		join_room()

func make_avatar():
	for side in [-1,1]:
		var wing := arena.box(Vector3(side*0.76,0.26,0),Vector3(1.1,0.18,0.44),Arena.ICE,false,Vector3(0,0,side*0.34))
		wing.reparent(opponent)
	for offset in [0.0,0.65,-0.62]:
		var body := arena.box(Vector3(0,offset,0),Vector3(0.6 if offset==0 else 0.4,0.9 if offset==0 else 0.42,0.48),Arena.ORANGE,false)
		body.reparent(opponent)
	opponent.visible = false

func setup_menu():
	hud.add_child(panel)
	hud.add_child(pad_keyboard)
	pad_keyboard.visibility_changed.connect(hud.queue_redraw)
	hud.add_child(bindings)
	bindings.visibility_changed.connect(hud.queue_redraw)
	bindings.closed.connect(show_menu.bind(true))
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = get_viewport().get_visible_rect().size*0.5-Vector2(190,202)
	panel.size.x = 380
	panel.add_theme_constant_override("separation",7)
	panel.hide()
	button("Resume",func(): show_menu(false))
	address.text = "127.0.0.1"
	address.placeholder_text = "Server IP, hostname or signaling URL"
	code.placeholder_text = "Private room code"
	code.max_length = 32
	panel.add_child(address)
	panel.add_child(code)
	button("Join room",join_room)
	button("Host on this PC",host)
	button("Solo training",func(): offline("Solo training"); show_menu(false))
	button("Controls",func(): panel.hide(); bindings.open())
	var rtc_actions := HBoxContainer.new()
	panel.add_child(rtc_actions)
	for entry in [["WebRTC Create",start_rtc.bind(true)],["WebRTC Join",start_rtc.bind(false)]]:
		menu_button(rtc_actions,entry[0],entry[1])
	var invites := HBoxContainer.new()
	panel.add_child(invites)
	menu_button(invites,"Copy Invite",copy_invite)
	menu_button(invites,"Join Clipboard",join_invite)
	button("Quit",get_tree().quit)

func button(title: String, action: Callable):
	menu_button(panel,title,action)

func menu_button(parent: Container, title: String, action: Callable):
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.text = title
	b.custom_minimum_size.y = 32
	b.pressed.connect(action)
	parent.add_child(b)

func show_menu(open: bool):
	menu = open
	panel.visible = open
	if open: panel.get_child(0).grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED

func tell(words: String):
	message = words
	notice = 3
	print(words)

func _input(event: InputEvent):
	if pad_keyboard.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
			get_viewport().set_input_as_handled()
			pad_keyboard.finish(false)
		return
	if not menu or not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		return
	var target := get_viewport().gui_get_focus_owner()
	if target in [address,code] and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		pad_keyboard.open(target)

func _unhandled_input(event: InputEvent):
	if bindings.visible:
		if event.is_action_pressed("ui_cancel"): bindings.close()
		return
	if ((menu or event is InputEventKey) and event.is_action_pressed("ui_cancel")) or event.is_action_pressed("menu"):
		show_menu(not menu)
		return
	if menu:
		return
	if event is InputEventMouseMotion:
		yaw = wrapf(yaw-event.relative.x*0.002,-PI,PI)
		pitch = clampf(pitch-event.relative.y*0.002,-1.56,1.56)
	if event.is_action_pressed("training") and solo:
		pilot.safe = not pilot.safe
		tell("Training  /  impacts off" if pilot.safe else "Impact damage on")
	if (event.is_action_pressed("tag") or event.is_action_pressed("swap")) and not solo and connected:
		var swap := event.is_action_pressed("swap")
		if multiplayer.is_server(): change_mode(swap)
		elif can_send(1): request_mode.rpc_id(1,swap)
	if event.is_action_pressed("field_of_view"):
		camera.fov = 95 if camera.fov==78 else 78
	if event.is_action_pressed("help"):
		hud.help = not hud.help

const controls = {"wings":Pilot.WING,"boost":Pilot.BOOST,"boost_alt":Pilot.BOOST,
	"invert":Pilot.INVERT,"invert_alt":Pilot.INVERT,"jump":Pilot.PRESS,"reset":Pilot.RESET,
	"rear_blast":Pilot.BOOST | Pilot.REAR,"forward_blast":Pilot.BOOST | Pilot.FORWARD}

func input_frame() -> Array:
	if menu:
		return [yaw,pitch,Vector2.ZERO,0]
	var look := Input.get_vector("look_left","look_right","look_up","look_down")
	var turn := look * deg_to_rad(bindings.sensitivity) * Pilot.DT
	yaw = wrapf(yaw - turn.x,-PI,PI)
	pitch = clampf(pitch - turn.y,-1.56,1.56)
	var move := Input.get_vector("left","right","forward","back")
	var flags := 0
	if Input.is_action_pressed("jump"): flags |= Pilot.JUMP
	if Input.is_action_pressed("wing_lock") != bindings.inverted: flags |= Pilot.LOCK
	if Input.is_action_pressed("slide"): flags |= Pilot.SLIDE
	if Input.is_action_pressed("air_brake"): flags |= Pilot.BRAKE
	if Input.is_action_pressed("walk"): flags |= Pilot.WALK
	for action in controls:
		# Releasing Confirm on Resume must not also trigger Jump.
		if Input.is_action_just_released("ui_accept") and bindings.pad.get(action) == bindings.pad.ui_accept: continue
		if Input.is_action_just_pressed(action):
			flags |= controls[action]
	if flags & Pilot.BOOST and not flags & (Pilot.REAR | Pilot.FORWARD) and Input.is_action_pressed("hold_invert"):
		flags |= Pilot.REAR if pilot.forward_blast != bool(flags & Pilot.INVERT) else Pilot.FORWARD
	if flags & Pilot.RESET:
		yaw = 0
		pitch = -0.16
		reset_course()
	return [yaw,pitch,move,flags]

func reset_course():
	assisted = false
	notice = 0
	gate = 0
	running = false
	clock = 0
	arena.mark_gate(0)

func course_tick(start: Vector3):
	if solo and pilot.safe and pilot.boundary_expired():
		pilot.reset()
		if gate > 0: pilot.position = Arena.GATES[gate-1]
		var target: Vector3 = Arena.GATES[gate % Arena.GATES.size()]
		var direction := pilot.position.direction_to(target)
		yaw = atan2(-direction.x, -direction.z)
		pitch = asin(direction.y)
		tell("Checkpoint   /   %02d" % gate)
		return
	if pilot.deaths!=last_deaths:
		last_deaths = pilot.deaths
		reset_course()
		tell("Respawned")
		return
	if gate>=Arena.GATES.size():
		return
	if pilot.safe and (running or pilot.position.distance_to(pilot.spawn)>1.0): assisted = true
	if not running and pilot.position.distance_to(pilot.spawn)>1.0:
		running = true
	if running:
		clock += Pilot.DT
	if Arena.crossed_gate(gate, start, pilot.position):
		gate += 1
		sounds.play("gate")
		arena.mark_gate(gate)
		if gate==Arena.GATES.size():
			running = false
			if not assisted and (best==0 or clock<best): best=clock
			tell("Assisted finish" if assisted else "Course complete")

func _physics_process(_dt):
	if rtc:
		var failure := rtc.poll()
		if failure:
			return_to_menu(failure)
			return
	var start := pilot.position
	var cmd := input_frame()
	var old_hp := pilot.hp
	var was_deployed := pilot.deployed
	var deaths := pilot.deaths
	if solo:
		if not menu: pilot.step(cmd)
	elif multiplayer.is_server() and connected:
		chase_ticks += 1
		var starts := {}
		for id in roster: starts[id] = roster[id].position
		expire_joins()
		if not dedicated: pilot.step(cmd)
		headings[1] = yaw
		for id in roster:
			if id == 1: continue
			var stream: Stream = inbox[id]
			stream.advance(roster[id])
			headings[id] = stream.held[0]
		var interrupted := false
		for id in roster:
			if roster[id].step_event:
				record_event(roster[id].step_event,id)
				interrupted = true
		if interrupted:
			touching = roster.size()==2 and roster[hunter].position.distance_to(other(hunter).position)<=CATCH_RADIUS
		else:
			check_tag(starts)
		if Engine.get_physics_frames()%2==0:
			for id in roster:
				if id==1: continue
				var remote = other(id)
				if not can_send(id): continue
				sync_state.rpc_id(id,inbox[id].tick,roster[id].snapshot(),remote.position if remote else Vector3.ZERO,remote!=null,tag,hunter,count,remote.deployed if remote else false,headings.get(roster.find_key(remote),0.0))
		if not dedicated:
			have_other = roster.size()==2
			if have_other:
				other_pos = other(1).position
				remote_wings = other(1).deployed
				remote_yaw = headings.get(roster.find_key(other(1)),0.0)
	elif connected:
		var batch := prediction.predict(pilot,cmd)
		if can_send(1): submit.rpc_id(1,prediction.tick,batch)
		if prediction.tick % 60 == 0 and multiplayer.multiplayer_peer is ENetMultiplayerPeer:
			var peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
			var server := peer.get_peer(1)
			var rtt := server.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)
			print("LINK tick=%d rtt_ms=%d corrections=%d" % [prediction.tick, rtt, prediction.corrections])
	if not dedicated:
		if (solo or multiplayer.is_server() or connected) and cmd[3] & Pilot.BOOST and not cmd[3] & Pilot.RESET:
			sounds.play("pulse")
			old_hp -= Pilot.BOOST_COST
		if old_hp > pilot.hp or deaths != pilot.deaths: sounds.play("impact")
		if was_deployed != pilot.deployed: sounds.play("deploy")
		if (solo or connected) and not cmd[3] & Pilot.RESET: course_tick(start)
		camera.position = pilot.position+Vector3.UP*(0.15 if pilot.slide else 0.6)
		camera.rotation = Vector3(pitch,yaw,0)
		opponent.visible = have_other
		opponent.rotation.y = remote_yaw
		for i in 2: opponent.get_child(i).visible = remote_wings
		opponent.position = opponent.position.lerp(other_pos,0.32)
		notice -= Pilot.DT
		hud.queue_redraw()

func return_to_menu(reason: String):
	offline(reason)
	if pad_keyboard.visible: pad_keyboard.finish(false)
	if bindings.visible: bindings.close()
	show_menu(true)

func offline(reason: String):
	var old := multiplayer.multiplayer_peer
	if rtc: stop_rtc()
	elif old: old.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	for body in roster.values():
		if body!=pilot: body.queue_free()
	roster.clear()
	pending.clear()
	headings.clear()
	inbox.clear()
	prediction = Stream.new()
	connected = false
	have_other = false
	solo = true
	tag = false
	count = 0
	touching = false
	events.clear()
	chase_ticks = 0
	pilot.online = false
	pilot.tuning = practice_tuning
	pilot.spawn = Arena.START
	pilot.safe = false
	pilot.forward_blast = false
	pilot.reset()
	reset_course()
	if reason: tell(reason)

func _exit_tree():
	stop_rtc()

func can_send(id: int) -> bool:
	return not rtc or rtc.channels_open(id)

func stop_rtc():
	if rtc:
		rtc.close()
		rtc = null
	if signaling:
		signaling.stop()
		signaling.queue_free()
		signaling = null

var rtc_endpoint := ""

func invite_text() -> String:
	if not rtc or not rtc.hosting or rtc.deadline: return ""
	var endpoint := rtc_endpoint
	if signaling:
		for ip in IP.get_local_addresses():
			if ip.is_valid_ip_address() and not ":" in ip and (ip.begins_with("192.168.") or ip.begins_with("10.") or (ip.begins_with("172.") and int(ip.get_slice(".",1)) in range(16,32))):
				endpoint = ip
				break
	return "KO6|" + rtc.code + "|" + endpoint

func copy_invite():
	var invite := invite_text()
	if invite.is_empty():
		tell("Create a WebRTC room first")
		return
	DisplayServer.clipboard_set(invite)
	tell("LAN invite copied" if signaling else "WebRTC invite copied")

func join_invite():
	var parts := DisplayServer.clipboard_get().strip_edges().split("|")
	if parts.size()!=3 or parts[0]!="KO6" or not RegEx.create_from_string("^[A-Z0-9]{6,12}\\z").search(parts[1]) or not RegEx.create_from_string("^(wss?://)?[a-zA-Z0-9.-]+(:[0-9]{1,5})?(/[a-zA-Z0-9_./-]*)?\\z").search(parts[2]):
		tell("Copy a valid WebRTC invite first")
		return
	address.text = parts[2]
	code.text = parts[1]
	start_rtc(false)

func start_rtc(create: bool, signal_url := ""):
	offline("")
	var target := address.text.strip_edges()
	if signal_url:
		target = signal_url
	elif create and target == "127.0.0.1":
		signaling = Signaling.new()
		add_child(signaling)
		if signaling.start("0.0.0.0",9080) != OK:
			return_to_menu("Signaling port 9080 unavailable")
			return
	rtc_endpoint = target
	rtc = RtcRoom.new()
	rtc.capacity = 8 if dedicated else 7
	var failure := rtc.open(create,target,code.text)
	if failure:
		return_to_menu(failure)
		return
	rtc.waiting.connect(room_ready)
	rtc.guest_left.connect(depart)
	rtc.assigned.connect(func(): multiplayer.multiplayer_peer = rtc.peer)
	room = rtc.code
	code.text = room
	solo = false
	if create:
		multiplayer.multiplayer_peer = rtc.peer
		begin_host()
	show_menu(false)
	tell("Connecting to WebRTC room...")

func room_ready():
	print("WebRTC room ready")
	message = "WebRTC room   /   " + room
	notice = INF

func host():
	offline("")
	room = code.text
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT,8)!=OK:
		tell("Port unavailable")
		return
	multiplayer.multiplayer_peer = peer
	begin_host()
	show_menu(false)
	tell("Hosting on UDP 39125")

func begin_host():
	solo = false
	connected = true
	pilot.online = true
	pilot.safe = "--no-impact" in OS.get_cmdline_user_args()
	if not dedicated:
		roster[1] = pilot
		hunter = 1
	tag = dedicated

func expire_joins():
	var now := Time.get_ticks_msec()
	for id in pending.keys():
		var deadline: int = pending[id]
		if now < absi(deadline): continue
		if deadline > 0:
			reject_join(id,"Join timed out")
		else:
			pending.erase(id)
			if rtc: rtc.drop(id)
			else: multiplayer.multiplayer_peer.disconnect_peer(id,true)

func reject_join(id: int, reason: String):
	# Give reliable delivery time before dropping an unresponsive peer.
	pending[id] = -(Time.get_ticks_msec()+1000)
	if can_send(id): rejected.rpc_id(id,reason)

func join_room():
	offline("")
	room = code.text
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(address.text.strip_edges(),PORT)!=OK:
		tell("Invalid address")
		return
	multiplayer.multiplayer_peer = peer
	solo = false
	show_menu(false)
	tell("Connecting...")

@rpc("any_peer","call_remote","reliable")
func register(version: String, supplied: String):
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id()
	if pending.get(id,0)<=0 or not can_send(id): return
	if supplied!=room:
		reject_join(id,"Incorrect room code")
		return
	if version!=VERSION:
		reject_join(id,"Incompatible game version")
		return
	if roster.size()>=2:
		reject_join(id,"Room full")
		return
	pending.erase(id)
	var body := Pilot.new()
	body.online = true
	body.safe = pilot.safe
	body.tuning = pilot.tuning
	if roster.size() and roster.values()[0].spawn==Arena.START:
		body.spawn = Arena.START+Vector3(3,0,4)
	add_child(body)
	roster[id] = body
	inbox[id] = Stream.new()
	if not hunter in roster: hunter = id
	welcome.rpc_id(id,body.spawn,body.tuning,body.safe)
	if rtc: rtc.deadline = 0
	tell("Pilot joined")

@rpc("authority","call_remote","reliable")
func rejected(reason: String):
	return_to_menu(reason)

@rpc("authority","call_remote","reliable")
func welcome(at: Vector3, tuning: String, safe: bool):
	if tuning not in Pilot.TUNING:
		offline("Unsupported movement preset")
		return
	pilot.online = true
	pilot.safe = safe
	pilot.tuning = tuning
	pilot.spawn = at
	pilot.reset()
	connected = true
	if rtc: rtc.deadline = 0
	tell("Connected")

func depart(id: int):
	if rtc and rtc.hosting and rtc.connections.has(id): rtc.drop.call_deferred(id)
	pending.erase(id)
	if id in roster:
		roster[id].queue_free()
		roster.erase(id)
		inbox.erase(id)
		headings.erase(id)
		count = 0
		touching = false
		if roster.size(): hunter = roster.keys()[0]
		tell("Pilot left")

@rpc("any_peer","call_remote","unreliable_ordered")
func submit(tick: int, batch: Array):
	if not multiplayer.is_server(): return
	var id := multiplayer.get_remote_sender_id()
	if id in inbox: inbox[id].receive(tick,batch)

@rpc("authority","call_remote","unreliable_ordered")
func sync_state(tick: int, values: Array, pos: Vector3, present: bool, tagging: bool, leader: int, total: int, wings: bool, facing: float):
	if not connected: return
	prediction.reconcile(pilot,tick,values)
	have_other = present
	other_pos = pos
	remote_wings = wings
	remote_yaw = facing
	tag = tagging
	hunter = leader
	count = total

func other(id: int):
	for k in roster:
		if k!=id: return roster[k]
	return null

const CATCH_RADIUS := 2.0

func check_tag(starts: Dictionary):
	if roster.size()!=2: return
	var a: Pilot = roster[hunter]
	var b: Pilot = other(hunter)
	var start_a: Vector3 = starts[hunter]
	var start_b: Vector3 = starts[roster.find_key(b)]
	var offset := start_a - start_b
	var travel := (a.position - b.position) - offset
	if offset.length() > CATCH_RADIUS: touching = false
	if not tag: return
	var t := 0.0
	if travel.length_squared() > 0:
		t = clampf(-offset.dot(travel)/travel.length_squared(), 0, 1)
	var close_a := start_a.lerp(a.position,t)
	var close_b := start_b.lerp(b.position,t)
	if not touching and close_a.distance_to(close_b) <= CATCH_RADIUS and not a.ray(close_a,close_b):
		touching = true
		count += 1
		record_event("catch",hunter)


@rpc("any_peer","call_remote","reliable")
func request_mode(swap: bool):
	if dedicated and multiplayer.is_server() and roster.size() and roster.keys()[0]==multiplayer.get_remote_sender_id():
		change_mode(swap)

func change_mode(swap: bool):
	if swap:
		if roster.size()!=2: return
		hunter = roster.keys()[1] if hunter==roster.keys()[0] else roster.keys()[0]
	else:
		tag = not tag
	record_event("swap" if swap else ("tag" if tag else "free"),hunter)
	count = 0
