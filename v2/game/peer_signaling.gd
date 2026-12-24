extends RefCounted

# PeerServer routes by dst and supplies src. Only our authenticated inner
# messages carry RTC signaling. PeerServer never assigns multiplayer IDs.
signal received(packet: Dictionary)
const CLOUD := "wss://0.peerjs.com"
const GUEST_PREFIX := "ko-v2-guest-"
const SERVICE_ERROR := "Room service unavailable. Try again."
const ConnectionLog = preload("res://connection_log.gd")
var trace: ConnectionLog
var socket := WebSocketPeer.new()
var crypto := Crypto.new()
var key: PackedByteArray
var host: String
var local: String
var routes := {}
var next_id := 2
var heartbeat := 0
var peer_messages := 0
var verified_messages := 0
var failure := ""
var offline := false
var retry_at := 0
var retry_delay := 1000
var reconnect_deadline := 0

func _init(logbook: ConnectionLog = ConnectionLog.new()):
	trace = logbook

func open(create: bool, code: String) -> String:
	key = code.to_utf8_buffer()
	# PeerServer has one global ID space. Scope discovery to V2 before pairing.
	host = "ko-v2-host-" + ("ko-v2-room-" + code).sha256_text().left(32)
	local = host if create else GUEST_PREFIX + random_token()
	if not create: routes[1] = [host,random_token()]
	return connect_service()

func connect_service() -> String:
	socket = WebSocketPeer.new()
	failure = ""
	heartbeat = 0
	peer_messages = 0
	verified_messages = 0
	var base := OS.get_environment("KO_PEER_SERVER")
	if base.is_empty(): base = CLOUD
	trace.stage = "websocket"
	trace.event("connecting","service=cloud" if base == CLOUD else "service=custom")
	var url := base + "/peerjs?key=peerjs&id=" + local + "&token=" + random_token()
	return SERVICE_ERROR if trace.error("connect_to_url",socket.connect_to_url(url)) else ""

func details() -> String:
	return trace.websocket(socket) + " peer_messages=%d verified_messages=%d" % [peer_messages,verified_messages]

func random_token() -> String:
	return crypto.generate_random_bytes(16).hex_encode()

func signature(src: String, dst: String, session: String, body: String) -> String:
	var data := "\n".join([src,dst,session,body]).to_utf8_buffer()
	return crypto.hmac_digest(HashingContext.HASH_SHA256,key,data).hex_encode()

func write(packet: Dictionary):
	if trace.error("send_text",socket.send_text(JSON.stringify(packet))): failure = SERVICE_ERROR

func transmit(route: Array, packet: Dictionary):
	var body := JSON.stringify(packet)
	var tag := signature(local,route[0],route[1],body)
	var kind := "CANDIDATE" if packet.type == "ice" else ("OFFER" if packet.type == "join" else "ANSWER")
	var payload := {"connectionId":route[1],"type":"data","metadata":{"body":body,"tag":tag}}
	if kind == "CANDIDATE":
		payload.candidate = {"candidate":packet.candidate,"sdpMid":packet.media,"sdpMLineIndex":packet.index}
	else:
		payload.sdp = {"type":kind.to_lower(),"sdp":packet.get("sdp","v=0\r\n")}
	if kind == "OFFER":
		payload.merge({"label":route[1],"reliable":true,"serialization":"binary"})
	write({"type":kind,"dst":route[0],"payload":payload})

func send(packet: Dictionary):
	if not offline and routes.has(packet.id): transmit(routes[packet.id],packet)

func drop(id: int, notify: bool):
	if notify: send({"type":"left","id":id})
	routes.erase(id)

func close(notify := true):
	retry_at = 0
	reconnect_deadline = 0
	if notify and not offline and socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		for id in routes.keys(): drop(id,true)
	socket.close()
	socket.poll()
	offline = true

func retry_host():
	# Keep existing route IDs so new guests cannot collide with active peers.
	trace.event("retry_scheduled","delay_ms=%d" % retry_delay)
	close(false)
	retry_at = Time.get_ticks_msec() + retry_delay
	retry_delay = mini(retry_delay * 2,30000)

