extends "res://tests/peer_rematch.gd"

var delayed := []
var movement := 0
var drops := 0
var stalls := 0

func impair(outgoing: Array, packet: Array) -> bool:
	movement += 1
	if movement % 31 == 12:
		drops += 1
		return false
	if movement % 31 == 19:
		stalls += 1
		delayed = packet
		return false
	if delayed:
		outgoing.append(delayed)
		delayed = []
	return true

func trigger(pressed: bool):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _initialize():
	create_timer(40.).timeout.connect(func(): quit(1))
	await physics_frame
	var host = session()
	var guest = session()
	var to_host := []
	var to_guest := []
	var uplink := MemoryPeer.new(2,to_guest,to_host)
	host.multiplayer.multiplayer_peer = MemoryPeer.new(1,to_host,to_guest)
	guest.multiplayer.multiplayer_peer = uplink
	host.begin_host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"sandbox","map":0})
	guest.solo = false
	host.multiplayer.multiplayer_peer.peer_connected.emit(2)
	uplink.peer_connected.emit(1)
	for i in 12: await physics_frame
	if not guest.in_lobby:
		printerr("Guest registration failed")
		quit(1)
		return
	guest.team_action("team",{"team":1})
	for i in 6: await physics_frame
	host.team_action("launch_room")
	for i in 10: await physics_frame
	# Both games share Input. The host remains online with its own controls paused.
	host.show_menu(true)
	guest.team_action("class",{"role":"Operator"})
	for i in 6: await physics_frame
	guest.team_view.select_slot(2)
	for i in 24: await physics_frame
	var p: Dictionary = host.teams.players[2]
	check(guest.team_state.me.weapon == "Minigun" and p.slot == 1,"replicated weapon")
	for impaired in [false,true]:
		if impaired: uplink.movement_filter = impair
		var seq: int = p.shot_seq
		var hits := []
		trigger(true)
		check(guest.team_view.fire_held and not host.team_view.fire_held,"only guest presses fire")
		for tick in 276:
			await physics_frame
			if seq != p.shot_seq:
				hits.append(tick)
				seq = p.shot_seq
		trigger(false)
		# The movement stream queues three ticks. Count rounds already in
		# flight until release reaches the host, then check the silent tail.
		for tick in 8:
			await physics_frame
			if seq != p.shot_seq:
				check(tick < 5,"guest release reached host")
				hits.append(276+tick)
				seq = p.shot_seq
		var first := int(hits.front()) if hits else 0
		var spin: int = host.teams.combat.SPIN_START-1
		check(first >= spin and first <= spin+5,"wind-up and press delivery delay")
		check(absi(hits.size()-77) <= 2,"guest minigun count")
		check(p.ammo[1] == 120-hits.size(),"ammo tracks guest shots")
		guest.team_action("reload")
		for tick in 135: await physics_frame
		check(seq == p.shot_seq and p.ammo[1] == 120 and guest.team_state.me.ammo == 120,"released through reload")
		print("CADENCE impaired=",impaired," shots=",hits.size()," first=",first," ticks=",hits.slice(0,7)," drops=",drops," delays=",stalls)
	check(drops > 0 and stalls > 0,"movement loss and delayed frames exercised")
	guest.offline("")
	host.offline("")
	print("PEER CADENCE COMPLETE failures=",failures)
	quit(1 if failures else 0)
