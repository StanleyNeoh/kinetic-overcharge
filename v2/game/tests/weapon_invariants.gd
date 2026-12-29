extends SceneTree

const Pilot = preload("res://pilot.gd")
const Utility = Pilot.Utility
const Combat = preload("res://team_combat.gd")
const Match = preload("res://team_match.gd")
const ORIGIN := Vector3(0,220,0)

class CountingMatch extends Match:
	var records := 0

	func _orb_state(orb: Dictionary, own: bool, motion_tick: int) -> Dictionary:
		records += 1
		return super._orb_state(orb,own,motion_tick)

class CountingCombat extends Combat:
	var scans := 0
	var smoke_tests := 0

	func _hidden_from_beacon(q: Dictionary) -> bool:
		smoke_tests += 1
		return super._hidden_from_beacon(q)

	func _cores() -> Array:
		scans += 1
		return super._cores()

var game
var combat: Combat
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func bounds():
	# These are distances from the pilot centre. Rotating the pose preserves
	# length. Add the maximum stance translation and airborne margin.
	var body: Pilot = game.pilot
	var extra := Pilot.CROUCH_DROP+.16
	for role in Utility.HEAD:
		for shape in Utility.HEAD[role]:
			var center: Vector3 = shape.centre-Vector3.UP*Utility.FOOT_OFFSET
			var radius: Vector3 = shape.radii
			check(center.length()+radius[radius.max_axis_index()]+extra<Utility.PILOT_REACH,role+" head")
		var jaw: Dictionary = Utility.HEAD[role][0]
		var shoulder: float = jaw.centre.y-jaw.radii.y-Utility.FOOT_OFFSET+Utility.JAW_OVERLAP-Utility.TORSO_RADIUS
		check(maxf(.52,absf(shoulder))+Utility.TORSO_RADIUS+extra<Utility.PILOT_REACH,role+" torso")
	check(Utility.PILOT_REACH<=Combat.Autocannon.RADIUS,"pilot fits outer rejection bound")
	body.ground = false
	body.deployed = true
	for crouch in [false,true]:
		body.crouched = crouch
		for i in 16:
			body.wing_right = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/16.)
			for side in [-1,1]:
				var span := 1.4*Utility.WING_SCALE
				var tip: Vector3 = body.wing_right*side*(.16+span)+Vector3.UP*(.44-body.stance_drop+span*sin(Utility.WING_RISE))
				tip += body.wing_right.cross(Vector3.UP)*.32
				check(tip.length()+.27<Utility.PILOT_REACH,"wing tip")
				for radius in [0.,.18,.4,.65]:
					var edge: Vector3 = ORIGIN+tip+tip.normalized()*(.269+radius)
					var far := ORIGIN+tip.normalized()*80.
					check(Utility.pilot_contact(far,edge,ORIGIN,body,radius).is_finite(),"wing at end of long sweep")
					check(Utility.pilot_contact(edge,edge,ORIGIN,body,radius).is_finite(),"stationary wing contact")
	body.crouched = false
	body.deployed = false
	body.ground = true
	body.wing_right = Vector3.RIGHT

func mine(owner: Dictionary) -> Dictionary:
	combat.Demolisher._launch(combat,owner,ORIGIN+Vector3.FORWARD,Vector3.DOWN,"Mine")
	var item: Dictionary = combat.orbs.back()
	item.merge({"landed":true,"arm":15,"normal":Vector3.UP,"velocity":Vector3.ZERO},true)
	return item

func pellet(owner: Dictionary, direction: Vector3):
	combat._launch(owner,"Pellet",ORIGIN,direction*180.,1)
	combat.orbs.back().merge({"remaining":3.,"volley":{"hit":false}})

func sweep(p: Dictionary, q: Dictionary):
	combat.live = [p,q]
	p.start = ORIGIN
	q.start = ORIGIN+Vector3.FORWARD*2.2
	p.body.position = p.start
	q.body.position = q.start
	q.shield = 0
	for expire in [false,true]:
		# A miss builds the candidate list before the mine's turn.
		pellet(p,Vector3.RIGHT)
		var item := mine(q)
		if expire:
			item.landed = false
			item.time = 1
		else:
			item.hp = 9
			pellet(p,Vector3.FORWARD)
		pellet(p,Vector3.FORWARD)
		q.body.hp = 100.
		combat._projectiles()
		check(q.body.hp==91. and combat.orbs.is_empty(),"later pellet passes retired mine")
	# A new sweep must discover the new object, even in the same tick.
	var fresh := mine(q)
	pellet(p,Vector3.FORWARD)
	combat._projectiles()
	check(fresh.hp==11 and q.body.hp==91.,"fresh mine intercepts the next volley")
	combat.orbs.clear()

