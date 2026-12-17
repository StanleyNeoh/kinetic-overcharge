extends MultiMeshInstance3D

signal gunshot(kind: String, origin: Vector3, own: bool)
signal ability_cue(kind: String, at: Vector3, own: bool)
signal explosion(at: Vector3, kind: String)

const Shot = preload("res://team_combat.gd").Shot
const Burst = preload("res://team_combat.gd").Burst

# One preallocated quad batch for every tracer, flare, wisp and spark.
const CAP := 1024
const AMBER := Color("ffc164")
const ICE := Color("72faff")
const VIOLET := Color("b38aff")
const TINT = {"Charged":Color("71ffe1"),"Autocannon":AMBER,"Slash":VIOLET,"Heavy slash":Color("fc88ff"),"Parry":ICE,"Slice":VIOLET,"Rocket":Color("ff9652"),"Laser gun":Color("44ffdc"),"Flamethrower":Color("ff7c26"),
	"Sniper":VIOLET,"Lightning":Color("9c94ff"),"Missile":AMBER,
	"Stall":VIOLET,"Strike":Color.WHITE}
const MARK_LIMIT := 128
var marks := []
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
	marks.clear()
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
	var prev: Dictionary = seen.get(id,{"shot":0,"burst":0})
	if p.has("shot") and p.shot[Shot.SEQ] > prev.shot:
		prev.shot = p.shot[Shot.SEQ]
		var charged: bool = p.shot.size() > Shot.CHARGED and p.shot[Shot.CHARGED]
		gunshot.emit("Charged" if charged else p.shot[Shot.KIND],p.shot[Shot.ORIGIN],own)
		if not obscured:
			var kind: String = p.shot[Shot.KIND]
			if is_inside_tree() and kind in ["Sniper","Laser gun","Autocannon"]:
				if p.shot[Shot.HIT]: _bullet_mark(p.shot[Shot.ORIGIN],p.shot[Shot.END])
			var size := 2.1 if kind in ["Autocannon","Sniper"] else 1.3
			add_event(p.shot[Shot.END],Color("71ffe1") if charged else TINT.get(kind,ICE),2.5 if charged else size,p.shot,own)
	for burst in p.get("bursts",[]):
		if burst[Burst.SEQ] <= prev.burst: continue
		prev.burst = burst[Burst.SEQ]
		var kind: String = burst[Burst.KIND]
		var at: Vector3 = burst[Burst.POSITION]
		if kind == "Grapple":
			# Local tools are predicted along with movement.
			if not own: ability_cue.emit(kind,at,false)
			continue
		if kind in preload("res://effects.gd").ABILITY_CUES:
			ability_cue.emit(kind,at,own)
		if kind in ["Lock","Stall charge","Beacon","Charge","Smoke","Bolt","Launch"]:
			continue
		if kind in ["Armor","Redirect","Vent"]:
			if own or not obscured:
				add_event(at,VIOLET if kind == "Redirect" else Color("fff472"),2.)
			continue
		if kind in preload("res://team_combat.gd").BLAST_RADIUS:
			explosion.emit(burst[Burst.POSITION],kind)
			if is_inside_tree(): _scorch(at,kind)
		if not obscured or kind in ["Lightning","Missile","Rocket"]:
			add_event(burst[Burst.POSITION],TINT.get(kind,ICE),1. if kind == "Autocannon" else 3.)
			if kind in ["Slash","Heavy slash"]: events.back().blade = true
			if kind == "Lightning": events.back().storm = true
			if not obscured and burst.size() > Burst.TRAIL: events.back().trail = burst[Burst.TRAIL]
	seen[id] = prev

func _surface(start: Vector3, end: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(start,end,1))

func _bullet_mark(origin: Vector3, end: Vector3):
	var dir := origin.direction_to(end)
	if dir.is_zero_approx(): return
	var hit := _surface(end-dir*.08,end+dir*.025)
	if hit: _mark(hit,.095,false)