func poll(capacity: int) -> String:
	if offline:
		var now := Time.get_ticks_msec()
		if retry_at:
			if now < retry_at: return ""
			retry_at = 0
			reconnect_deadline = now + 10000
			var error := connect_service()
			if error: return error
		elif not reconnect_deadline: return ""
		elif now >= reconnect_deadline:
			trace.event("reconnect_timeout",trace.websocket(socket))
			return SERVICE_ERROR
	socket.poll()
	match socket.get_ready_state():
		WebSocketPeer.STATE_CONNECTING: return ""
		WebSocketPeer.STATE_OPEN:
			if not heartbeat:
				trace.stage = "service_open"
				trace.event("websocket_open")
			if Time.get_ticks_msec() >= heartbeat:
				write({"type":"HEARTBEAT"})
				heartbeat = Time.get_ticks_msec() + 5000
			while socket.get_available_packet_count() and not failure:
				var bytes := socket.get_packet()
				if bytes.size() > 32768: continue
				var parsed := JSON.new()
				if parsed.parse(bytes.get_string_from_utf8()) == OK and parsed.data is Dictionary:
					accept(parsed.data,capacity)
		_:
			trace.event("service_disconnected",trace.websocket(socket))
			return SERVICE_ERROR
	return failure

func accept(message: Dictionary, capacity: int):
	var src = message.get("src")
	match message.get("type"):
		"OPEN":
			offline = false
			reconnect_deadline = 0
			retry_delay = 1000
			if local == host:
				received.emit({"type":"ready"})
			else:
				send({"type":"join","id":1})
				if not failure:
					trace.stage = "host_reply"
					trace.event("join_sent")
			return
		"ID-TAKEN":
			trace.event("service_rejected","response=ID-TAKEN")
			failure = "Room code taken. Create a new room."
			return
		"ERROR", "INVALID-KEY":
			trace.event("service_rejected","response=" + message.type)
			failure = SERVICE_ERROR
			return
		"EXPIRE":
			if local != host and src == host:
				trace.event("service_rejected","response=EXPIRE")
				failure = "Room not found. Check the code."
			return
		"OFFER","ANSWER","CANDIDATE": peer_messages += 1
		_: return
	if not src is String or message.get("dst",local) != local: return
	var payload = message.get("payload")
	if not payload is Dictionary: return
	var session = payload.get("connectionId")
	var metadata = payload.get("metadata")
	if not metadata is Dictionary: return
	var body = metadata.get("body")
	if not session is String or not body is String: return
	if not RegEx.create_from_string("^[a-f0-9]{32}\\z").search(session): return
	if local == host:
		if not RegEx.create_from_string("^" + GUEST_PREFIX + "[a-f0-9]{32}\\z").search(src): return
	elif src != host: return
	if metadata.get("tag") != signature(src,local,session,body): return
	verified_messages += 1
	var parsed := JSON.new()
	if parsed.parse(body) != OK or not parsed.data is Dictionary: return
	var packet: Dictionary = parsed.data
	var route := [src,session]
	if local == host and message.type == "OFFER" and packet.get("type") == "join":
		for existing in routes.values():
			if existing[0] == src: return
		if routes.size() >= capacity:
			trace.event("room_full","capacity=%d" % capacity)
			transmit(route,{"type":"full"})
			return
		var assigned := next_id
		next_id += 1
		routes[assigned] = route
		received.emit({"type":"paired","id":assigned})
		return
	var id = routes.find_key(route)
	if id == null: return
	match packet.get("type"):
		"full":
			if local != host: failure = "Room full"
			return
		"offer":
			var assigned = packet.get("id")
			if local == host or not assigned is float or assigned < 2 or assigned > 2147483647 or assigned != floor(assigned): return
			received.emit({"type":"paired","id":assigned})
		"answer":
			if local != host: return
		"ice","left": pass
		_: return
	packet.id = id
	received.emit(packet)
