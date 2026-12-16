extends RefCounted

signal waiting
signal guest_left(id: int)
signal assigned

const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const TIMEOUT_MS := 20000
var peer := WebRTCMultiplayerPeer.new()
var socket := WebSocketPeer.new()
var connections := {}
var negotiating := {}
var capacity := 7
var hosting: bool
var code: String
var options := {}
var sent := false
var deadline := 0
var failure := ""

func open(create: bool, address: String, requested: String) -> String:
	hosting = create
	code = requested.strip_edges().to_upper()
	if hosting and code.is_empty():
		for byte in Crypto.new().generate_random_bytes(8):
			code += ALPHABET[byte % 32]
	if RegEx.create_from_string("^[A-Z0-9]{6,12}$").search(code) == null:
		return "Use 6-12 letters or digits for WebRTC"
	if not OS.has_feature("web") and not ClassDB.class_exists("WebRTCLibPeerConnection"):
		return "WebRTC extension unavailable"
	var ice := OS.get_environment("KO_ICE_SERVERS")
	if not ice.is_empty():
		var servers = JSON.parse_string(ice)
		if not servers is Array: return "Invalid KO_ICE_SERVERS"
		for server in servers:
			if not server is Dictionary or not server.has("urls"):
				return "Invalid KO_ICE_SERVERS"
		options.iceServers = servers
	var url := address.strip_edges()
	if not url.contains("://"):
		url = "ws://" + url + ":9080"
	if not (url.begins_with("ws://") or url.begins_with("wss://")):
		return "Use a ws:// or wss:// URL"
	var err := peer.create_server() if hosting else OK
	if err != OK: return "Cannot start WebRTC"
	if socket.connect_to_url(url) != OK: return "Invalid signaling URL"
	deadline = Time.get_ticks_msec() + TIMEOUT_MS
	return ""

# Native data channels can close between MultiplayerAPI polls, before
# peer_disconnected or the signaling server's departure notice arrives.
func channels_open(id: int) -> bool:
	if not peer.has_peer(id): return false
	var remote := peer.get_peer(id)
	for channel: WebRTCDataChannel in remote.channels:
		if channel.get_ready_state() != WebRTCDataChannel.STATE_OPEN:
			return false
	return true

func close():
	socket.close()
	socket.poll()
	peer.close()
	for conn in connections.values(): conn.close()
	connections.clear()

func poll() -> String:
	socket.poll()
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		if not sent:
			send({"type":"host" if hosting else "join", "code":code, "capacity":capacity})
			sent = true
		while socket.get_available_packet_count() and failure.is_empty():
			var packet = JSON.parse_string(socket.get_packet().get_string_from_utf8())
			if not packet is Dictionary:
				return "Invalid signaling reply"
			receive(packet)
	elif socket.get_ready_state() != WebSocketPeer.STATE_CONNECTING:
		return "Signaling server unavailable"
	if deadline and Time.get_ticks_msec() > deadline:
		return "WebRTC timed out. Check server and ICE."
	for id in negotiating.keys():
		if channels_open(id):
			negotiating.erase(id)
		elif Time.get_ticks_msec() > negotiating[id]:
			drop(id)
	return failure

func send(packet: Dictionary):
	if socket.send_text(JSON.stringify(packet)) != OK:
		failure = "Signaling send failed"

func drop(id: int, notify := true):
	negotiating.erase(id)
	if not connections.has(id): return
	var conn: WebRTCPeerConnection = connections[id]
	connections.erase(id)
	if peer.has_peer(id): peer.remove_peer(id)
	conn.close()
	if hosting:
		if notify: send({"type":"drop", "id":id})
		guest_left.emit(id)
	else:
		failure = "Host disconnected"

func receive(packet: Dictionary):
	var assigned_id := int(packet.get("id",0))
	var id := assigned_id if hosting else 1
	var connection: WebRTCPeerConnection = connections.get(id)
	match packet.get("type"):
		"ready":
			if hosting:
				deadline = 0
				waiting.emit()
		"paired":
			if assigned_id < 2 or connection:
				failure = "Unexpected WebRTC pairing"
				return
			if not hosting:
				if peer.create_client(assigned_id) != OK:
					failure = "WebRTC client unavailable"
					return
				assigned.emit()
			pair(id)
		"offer", "answer":
			if not connection: return
			if not packet.get("sdp") is String or packet.type != ("answer" if hosting else "offer"):
				drop(id)
			elif connection.set_remote_description(packet.type, packet.sdp) != OK:
				drop(id)
		"ice":
			if not connection: return
			if not packet.get("media") is String or not packet.get("candidate") is String or not packet.get("index") is float:
				drop(id)
			elif connection.add_ice_candidate(packet.media, int(packet.index), packet.candidate) != OK:
				drop(id)
		"left":
			drop(id,false)
		"error":
			failure = str(packet.get("message","Room unavailable")).left(48)
		_:
			failure = "Unknown signaling reply"

func pair(id: int):
	var connection := WebRTCPeerConnection.new()
	connections[id] = connection
	if hosting: negotiating[id] = Time.get_ticks_msec() + TIMEOUT_MS
	if connection.initialize(options) != OK:
		drop(id)
		return
	connection.session_description_created.connect(description.bind(id))
	connection.ice_candidate_created.connect(candidate.bind(id))
	if peer.add_peer(connection,id) != OK:
		drop(id)
	elif hosting and connection.create_offer() != OK:
		drop(id)

func description(kind: String, sdp: String, id: int):
	if not connections.has(id): return
	if connections[id].set_local_description(kind, sdp) != OK:
		drop(id)
		return
	send({"type":kind, "sdp":sdp, "id":id})

func candidate(media: String, index: int, value: String, id: int):
	if connections.has(id):
		send({"type":"ice", "media":media, "index":index, "candidate":value, "id":id})