func _scorch(at: Vector3, kind: String):
	var radius := clampf(preload("res://team_combat.gd").BLAST_RADIUS[kind]*.24,.8,2.2)
	var nearest := {}
	var distance := radius*.8
	for dir in [Vector3.DOWN,Vector3.UP,Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var hit := _surface(at,at+dir*distance)
		if hit:
			nearest = hit
			distance = at.distance_to(hit.position)
			if distance < .05: break
	if nearest: _mark(nearest,radius-distance,true)

func _mark(hit: Dictionary, radius: float, burn: bool):
	var n: Vector3 = hit.normal
	if n.is_zero_approx(): return
	var x := n.cross(Vector3.UP if absf(n.y) < .9 else Vector3.RIGHT).normalized()
	var y := n.cross(x)
	if burn:
		# Keep the scorch on narrow ledges by shrinking it to the supporting face.
		for dir in [x,-x,y,-y]:
			for attempt in 3:
				var edge: Vector3 = hit.position + dir*radius*.85
				var support := _surface(edge+n*.05,edge-n*.05)
				if support and support.normal.dot(n) > .96: break
				radius *= .65
				if radius < .12: return
		var roll := fmod(hit.position.length()*3.7,TAU)
		x = x.rotated(n,roll)
		y = n.cross(x)
	if marks.size() >= MARK_LIMIT: marks.pop_front()
	marks.append({"at":hit.position+n*.009,"x":x*radius,"y":y*radius,"burn":burn,"life":24. if burn else 14.})

func _draw_marks(dt: float):
	for i in range(marks.size()-1,-1,-1):
		var m: Dictionary = marks[i]
		m.life -= dt
		if m.life <= 0:
			marks.remove_at(i)
			continue
		if used >= CAP or camera.global_position.distance_squared_to(m.at) > (14400. if m.burn else 1600.): continue
		var fade := smoothstep(0.,3.,m.life)
		quad(m.at,m.x,m.y,Color("211612") if m.burn else Color("b49b80"),fade)
		quad(m.at,m.x*.66,m.y*.66,Color("08090c"),fade)
		if m.burn and not reduced:
			for j in 9:
				var angle := j*2.4
				var dir: Vector3 = m.x*cos(angle)+m.y*sin(angle)
				var across: Vector3 = m.y*cos(angle)-m.x*sin(angle)
				var length := .32+.16*sin(j*4.8)
				quad(m.at+dir*.36,dir*length,across*(.13+.08*cos(j*3.)),Color("170e09"),fade*.58)
				quad(m.at+dir*(.34+length*.6),dir*.19,across*.028,Color("130e0b"),fade*.54)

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

func arc(start: Vector3, end: Vector3, seed_index: int, width: float, alpha: float):
	var prev := start
	var segments := 3 if reduced else 6
	for i in range(1,segments+1):
		var next := start.lerp(end,float(i)/segments)
		if i < segments: next += rays[(seed_index+i)%32]*width*5
		streak(prev,next,width*2.6,Color("6266ff"),alpha*.74)
		streak(prev,next,width,ICE,alpha)
		prev = next

func exhaust(at: Vector3, velocity: Vector3, tint: Color):
	if not active or camera.position.distance_squared_to(at)>22500: return
	var back := -velocity.normalized()
	streak(at,at+back*3.6,.26,tint,.92)
	glow(at,.38,tint,.4)
	if reduced: return
	for i in 7:
		var pos := at+back*(.48*i+.4)+rays[i]*i*.06
		glow(pos,.17+.064*i,Color("bad1ec"),.46-.05*i)
		streak(pos,pos+back*.45,.041,Color.WHITE,.9-.1*i)

func tracer(start: Vector3, end: Vector3, tint: Color, alpha: float, width: float):
	if alpha <= .01 or start.distance_squared_to(end) < .0001: return
	# Preserve a narrow core at range without washing out the sight picture.
	var radius := width*clampf(camera.position.distance_to(start.lerp(end,.5))/32.,1.,3.)
	streak(start,end,radius*2.4,tint,.54*alpha)
	streak(start,end,radius,tint.lerp(Color.WHITE,.58),alpha)

func blade_wave(at: Vector3, forward: Vector3, axis: Vector3):
	var span: Vector3 = axis*preload("res://team_combat.gd").WAVE_HALF_WIDTH
	var prev := at-span-forward*.85
	for i in range(1,17):
		var t := i/8.-1.
		var point := at+span*t-forward*(.85*t*t)
		var width := .035+.085*(1.-t*t)
		tracer(prev,point,Color("e583ff"),.95,width)
		if not reduced:
			streak(prev-forward*.23,point-forward*.23,width*1.6,VIOLET,.55)
			if i%2 == 0: streak(point,point-forward*(1.+t*t),width*.52,VIOLET,.32)
		prev = point

func path_tracer(points: PackedVector3Array, end: Vector3, tint: Color, alpha: float):
	for i in points.size():
		var next := points[i+1] if i+1 < points.size() else end
		tracer(points[i],next,tint,alpha*(i+1)/points.size(),.085)

func discharge(e: Dictionary):
	var shot: Array = e.shot
	var start: Vector3 = shot[Shot.ORIGIN]
	var aim := start.direction_to(e.at)
	var age: float = e.age
	var kind: String = shot[Shot.KIND]
	if not e.has("muzzle"):
		var muzzle := start+aim*.52+Vector3.DOWN*.21+aim.cross(Vector3.UP)*.23
		if e.own and emitter.visible:
			muzzle = camera.position+camera.position.direction_to(emitter.to_global(Vector3(0,0,-64)))*.56
		# Freeze each origin, including shots fired through the sniper scope.
		e.muzzle = muzzle
	var muzzle: Vector3 = e.muzzle
	if kind == "Flamethrower":
		for i in (5 if reduced else 13):
			var t := minf(1.,age*3.6+i*.017)
			var pos := muzzle.lerp(e.at,t)+rays[(shot[Shot.SEQ]+i)%32]*t*1.8
			var heat := Color("fff8a6").lerp(Color("ff4b12"),t)
			var intensity := 1.-smoothstep(.68,1.,t)
			glow(pos,.035+1.05*t,heat,.34*intensity*smoothstep(.04,.28,t))
			if not reduced: streak(pos,pos-aim*(.22+t*.72),.04+t*.15,heat,.62*intensity)
		return
	var lifetime := .48 if kind == "Sniper" else (.22 if kind == "Laser gun" else .36)
	var tail := 1.-smoothstep(.045,lifetime,age)
	var width := .045 if kind == "Laser gun" else .078
	if e.own and not reduced and muzzle.distance_to(e.at)>2.:
		# Split the nearby part so the feathered core remains visible in perspective.
		var dir := muzzle.direction_to(e.at)
		var bend := muzzle+dir*.55
		var far := muzzle+dir*1.75
		tracer(muzzle,bend,e.tint,tail,.009)
		tracer(bend,far,e.tint,tail,.018)
		tracer(far,e.at,e.tint,tail,width)
	else:
		tracer(muzzle,e.at,e.tint,tail,width)
	if kind == "Laser gun":
		var beam := 1.-smoothstep(.07,.15,age)
		streak(muzzle,e.at,.13,e.tint,.38*beam)
		streak(muzzle,e.at,.06,Color.WHITE,beam)
		glow(e.at,.52,e.tint,beam)
		return
	if age > .09: return
	var size: float = e.size*(.26 if e.own else .53)
	var fade := 1.-smoothstep(.008,.09,age)
	var tip: Vector3 = muzzle + muzzle.direction_to(e.at)*minf(2.4,muzzle.distance_to(e.at))
	glow(muzzle,.35*size,e.tint,.46*fade)
	glow(muzzle,.18*size,Color.WHITE,.55*fade)
	if reduced: return
	for i in 4:
		var ray := rays[(i+shot[Shot.SEQ])%32]
		var p := muzzle.lerp(tip,(.018+age*.42)*i)+ray*size*(.14+age)
		glow(p+Vector3.UP*age*.32,size*(.15+age*.8),e.tint.lerp(Color("a9bcd2"),1.-fade),.35*(1.-age/.24))
		streak(muzzle,p+ray*size*.44,.019*size,Color.WHITE,fade)

func embers(at: Vector3, remaining: float):
	if not active or camera.position.distance_squared_to(at)>22500: return
	var fade := smoothstep(0.,.3,remaining)
	var phase := 0. if reduced else Time.get_ticks_msec()*.002
	for i in (4 if reduced else 12):
		var t := fposmod(phase+i*.37,1.)
		var radial := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)*.36
		var pos := at+radial+Vector3.UP*(t*1.35-.55)
		var heat := Color("ff5c15").lerp(Color("ffd359"),t)
		glow(pos,.32*(1.-t)+.09,heat,fade*(1.-t)*.9)
		if not reduced: streak(pos,pos+Vector3.UP*.085,.033,heat,fade)

