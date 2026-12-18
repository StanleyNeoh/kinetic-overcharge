extends "res://tests/team_rules.gd"

const Hud = preload("res://hud.gd")

# Record the damage accepted by the actual game. Splash has a maximum
# base power of 12, while every direct pellet has a base power of 25.
class Meter extends "res://team_combat.gd":
	var direct := 0.
	var splash := 0.
	var criticals := 0
	func _damage(p: Dictionary, q: Dictionary, amount: float, critical := false, blocked := false, burning := false, cause := ""):
		var hp: float = q.body.hp
		super(p,q,amount,critical,blocked,burning,cause)
		if hp == q.body.hp: return
		if critical: criticals += 1
		if amount == 25: direct += hp-q.body.hp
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
	var log := FileAccess.open("user://pellets.csv",FileAccess.WRITE)
	log.store_csv_line(["distance","crouch","elevation","wall","exposure","direct","splash","criticals","endpoints"])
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
				for exposure in [-1,0,300,900]:
					meter.beacons.clear()
					if exposure >= 0:
						meter.beacons.append({"position":q.start,"team":p.team,"owner":1,"exposure":{2:exposure}})
					for d in range(1,181):
						p.start = q.start+Vector3(0,-height,d)
						p.body.position = p.start
						q.body.hp = 100
						var eye: Vector3 = p.start+p.body.eye_offset
						var aim := eye.direction_to(q.start)
						meter.direct = 0
						meter.splash = 0
						meter.criticals = 0
						meter._cannon(p,eye,aim,meter.KITS.Hacker[0],true)
						var ends: PackedVector3Array = p.shot[meter.Shot.PELLETS]
						check(ends.size()==5 and is_equal_approx(meter.direct+meter.splash,100.-q.body.hp),"damage ledger")
						if not backdrop: check(meter.splash==0,"clear sky")
						if meter.splash: splash_rows += 1
						if meter.criticals: edge_crits += 1
						if not backdrop and not crouch and not height and exposure == -1:
							for i in range(1,5):
								var ray := eye.direction_to(ends[i])
								for fov in [60.,78.,110.]:
									var actual := 360.*tan(ray.angle_to(aim))/tan(deg_to_rad(fov*.5))
									check(absf(actual-Hud.spread_radius(720,fov))<.02,"reticle error")
							if d in [40,60,80]:
								check(q.body.hp=={40:25,60:-25,80:75}[d],"distance %d hp %s"%[d,q.body.hp])
						log.store_csv_line([str(d),str(crouch),str(height),str(backdrop),str(exposure),str(meter.direct),str(meter.splash),str(meter.criticals),str(ends)])
						rows += 1
	log.close()
	check(splash_rows > 0 and edge_crits > 0,"sweep coverage")
	for body in bodies.values(): body.free()
	wall.free()
	print("CANNON rows=",rows," splash=",splash_rows," critical=",edge_crits," failures=",failed)
	quit(int(failed>0))
