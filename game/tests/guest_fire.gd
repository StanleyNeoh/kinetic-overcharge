extends SceneTree

const Pilot = preload("res://pilot.gd")
const Stream = preload("res://movement_stream.gd")
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	await physics_frame
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.create_lobby()
	game.add_bot(1,"Operator")
	var id: int = game.bots.keys()[0]
	game.teams.action(1,"sandbox",{})
	var p: Dictionary = game.teams.players[id]
	var idle := [0.,0.,Vector2.ZERO,0]
	var held := [0.,0.,Vector2.ZERO,Pilot.AUTO_FIRE]
	var stream := Stream.new()
	game.inbox[id] = stream
	stream.delay = 0
	game.teams.action(id,"slot_2",{})
	for i in 15:
		stream.receive(stream.tick+1,[idle])
		game.step_roster(idle)
	var seq: int = p.shot_seq
	game.teams.action(id,"fire",{})
	for tick in 276:
		stream.receive(stream.tick+1,[held])
		game.step_roster(idle)
	check(p.shot_seq-seq == 40 and p.reload == 49 and not p.ammo[1],"guest cadence and reload")
	seq = p.shot_seq
	# A release coinciding with readiness must beat the last held frame.
	for tick in 48:
		stream.receive(stream.tick+1,[held])
		game.step_roster(idle)
	stream.receive(stream.tick+1,[idle])
	game.step_roster(idle)
	check(p.shot_seq == seq,"queued release")
	stream.receive(stream.tick+1,[held])
	game.step_roster(idle)
	check(p.shot_seq == seq+1,"fresh hold after release")
	for tick in 7: game.step_roster(idle)
	check(p.shot_seq == seq+1,"lost packets cannot sustain fire")
	# A reliable press arrives before its movement history. The normal
	# three-frame guest delay must not stretch a two-tick tap into a burst.
	stream = Stream.new()
	game.inbox[id] = stream
	seq = p.shot_seq
	game.teams.action(id,"fire",{})
	for tick in 12:
		stream.receive(tick+1,[held if tick < 2 else idle])
		game.step_roster(idle)
	check(p.shot_seq == seq+1,"delayed tap replay")
	stream = Stream.new()
	game.inbox[id] = stream
	game.in_lobby = false
	seq = p.shot_seq
	for tick in range(1,13):
		if tick not in [3,4]: stream.receive(tick,[held if tick < 3 else idle])
		if tick == 8: game.handle_action(id,"fire",{"press_tick":1},Vector2.ZERO)
		game.step_roster(idle)
	check(p.shot_seq == seq+1,"late reliable press cannot replay a shot")
	game.round_tick = 1024
	stream = Stream.new()
	game.inbox[id] = stream
	seq = p.shot_seq
	game.handle_action(id,"fire",{"press_tick":1},Vector2.ZERO)
	for tick in 8:
		stream.receive(tick+1,[held if tick == 0 else idle])
		game.step_roster(idle)
	check(p.shot_seq == seq+1,"first tap on reconnected stream")
	game.queue_free()
	await process_frame
	print("GUEST FIRE COMPLETE failures=",failures)
	quit(1 if failures else 0)
