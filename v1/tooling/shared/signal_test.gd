extends SceneTree

# Real local WebSocket clients. Pump all sockets while waiting for each reply.
var sockets: Array[WebSocketPeer] = []
var deadline := Time.get_ticks_msec() + 15000

func poll():
    for socket in sockets:
        if socket.get_ready_state() != WebSocketPeer.STATE_CLOSED: socket.poll()
    OS.delay_msec(3)

func connect_client(message) -> WebSocketPeer:
    var client := WebSocketPeer.new()
    sockets.append(client)
    var result := client.connect_to_url("ws://127.0.0.1:%s/" % OS.get_cmdline_user_args()[0])
    assert(result == OK)
    while client.get_ready_state() == WebSocketPeer.STATE_CONNECTING and Time.get_ticks_msec() < deadline: poll()
    send(client,message)
    return client

func send(client: WebSocketPeer, message):
    var result := client.send_text(message if message is String else JSON.stringify(message))
    assert(result == OK)

func receive(client: WebSocketPeer, kind: String) -> Dictionary:
    while not client.get_available_packet_count() and Time.get_ticks_msec() < deadline:
        if client.get_ready_state() == WebSocketPeer.STATE_CLOSED: break
        poll()
    assert(client.get_available_packet_count(), "Missing " + kind)
    var data = JSON.parse_string(client.get_packet().get_string_from_utf8())
    assert(data.type == kind)
    return data

func rejected(client: WebSocketPeer):
    # WebSocketPeer can discard queued frames when it processes a close.
    while client.get_ready_state() != WebSocketPeer.STATE_CLOSED and Time.get_ticks_msec() < deadline:
        if client.get_available_packet_count():
            var error := receive(client,"error")
            assert(error.get("message","") != "")
        poll()
    assert(client.get_ready_state() == WebSocketPeer.STATE_CLOSED and client.get_close_code() == 1008)

func _initialize():
    quit(1)
    var host := connect_client({"type":"host","code":"ABC123"})
    receive(host,"ready")
    var join := {"type":"join","code":"ABC123"}
    var guest := connect_client(join)
    receive(guest,"paired")
    receive(host,"paired")
    send(host,{"type":"offer","sdp":"private-offer"})
    assert(receive(guest,"offer").sdp == "private-offer")
    send(guest,{"type":"answer","sdp":"private-answer"})
    assert(receive(host,"answer").sdp == "private-answer")
    send(guest,{"type":"ice","media":"0","index":0,"candidate":"private-ice"})
    assert(receive(host,"ice").candidate == "private-ice")
    for invalid in [join,{"type":"join","code":"ABSENT"},"broken"]:
        rejected(connect_client(invalid))
    for code in ["ABC123","ABC12","abc123","ABC1234567890",123456]:
        rejected(connect_client({"type":"host","code":code}))
    for bad in [{"type":"offer","sdp":"wrong-direction"},{"type":"ice","media":"0","index":1.5,"candidate":"invalid"},null]:
        if bad:
            send(guest,bad)
            rejected(guest)
        else: guest.close()
        receive(host,"left")
        guest = connect_client(join)
        receive(guest,"paired")
        receive(host,"paired")
    host.close()
    while guest.get_ready_state() != WebSocketPeer.STATE_CLOSED and Time.get_ticks_msec() < deadline:
        if guest.get_available_packet_count(): receive(guest,"left")
        poll()
    assert(guest.get_ready_state() == WebSocketPeer.STATE_CLOSED and guest.get_close_code() == 1000)
    receive(connect_client({"type":"host","code":"ABC123"}),"ready")
    var owner := connect_client({"type":"host","code":"SECOND","capacity":8})
    receive(owner,"ready")
    var ids := {}
    for i in 8:
        var peer := connect_client({"type":"join","code":"SECOND"})
        var id = receive(peer,"paired").id
        assert(id and not ids.has(id) and receive(owner,"paired").id == id)
        ids[id] = peer
    rejected(connect_client({"type":"join","code":"SECOND"}))
    for id in ids:
        var offer := "private-" + str(id)
        send(owner,{"type":"offer","sdp":offer,"id":id})
        assert(receive(ids[id],"offer").sdp == offer)
        send(ids[id],{"type":"answer","id":1,"sdp":"private-answer"})
        assert(receive(owner,"answer").id == id)
    for socket in sockets: socket.close()
    print("RTC_SIGNAL_TEST_PASS")
    quit(0)
