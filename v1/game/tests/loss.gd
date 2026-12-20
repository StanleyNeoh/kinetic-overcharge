extends SceneTree

const Pilot = preload("res://pilot.gd")
const Stream = preload("res://movement_stream.gd")
var failures := 0

func check(ok: bool, message: String):
	if not ok:
		printerr("FAIL ", message)
		failures += 1

func _initialize():
	await physics_frame
	var session = preload("res://main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	await physics_frame
	var body: Pilot = session.pilot
	var host = Stream.new()
	body.position.y = 50
	var pulse := [[0.0, 0.0, Vector2.RIGHT, Pilot.BOOST | Pilot.INVERT]]
	host.receive(1, pulse)
	host.receive(1, pulse)
	for i in host.delay + 1 + Stream.HOLD_TICKS:
		host.advance(body)
	var speed := body.velocity
	for i in 20:
		host.advance(body)
	check(body.velocity.y < speed.y - 5 and body.hp == 90, "gravity continues and duplicate or held input never charges twice")
	var expected := Pilot.AIR_STRAFE_ACCEL * Pilot.DT * (Stream.HOLD_TICKS + 1)
	check(is_equal_approx(speed.x, expected) and is_equal_approx(body.velocity.x, speed.x), "stale strafe expires")
	check(body.forward_blast, "duplicate invert and held input never replay edges")
	host = Stream.new()
	body.reset()
	body.forward_blast = false
	host.receive(500000, pulse)
	host.receive(1, [[0.0,0.0,Vector2.RIGHT * 4,Pilot.INVERT]])
	for i in 10: host.advance(body)
	check(not body.forward_blast and body.velocity.x == 0, "reject amplified input")
	check(host.tick == 0, "implausible sequence cannot start stream")
	host.receive(1, [[0.0,0.0,Vector2.ZERO,0]])
	for i in 4: host.advance(body)
	for i in 60:
		host.receive(26+i, [[0.0,0.0,Vector2.RIGHT,0]])
		host.advance(body)
	check(body.velocity.x > 1, "resume after host hitch with guest 25 ticks ahead")
	var guest := Pilot.new()
	session.add_child(guest)
	# Losing the first packet still delivers both presses via command history.
	var client := Stream.new()
	host = Stream.new()
	body.reset()
	body.position.y = 50
	guest.restore(body.snapshot())
	client.predict(guest, pulse[0])
	var batch := client.predict(guest, pulse[0])
	host.receive(2, batch)
	host.receive(2, batch)
	for i in 4: host.advance(body)
	client.reconcile(guest, host.tick, body.snapshot())
	check(body.hp == 90 and guest.hp == 80, "replay only the unacknowledged second boost")
	host.advance(body)
	client.reconcile(guest, host.tick, body.snapshot())
	check(body.hp == 80 and guest.hp == 80, "both boosts charged once after reconciliation")
	check(body.impulse_spread_ticks == Pilot.AIM_RECOVERY_TICKS and guest.impulse_spread_ticks == body.impulse_spread_ticks,"boost spread reconciles")
	var clean := trial(body, guest, false)
	var impaired := trial(body, guest, true)
	check(clean.is_equal_approx(impaired), "same landing position")
	body.position.y = -40
	host.advance(body)
	for i in 190: host.advance(body)
	check(body.deaths == 1, "one death through outage")
	print("LOSS failures=", failures)
	quit(int(failures > 0))

# Each direction loses one packet per fifty, including the first boost.
# Three ticks each way on average, varying by one tick.
func trial(body: Pilot, guest: Pilot, impaired: bool) -> Vector3:
	var host = Stream.new()
	var client = Stream.new()
	body.reset()
	guest.reset()
	var commands := []
	var snapshots := []
	var boosts := 0
	var toggles := 0
	var fell := false
	for i in 400:
		var flags := Pilot.BOOST if i == 10 else (Pilot.WING if i >= 30 and i < 60 else 0)
		# Keep the higher jump on the flat runway, clear of the downhill ramp.
		var batch = client.predict(guest, [0.0,1.56,Vector2.ZERO,flags])
		if not impaired or i % 50 != 10:
			commands.append([i + ([2,3,4,3][i%4] if impaired else 0),i+1,batch])
		while commands and commands[0][0] <= i:
			var packet: Array = commands.pop_front()
			host.receive(packet[1], packet[2])
		var before := body.hp
		var wings := body.deployed
		host.advance(body)
		if body.hp == before - Pilot.BOOST_COST: boosts += 1
		if body.deployed != wings: toggles += 1
		if body.velocity.y < -3: fell = true
		if i % 2 == 0 and (not impaired or i % 100 != 30):
			snapshots.append([i + (2 + (i%4) if impaired else 0),host.tick,body.snapshot()])
		while snapshots and snapshots[0][0] <= i:
			var state: Array = snapshots.pop_front()
			client.reconcile(guest,state[1],state[2])
	print("impaired=",impaired," corrections=",client.corrections," hp=",body.hp," velocity=",body.velocity," position=",body.position)
	check(boosts == 1 and toggles == 2 and fell and body.ground, "one boost, glide, fall and landing")
	check(body.deaths == 0 and guest.deaths == 0, "no extra deaths")
	check(guest.hp == body.hp and body.hp == 100 and guest.velocity.is_equal_approx(body.velocity) and body.velocity.is_zero_approx(), "recovered health and velocity")
	check(guest.position.is_equal_approx(body.position), "guest recovers position")
	return body.position
