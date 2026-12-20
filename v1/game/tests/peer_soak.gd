extends "res://tests/peer_cadence.gd"

# Use fresh guest IDs so restoring a pilot by credentials is mandatory.
class Link extends MemoryPeer:
	var remote_id := 1
	func _get_packet_peer() -> int: return remote_id

const PLAY_TICKS := 360
var snapshots := 0
var lost_snapshots := 0

func burst_loss(_outgoing: Array, _packet: Array) -> bool:
	snapshots += 1
	if snapshots % 53 in [20,21,22]:
		lost_snapshots += 1
		return false
	return true

func sample(cycle: int, intervals: Array[int]) -> Array:
	intervals.sort()
	var snapshot := [
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.MEMORY_STATIC)),
	]
	print("SOAK cycle=",cycle," nodes/orphans/objects/bytes=",snapshot,
		" tick_us p50=",intervals[PLAY_TICKS/2]," p95=",intervals[PLAY_TICKS*95/100]," max=",intervals.back())
	return snapshot

func _initialize():
	var rejoins := 60 if "--long-soak" in OS.get_cmdline_user_args() else 20
	create_timer(550.).timeout.connect(func(): quit(1))
	await physics_frame
	var host = session()
	var guest = session()
	var upstream := []
	var downstream := []
	var server := Link.new(1,upstream,downstream)
	server.movement_filter = burst_loss
	host.multiplayer.multiplayer_peer = server
	host.begin_host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"lts","map":0})
	var baseline := []
	var slot := 0
	var peak_pending := 0
	var peak_queue := 0
	var started := Time.get_ticks_msec()
	for cycle in rejoins+1:
		var id := cycle+2
		server.remote_id = id
		var client := Link.new(id,downstream,upstream)
		client.movement_filter = impair
		guest.solo = false
		guest.multiplayer.multiplayer_peer = client
		server.peer_connected.emit(id)
		client.peer_connected.emit(1)
		for i in 18: await physics_frame
		if cycle == 0:
			guest.team_action("team",{"team":1})
			guest.team_action("class",{"role":"Rogue"})
			for i in 8: await physics_frame
			host.team_action("launch_room")
			host.show_menu(true)
		guest.show_menu(false)
		for i in 24: await physics_frame
		if not guest.connected or id not in host.teams.players or id not in guest.team_state.get("players",{}):
			printerr("Registration failed cycle=",cycle," reason=",guest.message)
			quit(1)
			return
		var p: Dictionary = host.teams.players[id]
		if cycle == 0: slot = p.slot_id
		check(guest.team_state.phase == "live" and guest.team_state.players.size() == 2,"live two-player view")
		check(host.roster.size() == 2 and host.inbox.size() == 1 and host.teams.players.size() == 2,"one active guest")
		var replica: Dictionary = guest.team_state.players[id]
		for player in [p,replica]:
			check(player.team == 1 and player.role == "Rogue" and player.slot_id == slot,"restored team, class and slot")
		var seq: int = p.shot_seq
		var intervals: Array[int] = []
		var before := Time.get_ticks_usec()
		for tick in PLAY_TICKS:
			if tick == 10: trigger(true)
			if tick == 70: trigger(false)
			await physics_frame
			var now := Time.get_ticks_usec()
			intervals.append(now-before)
			before = now
			peak_pending = maxi(peak_pending,guest.prediction.pending.size())
			peak_queue = maxi(peak_queue,host.inbox[id].queued.size())
		check(p.shot_seq > seq,"guest weapon input after join")
		check(host.inbox[id].tick >= PLAY_TICKS and absi(host.inbox[id].tick - guest.prediction.tick) < 12,"host advances new input stream")
		var counts := sample(cycle,intervals)
		if cycle == 2: baseline = counts
		if cycle > 2:
			check(counts[0] <= baseline[0]+4 and counts[1] <= baseline[1],"bounded nodes after warmup")
		if cycle == rejoins: break
		var previous: WeakRef = weakref(p.body)
		server.peer_disconnected.emit(id)
		guest.multiplayer.server_disconnected.emit()
		upstream.clear()
		downstream.clear()
		delayed = []
		for i in 12+cycle: await physics_frame
		check(not guest.connected and guest.prediction.pending.is_empty() and guest.team_state.is_empty(),"offline prediction cleared")
		check(previous.get_ref() == null and not host.roster.has(id) and not host.inbox.has(id),"old guest body and inbox freed")
		check(p.body == null and p.grace > 0,"slot reserved")
	check(peak_pending < 30 and peak_queue <= 12,"prediction and host queues bounded")
	check(lost_snapshots > 0 and drops > 0 and stalls > 0,"loss and delay exercised")
	print("SOAK rejoins=",rejoins," play_ticks=",(rejoins+1)*PLAY_TICKS," elapsed_ms=",Time.get_ticks_msec()-started,
		" lost_snapshots=",lost_snapshots," drops=",drops," delays=",stalls," peak_pending=",peak_pending," peak_queue=",peak_queue)
	guest.offline("")
	host.offline("")
	print("PEER SOAK COMPLETE checks=",checks," failures=",failures)
	quit(1 if failures else 0)
