extends RefCounted

signal waiting
signal guest_left(id: int)
signal assigned
signal progress(message: String)

const OFFLINE_NOTICE := "Room service offline. Reconnecting to accept new players..."

const Invite = preload("res://internet_invite.gd")
const SIGNAL_PORT := 9081
const EXCHANGE_MS := 120000
var manual := false
var public_room := false
const PublicSignaling = preload("res://peer_signaling.gd")
var broker: PublicSignaling
var pending_id := 0
var next_id := 2
var exchange_text := ""
var outgoing := {}
var expires := 0

const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const TIMEOUT_MS := 20000
var peer := WebRTCMultiplayerPeer.new()
var socket := WebSocketPeer.new()
var connections := {}
var negotiating := {}
var relay_candidates := {}
var capacity := 7
var hosting: bool
var code: String
var options := {}
var sent := false
var deadline := 0
var failure := ""

func open(create: bool, address: String, requested: String) -> String:
	public_room = address == "public"
	var error := configure(create,requested)
	if error: return error
	deadline = Time.get_ticks_msec() + TIMEOUT_MS
	if public_room:
		broker = PublicSignaling.new()
		broker.received.connect(receive)
		return broker.open(create,code)
	var url := address.strip_edges()
	if not url.contains("://"):
		url = "ws://%s:%d" % [url, SIGNAL_PORT]
	if not (url.begins_with("ws://") or url.begins_with("wss://")):
		return "Use a ws:// or wss:// URL"
	if socket.connect_to_url(url) != OK: return "Invalid signaling URL"
	return ""

static func public_code(value: String) -> String:
	var normalized := value.strip_edges().to_upper()
	return normalized if RegEx.create_from_string("^[A-Z0-9]{8}\\z").search(normalized) else ""

func configure(create: bool, requested: String) -> String:
	hosting = create
	code = requested.strip_edges().to_upper()
	if hosting and code.is_empty():
		for byte in Crypto.new().generate_random_bytes(8):
			code += ALPHABET[byte % 32]
	if public_room:
		code = public_code(code)
		if not code: return "Enter the 8-character room code"
	elif RegEx.create_from_string("^[A-Z0-9]{6,12}$").search(code) == null:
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
	elif manual:
		options.iceServers = [{"urls":["stun:stun.cloudflare.com:3478"]}]
	var err := peer.create_server() if hosting else OK
	if err != OK: return "Cannot start WebRTC"
	return ""

func open_manual(offer := "") -> String:
	manual = true
	if offer.is_empty(): return configure(true,"")
	var packet := Invite.decode(offer,"offer")
	if packet.is_empty(): return "Copy a valid Internet invite first"
	var error := configure(false,packet.code)
	if error: return error
	if peer.create_client(int(packet.id)) != OK: return "WebRTC client unavailable"
	start_exchange(1,int(packet.id))
	return apply_remote(1,packet)

func make_offer() -> String:
	if not hosting or not manual: return "Host an Internet room first"
	if pending_id: drop(pending_id,false)
	if connections.size() >= capacity: return "Room full"
	var id := next_id
	next_id += 1
	start_exchange(id,id)
	return "" if connections.has(id) else "Could not create invite"

func start_exchange(id: int, guest_id: int):
	pending_id = id
	expires = Time.get_ticks_msec() + TIMEOUT_MS
	outgoing = {"id":guest_id,"code":code,"ice":[]}
	pair(id)

func apply_answer(text: String) -> String:
	if not hosting or not pending_id or not exchange_text: return "Create a fresh invite first"
	var packet := Invite.decode(text,"answer")
	if packet.is_empty() or packet.code != code or packet.id != pending_id:
		return "Copy the reply for this invite"
	var id := pending_id
	clear_exchange()
	negotiating[id] = Time.get_ticks_msec() + TIMEOUT_MS
	return apply_remote(id,packet)

func apply_remote(id: int, packet: Dictionary) -> String:
	var conn: WebRTCPeerConnection = connections.get(id)
	if not conn or conn.set_remote_description(packet.type,packet.sdp) != OK:
		drop(id)
		return "Exchange failed. Try a new invite."
	for item in packet.ice:
		if conn.add_ice_candidate(item[0],int(item[1]),item[2]) != OK:
			drop(id)
			return "Invalid network address"
	return ""

func clear_exchange():
	pending_id = 0
	exchange_text = ""
	outgoing = {}

