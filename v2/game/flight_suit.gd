extends Node3D
const Utility = preload("res://movement_utility.gd")
const PilotRig = preload("res://pilot_rig.gd")

const Assets = preload("res://assets.gd")
const COLORS = [Color("53e3ff"),Color("ff725e")]
const DISC_LIGHT = Color("ffbf29")
var role: String
var team: int
var outline := ShaderMaterial.new()
var highlight := ShaderMaterial.new()
var status := StandardMaterial3D.new()
var overlay: Material
var panels := []
var pose_interval := 1./24.
var originals: Array[Mesh] = []
var distant_mesh: Mesh
var distant := false
var pulse_seq := 0
var redirect_seq := 0
var flare := 0.
var stride := 0.
var spread := 0.
var wall_lean := Vector3.ZERO
var spine := Node3D.new()
var actor: PilotRig
var gear: Node3D
var equipped := ""
var finish := ""
var grips := {}
var fangs := {}
var fang_rest := {}
var pose_time := 0.
var resting := false
var resting_low := false
var first_pose := true

func _init(data: Dictionary):
	role = data.role
	team = data.team
	position = data.position
	pulse_seq = data.pulse_seq
	redirect_seq = data.redirect_seq
	outline.shader = preload("res://rim.gdshader")
	highlight.shader = preload("res://beacon_outline.gdshader")
	status.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	status.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	status.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	outline.set_shader_parameter("team",COLORS[team])
	add_child(spine)
	actor = PilotRig.new(role,team)
	actor.position.y = -Utility.FOOT_OFFSET
	actor.rotation.y = PI
	spine.add_child(actor)
	panels = actor.find_children("*","MeshInstance3D",true,false)
	for part in panels:
		originals.append(part.mesh)
		part.extra_cull_margin = 2.
	if originals and originals[0].has_meta(&"distant"):
		distant_mesh = originals[0].get_meta(&"distant")

func detail(far: bool):
	if distant == far: return
	distant = far
	pose_interval = 1./12. if far else 1./24.
	if not far: pose_time = 0.
	if not distant_mesh: return
	for i in panels.size():
		if far: panels[i].mesh = distant_mesh if i==0 else null
		else: panels[i].mesh = originals[i]

func equip(key: String, skin := ""):
	if equipped == key and finish == skin: return
	equipped = key
	finish = skin
	if gear: gear.free()
	grips.clear()
	fangs.clear()
	fang_rest.clear()
	if key.is_empty(): return
	gear = Assets.equipment(key,skin)
	spine.add_child(gear)
	if key == "fangs":
		for tag in ["FangR","FangL","GripR","GripL"]:
			fangs[tag] = gear.find_child(tag,true,false)
			fang_rest[tag] = fangs[tag].transform
		fang_finish(fangs)
	for side in ["R","L"]:
		var grip := gear.find_child("Grip"+side,true,false)
		if grip: grips[side] = grip.position

# The trail runs from -axis to +axis. Reach full extension before recovering.
static func blade_motion(b: Dictionary) -> Dictionary:
	var phase := 1.-maxf(b.swing,b.dash)
	var follow: float = b.get("follow",float(phase < 1.))
	var link: float = b.get("link",0.)
	var blend := smoothstep(0.,.18,phase)
	var weight := lerpf(link,1.,blend)*follow
	var axis := preload("res://team_combat.gd").cut_axis(Vector3.FORWARD,b.cut)
	if link > 0. and blend < 1.:
		var previous := preload("res://team_combat.gd").cut_axis(Vector3.FORWARD,b.cut-1)
		axis = (-previous).slerp(axis,blend)
	# Torso leads the sword through the cut, then drops the hand on recovery.
	var settle := smoothstep(.69,1.,phase)
	var turn := lerpf(-1.06+.40*link,1.06,smoothstep(.15,.65,phase))-.40*settle
	var angle := lerpf(-1.+.32*link,1.,smoothstep(.20,.70,phase))-.32*settle
	var orbit := axis*sin(turn)+Vector3.FORWARD*cos(turn)
	return {"weight":weight,"orbit":orbit,"turn":turn*axis,
		"flip":(1.-blend) if link > 0 else 0.,"drop":4.*weight*(1.-weight) if phase >= .7 or link > 0 else 0.,"across":axis*sin(angle),"forward":cos(angle),
		"tangent":axis*cos(angle)-Vector3.FORWARD*sin(angle)}

