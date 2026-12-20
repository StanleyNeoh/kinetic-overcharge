extends "res://tests/team_rules.gd"

const Hud = preload("res://hud.gd")

# Count any damage other than a direct pellet as unexpected splash.
class Meter extends "res://team_combat.gd":
	var direct := 0.
	var splash := 0.
	var criticals := 0
	func _damage(p: Dictionary, q: Dictionary, amount: float, critical := false, blocked := false, burning := false, cause := "", mini_crit := false):
		var hp: float = q.body.hp
		super(p,q,amount,critical,blocked,burning,cause,mini_crit)
		if hp == q.body.hp: return
		if critical: criticals += 1
		if amount == KITS.Hacker[1].power: direct += hp-q.body.hp
		else: splash += hp-q.body.hp

func _initialize():
	await physics_frame
	teams = Teams.new()
	var meter := Meter.new()
	teams.combat = meter
	meter.players = teams.players
	meter.settings = teams.settings
	duel()
	var p: Dictionary = teams.players[1]
	var q: Dictionary = teams.players[2]
	p.body.position = Vector3(0,80,0)
	q.body.position = Vector3(0,80,-10)
	teams.before_tick()
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(50,50,.2)
	wall.add_child(shape)
	wall.position = Vector3(0,80,-11)
	root.add_child(wall)
	await physics_frame
	p.body.ground = true
	q.body.ground = true
	# A swept edge may overlap the pilot even when the projectile center misses.
	for kind in ["Pellet"]:
		var reach := .56
		for offset in [0.,reach-.01,reach+.01]:
			q.body.hp = 100
			meter._launch(p,kind,q.start+Vector3(offset,0,1),Vector3.FORWARD*140.,10)
			var shot: Dictionary = meter.orbs.back()
			shot.merge({"power":30.,"remaining":25.,"volley":{"hit":false}})
			meter._projectiles()
			check((q.body.hp < 100) == (offset < reach),"%s contact at %.2f m" % [kind,offset])
			meter.orbs.clear()
		var behind := Vector3(0,80,-11.35)
		q.start = behind
		check(meter._trace(p,Vector3(0,80,-10),Vector3(0,80,-10.86),reach-.38).is_empty(),"cover blocks "+kind)
		q.start = q.body.position
	check(meter._trace(p,q.start+Vector3(.4,0,1),q.start+Vector3(.4,0,-1)).is_empty(),"hitscan stays narrow")
	var high: Vector3 = q.start+Vector3(1.85,.82,0)
	var low: Vector3 = q.start+Vector3(.44,0,0)
	check(not meter._trace(p,low+Vector3.BACK,low+Vector3.FORWARD),"grounded width unchanged")
	q.body.ground = false
	check(meter._trace(p,low+Vector3.BACK,low+Vector3.FORWARD).has("player"),"airborne margin")
	check(not meter._trace(p,high+Vector3.BACK,high+Vector3.FORWARD),"folded wing misses")
	q.body.deployed = true
	q.body.wing_right = Vector3.RIGHT
	for side in [-1.,1.]:
		var wing: Vector3 = high*Vector3(side,1,1)
		var hit := meter._trace(p,wing+Vector3.BACK,wing+Vector3.FORWARD)
		check(hit.has("player") and not Pilot.Utility.head_hit(hit.point,q.start,0.),"deployed wing takes body damage")
		check(not meter._trace(p,wing+Vector3.BACK-Vector3.UP,wing+Vector3.FORWARD-Vector3.UP),"below wing misses")
	var edge: Vector3 = q.start+Vector3(2.64,.88,0)
	check(not meter._trace(p,edge+Vector3.BACK,edge+Vector3.FORWARD),"hitscan misses outside wingtip")
	for kind in ["Pellet","Rocket","Missile"]:
		check(meter._trace(p,edge+Vector3.BACK,edge+Vector3.FORWARD,meter.PROJECTILE_RADIUS[kind]).has("player"),"projectile clips wingtip "+kind)
	q.body.wing_right = Vector3.BACK
	check(not meter._trace(p,high+Vector3.BACK,high+Vector3.FORWARD),"side-on wings turn with pilot")
	q.body.deployed = false
	q.body.ground = true
	var log := FileAccess.open("user://pellets.csv",FileAccess.WRITE)
	log.store_csv_line(["distance","crouch","elevation","wall","draw","direct","splash","criticals","endpoints"])
	var rows := 0
	var splash_rows := 0
	var edge_crits := 0
	for backdrop in [false,true]:
		# Move the shooter to vary range while the backdrop stays fixed.
		q.start = Vector3(0,80,-10 if backdrop else 30)
		q.body.position = q.start
		for crouch in [false,true]:
			q.body.crouched = crouch
			for height in [-4,0,4]:
				for draw in [0.,.25,.5,1.]:
					for d in range(1,181):
						p.start = q.start+Vector3(0,-height,d)
						p.body.position = p.start
						q.body.hp = 100
						var eye: Vector3 = p.start+p.body.eye_offset
						var aim := eye.direction_to(q.start)
						meter.direct = 0
						meter.splash = 0
						meter.criticals = 0
						meter._shotgun(p,eye,aim,draw)
						var ends := PackedVector3Array()
						for pellet in meter.orbs:
							var ray: Vector3 = pellet.velocity.normalized()
							ends.append(eye+ray*pellet.remaining)
							for fov in [60.,78.,110.]:
								var actual := 360.*tan(ray.angle_to(aim))/tan(deg_to_rad(fov*.5))
								check(actual <= Hud.spread_radius(720,fov,meter.weapon_spread(p.body,"Shotgun",draw))+.02,"reticle boundary")
						for step in 60:
							if meter.orbs.is_empty(): break
							meter._projectiles()
						check(meter.orbs.is_empty() and ends.size()==10 and is_equal_approx(meter.direct+meter.splash,100.-q.body.hp),"damage ledger")
						check(meter.splash == 0 and meter.direct <= 90.+4.5*meter.criticals,"volley limits")
						if not crouch and height == 0 and d <= 10:
							check(meter.direct >= 54,"centered close shot lands at least six pellets")
						if meter.splash: splash_rows += 1
						if meter.criticals: edge_crits += 1
						log.store_csv_line([str(d),str(crouch),str(height),str(backdrop),str(draw),str(meter.direct),str(meter.splash),str(meter.criticals),str(ends)])
						rows += 1
	log.close()
	check(splash_rows == 0 and edge_crits > 0,"sweep coverage")
	for body in bodies.values(): body.free()
	wall.free()
	print("CANNON rows=",rows," splash=",splash_rows," critical=",edge_crits," failures=",failed)
	quit(int(failed>0))
