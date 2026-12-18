extends "res://tests/delayed_kits.gd"

# Run with --fixed-fps 60. The guest's movement stream has its own playout
# delay in addition to SlowPeer's three ticks each way.
var boost_lead := -1

func boost():
	var event := InputEventAction.new()
	event.action = "boost"
	event.pressed = true
	guest._unhandled_input(event)

func _initialize():
	create_timer(160.).timeout.connect(func(): quit(1))
	await physics_frame
	host = session()
	guest = session()
	var to_host := []
	var to_guest := []
	host.multiplayer.multiplayer_peer = SlowPeer.new(1,to_host,to_guest)
	guest.multiplayer.multiplayer_peer = SlowPeer.new(2,to_guest,to_host)
	host.begin_host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"sandbox","map":0})
	guest.solo = false
	host.multiplayer.multiplayer_peer.peer_connected.emit(2)
	guest.multiplayer.multiplayer_peer.peer_connected.emit(1)
	for i in 24: await physics_frame
	guest.team_action("team",{"team":1})
	for i in 14: await physics_frame
	host.team_action("launch_room")
	for i in 20: await physics_frame
	host.teams.settings.contact = false
	host.show_menu(false)
	guest.show_menu(false)
	boost()
	for i in 15:
		await physics_frame
		if host.teams.players[2].body.boosted: boost_lead = i
	print("DUEL boost_lead=",boost_lead)
	check(boost_lead >= 3 and boost_lead < 12,"guest boost via delayed stream")
	for approach in ["still","horizontal","down"]:
		for distance in [2.4,2.6,4.]:
			for defense in ["open","guard","shield","armor"]:
				for blade in [false,true]:
					await duel(approach,distance,defense,blade)
		await duel(approach,2.4,"late",false)
		for blade in [false,true]: await duel(approach,2.4,"evade",blade)
	for initial in [2.4,4.,5.4,6.4,8.4]:
		for blade in [false,true]: await guest_attack(initial,blade)
	guest.offline("")
	host.offline("")
	print("DELAYED DUELS checks=",checks," failures=",failures)
	quit(int(failures>0))

