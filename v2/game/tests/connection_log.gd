extends SceneTree

# Accept the public join request locally but never forward it to a host.
# Use -- --full-timeout to wait for the real deadline.
class Capture extends Logger:
	var output := ""

	func _log_message(message: String, _error: bool):
		output += message + "\n"

var capture := Capture.new()
var failed := 0
var server := TCPServer.new()
var socket := WebSocketPeer.new()
var game

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failed += 1

func _initialize():
	await process_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.go_home()
	game.hangar.select_mode("join")
	game.hangar.code.text = "PRIVATE8"
	OS.add_logger(capture)
	check(await timeout_in_hangar(),"hangar timeout completed")
	check(await retry(),"retry completed")
	check(await signaling_rejection(),"signaling rejection completed")
	OS.remove_logger(capture)
	for secret in ["PRIVATE8","127.0.0.1","token=","ko-v2-guest-","PRIVATE_CREDENTIAL","candidate:"]:
		check(not capture.output.contains(secret),"private connection data in log")
	socket.close()
	server.stop()
	game.queue_free()
	await process_frame
	print("CONNECTION LOG COMPLETE ",failed," failed")
	quit(int(failed > 0))

func timeout_in_hangar() -> bool:
	if server.listen(0,"127.0.0.1") != OK: return false
	OS.set_environment("KO_PEER_SERVER","ws://127.0.0.1:%d" % server.get_local_port())
	OS.set_environment("KO_ICE_SERVERS","[]")
	await game.hangar.deploy()
	var limit := Time.get_ticks_msec() + 5000
	var opened := false
	var joined := false
	while not joined and Time.get_ticks_msec() < limit:
		await process_frame
		if server.is_connection_available():
			if socket.accept_stream(server.take_connection()) != OK: return false
		socket.poll()
		if socket.get_ready_state() != WebSocketPeer.STATE_OPEN: continue
		if not opened:
			socket.send_text('{"type":"OPEN"}')
			opened = true
		while socket.get_available_packet_count():
			var packet = JSON.parse_string(socket.get_packet().get_string_from_utf8())
			if packet.type == "OFFER": joined = true
	if not joined or not game.rtc: return false
	if not "--full-timeout" in OS.get_cmdline_user_args(): game.rtc.deadline = 1
	limit = maxi(game.rtc.deadline,Time.get_ticks_msec()) + 2000
	while game.rtc and Time.get_ticks_msec() < limit:
		await process_frame
		socket.poll()
	var reason := "Connection timed out. Check the room code and network."
	check(not game.rtc and game.hangar.summary.text == reason,"hangar shows timeout after cleanup")
	check("attempt=1 role=guest transport=public_webrtc elapsed_ms=" in capture.output,"guest attempt and timing")
	check("event=join_sent" in capture.output,"join reached room service")
	check('stage=host_reply event=failed reason="%s" websocket=open' % reason in capture.output,"timeout stage and reason")
	check("peer_messages=0 verified_messages=0" in capture.output,"no peer response before timeout")
	check(capture.output.count("event=failed") == 1,"one failure per attempt")
	return true

func retry() -> bool:
	OS.set_environment("KO_ICE_SERVERS",'[{"credential":"PRIVATE_CREDENTIAL"}]')
	await game.hangar.deploy()
	check("attempt=2 role=guest" in capture.output,"retry gets a new attempt")
	check('stage=setup event=failed reason="Invalid KO_ICE_SERVERS"' in capture.output,"setup error before signaling")
	check(capture.output.count("event=failed") == 2,"retry failure recorded once")
	return true

func signaling_rejection() -> bool:
	OS.set_environment("KO_ICE_SERVERS","[]")
	game.room_service = "ws://127.0.0.1:%d" % server.get_local_port()
	await game.hangar.deploy()
	if not game.rtc: return false
	# Inject the decoded replies before the next socket poll.
	game.rtc.receive({"type":"paired","id":17})
	game.rtc.count_candidate(1,"local","candidate:1 typ host")
	game.rtc.count_candidate(1,"remote","candidate:2 typ relay")
	var reason := "Cannot join PRIVATE8"
	game.rtc.receive({"type":"error","message":reason})
	await physics_frame
	await process_frame
	check(game.hangar.summary.text == reason,"original rejection displayed in hangar")
	check('event=failed reason="Signaling server rejected request"' in capture.output,"custom rejection redacted")
	check("local_ice=1 local_relay=0 remote_ice=1 remote_relay=1" in capture.output,"candidate totals before teardown")
	check(capture.output.count("event=failed") == 3,"one rejection recorded")
	return true
