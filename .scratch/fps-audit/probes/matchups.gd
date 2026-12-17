extends SceneTree
const Bot = preload("res://practice_bot.gd")
var g
func _initialize():
	await physics_frame
	g=preload("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.create_lobby()
	g.add_bot(1)
	var id=g.bots.keys()[0]
	var t=g.teams
	t.settings.balance=false
	t.settings.respawns=0
	print("map,volt,ember,level,steps,outcome,hp0,hp1,clear_spawn_lanes")
	for map in 10:
		g.load_arena(map)
		for body in g.roster.values(): g.configure_pilot(body)
		await physics_frame
		await physics_frame
		var lanes=0
		for a in 4:
			for b in 4:
				if g.pilot.ray(Vector3((a-3.5)*3,13.503,96),Vector3((b+.5)*3,13.503,-96)).is_empty(): lanes+=1
		for l in (3 if map==0 else 1):
			var level=[1,0,2][l]
			for v in t.ROLES:
				for e in t.ROLES:
					t.action(1,"sandbox",{})
					t.action(1,"class",{"role":v})
					t.action(id,"class",{"role":e})
					var err=t.action(1,"start",{})
					if err: print(err);quit(1);return
					var a=Bot.new(true)
					var b=Bot.new(true)
					a.difficulty=level
					b.difficulty=level
					var i=0
					while i<1800 and t.phase=="live":
						var cmd=a.think(t,1)
						g.step_roster(cmd,{id:b.think(t,id)})
						i+=1
					var out="time" if t.phase=="live" else t.result
					print("%s,%s,%s,%d,%d,%s,%.1f,%.1f,%d"%[g.Catalog.title(map),v,e,level,i,out,g.pilot.hp,g.roster[id].hp,lanes])
	g.queue_free()
	await process_frame
	quit()