# The right blade's hooked point in FangR mesh space.
const FANG_TIP := Vector3(-.434,.35,-.092)

static func fang_finish(parts: Dictionary):
	# A per-weapon override leaves the shared equipment mesh unchanged.
	var sword: MeshInstance3D = parts.FangR
	for i in sword.mesh.get_surface_count():
		var material: StandardMaterial3D = sword.mesh.surface_get_material(i)
		if material.resource_name != "Ink Ceramic": continue
		var gold: StandardMaterial3D = material.duplicate()
		gold.albedo_color = DISC_LIGHT
		gold.emission_enabled = true
		gold.emission = Color("ff9d18")
		gold.emission_energy_multiplier = .65
		parts.gold = gold
		parts.edge = i
		break

static func fang_pose(parts: Dictionary, rest: Dictionary, blade: Dictionary, reduced: bool):
	# Snap one sword forward and recover before the opposite hand strikes.
	var phase: float = 1. - blade.get("swing",0.)
	var active := "R" if blade.get("cut",1) else "L"
	var strike := smoothstep(-.1,.2,phase) * (1. - smoothstep(.35,.95,phase))
	var caught: bool = blade.get("primed",false) or blade.get("double",false)
	var guard := clampf(blade.get("catch",0)/3.,0.,1.)
	var vault: int = blade.get("vault",0)
	var t := 1.-float(vault)/preload("res://pilot.gd").VAULT_TICKS
	for side in ["L","R"]:
		var s := 1. if side == "R" else -1.
		var cut := strike if side == active else 0.
		if vault:
			var peak := .44 if side == active else .59
			cut = 1.-smoothstep(0.,.34,absf(peak-t)) if side == active or caught else 0.
		if reduced: cut *= .35
		var label: String = "Fang"+side
		var part: MeshInstance3D = parts[label]
		var offset := Vector3(-.17*cut,-.04+.06*cut,s*.09*cut)
		var angles := Vector3(s*lerpf(.94,.51,cut),s*lerpf(-.41,.45,cut),.42*cut)
		part.position = rest[label].origin + offset.lerp(Vector3(-.08,-.024,s*.07),guard)
		part.rotation = angles.lerp(Vector3(s*.43,s*.77,.12),guard)
		if parts.has("edge"):
			var glow: Material = parts.gold if caught else null
			if part.get_surface_override_material(parts.edge) != glow: part.set_surface_override_material(parts.edge,glow)
		parts["Grip"+side].position = part.position

var winch: Node3D