func counts(p: Dictionary, q: Dictionary):
	var counted := CountingCombat.new()
	counted.players = combat.players
	counted.settings = combat.settings
	counted.live = [p,q]
	combat = counted
	mine(q)
	counted._projectiles()
	check(counted.scans==0,"no target scan while all mines are stationary")
	for i in 40: pellet(p if i%2 else q,Vector3.RIGHT)
	counted._projectiles()
	check(counted.scans==1,"one target scan for pellets on both teams")
	for i in 40: pellet(p,Vector3.LEFT)
	counted._projectiles()
	check(counted.scans==2,"new sweep rebuilds targets once")
	counted.orbs.clear()
	pellet(p,Vector3.BACK)
	pellet(q,Vector3.RIGHT)
	counted._projectiles()
	check(counted.scans==3,"an empty result is still shared")
	combat = game.teams.combat

func views(p: Dictionary, q: Dictionary):
	var teams = game.teams
	combat._toss_disc(p)
	mine(q)
	combat._launch(p,"Shell",ORIGIN,Vector3.RIGHT,60)
	q.role = "Operator"
	q.loadout.launcher = "Demolisher"
	q.slot = 0
	combat.Demolisher._launch(combat,q,ORIGIN,Vector3.DOWN,"Mine")
	p.body.tethered = true
	p.body.anchor = ORIGIN+Vector3.UP*10.
	q.body.rockets.append([ORIGIN,Vector3.RIGHT,1])
	q.body.rocket_ticks.append(30)
	game.inbox[1] = game.Stream.new(100)
	game.inbox[1].missing = 2
	game.spectators[99] = true
	teams.sight_tick = 30
	teams.sightings = {1:{2:{"tick":24,"at":q.start}},3:{4:{"tick":30,"at":ORIGIN}},2:{1:{"tick":21,"at":p.start}}}
	teams.players[4].marked = 60
	teams.players[4].mark_team = p.team
	for order in [[99,2,1,3,4],[3,1,4,2,99]]:
		var shared: Dictionary = game.broadcast_views()
		var snapshots := {}
		for id in order: snapshots[id] = game.view_for(id,shared)
		for id in order:
			var view: Dictionary = snapshots[id]
			check(var_to_bytes(view)==var_to_bytes(game.view_for(id)),"individual and shared view "+str(id))
			check(view.orbs[0].has("previous")==(id==1) and view.orbs[0].has("motion_tick")==(id==1),"private coin prediction")
			check(view.orbs[1].own==(id==2),"mine owner")
			check(view.players[1].has("anchor")==(id!=1) and view.players[2].has("pulses")==(id!=2),"tool prediction")
			check(is_same(view.orbs[2],shared.orbs[2]),"one public shell record")
			check(is_same(view.orbs[3],shared.orbs[3]),"one flying mine record")
			for name in ["players","me","clouds","orbs"]:
				var keys := view.keys()
				check(typeof(keys[keys.find(name)])==TYPE_STRING,"snapshot String key "+name)
		check(snapshots[2].me.mine_count==2,"airborne and landed mines count towards the limit")
		check(is_same(snapshots[3].orbs,snapshots[99].orbs),"observers reuse the full public list")
		check(2 in snapshots[1].outlines and 2 not in snapshots[3].outlines and 2 in snapshots[3].sightings,"personal outline")
		check(not snapshots[99].sightings and not snapshots[99].me,"spectator privacy")
	teams.players[3].alive = false
	var dead: Dictionary = game.view_for(3,game.broadcast_views())
	check(dead.me.vision.has(p.slot_id) and not dead.me.vision.has(q.slot_id),"eligible follow cameras only")
	combat.orbs.clear()
	check(not game.view_for(1,game.broadcast_views()).orbs,"no stale projectiles")
	game.inbox.clear()
	game.spectators.clear()

func broadcast_budget():
	var room := CountingMatch.new()
	for id in range(1,9):
		var body := Pilot.new()
		game.add_child(body)
		check(room.join(id,body,"").is_empty(),"join broadcast")
		var p: Dictionary = room.players[id]
		if id<=4:
			p.role = "Operator"
			p.loadout.launcher = "Demolisher"
			for n in 5:
				room.combat.orbs.append({"kind":"Mine","position":ORIGIN+Vector3(id,0,n),"team":p.team,
					"owner":id,"landed":true,"normal":Vector3.UP,"arm":0,"hp":20})
		else:
			for n in 10:
				room.combat._launch(p,"Pellet",ORIGIN+Vector3.RIGHT*id,Vector3(n,0,-80),20)
	var rows := room.public_roster()
	var shared := room.broadcast_views()
	var packets := {}
	for id in room.players:
		var view := room.state_for(id,rows,-1,shared)
		check(view.orbs.size()==60 and view.me.mine_count==(5 if id<=4 else 0),"all rounds and personal count")
		packets[id] = var_to_bytes(view)
	# Every round needs one public record. The twenty planted mines also
	# need one record each with own=true for their respective owners.
	check(room.records==60+20,"one record per distinct projectile view")
	room.records = 0
	for id in room.players:
		check(var_to_bytes(room.state_for(id,rows))==packets[id],"identical individual packet "+str(id))
	check(room.records==60*8,"individual construction per recipient")

