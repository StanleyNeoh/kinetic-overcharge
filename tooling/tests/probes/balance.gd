extends SceneTree
var g
var t
var id
func reset(role,enemy="Hacker",d=20.):
	t.action(1,"sandbox",{})
	t.action(1,"class",{"role":role})
	t.action(id,"class",{"role":enemy})
	t.action(1,"start",{})
	g.pilot.position=Vector3(0,150,0)
	g.roster[id].position=Vector3(0,150,-d)
	t.aim(1,0,0)
	t.aim(id,PI,0)
func tick(n=1):
	for i in n:
		t.before_tick()
		t.after_tick()
func _initialize():
	await physics_frame
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.create_lobby()
	g.add_bot(1)
	id=g.bots.keys()[0]
	t=g.teams
	for map in 10:
		g.load_arena(map)
		await physics_frame
		await physics_frame
		var hits=0
		for actor in [1,id]:
			reset("Rogue","Rogue")
			var p=t.players[actor]
			var q=t.players[1 if actor==id else id]
			for r in [p,q]: r.body.position=r.body.spawn
			p.look=(p.body.position+p.body.eye_offset).direction_to(q.body.position+Vector3.UP*.75)
			t.action(actor,"fire",{})
			tick()
			if not q.alive: hits+=1
		print("SPAWN ",g.Catalog.title(map)," lethal first tick ",hits,"/2")
	for d in [6.,20.,32.,40.,60.,80.,100.,150.]:
		reset("Hacker","Operator",d)
		t.aim(1,0,-atan(.6/d))
		t.action(1,"charge",{})
		tick(48)
		t.action(1,"release_charge",{})
		tick()
		print("CANNON ",d," remaining HP ",g.roster[id].hp)
	for e in t.ROLES:
		reset("Hacker",e)
		t.action(1,"ability",{})
		tick()
		t.players[1].slot=1
		t.action(1,"ability",{})
		tick(600)
		var q=t.players[id]
		print("STALL ",e," tracked after 10s ",q.tracked," rate ",q.body.motion_rate)
		t.aim(1,.24,0)
		tick()
		print("off axis 0.24 rad ",q.tracked)
		t.aim(1,.4,0)
		tick(60)
		print("one second off ",q.body.motion_rate)
	t.settings.mode="elimination"
	reset("Rogue","Operator")
	t.action(1,"ability",{})
	t.players[id].slot=1
	t.action(id,"ability",{})
	tick()
	t.action(id,"ability",{})
	tick()
	g.pilot.hp=0
	tick()
	tick(300)
	print("NEXT ROUND ",t.phase," smoke charges=",t.players[1].charges," armor_cd=",t.players[id].armor_cd," recovery=",t.players[id].recovery)
	reset("Hacker","Operator")
	t.settings.mode="elimination"
	t.action(1,"ability",{})
	tick()
	g.pilot.hp=0
	tick()
	tick(300)
	print("NEXT ROUND ",t.phase," beacon deadlines=",t.players[1].beacon_ready," tick=",t.combat.combat_tick)
	t.settings.mode="ctf"
	reset("Rogue","Rogue")
	t.timer=1
	t.carriers=[id,1]
	for p in t.players.values(): p.body.position=t.BASES[p.team]
	tick()
	print("CTF timeout both held ",t.result)
	for actor in [1,id]:
		reset("Rogue","Rogue")
		var scorer=t.players[actor]
		var thief=t.players[id if actor==1 else 1]
		t.carriers[1-scorer.team]=actor
		for p in [scorer,thief]: p.body.position=t.BASES[scorer.team]
		tick()
		print("FLAG contested return scorer team ",scorer.team," score ",t.wins)
	t.settings.mode="lts"
	for weapon in ["Laser","Sniper","Melee","Flame","Katana"]:
		reset({"Laser":"Hacker","Flame":"Operator"}.get(weapon,"Rogue"),"Hacker",2.)
		var p=t.players[1]
		var q=t.players[id]
		q.shield=21
		p.slot=int(weapon in ["Katana","Laser","Flame"])
		p.body.tool_equipped=weapon=="Melee"
		t.action(1,"melee" if weapon=="Melee" else "fire",{})
		tick()
		print("SHIELD ",weapon," HP ",q.body.hp)
	reset("Hacker","Rogue")
	t.action(1,"ability",{})
	tick()
	t.players[1].slot=1
	t.action(1,"ability",{})
	tick()
	t.action(id,"fire",{})
	tick()
	print("FROZEN shot ",t.players[id].freeze," shooter HP ",g.pilot.hp)
	t.action(id,"ability",{})
	tick()
	print("SMOKE breaks lock ",not t.players[id].tracked," speed ",g.roster[id].motion_rate)
	reset("Rogue")
	t.action(1,"sandbox",{})
	g.add_bot(0,"Hacker")
	t.action(1,"start",{})
	var ally=t.players.values().back()
	ally.body.position=g.pilot.position+Vector3.RIGHT*5
	t.action(1,"ability",{})
	tick()
	print("SMOKE team ",ally.team," blind ticks ",ally.blind," friendly fire ",t.settings.friendly)
	g.queue_free()
	await process_frame
	quit()
