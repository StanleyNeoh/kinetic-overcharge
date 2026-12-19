extends "res://tests/peer_rematch.gd"

# Delay both reliable commands and unreliable snapshots by three physics
# ticks per direction, preserving delivery order within each direction.
class SlowPeer extends MemoryPeer:
	var pending := []
	func _put_packet_script(buffer: PackedByteArray) -> Error:
		pending.append([Engine.get_physics_frames()+3,[buffer,mode,channel]])
		return OK
	func _poll():
		while pending and pending.front()[0] <= Engine.get_physics_frames():
			outgoing.append(pending.pop_front()[1])

var host
var guest

func sample(role: String, slot: int, flying: bool, continuous: bool):
	var teams = host.teams
	var shooter: Dictionary = teams.players[2]
	var victim: Dictionary = teams.players[1]
	teams.settings.continuous = continuous
	teams.settings.contact = false
	shooter.next = role
	for p in [shooter,victim]:
		teams._spawn(p)
		p.body.continuous = continuous
		p.body.position = Vector3(0,150,0) if flying else Vector3(0,12.903,96)
		p.body.velocity = Vector3.ZERO
	victim.body.position.z -= 3
	guest.yaw = 0
	guest.pitch = -.15
	guest.team_action("slot_2" if slot else "slot_1")
	for i in 20: await physics_frame
	var label := "%s %d air=%s continuous=%s"%[role,slot,flying,continuous]
	check(guest.team_state.me.weapon == teams.combat.KITS[role][slot].name,label+" equipped")
	check(victim.body.ground != flying,label+" surface")
	var start: int = shooter.hit_seq
	var incoming: int = victim.incoming_seq
	var self_hits: int = shooter.incoming_seq
	# Sustain the minigun through spin-up, measuring latency from the firing tick.
	if role == "Operator" and slot == 1:
		for i in teams.combat.SPIN_START-1:
			guest.team_action("fire")
			await physics_frame
	var press := Engine.get_physics_frames()
	if role == "Hacker" and slot == 1:
		guest.team_action("charge")
		await physics_frame
		guest.team_action("release_charge")
	else:
		guest.team_action("fire")
	var first := 0
	var hp := 0.
	var last_hit := incoming
	for frame in 18:
		await physics_frame
		if victim.incoming_seq > last_hit:
			last_hit = victim.incoming_seq
			if not first: first = Engine.get_physics_frames()-press
			hp = victim.body.hp
	check(first >= 3 and first <= 12,label+" delayed hit")
	var splash := int(role == "Operator" and slot == 0)
	check(shooter.incoming_seq == self_hits+splash,label+" self splash")
	# A lethal volley emits a separate elimination event on both peers.
	var elimination := int(hp <= 0.)
	var hits: int = victim.incoming_seq-incoming-elimination
	var limit := 10 if role == "Hacker" and slot == 1 else 1
	check(hits >= 1 and hits <= limit and shooter.hit_seq == start+hits+splash+elimination,label+" single volley")
	check(guest.team_state.me.hit_seq == shooter.hit_seq and host.team_state.me.incoming_seq == victim.incoming_seq,label+" shared hit")
	check((victim.body.hp > hp) == (continuous and hp > 0.),label+" regeneration")
	print("KIT ",label," delay=",first," hp=",hp," end=",victim.body.hp," hits=",shooter.hit_seq-start)

func connect_delayed_pair():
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
	for i in 14: await physics_frame

func _initialize():
	await connect_delayed_pair()
	for role in host.teams.ROLES:
		for slot in 2:
			for air in [false,true]:
				for regen in [false,true]:
					await sample(role,slot,air,regen)
	guest.offline("")
	host.offline("")
	print("DELAYED KITS checks=",checks," failures=",failures)
	quit(int(failures>0))
