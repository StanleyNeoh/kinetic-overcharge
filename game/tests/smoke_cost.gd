extends "res://tests/team_rules.gd"

func _initialize():
	await physics_frame
	teams = Teams.new()
	duel()
	enter(3)
	teams.players[3].team = teams.players[1].team
	teams.settings.contact = false
	teams.action(1,"class",{"role":"Rogue"})
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(.25,6,6)
	wall.add_child(shape)
	wall.position = Vector3(3,80,0)
	root.add_child(wall)
	await physics_frame
	var c = teams.combat
	var p: Dictionary = teams.players[1]
	for charges in [1,2,3]:
		c.clouds.clear()
		for pilot in teams.players.values():
			pilot.blind = 0
			pilot.body.position = Vector3(0,80,0)
		p.charges = charges
		p.recharge = 100
		bodies[2].position.z = 4
		bodies[3].position.z = -4
		teams.action(1,"ability1",{})
		combat_ticks(1)
		check(c.clouds.size()==1 and p.charges==0,"smoke consumes remaining dashes")
		var radius: int = c.smoke_radius(charges)
		check(radius == 5+5*charges and c.clouds[0].radius==radius,"radius")
		check(c.clouds[0].time == c.smoke_ticks(charges),"duration")
		check(not p.blind and p.smoked.is_empty(),"owner immunity")
		for i in [2,3]:
			check(teams.players[i].blind == 60 and 1 in teams.players[i].smoked,"inside refreshed blindness")
		bodies[2].position = Vector3(5,80,0)
		bodies[3].position.z = -radius-1
		combat_ticks(60)
		check(not teams.players[2].blind and not teams.players[3].blind,"cover and distance clear blindness")
		bodies[2].position = Vector3(0,80,radius+1)
		combat_ticks(1)
		check(3 in teams.players[2].smoked and 2 in teams.players[3].smoked,"smoke blocks sight across cloud")
		check(not p.charges and not p.dash,"dash remains spent")
	for body in bodies.values(): body.free()
	wall.free()
	print("SMOKE COST failures=",failed)
	quit(int(failed>0))
