extends "res://tests/peer_rematch.gd"

# Capture the actual first live labels, before any death can spend a life.
class ScoreHud extends "res://hud.gd":
	var first := []
	func word(at: Vector2, text: String, px := 15, color := W, heavy := false):
		if first.size() < 2 and game.team_state.get("phase") == "live" and " team li" in text:
			first.append(text)
		super.word(at,text,px,color,heavy)

func with_scores():
	var branch := Node.new()
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var game = preload("res://main.tscn").instantiate()
	game.hud.radar.free()
	game.hud.free()
	game.hud = ScoreHud.new()
	branch.add_child(game)
	game.code.text = room
	return game

func sample(seats: Array, reserves: int):
	var host = with_scores()
	var guest = with_scores()
	var upstream := []
	var downstream := []
	host.multiplayer.multiplayer_peer = MemoryPeer.new(1,upstream,downstream)
	guest.multiplayer.multiplayer_peer = MemoryPeer.new(2,downstream,upstream)
	host.begin_host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"lts","map":0})
	host.teams.settings.respawns = reserves
	guest.solo = false
	host.multiplayer.multiplayer_peer.peer_connected.emit(2)
	guest.multiplayer.multiplayer_peer.peer_connected.emit(1)
	for i in 12: await physics_frame
	guest.team_action("team",{"team":1})
	for i in 6: await physics_frame
	for side in 2:
		for i in seats[side]-1:
			check(host.add_bot(side) == "","add bot")
	host.publish_lobby()
	for i in 6: await physics_frame
	var totals := [seats[0]*(reserves+1),seats[1]*(reserves+1)]
	for game in [host,guest]:
		var hint: String = game.panel.status.text
		check("%d vs %d" % seats in hint and "%d vs %d lives" % totals in hint,"preview "+hint)
		check(("Uneven" in hint) == (seats[0]!=seats[1]),"uneven warning")
		check("2 human, %d AI" % (seats[0]+seats[1]-2) in hint,"occupied seats")
	host.team_action("launch_room")
	for i in 12: await physics_frame
	for game in [host,guest]:
		check(game.team_state.get("effective") == totals and game.team_state.get("living") == seats,"launch keeps assignments")
		for side in 2:
			var label := "1 team life" if totals[side] == 1 else "%d team lives" % totals[side]
			var team: String = game.TeamMatch.TEAM_NAMES[side].to_upper()
			check(game.hud.first.any(func(line): return line.begins_with(team) and line.ends_with(label)),"missing "+team+" "+label+" in "+str(game.hud.first))
	guest.offline("")
	host.offline("")
	for game in [host,guest]: game.get_parent().queue_free()
	await process_frame

func _initialize():
	await physics_frame
	create_timer(45.).timeout.connect(func(): quit(1))
	for seats in [[1,1],[1,3],[2,2],[4,4]]:
		for reserves in [0,5]:
			await sample(seats,reserves)
	print("PEER STAKES %d checks, %d failures" % [checks,failures])
	quit(int(failures>0 or not checks))
