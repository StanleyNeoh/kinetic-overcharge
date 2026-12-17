# Opt-in network check. Only report candidate types, never addresses or SDP.
extends SceneTree

const Ice := preload("res://public_ice.gd")
var peer := WebRTCPeerConnection.new()
var channel: WebRTCDataChannel
var relay := false

func _initialize() -> void:
	var turn = Ice.servers()[1]
	var index = int(OS.get_cmdline_user_args()[0])
	turn.urls = [turn.urls[index]]
	if peer.initialize({"iceServers":[turn]}) != OK:
		quit(1)
		return
	peer.session_description_created.connect(peer.set_local_description)
	peer.ice_candidate_created.connect(_candidate)
	channel = peer.create_data_channel("probe")
	if channel == null or peer.create_offer() != OK:
		quit(1)

func _candidate(_media: String, _index: int, candidate: String) -> void:
	if " typ srflx" in candidate:
		print("Gathered direct STUN candidate")
	if " typ relay" in candidate:
		relay = true
		print("Gathered TURN relay candidate")

func _process(_delta: float) -> bool:
	peer.poll()
	if relay or Time.get_ticks_msec() > 15000 or peer.get_gathering_state() == WebRTCPeerConnection.GATHERING_STATE_COMPLETE:
		peer.close()
		if not relay:
			push_error("No TURN candidate")
		quit(0 if relay else 1)
	return false