func contacts(p: Dictionary, q: Dictionary):
	var ally: Dictionary = combat.players[3]
	var rival: Dictionary = combat.players[4]
	ally.alive = true
	ally.body.position = ORIGIN+Vector3.RIGHT*80.
	rival.body.position = ORIGIN+Vector3.RIGHT*90.
	# Two overlapping allied beacons, an opposing beacon, a remote mark
	# and a pilot who discovered only the first enemy beacon.
	for owner in [p,ally,q]:
		combat.beacons.append({"team":owner.team,"owner":owner.id,"position":ORIGIN,"hp":45,
			"created":0,"discovery":{q.id:Combat.BEACON_REVEAL} if owner.id==p.id else {}})
	var shared: Dictionary = game.broadcast_views()
	var a: Dictionary = game.view_for(ally.id,shared)
	var b: Dictionary = game.view_for(q.id,shared)
	var c: Dictionary = game.view_for(rival.id,shared)
	var watcher: Dictionary = game.view_for(99,shared)
	check(a.contacts==[q.id,rival.id] and not a.scanned,"deduplicated beacon and remote mark")
	check(b.contacts==[p.id] and b.scanned and not b.marked,"opposing contact and scan warning")
	check(c.contacts==[p.id] and c.marked and c.scanned,"mark warning outside beacon radius")
	check(b.beacons[0].revealed and not b.beacons[1].revealed and not c.beacons[0].revealed,"private beacon discovery")
	check(not watcher.contacts and not watcher.marked and not watcher.scanned,"no spectator contacts")
	for id in [1,2,3,4,99]:
		check(var_to_bytes(game.view_for(id,shared))==var_to_bytes(game.view_for(id)),"scan parity "+str(id))
	combat.clouds.append({"team":p.team,"owner":p.id,"position":q.body.position+Vector3.RIGHT,"time":60,"radius":1.5})
	var probe := CountingCombat.new()
	probe.players = combat.players
	probe.beacons = combat.beacons
	probe.clouds = combat.clouds
	probe.scan_contacts()
	check(probe.smoke_tests==2,"one smoke test per pilot in range, including hidden pilots")
	var hidden: Dictionary = game.broadcast_views()
	check(game.view_for(p.id,hidden).contacts==[rival.id] and not game.view_for(q.id,hidden).scanned,"smoke blocks both overlapping beacons")
	check(a.contacts==[q.id,rival.id],"old frame retained the initial contacts")
	combat.clouds.clear()
	combat.beacons.clear()

func models():
	var view = game.team_view
	view.set_process(false)
	if not view.fx.active: view.fx.setup()
	var items := []
	for kind in ["Mine","Disc","Missile","Grenade","Sentry","Mine"]:
		items.append({"team":0,"kind":kind,"position":ORIGIN+Vector3.RIGHT*items.size(),"velocity":Vector3.FORWARD,
			"landed":true,"armed":false,"normal":Vector3.UP,"spin":0.,"yaw":0.,"age":.3,"trail":PackedVector3Array([ORIGIN])})
	var roots := {}
	var count := 0
	for step in 24:
		var current: Array = [items,items.slice(2),[],items.slice(0,3)][step%4]
		view.fx.begin(view)
		view.volumes(view.orbs,current,0,false)
		view.fx.finish(Pilot.DT)
		check(view.orbs.size()==current.size(),"one model per visible projectile")
		for model in view.orbs: roots[model] = true
		for model in roots: check(model.visible==(model in view.orbs),"hide only surplus models")
		if step==0: count = get_node_count()
		check(get_node_count()==count and roots.size()==items.size(),"no model allocations after peak")
		items.push_back(items.pop_front())
	view.clear()
	for model in roots: check(model.is_queued_for_deletion(),"release inactive models on reset")

func _initialize():
	await physics_frame
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.start_practice(true)
	await physics_frame
	combat = game.teams.combat
	bounds()
	var p: Dictionary = combat.players[1]
	var q: Dictionary = combat.players[2]
	sweep(p,q)
	counts(p,q)
	views(p,q)
	broadcast_budget()
	contacts(p,q)
	models()
	game.free()
	await process_frame
	print("WEAPON INVARIANTS ",checks," checks, ",failures," failures")
	quit(int(failures>0))
