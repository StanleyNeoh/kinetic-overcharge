extends MultiMeshInstance3D

const Shot = preload("res://team_combat.gd").Shot
const Burst = preload("res://team_combat.gd").Burst

# One preallocated quad batch for every tracer, flare, wisp and spark.
const CAP := 1024
const AMBER := Color("ffc164")
const ICE := Color("72faff")
const VIOLET := Color("b38aff")
const TINT = {"SMG":AMBER,"Autocannon":Color("ff9652"),"Shotgun":Color("ff7543"),
	"Sniper":VIOLET,"Grenade pistol":AMBER,"Grenade":AMBER,"Missile":AMBER,
	"Stall":VIOLET,"EMP":VIOLET,"Strike":Color.WHITE}
var events := []
var seen := {}
var used := 0
var camera: Camera3D
var emitter: Node3D
var gain := 1.0
var reduced := false
var rays: Array[Vector3] = []
var active := false

func _ready():
	if DisplayServer.get_name() == "headless": return
	active = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE*2
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	var feather := GradientTexture2D.new()
	feather.fill = GradientTexture2D.FILL_RADIAL
	feather.fill_from = Vector2.ONE*.5
	feather.fill_to = Vector2(1,.5)
	feather.gradient = Gradient.new()
	feather.gradient.colors = [Color.WHITE,Color(1,1,1,0)]
	paint.albedo_texture = feather
	quad.material = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = CAP
	multimesh.visible_instance_count = 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 371
	for i in 32:
		rays.append(Vector3(rng.randfn(),rng.randfn(),rng.randfn()).normalized()*rng.randf_range(.4,1.1))

func reset():
	seen.clear()
	events.clear()
	if active: multimesh.visible_instance_count = 0

func begin(view):
	if not active: return
	camera = view.game.camera
	emitter = view.emitter
	gain = .38 if view.options.dim else 1.
	reduced = view.options.reduced
	used = 0

func add_event(at: Vector3, tint: Color, size: float, shot := [], own := false):
	if events.size() >= 48: events.pop_front()
	events.append({"at":at,"tint":tint,"size":size,"shot":shot,"own":own,"age":0.0})

func combat(id: int, p: Dictionary, own: bool, obscured: bool):
	if not active: return
	var prev: Dictionary = seen.get(id,{"shot":0,"burst":0,"armor":false,"redirect":p.redirect_seq})
	if p.has("shot") and p.shot[Shot.SEQ] != prev.shot:
		prev.shot = p.shot[Shot.SEQ]
		if not obscured:
			var kind: String = p.shot[Shot.KIND]
			var size := 1.6 if kind in ["Autocannon","Sniper","Shotgun"] else 1.
			add_event(p.shot[Shot.END],TINT.get(kind,ICE),size,p.shot,own)
	for burst in p.get("bursts",[]):
		if burst[Burst.SEQ] <= prev.burst: continue
		prev.burst = burst[Burst.SEQ]
		var kind: String = burst[Burst.KIND]
		if not obscured or kind in ["Lightning","Missile","Grenade"]:
			add_event(burst[Burst.POSITION],TINT.get(kind,ICE),6. if kind == "EMP" else 3.)
	if not obscured and p.armor > 0 and not prev.armor:
		add_event(p.position,Color("fff472"),2.)
	if p.redirect_seq != prev.redirect and (own or not obscured):
		add_event(p.position,VIOLET,2.)
	prev.armor = p.armor > 0
	prev.redirect = p.redirect_seq
	seen[id] = prev

func quad(at: Vector3, x: Vector3, y: Vector3, tint: Color, alpha: float):
	if used >= CAP: return
	multimesh.set_instance_transform(used,Transform3D(Basis(x,y,camera.basis.z),at))
	multimesh.set_instance_color(used,Color(tint,clampf(alpha*gain,0,1)))
	used += 1

func glow(at: Vector3, radius: float, tint: Color, alpha: float):
	quad(at,camera.basis.x*radius,camera.basis.y*radius,tint,alpha)

