extends SceneTree

const Pilot = preload("res://pilot.gd")
const Stream = preload("res://movement_stream.gd")
const Combat = preload("res://team_combat.gd")
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ",title)
		failures += 1

func _initialize():
	await physics_frame
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(400,1,1000)
	floor_body.position.y = -.5
	floor_body.add_child(shape)
	root.add_child(floor_body)
	await physics_frame
	check(recovery(),"recovery checks completed")
	check(presentation(),"presentation checks completed")
	check(first_input(),"first input checks completed")
	check(guest_grapple(),"guest grapple checks completed")
	for scenario in ["local","fixed","jitter","burst","guest_pause","host_pause"]:
		check(run_route(scenario),scenario+" completed")
	check(guest_auto_fire(),"guest automatic attack checks completed")
	floor_body.free()
	print("MOVEMENT LATENCY failures=",failures)
	quit(int(failures > 0))

func guest_auto_fire() -> bool:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var guest := runner()
	guest.tool_id = 2
	var host := Stream.new()
	game.roster[2] = guest
	game.inbox[2] = host
	game.teams.action(1,"sandbox",{})
	game.teams.join(2,guest,"")
	game.teams.action(2,"class",{"role":"Operator"})
	game.teams.action(2,"slot_2",{})
	var idle := [0.,0.,Vector2.ZERO,0]
	var fire := [0.,0.,Vector2.ZERO,Pilot.AUTO_FIRE]
	for i in 15: game.step_roster(idle)
	var p: Dictionary = game.teams.players[2]
	game.handle_action(2,"fire",{"press_tick":1},Vector2.ZERO)
	# Deliver the initial press, then every other packet with its input history.
	var steady := true
	var first := 0
	for t in range(1,Combat.SPIN_MAX+1):
		if t % 2: host.receive(t,[fire] if t == 1 else [fire,fire])
		game.step_roster(idle)
		var me: Dictionary = game.teams.state_for(2).me
		if not is_equal_approx(me.charge,float(t)/Combat.SPIN_MAX): steady = false
		if not first and p.shot_seq: first = t
		if t == 60: check(me.capacity-me.ammo == 7,"paired inputs sustain seven rounds in one second")
	check(steady,"guest spin rises steadily to full speed")
	check(first == Combat.SPIN_START,"guest fires on the first eligible tick")
	var shots: int = p.shot_seq
	host.receive(host.tick+2,[fire,idle])
	for i in ceili(Combat.SPIN_MAX/3.): game.step_roster(idle)
	check(p.shot_seq == shots and not p.charging,"queued release stops the guest minigun")
	# Lose the connection one tick before the first shot, with no buffered inputs.
	for i in Combat.SPIN_START-1:
		host.receive(host.tick+1,[fire])
		game.step_roster(idle)
	for i in Stream.HOLD_TICKS: game.step_roster(idle)
	check(p.charging >= Combat.SPIN_START and p.shot_seq == shots,"motor alone cannot fire in silence")
	for i in Combat.SPIN_MAX: game.step_roster(idle)
	check(not p.charging and p.shot_seq == shots,"silence expires the held trigger")
	game.teams.action(2,"class",{"role":"Rogue","katana":"Twin Fang","revolver":"Frontier"})
	var before: int = p.burst_seq
	game.handle_action(2,"fire",{"press_tick":host.tick+1},Vector2.ZERO)
	for i in 60:
		host.receive(host.tick+1,[fire])
		game.step_roster(idle)
	check(p.burst_seq == before+6 and p.cut == 0,"guest holds Twin Fang for six alternating strikes in one second")
	host.receive(host.tick+1,[idle])
	game.step_roster(idle)
	check(not p.swing and p.burst_seq == before+6,"release on the next ready tick stops guest melee")
	check(guest_fan(game,host,p),"guest fan timing checks completed")
	guest.free()
	game.free()
	return true

