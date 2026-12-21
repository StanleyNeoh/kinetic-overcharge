extends SceneTree

# Two local game processes. Time the same connection with an immediate
# unreliable echo and with ordinary guest commands and host snapshots.
const PROBE := 0x494e4b50
const SAMPLES := 300
var sent := {}
var echo_us := []
var confirm_us := []
var game
var host := false
var lobby := "--lobby" in OS.get_cmdline_user_args()
var stall := "--stall" in OS.get_cmdline_user_args()

class Observer extends Node:
	func _physics_process(_dt):
		get_tree().sample_command()

	func _process(_dt):
		get_tree().sample_confirmations()

func _initialize():
	await physics_frame
	host = "--host" in OS.get_cmdline_user_args()
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	if lobby and host:
		game.team_action("lobby")
		game.team_action("select_room",{"mode":"deathmatch","map":0})
	game.multiplayer.peer_packet.connect(probe)
	if not host: root.add_child(Observer.new())
	var joined := false
	var chosen := false
	var furthest := 0.
	var deadline := Time.get_ticks_msec()+25000
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if host:
			if game.inbox:
				joined = true
				if game.in_lobby and game.roster.size() == 2:
					game.team_action("launch_room")
					if stall:
						await process_frame
						OS.delay_msec(2900)
				var id = game.inbox.keys()[0]
				if not game.in_lobby and game.roster.has(id):
					var body = game.roster[id]
					furthest = maxf(furthest,body.position.distance_to(body.spawn))
			elif joined:
				print("LINK TEST host saw guest travel_m=",furthest)
				quit(0 if furthest > 2 else 1)
				return
			continue
		if not game.connected: continue
		if game.in_lobby and not chosen:
			game.team_action("team",{"team":1})
			chosen = true
		if game.prediction.tick-game.round_tick >= (490 if stall else 90+SAMPLES):
			report("echo",echo_us)
			report("confirm",confirm_us)
			var distance: float = game.pilot.position.distance_to(game.pilot.spawn)
			print("LINK TEST corrections=",game.prediction.corrections," distance_m=",distance)
			var recovered := confirm_us.size() > SAMPLES/2 if stall else (confirm_us.size() == SAMPLES and echo_us.size() >= SAMPLES*.95)
			quit(0 if distance > 2 and recovered else 1)
			return
	printerr("FAIL link test timed out")
	quit(1)

func sample_command():
	if not game.connected or game.in_lobby: return
	var tick: int = game.prediction.tick-game.round_tick
	if tick == 35: Input.action_press("forward")
	if tick == (335 if stall else 200): Input.action_release("forward")
	if tick <= 60 or tick > 60+SAMPLES: return
	var now := Time.get_ticks_usec()
	sent[game.prediction.tick] = now
	var packet := PackedByteArray()
	packet.resize(12)
	packet.encode_u32(0,PROBE)
	packet.encode_u64(4,now)
	game.multiplayer.send_bytes(packet,1,MultiplayerPeer.TRANSFER_MODE_UNRELIABLE)

func sample_confirmations():
	var now := Time.get_ticks_usec()
	for key in sent.keys():
		if game.prediction.tick-key >= 120:
			sent.erase(key) # An expired prediction is not a confirmation.
		elif not game.prediction.pending.has(key):
			confirm_us.append(now-sent[key])
			sent.erase(key)

func probe(sender: int, packet: PackedByteArray):
	if packet.size() != 12 or packet.decode_u32(0) != PROBE: return
	if host and game.inbox.has(sender):
		game.multiplayer.send_bytes(packet,sender,MultiplayerPeer.TRANSFER_MODE_UNRELIABLE)
	elif not host and sender == 1:
		echo_us.append(Time.get_ticks_usec()-packet.decode_u64(4))

func report(metric: String, samples: Array):
	if samples.is_empty(): return
	samples.sort()
	print("SAMPLE ",metric," n=",samples.size()," min_us=",samples[0],
		" median_us=",samples[ceili(.5*samples.size())-1],
		" p95_us=",samples[ceili(.95*samples.size())-1],
		" p99_us=",samples[ceili(.99*samples.size())-1]," max_us=",samples.back())
