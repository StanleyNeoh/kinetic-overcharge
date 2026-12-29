extends SceneTree

# Local two-peer fixture. Exercise reliable actions, motion and private kit
# snapshots together. Both peers use the same short lane above the arena.
const ORIGIN := Vector3(0,220.903,0)
var game
var failed := false

func check(ok: bool, msg: String):
	if not ok:
		printerr("FAIL ",msg)
		failed = true

func step(count: int):
	for i in count: await physics_frame

func press(action: String, down: bool):
	var event := InputEventAction.new()
	event.action = action
	event.pressed = down
	game.team_view._input(event)

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	var host := "--host" in OS.get_cmdline_user_args()
	for i in 1200:
		await physics_frame
		if game.connected and game.team_state.get("players",{}).size() == 2: break
	if game.team_state.get("players",{}).size() != 2 or game.team_state.get("phase","") != "sandbox":
		printerr("FAIL expected two pilots in sandbox")
		quit(1)
		return
	game.arena.box(Vector3(0,219,0),Vector3(100,2,100),Color.WHITE)
	if host: await host_checks()
	else: await guest_checks()
	print("WEAPON NETWORK ", "host" if host else "guest", " failed=",failed)
	quit(int(failed))

func host_checks():
	var id: int = game.inbox.keys()[0]
	var p: Dictionary = game.teams.players[id]
	for body in game.roster.values():
		body.position = ORIGIN if body == p.body else ORIGIN+Vector3(10,0,-8)
		body.velocity = Vector3.ZERO
	game.team_action("class",{"role":"Rogue","revolver":"Frontier"})
	game.team_view.select_slot(2)
	var fired := false
	var caught := false
	var planted := false
	var emptied := false
	var vault := false
	var fan := false
	var refunds := 0
	for i in 900:
		await physics_frame
		if not game.inbox.has(id): break
		for orb in game.team_state.orbs:
			if orb.kind == "Mine" and orb.landed and orb.armed and not orb.own: planted = true
			if orb.kind == "Disc": check(not orb.has("motion_tick") and not orb.has("previous"),"coin prediction leaked to a rival")
		if p.role == "Operator" and p.reload and not p.ammo[0]: emptied = true
		if p.catching and p.guard_meter <= 20 and not fired:
			check(game.team_state.me.weapon == "Revolver","host has the revolver drawn for the catch")
			var direction: Vector3 = (game.pilot.position+game.pilot.eye_offset).direction_to(p.body.position)
			game.yaw = atan2(-direction.x,-direction.z)
			game.pitch = asin(direction.y)
			game.team_action("fire")
			fired = true
		if p.primed: caught = true
		if p.body.vault_ticks and p.body.vault_side < 0 and p.vault.get("double",false): vault = true
		if p.refund_fan and p.refund_seq > refunds:
			refunds = p.refund_seq
			var disc: Dictionary = game.teams.combat._owned(p,"Disc")
			check(disc and not disc.kick,"fan kicked or consumed the coin")
			if p.amount == 35 and p.hit_multiplier == 1.: fan = true
	check(fired,"host saw the guest hold Catch for 40 ticks")
	check(caught,"guest caught the incoming round")
	check(emptied,"host received all five rapid grenade presses")
	check(refunds >= 2,"server should accept several rounds on one coin")
	check(planted and vault and fan,"host saw planted mine, left vault and 35 damage fan redirect %s"%str([planted,vault,fan]))

func guest_checks():
	for i in 240:
		await physics_frame
		if game.pilot.position.distance_to(ORIGIN)<.2: break
	check(game.pilot.position.distance_to(ORIGIN)<.2,"guest received the start")
	game.team_action("class",{"role":"Operator","launcher":"Demolisher"})
	await step(25)
	game.yaw = 0.
	game.pitch = -.14
	press("ability",true)
	await step(3)
	press("ability",false)
	await step(80)
	check(game.team_state.me.mine_count == 1 and game.team_state.me.ammo == 5,"guest tap plants a mine")
	press("ability",true)
	await step(12)
	check(game.team_state.me.mine_hold>0.,"hold progress returned to guest")
	await step(27)
	press("ability",false)
	await step(12)
	check(not game.team_state.me.mine_count,"hold detonates without an extra mine")
	game.pitch = .6
	for i in 5:
		press("fire",true)
		press("fire",false)
		await step(1)
	await step(12)
	check(game.team_state.me.ammo == 0 and game.team_state.me.reload > 0.,"guest empties the drum without shot cooldowns")
	game.team_action("class",{"role":"Rogue","katana":"Twin Fang","revolver":"Frontier"})
	for i in 60:
		await physics_frame
		if game.team_view.twin_fang(): break
	check(game.team_view.twin_fang(),"guest has Twin Fang equipped before raising guard")
	game.yaw = 0.
	game.pitch = 0.
	press("aim",true)
	for i in 90:
		await physics_frame
		if game.team_state.me.blade.get("primed",false): break
	var charge: float = game.team_state.me.guard_meter
	check(game.team_state.me.blade.get("primed",false) and game.pilot.hp == 100. and charge < .5,"held guard stored a late frontal shot")
	press("aim",false)
	await step(12)
	check(not game.team_state.me.blade.guard and game.team_state.me.guard_meter > charge,"guest sees guard drop and refill")
	Input.action_press("left")
	press("ability",true)
	press("ability",false)
	Input.action_release("left")
	var curved := false
	var spent := false
	for i in 45:
		await physics_frame
		if game.pilot.vault_ticks and game.pilot.position.x < -2. and game.pilot.position.y > ORIGIN.y+3.: curved = true
		if game.team_state.me.blade.get("double",false): spent = true
	check(curved and spent and game.team_state.me.charges == 2 and game.team_state.me.recharge > 0.,"guest replays the left vault with two charges left")
	game.team_view.select_slot(2)
	await step(30)
	await track_fan(1.55,18)
	await step(120) # Let the steep coin expire before tracking another.
	await track_fan(0.,40)
	# Leave through the game's normal channel shutdown before quitting.
	game.offline("",true)
	await step(12)

func track_fan(pitch: float, release_tick: int):
	var before: int = game.team_state.me.refund_seq
	press("aim",true)
	await step(30)
	game.yaw = 0.
	game.pitch = pitch
	game.team_action("ability")
	await step(release_tick)
	var released := false
	var returned := false
	for i in 48:
		var orbs: Array = game.team_state.orbs
		for orb in orbs:
			if orb.kind != "Disc" or not orb.own or orb.has("rest_normal"): continue
			check(orb.has("previous") and orb.has("motion_tick"),"owner receives flight samples")
			check(orb.ready and game.team_state.me.disc_active,"guest keeps the blue ring through the fan")
			var at: Vector3 = game.team_view.coin_position(orb)
			var aim: Vector3 = (game.pilot.position+game.pilot.eye_offset).direction_to(at)
			game.yaw = atan2(-aim.x,-aim.z)
			game.pitch = asin(aim.y)
			if game.team_state.me.fanning and aim.dot(Vector3.FORWARD) > cos(deg_to_rad(10.)):
				returned = true
			if not released:
				press("aim",false)
				released = true
		await physics_frame
	var refunds: int = game.team_state.me.refund_seq-before
	print("GUEST FAN refunds=",refunds," ammo=",game.team_state.me.ammo)
	check(released and refunds>=2 and game.team_state.me.refund_fan,"fan confirmation reached guest")
	if pitch == 0.: check(returned and refunds>=4,"late fan continues across the original throw line")