func guest_fan(game, host: Stream, p: Dictionary) -> bool:
	var idle := [0.,0.,Vector2.ZERO,0]
	p.body.position = Vector3(100,.901,200)
	p.body.velocity = Vector3.ZERO
	game.teams.action(2,"slot_2",{})
	for i in 15:
		host.receive(host.tick+1,[idle])
		game.step_roster(idle)
	game.handle_action(2,"charge",{},Vector2.ZERO)
	game.handle_action(2,"ability",{},Vector2.ZERO)
	for i in 50:
		host.receive(host.tick+1,[idle])
		game.step_roster(idle)
	var coin: Dictionary = game.teams.combat._owned(p,"Disc")
	if not coin: return false
	var eye: Vector3 = p.body.position+p.body.eye_offset
	game.handle_action(2,"release_charge",{},Vector2(0.,asin(eye.direction_to(coin.position).y)))
	for i in Combat.FAN_INTERVAL:
		host.receive(host.tick+1,[idle])
		game.step_roster(idle)
	check(p.refund_seq == 1 and p.salvo == 5,"guest opens a six-round fan on the coin")
	# A host stall delivers four inputs before the next shot. The last view
	# follows a coin three ticks further down the arc than the one being shot.
	var future: Vector3 = coin.position+Combat.disc_travel(coin.velocity,3)
	var on_time := [0.,asin(eye.direction_to(coin.position).y),Vector2.ZERO,0]
	var later := [0.,asin(eye.direction_to(future).y),Vector2.ZERO,0]
	host.receive(host.tick+4,[on_time,later,later,later])
	game.teams.aim(2,0.,later[1])
	var look: Vector3 = p.look
	game.step_roster(idle)
	check(p.refund_seq == 2 and p.ammo[1] == 6,"fan uses the view from the scheduled shot tick")
	check(p.look == look,"the guest keeps their latest facing")
	for i in Combat.FAN_INTERVAL-1:
		host.receive(host.tick+1,[idle])
		game.step_roster(idle)
	# Reacquiring the coin after the shot must not turn a miss into a refund.
	var refunds: int = p.refund_seq
	var ammo: int = p.ammo[1]
	on_time[1] = asin(eye.direction_to(coin.position).y)
	host.receive(host.tick+4,[idle,on_time,on_time,on_time])
	game.teams.aim(2,0.,on_time[1])
	game.step_roster(idle)
	check(p.refund_seq == refunds and p.ammo[1] == ammo-1,"a late correction cannot rescue a missed round")
	return true

func runner() -> Pilot:
	var pilot := Pilot.new()
	pilot.spawn = Vector3(100,.901,200)
	pilot.channels = []
	pilot.online = true
	root.add_child(pilot)
	for i in 8: pilot.step([0.,0.,Vector2.ZERO,0])
	return pilot

func guest_grapple() -> bool:
	var body := runner()
	var guest := runner()
	body.position.y = 24.
	body.ground = false
	guest.restore(body.snapshot())
	var host := Stream.new()
	var client := Stream.new()
	var held := Pilot.WING | Pilot.JUMP | Pilot.UTILITY | Pilot.REEL
	for i in 8:
		var flags := held | (Pilot.USE_TOOL if i == 0 else 0)
		var batch := client.predict(guest,[0.,-.8,Vector2.ZERO,flags])
		host.receive(client.tick,batch)
		host.advance(body)
	check(body.deployed and body.tethered and body.reel_speed > 0.,"host reels a gliding guest toward the floor")
	# A correction for the attached frame must replay the more recent release.
	client.predict(guest,[0.,-.8,Vector2.ZERO,held | Pilot.RELEASE_TOOL])
	client.reconcile(guest,host.tick,host.snapshot(body))
	check(guest.deployed and guest.tool_equipped and not guest.tethered,"replay detaches without interrupting the glide")
	body.free()
	guest.free()
	return true