func pose(p: Dictionary, dt: float, show_outline: bool, reduced: bool, amplified := false):
	var grappling: bool = p.get("prop","") == "grapple"
	if grappling and not winch:
		winch = Assets.equipment("winch")
		spine.add_child(winch)
		winch.position = Vector3(0,.1,.25)
		winch.rotation.y = PI
		winch.scale = Vector3.ONE*.72
	if winch: winch.visible = grappling
	var paint: Material = highlight if amplified else (outline if show_outline else null)
	flare = maxf(0,flare-dt)
	# TeamView handles through-wall visibility for outlines and scanners.
	if not paint:
		var tint := Color.TRANSPARENT
		if p.get("armor",0)>0: tint = Color("fff45942") if p.armor>.5 else Color("ffa93342")
		elif p.get("recovery",0)>0: tint = Color(Color("ff6621"),.09*p.recovery)
		elif p.get("shield",0)>0: tint = Color("ffffff48")
		if flare>0 and not reduced: tint = tint.lerp(Color.WHITE,flare*3.)
		if tint.a>0:
			status.albedo_color = tint
			paint = status
	if overlay != paint:
		overlay = paint
		for panel in panels:
			panel.material_overlay = overlay
			panel.ignore_occlusion_culling = overlay==outline or overlay==highlight
	if position != p.position:
		if p.freeze > 0 or position.distance_squared_to(p.position)>25: position = p.position
		else: position = position.lerp(p.position,1-exp(-32*dt))
	if rotation.y != p.yaw: rotation.y = lerp_angle(rotation.y,p.yaw,1-exp(-30*dt))
	var frozen: bool = p.freeze>0
	if show_outline: outline.set_shader_parameter("frozen",frozen)
	if not frozen: spread = move_toward(spread,float(p.deployed),dt*6.)
	var last_step := actor.step
	actor.deploy(spread)
	if last_step != actor.step: resting = false
	var wall: Vector3 = p.get("wall_normal",Vector3.ZERO)
	var running: bool = not wall.is_zero_approx() and not p.deployed
	var weight := minf(1.,p.velocity.length()/8.) if (p.ground or running) and not frozen else 0.
	if not frozen: stride += dt*(1.-float(p.get("slow",0.)))*14*weight
	var low: bool = p.get("crouched",false)
	var height := sin(stride*2)*.03*weight - (preload("res://pilot.gd").CROUCH_DROP if low else 0.)
	if spine.position.y != height: spine.position.y = height
	wall_lean = wall_lean.move_toward(wall if running else Vector3.ZERO,dt*8.)
	var lean := Utility.spine_basis(p.axis,transform.basis,spread,weight,wall_lean)
	if spine.basis != lean: spine.basis = lean
	if not visible: return
	pose_time -= dt
	var unchanged: bool = equipped == p.get("prop","") and finish == p.get("skin","")
	if pose_time > 0 and unchanged: return
	pose_time = pose_interval
	# Stagger the next sample across the roster so a crowd does not
	# request every skinned mesh update on the same simulation tick.
	if first_pose:
		first_pose = false
		var phases := 5 if distant else 3
		pose_time *= (1+int(p.get("slot_id",0))%phases)/float(phases)
	# Travel and wing deployment still update above. When neither a limb
	# nor a grip has moved, keep the existing skin buffers.
	var still: bool = weight==0. and (p.get("prop","")!="katana" or p.has("blade"))
	if still and p.has("blade"):
		var blade: Dictionary = p.blade
		still = not (blade.get("draw",0.) or blade.get("guard",false) or blade.get("follow",0.)
			or blade.get("swing",0.) or blade.get("vault",0) or blade.get("catch",0) or blade.get("primed",false))
	if still and resting and low==resting_low and unchanged: return
	resting = still
	resting_low = low
	equip(p.get("prop",""),p.get("skin",""))
	if gear:
		gear.position = Vector3(.14,.34,-.31)
		gear.rotation = Vector3(0,-PI/2,0)
		if equipped == "fangs":
			gear.position = Vector3(0,.2,-.36)
			fang_pose(fangs,fang_rest,p.get("blade",{}),reduced)
			for hand in ["L","R"]: grips[hand] = fangs["Grip"+hand].position
		if equipped == "launcher": gear.position += Vector3(.15,.19,0)
		if equipped == "minigun": gear.position += Vector3(0,-.32,-.09)
		if equipped == "katana" and p.has("blade"):
			gear.position = Vector3(.08,.14,-.41).lerp(Vector3(.32,.31,-.24),p.blade.get("draw",0.))
			gear.rotation = Vector3(.18,-PI/2,0)
			if p.blade.guard: gear.rotation = Vector3(0,0,-.85)
			if not reduced and p.blade.follow>0:
				var motion := blade_motion(p.blade)
				gear.position = gear.position.lerp(motion.orbit*.51+Vector3.UP*.24,motion.weight)
				var direction: Vector3 = motion.across + Vector3.FORWARD*motion.forward
				gear.quaternion = gear.quaternion.slerp(Quaternion(Vector3.LEFT,direction.normalized()),motion.weight)
	for side in ["L","R"]:
		var swing := sin(stride)*weight*(1. if side=="L" else -1.)
		actor.bend("thigh."+side,-1.16 if low else swing*.62)
		actor.bend("shin."+side,2.32 if low else maxf(0,swing)*.58)
		actor.bend("foot."+side,-1.16 if low else 0.)
		if side in grips:
			var at: Vector3 = gear.transform*grips[side]
			actor.reach(side,actor.transform.affine_inverse()*at)
		else:
			actor.bend("upperarm."+side,-swing*.42)
			actor.bend("forearm."+side,-.2)
