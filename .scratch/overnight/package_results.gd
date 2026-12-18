extends "package_spawn.gd"

func _initialize():
	await physics_frame
	var focus := "observer"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--viewer="): focus = arg.trim_prefix("--viewer=")
	var host = client() if focus == "host" else background_peer()
	var guest = client() if focus == "guest" else background_peer()
	var observer = client() if focus == "observer" else background_peer()
	var code := Crypto.new().generate_random_bytes(8).hex_encode()
	for game in [host,guest,observer]:
		game.code.text = code
		game.credentials[(game.address.text+"|"+code).sha256_text()] = Crypto.new().generate_random_bytes(32).hex_encode()
	host.host()
	host.team_action("lobby")
	host.team_action("select_room",{"mode":"lts","map":0})
	guest.join_room()
	observer.join_room()
	if not await wait_for_state(func(): return guest.in_lobby and observer.in_lobby,"lobby"): return
	guest.team_action("team",{"team":1})
	observer.team_action("team",{"team":-1})
	if not await wait_for_state(func(): return host.roster.size() == 2 and observer.spectating and guest.lobby_teams.get(guest.multiplayer.get_unique_id()) == 1,"seats"): return
	var teams = host.teams
	for reason in ["Elimination","Sudden death","Time expired","Capture limit"]:
		var mode := "ctf" if reason in ["Time expired","Capture limit"] else "lts"
		host.team_action("select_room",{"mode":mode,"map":0})
		host.team_action("launch_room")
		if not await wait_for_state(func(): return guest.team_state.get("phase") == "live" and observer.team_state.get("phase") == "live","launch "+reason): return
		match reason:
			"Elimination":
				teams.pool = [0,0]
				host.pilot.hp = 0
			"Sudden death":
				teams.timer = 1
				if not await wait_for_state(func(): return teams.phase == "sudden","overtime"): return
				host.pilot.hp = 0
			"Time expired": teams.timer = 1
			"Capture limit":
				for capture in range(1,4):
					host.pilot.position = teams.BASES[1]
					if not await wait_for_state(func(): return teams.carriers[1] == 1,"pickup"): return
					host.pilot.position = teams.BASES[0]
					if not await wait_for_state(func(): return teams.wins[0] == capture,"capture"): return
		if not await wait_for_state(func(): return guest.team_state.get("phase") == "result" and observer.team_state.get("phase") == "result","result "+reason): return
		var outcomes := ["Defeat","Victory","Ember wins"]
		if reason == "Time expired": outcomes = ["Draw","Draw","Draw"]
		if reason == "Capture limit": outcomes = ["Victory","Defeat","Volt wins"]
		for game in [host,guest,observer]:
			if not game.team_view.open: game.team_view.toggle()
			var sheet = game.team_view.sheet
			var expected = outcomes.pop_front()
			if reason == "Capture limit" and game.team_state.players[1].captures != 3:
				printerr("FAIL capture credit")
				quit(1)
				return
			if expected not in sheet.title.text or reason not in sheet.title.text or sheet.start.visible != (game == host) or sheet.return_lobby.visible != (game == host) or sheet.pilot_buttons[0].visible == (game == observer):
				printerr("FAIL expected ",expected," ",reason," saw ",sheet.title.text)
				quit(1)
				return
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://%s-%s.png"%[focus,reason.replace(" ","-")])
		if reason == "Capture limit":
			guest.offline("")
			if not await wait_for_state(func(): return host.roster.size() == 1,"guest left"): return
			if not await wait_for_state(func(): return "Volt wins" in observer.team_view.sheet.title.text and "Victory" in host.team_view.sheet.title.text,"preserved result"): return
		host.team_view.sheet.return_lobby.pressed.emit()
		if not await wait_for_state(func(): return host.panel.exit_dialog.visible,"host confirmation"): return
		host.panel.exit_dialog.get_ok_button().pressed.emit()
		if not await wait_for_state(func(): return host.in_lobby and observer.in_lobby and (reason == "Capture limit" or guest.in_lobby),"back to lobby"): return
	guest.join_room()
	if not await wait_for_state(func(): return guest.in_lobby,"guest returns"): return
	guest.team_action("team",{"team":1})
	var id: int = guest.multiplayer.get_unique_id()
	if not await wait_for_state(func(): return guest.lobby_teams.get(id) == 1,"guest returns to Ember"): return
	host.team_action("select_room",{"mode":"lts","map":0})
	host.team_action("launch_room")
	if not await wait_for_state(func(): return guest.team_state.get("phase") == "live" and observer.team_state.get("phase") == "live","launch departure"): return
	guest.offline("")
	if not await wait_for_state(func(): return not teams.players[id].body,"reserved"): return
	teams.players[id].grace = 1
	if not await wait_for_state(func(): return observer.team_state.get("end_reason") == "Team left" and host.team_state.get("end_reason") == "Team left","team left"): return
	observer.offline("")
	host.offline("")
	await create_timer(.3).timeout
	print("PACKAGED RESULTS passed")
	quit()
