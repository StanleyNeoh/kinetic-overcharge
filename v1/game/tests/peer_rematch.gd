extends "res://tests/team_network.gd"

# A lossless pair carries SceneMultiplayer packets without opening sockets.
# Both scenes use production registration, snapshots, input and reliable RPCs.
class MemoryPeer extends MultiplayerPeerExtension:
	var id: int
	var packets: Array
	var outgoing: Array
	var mode := TRANSFER_MODE_RELIABLE
	var channel := 0
	var connected := true
	var movement_filter: Callable

	func _init(number: int, inbox: Array, outbox: Array):
		id = number
		packets = inbox
		outgoing = outbox

	func _get_available_packet_count() -> int: return packets.size()
	func _get_max_packet_size() -> int: return 65535
	func _get_packet_script() -> PackedByteArray: return packets.pop_front()[0]
	func _put_packet_script(buffer: PackedByteArray) -> Error:
		if movement_filter.is_valid() and mode == TRANSFER_MODE_UNRELIABLE_ORDERED:
			if not movement_filter.call(outgoing,[buffer,mode,channel]): return OK
		outgoing.append([buffer,mode,channel])
		return OK
	func _get_packet_peer() -> int: return 3-id
	func _get_packet_mode() -> TransferMode: return packets.front()[1]
	func _get_packet_channel() -> int: return packets.front()[2]
	func _set_target_peer(_peer: int): pass
	func _set_transfer_channel(next: int): channel = next
	func _get_transfer_channel() -> int: return channel
	func _set_transfer_mode(next: TransferMode): mode = next
	func _get_transfer_mode() -> TransferMode: return mode
	func _is_server() -> bool: return id == 1
	func _poll(): pass
	func _close(): connected = false
	func _disconnect_peer(_peer: int, _force: bool): connected = false
	func _get_unique_id() -> int: return id
	func _set_refuse_new_connections(_enable: bool): pass
	func _is_refusing_new_connections() -> bool: return false
	func _is_server_relay_supported() -> bool: return false
	func _get_connection_status() -> ConnectionStatus:
		return CONNECTION_CONNECTED if connected else CONNECTION_DISCONNECTED

var failures := 0
var checks := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	create_timer(10.).timeout.connect(func(): quit(1))
	await physics_frame
	var host = session()
	var guest = session()
	var to_host := []
	var to_guest := []
	host.multiplayer.multiplayer_peer = MemoryPeer.new(1,to_host,to_guest)
	guest.multiplayer.multiplayer_peer = MemoryPeer.new(2,to_guest,to_host)
	host.begin_host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"lts","map":0})
	host.teams.settings.respawns = 0
	guest.solo = false
	host.multiplayer.multiplayer_peer.peer_connected.emit(2)
	guest.multiplayer.multiplayer_peer.peer_connected.emit(1)
	for i in 12: await physics_frame
	check(guest.in_lobby and guest.spectating,"guest reached lobby")
	guest.team_action("team",{"team":1})
	for i in 6: await physics_frame
	guest.settings.open()
	guest.settings.select_page("Comfort")
	host.team_action("launch_room")
	for i in 6: await physics_frame
	check(guest.team_state.get("phase") == "live","guest launched")
	check(not guest.settings.editing and not guest.settings.visible and not guest.menu,"launch clears nested settings")
	for i in 5:
		host.pilot.hp = 0
		for frame in 8: await physics_frame
		check(guest.team_state.get("phase") == "result","guest received result")
		guest.team_view.toggle()
		host.team_view.toggle()
		check(not guest.team_view.sheet.start.visible and "Victory" in guest.team_view.sheet.title.text,"guest has no start action")
		guest.team_action("start")
		for frame in 5: await physics_frame
		check(host.teams.phase == "result" and guest.message == "Host only","host-only denial")
		host.team_view.sheet.start.pressed.emit()
		for frame in 8: await physics_frame
		check(not guest.team_view.open and not host.team_view.open,"both results closed")
		check(guest.team_state.get("phase") == "live" and guest.team_state.timer < host.teams.settings.duration,"guest clock advancing")
		check(host.roster.size() == 2 and guest.team_state.players.size() == 2,"two pilots retained")
	# Both contact directions traverse the same real host and guest snapshot path.
	host.pilot.hp = 0
	for frame in 8: await physics_frame
	host.team_action("settings",{"mode":"ctf","contact":false})
	for team in 2:
		var runner := 1+team
		var thief := 3-runner
		for final_death in [false,true]:
			host.team_action("start")
			for frame in 6: await physics_frame
			check(guest.team_state.phase == "live" and guest.team_state.wins == [0,0],"fresh flags")
			host.teams.carriers[1-team] = runner
			host.teams.timer = 30
			host.roster[runner].position = host.teams.BASES[team]+Vector3.LEFT
			host.roster[thief].position = host.teams.BASES[team]+Vector3.RIGHT
			for frame in 8: await physics_frame
			for game in [host,guest]:
				check(game.team_state.wins == [0,0] and game.team_state.carriers == [2,1],"contested pickup denies score")
			host.roster[thief].position = host.teams.BASES[1-team]
			host.teams.timer = 1
			if final_death: host.roster[thief].hp = 0
			for frame in 8: await physics_frame
			var score := [0,0]
			if final_death: score[team] = 1
			for game in [host,guest]:
				var state: Dictionary = game.team_state
				check(state.phase == "result" and state.final_score == score and state.wins == score,"timeout score")
				check(state.carriers == ([0,0] if final_death else [2,1]),"final possession")
				check(state.winning_team == (team if final_death else -1),"winner mirrors contact")
				check(state.players[runner].captures == int(final_death),"runner credit")
	guest.show_menu(true)
	guest.settings.open()
	guest.settings.select_page("Comfort")
	host.multiplayer.multiplayer_peer.peer_disconnected.emit(2)
	guest.multiplayer.server_disconnected.emit()
	for frame in 3: await physics_frame
	check(host.roster.size() == 1 and host.team_state.phase == "result","guest departure retains host result")
	check(not guest.connected and guest.panel.visible and not guest.settings.visible and not guest.settings.editing,"host loss dismisses nested preferences")
	host.offline("")
	print("PEER REMATCH COMPLETE %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
