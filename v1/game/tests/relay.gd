extends SceneTree

# Opt-in test. Use only the private TURN file, with no public fallback.
class RelayRoom extends "res://rtc_room.gd":
	var relays: Array

	func connection_options(_now: int = 0) -> Dictionary:
		return {"iceServers":relays}

	func candidate(media: String, index: int, value: String, id: int):
		if " typ relay" in value: super.candidate(media,index,value,id)

	func apply_remote(id: int, packet: Dictionary) -> String:
		if "a=candidate:" in packet.sdp: return "Unexpected inline ICE"
		return super.apply_remote(id,packet)

var host := RelayRoom.new()
var guest := RelayRoom.new()

func _initialize():
	var ice = preload("res://public_ice.gd")
	if not FileAccess.file_exists(ice.RELAY_FILE):
		print("Missing private TURN configuration")
		quit(1)
		return
	host.relays = ice.relay_config(FileAccess.get_file_as_string(ice.RELAY_FILE))
	guest.relays = host.relays
	if host.relays.is_empty() or host.open_manual() or host.make_offer():
		quit(1)
		return
	run.call_deferred()

func run():
	var ok := await exchange()
	host.close()
	guest.close()
	print("RELAY round trip ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)

func exchange() -> bool:
	var deadline := Time.get_ticks_msec()+45000
	var answered := false
	var sent := false
	while Time.get_ticks_msec() < deadline:
		await process_frame
		host.peer.poll()
		if host.poll(): return false
		if host.exchange_text and not guest.manual:
			if guest.open_manual(host.exchange_text): return false
		if not guest.manual: continue
		guest.peer.poll()
		if guest.poll(): return false
		if guest.exchange_text and not answered:
			if host.apply_answer(guest.exchange_text): return false
			answered = true
		var id := guest.peer.get_unique_id()
		if not host.channels_open(id) or not guest.channels_open(1): continue
		if not sent:
			guest.peer.set_target_peer(1)
			if guest.peer.put_packet("ping".to_utf8_buffer()) != OK: return false
			sent = true
		if host.peer.get_available_packet_count():
			if host.peer.get_packet().get_string_from_utf8() != "ping": return false
			host.peer.set_target_peer(id)
			if host.peer.put_packet("pong".to_utf8_buffer()) != OK: return false
		if guest.peer.get_available_packet_count():
			return guest.peer.get_packet().get_string_from_utf8() == "pong"
	return false
