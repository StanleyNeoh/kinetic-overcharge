extends SceneTree

const Arenas = preload("res://arena_catalog.gd")
const Teams = preload("res://team_match.gd")

# Run with Godot's Movie Writer at 30 fps. Only supply input to the regular
# V2 simulation. The camera, HUD, sound mix, hits and race gates stay live.
class Demo extends "res://main.gd":
	var driver := preload("res://practice_bot.gd").new(true)
	var tick := 0

	func input_frame() -> Array:
		tick += 1
		if trial_index >= 0:
			return fly_course()
		var cmd: Array = driver.think(teams, 1)
		yaw = cmd[0]
		pitch = cmd[1]
		equipped_slot = 3 if cmd[3] & Pilot.UTILITY else teams.players[1].slot + 1
		return cmd

	func fly_course() -> Array:
		var points: Array = arena.points
		var flags := Pilot.WING
		if tick in [1, 9]:
			flags |= Pilot.BOOST
		if gate < points.size():
			var target: Vector3 = points[gate]
			var offset := target - pilot.position
			# Start banking for the next gate about 0.4 seconds before crossing.
			if gate + 1 < points.size():
				var lead := maxf(0, pilot.velocity.length() * 0.40 - offset.length())
				offset += target.direction_to(points[gate + 1]) * lead
			var desired := offset.normalized() * maxf(30., pilot.velocity.length())
			var aim := (desired - pilot.velocity * 0.32).normalized()
			yaw = rotate_toward(yaw, atan2(-aim.x, -aim.z), 0.045)
			pitch = move_toward(pitch, asin(aim.y), 0.035)
		return [yaw, pitch, Vector2.UP, flags]

func valid_args(args: PackedStringArray) -> bool:
	if args.size() != 4 or not args[3].is_valid_int() or int(args[3]) <= 0:
		return false
	var arena_id := Arenas.parse(args[1])
	if arena_id < 0 or arena_id >= Arenas.NAMES.size():
		return false
	if args[0] == "battle":
		return args[2] in Teams.ROLES
	return args[0] == "flight" and args[2].is_valid_int() and int(args[2]) in range(Arenas.tracks(arena_id).size())

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not valid_args(args):
		printerr("Use -- flight freefall 2 15 or -- battle neon-district Rogue 20")
		quit(1)
		return
	var game := Demo.new()
	# Keep the automated run out of the player's personal records.
	game.trial_path = "user://landing_capture_trials.cfg"
	var arena_id := Arenas.parse(args[1])
	await physics_frame
	root.add_child(game)
	if args[0] == "flight":
		game.inventory.role = "Rogue"
		game.select_arena(arena_id)
		game.start_trial(int(args[2]))
		game.show_menu(false)
	else:
		game.create_lobby()
		game.team_action("select_room", {"mode":"hill", "map":arena_id})
		game.team_action("class", {
			"role":args[2], "minigun":"Autocannon", "katana":"Twin Fang", "shotgun":"Mirage"
		})
		for i in 7:
			var error := game.add_bot(1 - i % 2, Teams.ROLES[(i / 2) % Teams.ROLES.size()])
			if error:
				printerr(error)
				game.free()
				quit(1)
				return
		game.team_action("launch_room")
		game.driver.difficulty = 2
	for frame in int(args[3]) * Engine.physics_ticks_per_second:
		await physics_frame
		if frame % 30 == 0:
			var player: Dictionary = game.teams.players[1]
			print("%5d  gates %2d  speed %3d  hp %3d  kills %2d  shots %2d  %s  %s" %
				[frame, game.gate, game.pilot.velocity.length(), game.pilot.hp, player.kills,
				player.shot_seq, game.team_state.me.weapon, game.pilot.position.round()])
	game.free()
	quit()