func armor_field(at: Vector3, time: float):
	if not active or camera.position.distance_squared_to(at)>22500: return
	var gold := Color("ffbd33") if time>3 else Color("ff7733")
	for layer in [-1,1]:
		var center: Vector3 = at+Vector3.UP*layer*.6
		for i in 8:
			var angle: float = i*TAU/8+(0. if reduced else time*layer*2)
			var radial := Vector3.RIGHT.rotated(Vector3.UP,angle)*.84
			streak(center+radial,center+radial.rotated(Vector3.UP,.61),.047,gold,.97)
			if i%2 == 0: glow(center+radial,.34,gold,.68)

func storm(e: Dictionary):
	var t: float = e.age
	var at: Vector3 = e.at
	var fade := 1.-smoothstep(.42,1.5,t)
	if t < .68:
		var intensity := 1.-smoothstep(.28,.68,t)
		var seed_index := 0 if reduced else floori(t*16)
		var base := at
		for i in 6:
			var next := at+Vector3.UP*(i+1)*(i+1)*6.+rays[(i+seed_index)%32]*2.2
			arc(base,next,3*i+seed_index,.31,intensity)
			if i<3 and not reduced: arc(next,base+rays[i+9]*10.,i,.12,intensity*.8)
			base = next
	var rise := 1.-exp(-3.7*(t+.02))
	var cap := at+Vector3.UP*rise*12.
	for i in 10:
		glow(at.lerp(cap,i*.1),2.7+rise,Color("756aa3"),fade*.8)
	for i in (10 if reduced else 22):
		var angle := i*TAU/22 if not reduced else i*TAU/10
		var edge := Vector3.RIGHT.rotated(Vector3.UP,angle)*rise*7.
		var pos := cap+edge+rays[i]*1.7
		glow(pos,5.2*rise,Color("49415e"),fade)
		glow(pos-Vector3.UP*1.7,3.2*rise,Color("a19afa"),fade*.76)
		if i%4 == 0 and t<.65: arc(pos,at+edge*1.7,i,.115,fade)
	glow(cap,8.*rise,Color("86819d"),fade)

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
			if e.shot and e.age < .48: discharge(e)
			if e.has("trail") and e.age < .36:
				if e.has("blade"):
					var count := ceili(smoothstep(.03,.17,e.age)*e.trail.size())
					if count > 0:
						var tip: Vector3 = e.at if count == e.trail.size() else e.trail[count]
						path_tracer(e.trail.slice(0,count),tip,e.tint,1.-e.age/.36)
				else:
					path_tracer(e.trail,e.at,e.tint,1.-e.age/.36)
			if e.has("storm"): storm(e)
			elif not e.has("blade") and (not e.shot or e.shot[Shot.HIT]): impact(e)
		e.age += dt
		if e.age >= (1.5 if e.has("storm") else .55): events.remove_at(i)
	if camera: _draw_marks(dt)
	if used or multimesh.visible_instance_count:
		multimesh.visible_instance_count = used
