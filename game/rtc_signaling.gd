extends Node

class Client:
	var socket := WebSocketPeer.new()
	var code := ""
	var deadline := Time.get_ticks_msec() + 10000
	var described := false
	var candidates := 0

	func reject(reason: String) -> void:
		send({"type": "error", "message": reason})
		socket.close(1008)

	func send(message: Dictionary) -> void:
		if socket.send_text(JSON.stringify(message)) != OK:
			socket.close()


var listener := TCPServer.new()
var clients: Array[Client] = []
var hosts: Dictionary[String, Client] = {}


var guests: Dictionary[String, Client] = {}
var _local_only_host := true


func start(bind_address: String, port: int, local_only_host := true) -> Error:
	if not bind_address.is_valid_ip_address() or port < 1 or port > 65535:
		return ERR_INVALID_PARAMETER
	_local_only_host = local_only_host
	return listener.listen(port, bind_address)


func stop() -> void:
	listener.stop()
	for client in clients:
		client.socket.close()
	clients.clear()
	hosts.clear()
	guests.clear()


func _process(_delta: float) -> void:
	if not listener.is_listening():
		return
	if listener.is_connection_available():
		var stream := listener.take_connection()
		var client := Client.new()
		client.socket.heartbeat_interval = 10.0
		if clients.size() < 64 and client.socket.accept_stream(stream) == OK:
			clients.append(client)
	for client: Client in clients.duplicate():
		var socket := client.socket
		socket.poll()
		if socket.get_ready_state() == WebSocketPeer.STATE_CLOSED:
			clients.erase(client)
		elif client.code.is_empty() and Time.get_ticks_msec() > client.deadline:
			socket.close(-1)
			clients.erase(client)
		elif socket.get_ready_state() == WebSocketPeer.STATE_OPEN and socket.get_available_packet_count():
			var packet := socket.get_packet()
			var json := JSON.new()
			if not socket.was_string_packet() or packet.size() > 32768 or json.parse(packet.get_string_from_utf8()) != OK or not json.data is Dictionary:
				client.reject("Invalid signaling message.")
			else:
				_receive(client, json.data)
		if socket.get_ready_state() >= WebSocketPeer.STATE_CLOSING and not client.code.is_empty():
			_leave(client)


func _leave(client: Client) -> void:
	var code := client.code
	if hosts.get(code) == client:
		hosts.erase(code)
		var guest: Client = guests.get(code)
		if guest:
			guests.erase(code)
			guest.code = ""
			guest.send({"type": "left"})
			guest.socket.close()
	else:
		guests.erase(code)
		var host := hosts[code]
		host.described = false
		host.candidates = 0
		host.send({"type": "left"})
	client.code = ""
	client.deadline = Time.get_ticks_msec() + 2000


func _receive(client: Client, message: Dictionary) -> void:
	if client.code.is_empty():
		_register(client, message)
		return
	var host := hosts[client.code]
	var target: Client = guests.get(client.code) if client == host else host
	if not target:
		# In-flight candidates from a previous pairing may arrive after a guest leaves.
		return
	var kind := "offer" if client == host else "answer"
	if message.get("type") == kind and not client.described and (client == host or host.described):
		var sdp = message.get("sdp")
		if sdp is String and not sdp.is_empty():
			client.described = true
			target.send({"type": kind, "sdp": sdp})
			return
	elif message.get("type") == "ice" and client.candidates < 128:
		var media = message.get("media")
		var index = message.get("index")
		var candidate = message.get("candidate")
		if (media is String and media.length() <= 256
				and index is float and index >= 0 and index <= 255 and index == floorf(index)
				and candidate is String and candidate.length() <= 4096):
			client.candidates += 1
			target.send({"type": "ice", "media": media, "index": int(index), "candidate": candidate})
			return
	client.reject("Unexpected signaling message.")


func _register(client: Client, message: Dictionary) -> void:
	var code = message.get("code")
	if not code is String or not RegEx.create_from_string("^[A-Z0-9]{6,12}\\z").search(code):
		client.reject("Invalid room code.")
		return
	match message.get("type"):
		"host":
			if _local_only_host and (not hosts.is_empty() or client.socket.get_connected_host() not in ["127.0.0.1", "::1"]):
				client.reject("Only the local player may host.")
				return
			if hosts.has(code):
				client.reject("Room code already in use.")
				return
			client.code = code
			hosts[code] = client
			client.send({"type": "ready"})
		"join":
			if not hosts.has(code) or guests.has(code):
				client.reject("Room unavailable or full.")
				return
			client.code = code
			guests[code] = client
			client.send({"type": "paired"})
			hosts[code].send({"type": "paired"})
		_:
			client.reject("Host or join a room first.")