func first_input() -> bool:
	# Vary both the delivery slot and the phase of the 30 Hz snapshot clock.
	var body := runner()
	var guest := runner()
	var initial := body.snapshot()
	var cases := 0
	for phase in 2:
		for arrival in 13:
			for downlink in 13:
				body.restore(initial)
				guest.restore(initial)
				var host := Stream.new(1024)
				var client := Stream.new(1024)
				var batch := client.predict(guest,[0.,0.,Vector2.UP,0])
				var packets := []
				var earliest := arrival + (arrival+phase)%2 + downlink
				for time in earliest+1:
					if time == arrival: host.receive(client.tick,batch)
					host.advance(body)
					if time == arrival: check(body.velocity.z < 0.,"move on arrival")
					if (time+phase)%2 == 0:
						packets.append([time+downlink,host.tick,host.snapshot(body)])
					if packets and packets[0][0] == time:
						var packet: Array = packets.pop_front()
						client.receive_snapshot(packet[1],packet[2])
						client.apply_snapshot(guest)
					check(client.pending.is_empty() == (time == earliest),"first eligible acknowledgment")
				cases += 1
	print("FIRST INPUT cases=",cases)
	body.free()
	guest.free()
	return true

func recovery() -> bool:
	var body := runner()
	var host := Stream.new(4096)
	var forward := [0.,0.,Vector2.UP,0]
	var pulse := [0.,0.,Vector2.UP,Pilot.BOOST]
	host.receive(4095,[pulse])
	host.receive(500000,[pulse])
	host.receive(4097,[[NAN,0.,Vector2.UP,0]])
	host.receive(4098,[[0.,0.,Vector2.UP*2.,0]])
	check(host.queued.is_empty(),"reject old rounds, future ticks and invalid commands")
	# Simulate three seconds of wall time with no host physics callbacks.
	host.origin_ms -= 3000
	for i in range(1,181):
		host.receive(4096+i,[forward])
		check(host.queued.size() <= Stream.WINDOW,"bounded host queue")
	host.advance(body)
	check(host.tick == 4276 and body.velocity.z < 0.,"resume immediately at latest valid input")
	check(body.spawn.distance_to(body.position) < .1,"one movement step despite backlog")
	host.receive(4278,[pulse,pulse])
	host.receive(4278,[pulse,pulse])
	for i in 2:
		host.advance(body)
		check(body.boosted,"preserve consecutive presses")
	for i in Stream.HOLD_TICKS+1:
		host.advance(body)
		check(not body.boosted and host.tick == 4278,"silence cannot replay or acknowledge")
	check(host.held[2] == Vector2.ZERO,"stale movement expires")
	var automatic := [0.,0.,Vector2.ZERO,Pilot.AUTO_FIRE]
	host.receive(4280,[automatic,forward])
	check(not host.combat_flags() & Pilot.AUTO_FIRE,"honor queued release")
	host.advance(body)
	host.receive(4281,[automatic])
	check(host.combat_flags() & Pilot.AUTO_FIRE,"fresh fire")
	host.advance(body)
	check(not host.combat_flags() & Pilot.AUTO_FIRE,"no automatic fire in silence")
	body.free()
	return true

func presentation() -> bool:
	var client := Stream.new()
	var body := runner()
	var previous := body.position
	var obsolete := body.snapshot()
	body.position.x += 1.
	var latest := body.snapshot()
	body.position = previous
	client.receive_snapshot(0,obsolete)
	client.receive_snapshot(1,latest)
	client.receive_snapshot(0,obsolete)
	client.apply_snapshot(body)
	check(body.position == previous+Vector3.RIGHT and client.corrections == 1,"apply only latest snapshot")
	check(body.position+client.view_offset == previous,"camera continuity")
	for i in 30: client.predict(body,[0.,0.,Vector2.ZERO,0])
	check(client.view_offset == Vector3.ZERO,"view converges")
	body.deaths += 1
	client.reconcile(body,client.tick,obsolete)
	check(client.view_offset == Vector3.ZERO,"no easing across lives")
	body.position.x += 10.
	client.reconcile(body,client.tick,obsolete)
	check(body.position == previous and client.view_offset == Vector3.ZERO,"immediate teleport")
	body.free()
	return true

