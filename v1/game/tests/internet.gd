extends SceneTree

const Room = preload("res://rtc_room.gd")
var host := Room.new()
var guest := Room.new()
var second := Room.new()

func _initialize():
	OS.set_environment("KO_ICE_SERVERS", "[]")
	run.call_deferred()

func run():
	var ok := host.open_manual().is_empty() and await exchange(guest)
	if ok:
		ok = await exchange(second)
		ok = ok and host.channels_open(guest.peer.get_unique_id())
	# Leave the transport alive until the channel resets can reach the host.
	for client in [guest,second]:
		client.close_channels(1)
	for frame in 5:
		await physics_frame
		host.peer.poll()
	host.close()
	guest.close()
	second.close()
	if ok: print("Internet invite loopback passed")
	quit(0 if ok else 1)

func exchange(client: Room) -> bool:
	if host.make_offer(): return false
	var limit := Time.get_ticks_msec() + 10000
	var answered := false
	while Time.get_ticks_msec() < limit:
		host.peer.poll()
		if host.poll(): return false
		if host.exchange_text and not client.manual:
			if not Room.new().open_manual(host.exchange_text.left(-1)): return false
			if client.open_manual(host.exchange_text): return false
		if client.manual:
			client.peer.poll()
			if client.poll(): return false
			if client.exchange_text and not answered:
				if not host.apply_answer(host.exchange_text): return false
				if host.apply_answer(client.exchange_text): return false
				if not host.apply_answer(client.exchange_text): return false
				answered = true
			if client.channels_open(1) and host.channels_open(client.peer.get_unique_id()):
				return client.code == host.code
		await process_frame
	return false