func duel(approach: String, distance: float, defense: String, blade: bool):
	var a: Dictionary = host.teams.players[1]
	var b: Dictionary = host.teams.players[2]
	a.next = "Rogue"
	b.next = "Operator" if defense == "armor" else "Rogue"
	# A respawn retains the previous Operator cooldown. Begin each trial
	# with fresh round resources, then activate armor via the guest RPC.
	host.teams.combat.reset()
	for p in [a,b]:
		host.teams._spawn(p)
		p.body.position = Vector3(0,150,0)
		p.body.velocity = Vector3.ZERO
	b.body.position.z -= 15
	for i in 10: await physics_frame
	host.team_view.select_slot(1 if blade else 3)
	guest.team_view.select_slot(2 if defense == "armor" else 1)
	var axis := Vector3.DOWN if approach == "down" else Vector3.FORWARD
	host.yaw = 0
	host.pitch = -1.56 if approach == "down" else 0.
	guest.yaw = PI
	guest.pitch = -host.pitch
	if defense == "evade":
		guest.yaw = host.yaw
		guest.pitch = host.pitch
	for i in 28: await physics_frame
	if defense == "guard": guest.team_action("guard")
	if defense == "armor": guest.team_action("ability2")
	var offset := {"late":-1,"shield":0,"evade":1}
	for lead in range(12,0,-1):
		if defense in offset and lead == boost_lead+offset[defense]:
			boost()
		# Three actual flight steps before impact. Both pilots fall under
		# the same gravity, preserving the desired relative closing speed.
		if lead == 3:
			var travel := 0. if approach == "still" else 3.
			b.body.position = Vector3(0,150,0)
			b.body.velocity = Vector3.ZERO
			a.body.position = b.body.position-axis*(distance+travel)
			a.body.velocity = axis*travel*20.
		await physics_frame
	var label := "%s %s %.1f %s" % ["blade" if blade else "strike",approach,distance,defense]
	var gap: float = a.body.position.distance_to(b.body.position)
	if defense == "evade":
		check(b.shield > 0 and gap > 2.5 and gap < 4.2,label+" boosted out of strike range")
	else:
		check(absf(gap-distance)<.04,label+" actual reach")
	if defense == "guard": check(b.blocking and b.look.dot(-axis) > .95,label+" facing guard")
	if defense == "armor": check(b.armor > 0 and b.body.armored,label+" active armor")
	if blade: host.team_action("fire")
	else: host.team_view.strike()
	var cue := 0
	var receipt := 0
	var death := 0
	var incoming: int = b.incoming_seq
	var hp := 0.
	for tick in range(1,15):
		await physics_frame
		if tick == 1:
			hp = b.body.hp
			check(a.swing > 0 if blade else a.melee_cd > 0,label+" attack consumed")
			check(b.body.boosted == (defense == "shield"),label+" impact boost timing")
		if not guest.team_state.players[2].alive and not death: death = tick
		if guest.team_state.me.incoming_seq > incoming and not receipt: receipt = tick
		for event in guest.team_state.players[1].get("bursts",[]):
			if event[2] == ("Slash" if blade else "Strike") and not cue: cue = tick
	var lethal := (defense == "armor") if blade else (distance < 2.5 and defense in ["open","late"])
	check(lethal == (not b.alive) and lethal == (death > 0),label+" shared result")
	if lethal: check(cue >= 4 and cue == death,label+" lethal cue timing")
	if blade:
		check(cue >= 4 and receipt == cue,label+" blade damage cue")
		if defense == "guard": check(hp == 100.,label+" timed parry")
		elif defense != "armor": check(is_equal_approx(hp,35. if defense in ["shield","evade"] else 45.),label+" blade damage")
	elif gap > 2.5: check(not cue and not receipt,label+" outside strike reach")
	elif defense == "shield": check(cue >= 4 and is_equal_approx(hp,90.),label+" shield stops strike")
	elif defense == "armor": check(cue >= 4 and is_equal_approx(hp,8.),label+" armor mitigates strike")
	print("DUEL ",label," gap=",gap," hp=",hp," cue=",cue," receipt=",receipt," death=",death)

# Measure positions on the authority at guest command submission and at
# resolution. A moving guest may cross the target while the RPC is in flight.
func guest_attack(initial: float, blade: bool):
	var a: Dictionary = host.teams.players[2]
	var b: Dictionary = host.teams.players[1]
	host.teams.combat.reset()
	for p in [a,b]:
		p.next = "Rogue"
		host.teams._spawn(p)
		p.body.position = Vector3(0,150,0)
		p.body.velocity = Vector3.ZERO
	b.body.position.z -= initial
	for i in 10: await physics_frame
	guest.yaw = 0.
	guest.pitch = 0.
	guest.team_view.select_slot(1 if blade else 3)
	for i in 40: await physics_frame
	var label := "guest %s from %.1f" % ["blade" if blade else "strike",initial]
	check(a.body.tool_equipped != blade and (not blade or a.slot == 0),label+" ready")
	var entry: float = a.body.position.z-b.body.position.z
	check(absf(entry-initial) < .04,label+" initial gap")
	a.body.velocity = b.body.velocity+Vector3.FORWARD*60.
	if blade: guest.team_action("fire")
	else: guest.team_view.strike()
	var at := 0
	var gap := 0.
	for tick in range(1,15):
		await physics_frame
		if not at and (a.swing if blade else a.melee_cd):
			at = tick
			gap = a.start.z-b.start.z
	check(at >= 4 and at <= 6,label+" delayed action")
	check(absf(entry-gap-(at-1))<.04,label+" approach through flight")
	var hits := gap > 0. and gap <= (4.2 if blade else 2.5)
	var expected := (45. if blade else 0.) if hits else 100.
	check(is_equal_approx(b.body.hp,expected),label+" damage at resolved position")
	check(guest.team_state.players[1].alive == b.alive,label+" mirrored result")
	print("DUEL ",label," signed_gap=",gap," resolved=",at," hp=",b.body.hp)