# 60 Hz. Both directions deliver in order. A delayed packet holds the
# following ones until they can arrive together. Compare body and camera.
func run_route(scenario: String) -> bool:
	var host := Stream.new()
	var client := Stream.new()
	var authority := runner()
	var guest := runner()
	var upstream := []
	var downstream := []
	var first_move := -1
	var first_ack := -1
	var ahead := 0
	var peak := 0.
	var view_jump := 0.
	var last_view := guest.position
	var backward := 0.
	var boosts := 0
	var delay := 0 if scenario == "local" else 2
	var largest_backlog := 0
	for time in 360:
		var pause := time >= 80 and time < 86
		var guest_live := not (scenario == "guest_pause" and pause)
		if guest_live:
			var n := client.tick
			var flags := Pilot.SPRINT
			if n in [81,201]: flags |= Pilot.BOOST
			var batch := client.predict(guest,[0.,0.,Vector2.UP if n < 300 else Vector2.ZERO,flags])
			var lag := delay
			if scenario == "jitter": lag += [0,1,0,2,0,0][time%6]
			if scenario == "burst" and time in [80,200]: lag += 5
			if scenario != "jitter" or time % 40 != 1:
				upstream.append([time+lag,client.tick,batch])
		if not (scenario == "host_pause" and pause):
			while upstream and upstream[0][0] <= time:
				var packet: Array = upstream.pop_front()
				host.receive(packet[1],packet[2])
			host.advance(authority)
			if authority.boosted: boosts += 1
			if first_move < 0 and authority.velocity.z < 0: first_move = time
			ahead = maxi(ahead,host.tick-client.tick)
			if time >= 100: largest_backlog = maxi(largest_backlog,client.tick-host.tick-delay)
			if time % 2 == 0:
				var lag := delay
				if scenario == "burst" and time in [120,240]: lag += 8
				downstream.append([time+lag,host.tick,host.snapshot(authority)])
		if guest_live:
			var before := guest.position
			var eye := guest.position+client.view_offset
			while downstream and downstream[0][0] <= time:
				var packet: Array = downstream.pop_front()
				if first_ack < 0 and packet[1] > 0: first_ack = time
				client.receive_snapshot(packet[1],packet[2])
			client.apply_snapshot(guest)
			peak = maxf(peak,before.distance_to(guest.position))
			var view := guest.position+client.view_offset
			view_jump = maxf(view_jump,eye.distance_to(view))
			backward = maxf(backward,view.z-last_view.z)
			last_view = view
	print("ROUTE ",scenario," first_move=",first_move," first_ack=",first_ack,
		" ahead=",ahead," backlog=",largest_backlog," boosts=",boosts,
		" corrections=",client.corrections," peak_m=",snappedf(peak,.0001),
		" view_jump_m=",snappedf(view_jump,.0001)," backward_m=",snappedf(backward,.0001))
	check(first_move == delay,scenario+" processes the first input on arrival")
	check(first_ack == 2*delay,scenario+" returns the first scheduled acknowledgment")
	check(ahead == 0,scenario+" never acknowledges unsent input")
	check(boosts == 2,scenario+" delivers each boost once")
	check(view_jump < .001,scenario+" no instantaneous view jump")
	check(backward < .001,scenario+" no backward camera movement")
	if scenario in ["local","fixed","host_pause"]:
		check(largest_backlog == 0,scenario+" no sustained input queue")
	if scenario in ["local","fixed"]:
		check(client.corrections == 0,scenario+" exact prediction")
	check(guest.position.is_equal_approx(authority.position),scenario+" converges after stopping")
	guest.free()
	authority.free()
	return true
