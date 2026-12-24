extends SceneTree

# Run with --headless --script res://tests/public_room.gd. Pass -- --live
# to exercise two players with PeerJS Cloud and the public ICE defaults.
const Room = preload("res://rtc_room.gd")
var server := TCPServer.new()
var sockets: Array[WebSocketPeer] = []
var routes := {}
var rooms: Array[Room] = []
var live := "--live" in OS.get_cmdline_user_args()
var ready := false
var lost_at := 0
var heartbeat := false
var missing_checked := false
var sent := false
var warning := ""
var closing := false
var reject_open := false
var relay_only := false
var relayed_candidates := 0

func _initialize():
	var offer := {"type":"offer","code":"V2TEST05","id":2,"sdp":"v=0\nm=application 9","ice":[["0",0,"candidate:1"]]}
	var invite := Room.Invite.encode(offer)
	if not invite.begins_with("KO-V2-") or Room.Invite.decode(invite,"offer").is_empty():
		return finish("V2 invite failed to round-trip")
	if not Room.Invite.decode(invite.replace("KO-V2-","KO6-"),"offer").is_empty():
		return finish("Accepted an invite from another game")
	if live:
		OS.unset_environment("KO_ICE_SERVERS")
		OS.unset_environment("KO_PEER_SERVER")
	else:
		OS.unset_environment("KO_ICE_SERVERS")
		var defaults := Room.new()
		defaults.public_room = true
		if defaults.configure(true,""): return finish("Cannot prepare public room")
		var ice = preload("res://public_ice.gd")
		if defaults.connection_options(1800000000).iceServers != ice.servers(1800000000) \
				or defaults.connection_options(1800007200).iceServers != ice.servers(1800007200):
			return finish("Late joins need fresh TURN credentials")
		defaults.close()
		OS.set_environment("KO_ICE_SERVERS","[]")
		if server.listen(0,"127.0.0.1") != OK: return finish("Cannot listen")
		OS.set_environment("KO_PEER_SERVER","ws://127.0.0.1:%s" % server.get_local_port())
	if Room.new().open(false,"public","ABCDEF").is_empty():
		return finish("Invalid short room code accepted")
	var host := Room.new()
	host.capacity = 2
	rooms.append(host)
	host.waiting.connect(func(): ready = true)
	host.progress.connect(func(message): warning = message)
	var error := host.open(true,"public","")
	if error: finish(error)
	elif not host.broker.host.begins_with("ko-v2-host-"):
		return finish("Room discovery must use the V2 namespace")
	elif not live and host.connection_options().iceServers != []:
		return finish("Ignored ICE override")

func _process(_delta):
	if closing: return false
	if not live: relay()
	for room in rooms:
		var error := room.poll()
		if not live and not missing_checked and room != rooms[0] and error.contains("Room not found"):
			room.close()
			rooms.pop_back()
			missing_checked = true
			break
		if rooms.size() == 4 and room == rooms.back() and error == "Room full":
			room.close()
			rooms.pop_back()
			lost_at = Time.get_ticks_msec()
			routes.values()[0].send_text('{"type":"ERROR"}')
			break
		if error: return finish(error)
		if room.hosting or room.connections: room.peer.poll()
	var host := rooms[0]
	if Time.get_ticks_msec() > 25000: return finish("Connection timed out")
	if lost_at:
		if Time.get_ticks_msec() - lost_at > 500:
			if not heartbeat: return finish("Missing heartbeat")
			if not warning.contains("offline"): return finish("Missing host warning")
			if not host.channels_open(2) or not host.channels_open(3):
				return finish("Relay failure disconnected players")
			return finish("")
	elif ready and rooms.size() < 4:
		for id in range(2,rooms.size()+1):
			if not host.channels_open(id) or not rooms[id-1].channels_open(1): return false
		if live and rooms.size() == 2:
			if not sent:
				rooms[1].peer.set_target_peer(1)
				rooms[1].peer.put_packet("pilot".to_utf8_buffer())
				sent = true
			if host.peer.get_available_packet_count() and host.peer.get_packet().get_string_from_utf8() == "pilot":
				return finish("")
			return false
		var guest := Room.new()
		rooms.append(guest)
		var code := host.code.to_lower() if live or missing_checked else "00000000"
		var error := guest.open(false,"public",code)
		if error: return finish(error)
	return false

func relay():
	for id in routes.keys():
		if routes[id].get_ready_state() != WebSocketPeer.STATE_OPEN: routes.erase(id)
	if server.is_connection_available():
		var incoming := WebSocketPeer.new()
		incoming.accept_stream(server.take_connection())
		sockets.append(incoming)
	for socket in sockets:
		socket.poll()
		if socket.get_ready_state() != WebSocketPeer.STATE_OPEN: continue
		var url := socket.get_requested_url()
		var id := url.get_slice("&id=",1).get_slice("&",0)
		if not routes.has(id):
			if not url.contains("/peerjs?key=peerjs&") or url.contains(rooms[0].code):
				return finish("Unexpected PeerJS URL")
			routes[id] = socket
			socket.send_text('{"type":"ERROR"}' if reject_open else '{"type":"OPEN"}')
		while socket.get_available_packet_count():
			var packet = JSON.parse_string(socket.get_packet().get_string_from_utf8())
			if packet.type == "HEARTBEAT":
				heartbeat = true
				continue
			packet.src = id
			if relay_only:
				# Route only TURN candidates, without changing the signed payload.
				if packet.type == "CANDIDATE":
					if not " typ relay" in packet.payload.candidate.candidate: continue
					relayed_candidates += 1
				elif "a=candidate:" in packet.payload.sdp.sdp:
					return finish("Unexpected inline ICE")
			if routes.has(packet.dst) and routes[packet.dst].get_ready_state() == WebSocketPeer.STATE_OPEN:
				if packet.type == "OFFER":
					var forged := packet.duplicate(true) as Dictionary
					forged.src = "ko-v2-guest-" + "a".repeat(32)
					routes[packet.dst].send_text(JSON.stringify(forged))
				routes[packet.dst].send_text(JSON.stringify(packet))
			else:
				socket.send_text(JSON.stringify({"type":"EXPIRE","src":packet.dst}))

func finish(error: String):
	if closing: return false
	closing = true
	shutdown.call_deferred(error)
	return false

func shutdown(error: String):
	for room in rooms:
		if not room.hosting: room.close_channels(1)
	for frame in 5:
		await physics_frame
		if rooms and rooms[0].hosting: rooms[0].peer.poll()
	for room in rooms: room.close()
	for socket in sockets: socket.close()
	server.stop()
	print("FAIL " + error if error else "PASS public RTC room")
	quit(1 if error else 0)
