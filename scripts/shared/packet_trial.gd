extends SceneTree

# Run against the exported PCK. Only the moving guest goes through the queue.
const LOCAL := "127.0.0.1"
const SERVER := 39125
var socket := PacketPeerUDP.new()
var client_port := 0
var packets := [0, 0]
var dropped := [0, 0]
var queue := []
var impaired := false

func pump():
	var now := Time.get_ticks_msec()
	while socket.get_available_packet_count():
		var data := socket.get_packet()
		var source := socket.get_packet_port()
		var inbound := source == SERVER
		if not inbound and not client_port: client_port = source
		if not inbound and source != client_port: continue
		var side := int(inbound)
		packets[side] += 1
		if impaired and packets[side] % 50 == 0:
			dropped[side] += 1
			continue
		var delay: int = [50, 42, 50, 58][packets[side] % 4] if impaired else 0
		queue.append([now + delay, client_port if inbound else SERVER, data])
	for packet in queue.duplicate():
		if packet[0] > now: continue
		socket.set_dest_address(LOCAL, packet[1])
		if socket.put_packet(packet[2]) != OK:
			push_error("UDP delivery failed")
		queue.erase(packet)

func tap(action: String):
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _initialize():
	await physics_frame
	var session = load("res://main.tscn").instantiate()
	root.add_child(session)
	var observer := "--observer" in OS.get_cmdline_user_args()
	if not observer:
		impaired = "--impaired" in OS.get_cmdline_user_args()
		if socket.bind(0, LOCAL) != OK:
			quit(1)
			return
		process_frame.connect(pump)
		var peer := ENetMultiplayerPeer.new()
		if peer.create_client(LOCAL, socket.get_local_port()) != OK:
			quit(1)
			return
		session.room = session.code.text
		session.solo = false
		session.multiplayer.multiplayer_peer = peer
	for i in 600:
		await physics_frame
		if session.have_other: break
	if not session.have_other:
		printerr("Missing other pilot")
		quit(1)
		return
	var p = session.pilot
	var safe := "--expect-safe" in OS.get_cmdline_user_args()
	if p.safe != safe:
		printerr("Guest did not receive the expected damage setting")
		quit(1)
		return
	var saw_wings := false
	var peak := 0.0
	var landed := false
	var swapped := false
	var free_flight := false
	var after_swap := 0
	var paid_boost := false
	for tick in 540:
		await physics_frame
		if observer:
			if tick == 0 or tick == 230: tap("tag")
			if session.count == 1 and not swapped:
				tap("swap")
				swapped = true
		else:
			if p.hp < 100 and not p.ground: paid_boost = true
			match tick:
				20:
					session.pitch = 1.52
					tap("boost")
				40: Input.action_press("jump")
				70: Input.action_release("jump")
				270:
					# Flat landings are harmless in both modes. Only walls deal impact damage.
					print("LAND hp=",p.hp," velocity=",p.velocity," position=",p.position)
					if not (paid_boost and p.ground and p.velocity.is_zero_approx() and p.hp == 100 and p.safe == safe and p.deaths == 0):
						quit(1)
						return
					session.yaw = atan2(3.0,4.0)
					Input.action_press("forward")
				302: Input.action_release("forward")
		var pos: Vector3 = session.other_pos if observer else p.position
		var wings: bool = session.remote_wings if observer else p.deployed
		if wings and not session.tag: free_flight = true
		peak = maxf(peak,pos.y)
		saw_wings = saw_wings or wings
		if saw_wings and not wings and absf(pos.y - 12.9) < 0.01:
			landed = true
		if "swap" in session.events:
			after_swap += 1
			if after_swap >= (55 if observer else 25): break
	print("TRIAL peak=",peak," wings=",saw_wings," landed=",landed," events=",session.events,
		" corrections=",session.prediction.corrections," packets=",packets," drops=",dropped)
	var ok: bool = peak > 20 and landed and free_flight and session.tag and session.events == ["free","tag","catch","swap"] and session.count == 0
	ok = ok and (session.hunter == session.multiplayer.get_unique_id()) != observer
	if impaired: ok = ok and dropped.min() > 0
	quit(0 if ok else 1)
