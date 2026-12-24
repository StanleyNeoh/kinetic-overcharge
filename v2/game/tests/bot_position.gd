extends SceneTree

const Position = preload("res://bot_position.gd")
const Teams = preload("res://team_match.gd")
const Pilot = preload("res://pilot.gd")
const START := Vector3(0,.904,0)
const CROSSING := Vector3(0,1,-32)
var teams := Teams.new()
var body := Pilot.new()
var p: Dictionary
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if ok: return
	failures += 1
	printerr("FAIL ",label)

func box(at: Vector3, size: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	wall.add_child(collider)
	wall.position = at
	root.add_child(wall)
	return wall

func habits() -> bool:
	var pos := Position.new()
	var left := Vector3(-8,13,-24)
	var right := Vector3(8,1,-24)
	for t in range(1,120,6):
		pos.observe(t,7,left,Vector3.DOWN*15.,START)
	pos.observe(120,0,Vector3.ZERO,Vector3.ZERO,START)
	pos.observe(132,7,left,Vector3.DOWN*15.,START)
	check(pos.read(132).count==1,"continuous sightings and a brief interruption count once")
	pos.observe(260,7,left+Vector3.RIGHT*.9,Vector3.DOWN*15.,START)
	var prior := pos.read(260,7)
	check(prior.count==2 and prior.pattern=="dive" and prior.confidence>.70,"repeat high dive")
	check(prior.approach==left,"stored broad lane, not exact last contact")
	check(pos.read(260,8).count==0,"different opponent")
	var guard := {"job":"watch","point":START,"focus":right}
	var cmd := pos.choose(p,261,guard,START,START,Vector3.ZERO,0,1)
	check(cmd.get("watch")==left and cmd.hold,"pre-aim a likely entrance while standing guard")
	guard.job = "cover"
	cmd = pos.choose(p,262,guard,START,START,Vector3.ZERO,0,1)
	check(cmd.get("watch")==right,"confirmed crossing has priority over a prediction")
	pos.observe(380,7,right,Vector3.FORWARD*-24.,START)
	check(pos.read(380).confidence<prior.confidence,"counterevidence lowers confidence")
	pos.observe(500,7,right,Vector3.BACK*24.,START)
	var new_read := pos.read(500)
	check(new_read.approach==right and new_read.pattern=="rush","switch entrances after independent approaches")
	pos.observe(600,8,right,Vector3.BACK*24.,START)
	check(pos.read(600).count==3 and pos.read(600,7).count==2,"distinguish team tendency from individual habits")
	var old_vote: float = pos.read(600).confidence
	pos.reset(true)
	check(pos.read(0).confidence<old_vote and pos.read(0).count==3,"discount broad habits across rounds")
	pos.reset()
	check(pos.read(0).count==0,"new match forgets lanes")
	pos.observe(1,7,left,Vector3.ZERO,START)
	pos.observe(20,7,left,Vector3.ZERO,START)
	check(pos.read(20).pattern=="perch","stationary high contact")
	pos.observe(121,8,CROSSING,Vector3.RIGHT*22.,START)
	check(pos.read(121,8).pattern=="flank","lateral movement")
	pos.observe(240,7,left,Vector3.DOWN*12.,START)
	check(pos.read(240,7).pattern=="lane","repeated entrance alone does not establish repeated tactics")
	check(pos.read(4000).count==0,"old lanes expire")
	pos.reset()
	for id in range(2,11):
		pos.observe(id,id,right,Vector3.ZERO,START)
	check(pos.read(11).count==9 and pos.read(11,10).count==1,"large opposition retains individual and shared approaches")
	return true

func covering() -> bool:
	var pos := Position.new()
	check(pos.can_cover(p,CROSSING),"clear angle with ready weapon")
	for field in ["reload","blind","freeze","cooldown","windup"]:
		p[field] = 20
		check(not pos.can_cover(p,CROSSING),"unavailable while "+field)
		p[field] = 0
	p.ammo[0] = 0
	check(not pos.can_cover(p,CROSSING),"empty weapon")
	p.ammo[0] = 4
	p.look = Vector3.RIGHT
	check(not pos.can_cover(p,CROSSING),"away from angle")
	p.look = Vector3.FORWARD
	check(not pos.can_cover(p,Vector3(0,1,-100)),"beyond recognition range")
	p.beacon_loaded = true
	check(not pos.can_cover(p,CROSSING),"beacon loaded in place of shot")
	p.beacon_loaded = false
	pos.set_clouds([{"position":Vector3(0,1,-12),"radius":5.,"owner":2}])
	check(not pos.can_cover(p,CROSSING),"smoke cancels earlier cover")
	pos.set_clouds([{"position":Vector3(0,1,-12),"radius":5.,"owner":1}])
	check(pos.can_cover(p,CROSSING),"owner sees through smoke")
	pos.set_clouds([])
	pos.set_allies([START,Vector3(0,.904,-12)])
	check(not pos.can_cover(p,CROSSING),"teammate crossing the firing line")
	pos.set_allies([START,Vector3(5,.904,-12)])
	check(pos.can_cover(p,CROSSING),"ally cleared")
	var squad := []
	for i in range(8):
		squad.append(START+Vector3.RIGHT*i)
	squad.append(START+Vector3.FORWARD*6.)
	pos.set_allies(squad)
	check(not pos.can_cover(p,CROSSING),"the ninth pilot can obstruct the shot")
	pos.set_allies([])
	p.slot = 1
	check(not pos.can_cover(p,Vector3(0,1,-10)),"shotgun needs to begin charging")
	p.charging = 2
	check(not pos.can_cover(p,CROSSING),"uncharged shotgun range")
	p.charging = 48
	check(pos.can_cover(p,CROSSING),"charged shotgun range")
	p.charging = 0
	p.slot = 0
	p.role = "Rogue"
	check(not pos.can_cover(p,CROSSING),"katana cannot cover a distant crossing")
	p.role = "Operator"
	pos.set_allies([CROSSING+Vector3.RIGHT*3.])
	check(not pos.can_cover(p,CROSSING),"unsafe splash near ally")
	pos.set_allies([])
	check(pos.can_cover(p,CROSSING),"clear rocket lane")
	p.slot = 1
	check(not pos.can_cover(p,CROSSING),"minigun must spin up")
	p.charging = teams.combat.SPIN_START
	check(pos.can_cover(p,CROSSING),"minigun ready")
	p.slot = 0
	p.charging = 0
	p.role = "Hacker"
	var wall := box(Vector3(0,2,-6),Vector3(2,4,1))
	await physics_frame
	check(not pos.can_cover(p,CROSSING),"solid wall blocks a promise")
	wall.free()
	return true

func angles() -> bool:
	var pos := Position.new()
	var guard := {"job":"anchor","hold":true,"mode":"hill","point":START,"focus":CROSSING}
	var cmd := pos.choose(p,1,guard,START,START,Vector3.ZERO,0,1)
	check(cmd.get("hold",false) and cmd.get("watch")==CROSSING,"settle on an open shot")
	teams.combat._shot(p,START,CROSSING,"Sniper",false,false)
	cmd = pos.choose(p,2,guard,CROSSING,CROSSING,CROSSING,2,1)
	check(cmd.has("waypoint") and cmd.waypoint.distance_to(START)>2.,"miss invalidates exposed peek")
	check(not cmd.has("watch"),"positioning cannot replace a legal target")
	guard.wait = true
	check(pos.choose(p,3,guard,START,START,Vector3.ZERO,0,1).is_empty(),"respect the staged plan")
	guard.wait = false
	for priority in ["air","press","evade","assigned"]:
		guard[priority] = true
		check(pos.choose(p,3,guard,START,START,Vector3.ZERO,0,1).is_empty(),"no local detour during "+priority)
		guard.erase(priority)
	body.hammer = true
	check(pos.choose(p,4,guard,START,START,Vector3.ZERO,0,1).is_empty(),"no carrier detour")
	body.hammer = false
	check(pos.choose(p,5,{"job":"entry","mode":"hill"},CROSSING,CROSSING,Vector3.ZERO,0,1).is_empty(),"preserve objective transit")
	p.role = "Rogue"
	check(pos.choose(p,5,guard,START,START,START+Vector3.FORWARD*6.,2,1).is_empty(),"avoid stopping just outside katana reach")
	p.role = "Hacker"
	# A parapet protects the torso on the right, leaving the eye clear.
	var wall := box(Vector3(2.45,.5,-4),Vector3(1.5,1.,.6))
	await physics_frame
	pos.reset()
	cmd = pos.choose(p,6,guard,START,START,Vector3.ZERO,0,1)
	check(cmd.has("waypoint") and cmd.waypoint.x>2.,"prefer partial cover to an open shot")
	var rail := box(Vector3(1.3,1,.3),Vector3(.2,2,.2))
	await physics_frame
	pos.reset()
	cmd = pos.choose(p,7,guard,START,START,Vector3.ZERO,0,1)
	check(not cmd.has("waypoint") or cmd.waypoint.x<1.,"a thin rail clipping the capsule blocks the step")
	rail.free()
	wall.free()
	body.position = START+Vector3.RIGHT*23.6
	guard.point = body.position
	guard.focus = body.position+Vector3.FORWARD*32.
	pos.reset()
	pos.choose(p,10,guard,guard.point,guard.point,Vector3.ZERO,0,1)
	teams.combat._shot(p,guard.point,guard.focus,"Sniper",false,false)
	cmd = pos.choose(p,11,guard,guard.point,guard.point,guard.focus,2,1)
	check(cmd.has("waypoint") and Vector2(cmd.waypoint.x,cmd.waypoint.z).length()<Teams.HILL_RADIUS,"change angle without leaving the hill")
	body.position = START+Vector3.RIGHT*27.
	cmd = pos.choose(p,11,{"mode":"hill","job":"anchor"},START,START,guard.focus,2,1)
	check(cmd.is_empty(),"contact while approaching cannot stop a capture outside the ring")
	body.position = START
	guard.point = START
	guard.focus = CROSSING
	pos.reset()
	pos.choose(p,12,guard,START,START,CROSSING,2,1)
	teams.combat._shot(p,START,CROSSING,"Sniper",true,false)
	p.hit_seq += 1
	cmd = pos.choose(p,13,guard,START,START,CROSSING,2,1)
	check(cmd.get("hold",false),"confirmed hit keeps successful angle")
	p.incoming_seq += 1
	cmd = pos.choose(p,14,guard,START,START,CROSSING,2,1)
	check(cmd.has("waypoint"),"return fire makes a successful angle too risky")
	pos.reset()
	pos.choose(p,15,guard,START,START,CROSSING,2,1)
	teams.combat._shot(p,START,CROSSING,"Shotgun",false,false)
	cmd = pos.choose(p,16,guard,START,START,CROSSING,2,1)
	check(cmd.get("hold",false),"projectile still in flight is not a miss")
	return true

func _initialize():
	await physics_frame
	var floor_body := box(Vector3(0,-.5,0),Vector3(100,1,100))
	root.add_child(body)
	teams.action(1,"sandbox",{})
	teams.join(1,body,"")
	p = teams.players[1]
	body.position = START
	body.ground = true
	p.look = Vector3.FORWARD
	await physics_frame
	for test: String in ["habits","covering","angles"]:
		check(await call(test)==true,test+" completed")
	body.free()
	floor_body.free()
	print("BOT POSITION COMPLETE checks=",checks," failures=",failures)
	quit(int(failures>0))