func poll_exchange():
	if not pending_id: return
	if not hosting and channels_open(1):
		clear_exchange()
		return
	if Time.get_ticks_msec() > expires:
		drop(pending_id)
		return
	if exchange_text or not outgoing.has("sdp") or outgoing.ice.is_empty(): return
	var conn: WebRTCPeerConnection = connections[pending_id]
	if conn.get_gathering_state() != WebRTCPeerConnection.GATHERING_STATE_COMPLETE: return
	exchange_text = Invite.encode(outgoing)
	if not exchange_text:
		drop(pending_id)
		return
	expires = Time.get_ticks_msec() + EXCHANGE_MS
	if not hosting: deadline = expires + TIMEOUT_MS
	progress.emit("Invite ready. Copy and send privately." if hosting else "Copy your reply and send it to the host.")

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
	# Request data-channel shutdown while the SCTP transport is still available.
	var drain := connections.keys().any(channels_open)
	for id in connections: close_channels(id)
	if broker: broker.close()
	socket.close()
	socket.poll()
	var retiring := connections.values()
	connections.clear()
	negotiating.clear()
	relay_candidates.clear()
	var tree := Engine.get_main_loop() as SceneTree
	if drain and tree and tree.root and tree.root.is_inside_tree():
		# Native SCTP resets are asynchronous. Keep only the old transport alive
		# while a returning player can immediately create a new session.
		tree.create_timer(0.12,true,false,true).timeout.connect(finish_close.bind(peer,retiring))
	else:
		finish_close(peer,retiring)

static func finish_close(transport: WebRTCMultiplayerPeer, retiring: Array):
	transport.close()
	for conn in retiring: conn.close()

func close_channels(id: int):
	if not peer.has_peer(id): return
	for channel: WebRTCDataChannel in peer.get_peer(id).channels:
		if channel.get_ready_state() == WebRTCDataChannel.STATE_OPEN: channel.close()

func poll() -> String:
	if broker:
		var error := broker.poll(capacity)
		if error:
			if hosting and not deadline:
				var announce := not broker.offline
				broker.retry_host()
				for id in negotiating.keys():
					if not channels_open(id): drop(id,false)
				if announce: progress.emit(OFFLINE_NOTICE)
			elif connections.keys().any(channels_open):
				broker.close(false)
			else: return error
	elif manual:
		poll_exchange()
	else:
		poll_socket()
	if deadline and Time.get_ticks_msec() > deadline:
		if public_room and not hosting and connections.has(1) and not relay_candidates.has(1):
			return "No direct link or relay. Try another network or configure TURN."
		if public_room: return "Connection timed out. Check the room code and network."
		return "WebRTC timed out. Check server and ICE."
	for id in negotiating.keys():
		if channels_open(id):
			negotiating.erase(id)
		elif Time.get_ticks_msec() > negotiating[id]:
			if hosting and public_room and not relay_candidates.has(id):
				progress.emit("Pilot connection timed out. No TURN relay available.")
			drop(id)
	return failure

func poll_socket():
	socket.poll()
	if socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		if not sent:
			send({"type":"host" if hosting else "join", "code":code, "capacity":capacity})
			sent = true
		while socket.get_available_packet_count() and failure.is_empty():
			var packet = JSON.parse_string(socket.get_packet().get_string_from_utf8())
			if not packet is Dictionary:
				failure = "Invalid signaling reply"
				return
			receive(packet)
	elif socket.get_ready_state() != WebSocketPeer.STATE_CONNECTING:
		failure = "Signaling server unavailable"

func send(packet: Dictionary):
	if broker:
		broker.send(packet)
		return
	if socket.send_text(JSON.stringify(packet)) != OK:
		failure = "Signaling send failed"

func drop(id: int, notify := true):
	relay_candidates.erase(id)
	if manual and (pending_id == id or negotiating.has(id)):
		if pending_id == id: clear_exchange()
		if notify:
			progress.emit("Connection failed or invite expired. Try a new invite.")
	negotiating.erase(id)
	if not connections.has(id): return
	var conn: WebRTCPeerConnection = connections[id]
	connections.erase(id)
	close_channels(id)
	if peer.has_peer(id): peer.remove_peer(id)
	conn.close()
	if broker: broker.drop(id,notify)
	if hosting:
		if notify and not manual and not broker: send({"type":"drop", "id":id})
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

func connection_options(now: int = int(Time.get_unix_time_from_system())) -> Dictionary:
	if public_room and not options.has("iceServers"):
		return {"iceServers":preload("res://public_ice.gd").servers(now)}
	return options

func pair(id: int):
	var connection := WebRTCPeerConnection.new()
	connections[id] = connection
	if hosting and not manual: negotiating[id] = Time.get_ticks_msec() + TIMEOUT_MS
	if connection.initialize(connection_options()) != OK:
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
	if manual:
		outgoing.type = kind
		outgoing.sdp = sdp
	else:
		send({"type":kind, "sdp":sdp, "id":id})

func candidate(media: String, index: int, value: String, id: int):
	if connections.has(id) and " typ relay" in value: relay_candidates[id] = true
	if manual:
		if pending_id == id and value and outgoing.ice.size() < Invite.MAX_ICE:
			outgoing.ice.append([media,index,value])
		return
	if connections.has(id):
		send({"type":"ice", "media":media, "index":index, "candidate":value, "id":id})