func tether(start: Vector3, end: Vector3):
	if not active or camera.position.distance_squared_to(end)>22500: return
	glow(end,.49,ICE,.82)
	if reduced: return
	var phase := fmod(Time.get_ticks_msec()*.0015,1.)
	for i in 3:
		var p := start.lerp(end,(phase+i)/3.)
		streak(p,p+start.direction_to(end)*.73,.066,Color.WHITE,.92)

func streak(start: Vector3, end: Vector3, width: float, tint: Color, alpha: float):
	var axis := (end-start)*.5
	var cross := axis.cross(start-camera.position).normalized()
	quad(start+axis,cross*width,axis,tint,alpha)

func exhaust(at: Vector3, velocity: Vector3, tint: Color):
	if not active or camera.position.distance_squared_to(at)>22500: return
	var back := -velocity.normalized()
	streak(at,at+back*3.6,.26,tint,.92)
	glow(at,.68,tint,.6)
	if reduced: return
	for i in 7:
		var pos := at+back*(.48*i+.4)+rays[i]*i*.06
		glow(pos,.17+.064*i,Color("bad1ec"),.46-.05*i)
		streak(pos,pos+back*.45,.041,Color.WHITE,.9-.1*i)

func discharge(e: Dictionary):
	var shot: Array = e.shot
	var start: Vector3 = shot[Shot.ORIGIN]
	var aim := start.direction_to(e.at)
	var age: float = e.age
	var muzzle := start+aim*.52+Vector3.DOWN*.21+aim.cross(Vector3.UP)*.23
	if e.own:
		# Match the first-person cuff's tip, projecting it beyond the view model.
		if not emitter.visible: return
		muzzle = camera.position+camera.position.direction_to(emitter.to_global(Vector3(0,0,-64)))*.56
	var size: float = e.size*(.47 if e.own else 1.)
	var fade := 1.-smoothstep(.012,.145,age)
	var tip: Vector3 = muzzle + muzzle.direction_to(e.at)*minf(2.4,muzzle.distance_to(e.at))
	if shot[Shot.KIND] != "Grenade pistol":
		streak(muzzle,e.at,.12*size,e.tint,.94*fade)
		streak(muzzle,e.at,.056*size,Color.WHITE,fade)
	glow(muzzle,.52*size,e.tint,.85*fade)
	glow(muzzle,.25*size,Color.WHITE,fade)
	if reduced: return
	for i in 8:
		var ray := rays[(i+shot[Shot.SEQ])%32]
		var p := muzzle.lerp(tip,(.018+age*.42)*i)+ray*size*(.14+age)
		glow(p+Vector3.UP*age*.32,size*(.15+age*.8),e.tint.lerp(Color("a9bcd2"),1.-fade),.35*(1.-age/.24))
		streak(muzzle,p+ray*size*.44,.019*size,Color.WHITE,fade)

func impact(e: Dictionary):
	var at: Vector3 = e.at
	var age: float = e.age
	var size: float = e.size
	var fade := 1.-age/.55
	var heat := 1.-smoothstep(.03,.22,age)
	var expansion := 1.-exp(-(age+.025)*13.)
	var eye := camera.position
	if eye.distance_squared_to(at)>90000: return
	if eye.distance_squared_to(at)>.5:
		glow(at,.98*size,e.tint,heat)
		glow(at,.55*size,Color.WHITE,heat)
	for i in (5 if reduced else (26 if size>1. else 16)):
		var ray := rays[i]*size
		var pos := at+ray*expansion-Vector3.UP*2.*age*age
		if i<7 and not reduced:
			var puff := at+ray*expansion*.54+Vector3.UP*age
			glow(puff,(.13+age*.88)*size,Color("8592a6").lerp(e.tint,heat*.68),.56*fade)
		streak(pos,pos-ray*fade*.48,.061*size,Color.WHITE if i%3==0 else e.tint,fade)

func finish(dt: float):
	if not active: return
	for i in range(events.size()-1,-1,-1):
		var e: Dictionary = events[i]
		if used < CAP:
			if e.shot and e.age < .24: discharge(e)
			if not e.shot or (e.shot[Shot.HIT] and e.shot[Shot.KIND] != "Grenade pistol"): impact(e)
		e.age += dt
		if e.age >= .55: events.remove_at(i)
	if used or multimesh.visible_instance_count:
		multimesh.visible_instance_count = used
