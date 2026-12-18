extends Node3D
# The suit follows the pilot's replicated stance. Collision lives on the pilot.
const Utility = preload("res://movement_utility.gd")
const Finish = preload("res://surfaces/finish.gd")
const CLOTH = Color("514986")
const HEM = Color("8178bd")
const STEEL = Color("445471")
const INK = Color("131b2c")
const IVORY = Color("deeaff")
const COLORS = [Color("53f5ff"), Color("ff925f")]
var paints := {}
static var padding: ArrayMesh
static var hard_shell: ArrayMesh
var role: String
var team: int
const BLINK_LIGHT := Color("ff56de")
const BLINK_SECONDS := preload("res://team_combat.gd").BLINK_SECONDS
var focus: Node3D
var sword: Node3D
var steel: Node3D
var spine := Node3D.new()
var legs := []
var knees := []
var boots := []
var arms := []
var wings := []
var seams := StandardMaterial3D.new()
var outline := ShaderMaterial.new()
var panels := []
var stride := 0.0
var wall_lean := Vector3.ZERO
var spread := 0.0
var highlight := ShaderMaterial.new()
var overlay: Material
var pulse_seq := 0
var redirect_seq := 0
var flare := 0.0

func _init(data: Dictionary):
	role = data.role
	team = data.team
	position = data.position
	pulse_seq = data.pulse_seq
	redirect_seq = data.redirect_seq
	outline.shader = preload("res://rim.gdshader")
	highlight.shader = preload("res://beacon_outline.gdshader")
	outline.set_shader_parameter("team", COLORS[team])
	seams.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	seams.albedo_color = COLORS[team]
	add_child(spine)
	var heavy := role == "Operator"
	var slim := role == "Rogue"
	var hoodie := role == "Hacker"
	var width := 0.78 if heavy else (0.43 if slim else 0.52)
	if hoodie:
		_hoodie()
	else:
		plate(spine, Vector3(0,0.1,0), Vector3(width,0.6,0.36), INK)
		plate(spine, Vector3(0,0.28,0), Vector3(width+0.04,0.31,0.44), IVORY)
		plate(spine, Vector3(0,0.59,0), Vector3(0.39,0.41,0.39), STEEL if heavy else INK)
		plate(spine, Vector3(0,0.62,-0.08), Vector3(0.4,0.08 if slim else 0.12,0.32), COLORS[team])
		plate(spine, Vector3(0,.725,0), Vector3(.41,.21,.43), IVORY)
		plate(spine,Vector3(0,.685,-.18),Vector3(.37,.035,.145),STEEL)
		plate(spine,Vector3(0,.534,-.175),Vector3(.16,.11,.105),STEEL)
		for i in 3:
			plate(spine,Vector3((i-1)*.038,.54,-.231),Vector3(.016,.062,.014),INK)
		plate(spine,Vector3(0,-.108,0),Vector3(width*.92,.105,.456),INK)
		plate(spine,Vector3(0,-.108,-.23),Vector3(.126,.086,.055),STEEL)
		plate(spine,Vector3(0,-.108,-.258),Vector3(.074,.023,.014),COLORS[team])
	if heavy:
		plate(spine,Vector3(0,.42,0),Vector3(.67,.17,.58),STEEL)
		plate(spine,Vector3(0,.26,0),Vector3(.8,.3,.58),STEEL)
		for i in 3:
			plate(spine,Vector3(0,.09-.105*i,-.04),Vector3(.65-.045*i,.13,.48),STEEL if i != 1 else INK)
	plate(spine,Vector3(0,0.29,0.24),Vector3(0.37,0.45,0.18),STEEL)
	for s in [-1,1]:
		# Fitted jaw guards, ear seals and hinged shoulder inserts.
		if not hoodie:
			plate(spine,Vector3(.145*s,.55,-.115),Vector3(.086,.155,.17),IVORY,-s*.27)
			plate(spine,Vector3(.193*s,.62,0),Vector3(.128,.055,.128),INK,.5*PI)
			plate(spine,Vector3(.219*s,.62,0),Vector3(.075,.02,.075),COLORS[team],.5*PI)
		else:
			plate(spine,Vector3(.195*s,.26,-.177),Vector3(.083,.39,.12),INK,s*.26)
		if heavy:
			plate(spine,Vector3(s*.18,.28,-.21),Vector3(.37,.24,.27),IVORY,s*.25)
			plate(spine,Vector3(s*.15,.29,-.34),Vector3(.06,.18,.04),COLORS[team],s*.32)
			plate(spine,Vector3(s*.26,.23,.22),Vector3(.21,.49,.23),IVORY)
		if slim:
			plate(spine,Vector3(0.16*s,0.72,0.22),Vector3(0.12,0.14,0.5),IVORY).rotation.x = -0.48
		if slim: plate(spine,Vector3(s*0.105,0.3,-0.205),Vector3(0.065,0.19,0.06),COLORS[team],s*0.78 if team == 0 else 0)
		var arm := joint(spine,arms,Vector3(s*width*0.57,0.31,0))
		if heavy:
			plate(arm,Vector3(0,-.16,0),Vector3(.32,.48,.35),INK)
			plate(arm,Vector3.ZERO,Vector3(.49,.38,.55),STEEL,s*.22)
			plate(arm,Vector3(0,.11,0),Vector3(.51,.18,.59),IVORY,s*.22)
			plate(arm,Vector3(0,-.03,0),Vector3(.5,.05,.57),COLORS[team],s*.22)
			plate(arm,Vector3(0,-.38,-.13),Vector3(.31,.32,.44),STEEL).rotation.x = -.25
			plate(arm,Vector3(0,-.4,-.26),Vector3(.29,.24,.23),IVORY).rotation.x = -.25
		elif hoodie:
			plate(arm,Vector3(0,-.12,0),Vector3(.3,.49,.32),CLOTH,s*.11)
			plate(arm,Vector3(0,-.35,-.08),Vector3(.25,.23,.35),CLOTH).rotation.x = -.34
			plate(arm,Vector3(0,-.43,-.16),Vector3(.21,.095,.23),HEM)
			plate(arm,Vector3(0,-.5,-.19),Vector3(.17,.14,.19),INK)
			plate(arm,Vector3(0,-.12,0),Vector3(.31,.05,.34),COLORS[team],s*.11)
		else:
			plate(arm,Vector3(0,-0.16,0),Vector3(0.18,0.42,0.22),INK)
			plate(arm,Vector3.ZERO,Vector3.ONE*0.23,STEEL,s*0.22)
			plate(arm,Vector3(0,0.04,0),Vector3(0.24,0.055,0.26),COLORS[team],s*0.22)
			plate(arm,Vector3(0,-0.37,-0.125),Vector3(0.18,0.2,0.36),IVORY).rotation.x = -0.25
		var fist := Vector3(0,-.49,-.31) if heavy else Vector3(0,-.46,-.2)
		if hoodie: fist.y -= .06
		var grip := 1.32 if heavy else 1.
		plate(arm,fist,Vector3(.16,.18,.19)*grip,INK)
		plate(arm,fist+Vector3(-.072*s,0,-.068)*grip,Vector3(.078,.13,.089)*grip,STEEL,s*.36)
		for digit in 3:
			plate(arm,fist+Vector3((digit-1)*.048,-.013,-.084)*grip,Vector3(.045,.095,.042)*grip,STEEL)
		var leg := joint(spine,legs,Vector3((.18 if heavy else .145)*s,-.105,0))
		if heavy: leg.scale = Vector3(1.35,1.06,1.3)
		plate(leg,Vector3(0,-0.185,0),Vector3(0.24,0.38,0.27),STEEL)
		plate(leg,Vector3(.05*s,-.185,-.085),Vector3(.19,.26,.135),IVORY,s*.09)
		plate(leg,Vector3(.05*s,-.115,-.094),Vector3(.196,.025,.135),COLORS[team],s*.09)
		var knee := joint(leg,knees,Vector3(0,-.35,0))
		plate(knee,Vector3(0,.01,-.12),Vector3(.21,.16,.17),STEEL)
		plate(knee,Vector3(0,0,-.206),Vector3(.105,.033,.02),INK)
		plate(knee,Vector3(0,-.14,0),Vector3(.215,.41,.25),INK)
		plate(knee,Vector3(0,-.10,-.06),Vector3(.22,.32,.23),IVORY)
		plate(knee,Vector3(0,-.19,-.157),Vector3(.06,.16,.05),STEEL)
		var ankle := joint(knee,boots,Vector3(0,-.35,0))
		plate(ankle,Vector3(0,0,-.05),Vector3(.23,.17,.37),STEEL)
		plate(ankle,Vector3(0,-.051,-.08),Vector3(.244,.075,.405),INK)
		plate(ankle,Vector3(0,.014,-.18),Vector3(.22,.095,.17),IVORY)
		var wing := joint(spine,wings,Vector3(0.16*s,0.31,0.32))
		plate(wing,Vector3(s*0.4,0,0),Vector3(0.88,0.13,0.18),INK)
		for j in 3:
			var at := Vector3(s*(0.59+0.32*j),0,0.14+0.09*j)
			var span := 0.82-0.09*j
			plate(wing,at,Vector3(span,0.07,0.49-j*0.06),IVORY if j != 1 else STEEL).rotation.y = -s*0.45
			plate(wing,at+Vector3(0,0,0.16),Vector3(span,0.085,0.055),COLORS[team]).rotation.y = -s*0.45

	if slim:
		focus = blink_focus(spine)
		focus.position = Vector3(0,.28,-.5)
		sword = Node3D.new()
		spine.add_child(sword)
		sword.hide()
		steel = Node3D.new()
		sword.add_child(steel)
		sword.position = Vector3(.42,.02,-.46)
		plate(steel,Vector3(0,.6,0),Vector3(.069,1.22,.038),IVORY)
		plate(steel,Vector3(-.03,.6,0),Vector3(.022,1.23,.04),COLORS[team])
		plate(steel,Vector3.ZERO,Vector3(.24,.036,.14),STEEL)
		plate(steel,Vector3(0,-.12,0),Vector3(.05,.24,.05),INK)

func _hoodie():
	plate(spine,Vector3(0,.07,-.253),Vector3(.018,.47,.022),INK)
	var torso := plate(spine,Vector3(0,.085,0),Vector3(.67,.64,.52),CLOTH)
	plate(spine,Vector3(0,-.22,0),Vector3(.56,.09,.44),HEM)
	plate(spine,Vector3(0,-.07,-.205),Vector3(.46,.18,.13),HEM).rotation.z = PI
	plate(spine,Vector3(0,.39,0),Vector3(.68,.18,.59),CLOTH)
	plate(spine,Vector3(0,.61,-.08),Vector3(.365,.36,.38),Color("090e1e"))
	for side in [-1,1]:
		plate(spine,Vector3(side*.08,.62,-.256),Vector3(.105,.045,.05),COLORS[team],side*.14)
		plate(spine,Vector3(side*.107,.24,-.257),Vector3(.019,.28,.019),IVORY,side*.12)
		plate(spine,Vector3(side*.124,.1,-.257),Vector3(.031,.055,.031),COLORS[team])
	# Loft a peaked hood from the back through the brow and into the face opening.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	var previous := PackedVector3Array()
	for section in [Vector3(.09,.09,.29),Vector3(.24,.24,.2),Vector3(.3,.3,-.07),Vector3(.26,.28,-.31),Vector3(.205,.215,-.3),Vector3(.17,.19,-.13)]:
		var ring := PackedVector3Array()
		for i in 12:
			var a := TAU*i/12.
			var y := cos(a)
			ring.append(Vector3(sin(a)*section.x*(1.-.18*y),.63+y*section.y,section.z-.06*y))
		if previous.is_empty():
			for i in 12:
				for v in [Vector3(0,.63,.29),ring[i],ring[(i+1)%12]]:
					surface.add_vertex(v)
		else:
			for i in 12:
				var j := (i+1)%12
				for v in [previous[i],ring[i],ring[j],previous[i],ring[j],previous[j]]:
					surface.add_vertex(v)
		previous = ring
	surface.generate_normals()
	var hood := MeshInstance3D.new()
	hood.mesh = surface.commit()
	hood.material_override = torso.material_override
	spine.add_child(hood)
	panels.append(hood)

func joint(root, list: Array, at: Vector3) -> Node3D:
	var node := Node3D.new()
	root.add_child(node)
	node.position = at
	list.append(node)
	return node

# Rounded rectangular cross-sections with a narrower cuff and rolled upper lip.
static func contour(exponent: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous := PackedVector3Array()
	for level in [Vector2(-.5,.001),Vector2(-.49,.32),Vector2(-.38,.42),Vector2(.17,.5),Vector2(.36,.49),Vector2(.48,.39),Vector2(.5,.001)]:
		var ring := PackedVector3Array()
		for i in 16:
			var angle := TAU*i/16
			var x := cos(angle)
			var z := sin(angle)
			ring.append(Vector3(signf(x)*pow(absf(x),exponent)*level.y,level.x,signf(z)*pow(absf(z),exponent)*level.y))
		if previous:
			for i in 16:
				var j := (i+1)%16
				for point in [previous[i],previous[j],ring[j],previous[i],ring[j],ring[i]]:
					surface.add_vertex(point)
		previous = ring
	surface.index()
	surface.generate_normals()
	return surface.commit()

func plate(root, at: Vector3, dimensions: Vector3, tint: Color, roll := 0.0) -> MeshInstance3D:
	if padding == null:
		padding = contour(.84)
		hard_shell = contour(.53)
	var model := MeshInstance3D.new()
	model.mesh = padding if tint in [CLOTH,INK,HEM] else hard_shell
	model.position = at
	model.rotation.z = roll
	model.scale = dimensions
	if tint == COLORS[team]:
		model.material_override = seams
	else:
		if not paints.has(tint):
			var paint := StandardMaterial3D.new()
			paint.albedo_color = tint
			var fabric := tint == CLOTH or tint == HEM
			Finish.coat(paint,2.5 if fabric else 1.2,fabric)
			paints[tint] = paint
		model.material_override = paints[tint]
	root.add_child(model)
	panels.append(model)
	return model

# The trail runs from -axis to +axis. Reach full extension before recovering.
static func blade_motion(b: Dictionary) -> Dictionary:
	var phase := 1.-maxf(b.swing,b.dash)
	var follow: float = b.get("follow",float(phase < 1.))
	var link: float = b.get("link",0.)
	var blend := smoothstep(0.,.18,phase)
	var weight := lerpf(link,1.,blend)*follow
	var release := lerpf(link,1.,smoothstep(0.,.14,phase))*follow
	var axis := preload("res://team_combat.gd").cut_axis(Vector3.FORWARD,b.cut)
	if link > 0. and blend < 1.:
		var previous := preload("res://team_combat.gd").cut_axis(Vector3.FORWARD,b.cut-1)
		axis = (-previous).slerp(axis,blend)
	# Torso leads the sword through the cut, then drops the hand on recovery.
	var settle := smoothstep(.69,1.,phase)
	var turn := lerpf(-1.06+.40*link,1.06,smoothstep(.15,.65,phase))-.40*settle
	var angle := lerpf(-1.+.32*link,1.,smoothstep(.20,.70,phase))-.32*settle
	var orbit := axis*sin(turn)+Vector3.FORWARD*cos(turn)
	return {"weight":weight,"release":release,"orbit":orbit,"turn":turn*axis,
		"flip":(1.-blend) if link > 0 else 0.,"drop":4.*weight*(1.-weight) if phase >= .7 or link > 0 else 0.,"across":axis*sin(angle),"forward":cos(angle),
		"tangent":axis*cos(angle)-Vector3.FORWARD*sin(angle)}

# Local +Y follows the length of the sword. Roll the sharpened -X edge
# toward the tangent to the arc, independently of the two wrist anchors.
const READY_ROLL := -1.18
static func edge_roll(direction: Vector3, motion: Dictionary) -> float:
	var local: Vector3 = Quaternion(Vector3.UP,direction).inverse()*motion.tangent
	return lerp_angle(READY_ROLL,atan2(local.z,-local.x)+PI*motion.flip,motion.weight)

# Both views use the same floating diamond and halo between the gauntlets.
static func focus_size(elapsed: float, gather: float, reduced: bool) -> float:
	return 1. if reduced else maxf(.001,gather)*(.74+.26*elapsed/BLINK_SECONDS)

static func blink_focus(parent: Node3D) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	for rim in [false,true]:
		var part := MeshInstance3D.new()
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.albedo_color = BLINK_LIGHT if rim else Color("ffe6fc")
		part.material_override = paint
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if rim:
			var ring := TorusMesh.new()
			ring.inner_radius = .85
			ring.outer_radius = 1.
			part.mesh = ring
			part.rotation.x = PI/2
		else:
			part.mesh = BoxMesh.new()
			part.scale = Vector3.ONE*.67
			part.rotation.z = PI/4
		node.add_child(part)
	node.hide()
	return node

func pose(p: Dictionary, dt: float, show_outline: bool, reduced: bool, amplified := false):
	var paint: Material = highlight if amplified else (outline if show_outline else null)
	if overlay != paint:
		overlay = paint
		for panel in panels: panel.material_overlay = overlay
	if p.freeze > 0 or position.distance_to(p.position)>5: position = p.position
	position = position.lerp(p.position,1-exp(-32*dt))
	rotation.y = lerp_angle(rotation.y,p.yaw,1-exp(-30*dt))
	var frozen: bool = p.freeze>0
	outline.set_shader_parameter("frozen",frozen)
	var wall: Vector3 = p.get("wall_normal",Vector3.ZERO)
	var running: bool = not wall.is_zero_approx() and not p.deployed
	var stride_weight := minf(1,p.velocity.length()/8) if (p.ground or running) and not frozen else 0.0
	if not frozen: stride += dt*(1.-float(p.get("slow",0.)))*14*stride_weight
	if not frozen or not p.deployed:
		spread = move_toward(spread,float(p.deployed),dt*6)
	var low: bool = p.get("crouched",false)
	spine.position.y = sin(stride*2)*0.03*stride_weight - (preload("res://pilot.gd").CROUCH_DROP if low else 0.)
	# Start from neutral on every axis so diagonal cuts cannot accumulate roll.
	spine.rotation = Vector3(-.77*spread-.12*stride_weight,0,0)
	# Keep the boots toward the wall even when the pilot looks across it.
	wall_lean = wall_lean.move_toward(wall if running else Vector3.ZERO,dt*8.)
	if not wall_lean.is_zero_approx():
		var local_wall := transform.basis.inverse()*wall_lean
		var tilt := Quaternion(Vector3.UP,(Vector3.UP+local_wall*.65).normalized())
		spine.quaternion = tilt*spine.quaternion

	for i in 2:
		var s := -1 if i == 0 else 1
		var swing := sin(stride)*stride_weight*s
		legs[i].rotation.x = 1.23+swing*.25 if low else swing*.62
		knees[i].rotation.x = -2.46 if low else 0.
		boots[i].rotation.x = 1.23 if low else 0.
		arms[i].rotation = Vector3(0.31-swing*0.39,0,s*(0.87 if frozen else 0.22))
		wings[i].scale = Vector3(lerpf(1.,Utility.WING_SCALE,spread),1.,1.+.3*spread)
		wings[i].rotation.z = s*lerpf(-1.49,Utility.WING_RISE,spread)
		if not frozen:
			wings[i].rotation.x = spread*(asin(clampf(p.axis.y,-1,1))*signf(-p.axis.dot(transform.basis.z))-spine.rotation.x)
	if role == "Rogue":
		var channel: bool = p.get("casting","") == "Blink"
		sword.visible = not channel and p.has("blade")
		if sword.visible:
			var b: Dictionary = p.blade
			sword.position = Vector3(-.17 if b.guard else 0.,.02,-.45)
			sword.rotation = Vector3(-.52 if b.guard else -1.1,0,-1.18 if b.guard else 0.)
			steel.rotation.y = READY_ROLL
			var release := 0.
			if not reduced:
				sword.rotation.z -= .58*sin(PI*b.parry)
				var motion := blade_motion(b)
				var weight: float = motion.weight
				release = motion.release
				var direction: Vector3 = motion.across + Vector3.FORWARD*motion.forward
				var turn := Basis.from_euler(Vector3(.52*motion.turn.y,-.80*motion.turn.x,0))
				var rest := spine.quaternion
				spine.quaternion = rest.slerp(rest*turn.get_rotation_quaternion(),weight)
				var grip: Vector3 = Vector3(.13,.22,0)+motion.orbit*.62
				sword.position = sword.position.lerp(turn.inverse()*grip,weight)
				sword.position.y -= motion.drop*.12
				steel.rotation.y = edge_roll(direction,motion)
				var cut := turn.get_rotation_quaternion().inverse()*Quaternion(Vector3.UP,direction)
				sword.quaternion = sword.quaternion.slerp(cut,weight)
			for i in 2:
				var hand := Vector3(0,-.2+.14*i,0)
				var target := sword.transform*hand
				if i == 0: target = target.lerp(Vector3(-.59,-.04,.07),release)
				var reach: Vector3 = target-arms[i].position
				var forearm := Vector3(0,-.37,-.125)
				arms[i].quaternion = Quaternion(forearm.normalized(),reach.normalized())
				arms[i].scale = Vector3(1,clampf(reach.length()/forearm.length(),.78,1.85),1)
		else:
			for arm in arms: arm.scale = Vector3.ONE
		focus.visible = channel
		if channel:
			var elapsed: float = BLINK_SECONDS-p.windup
			var lift := 1. if reduced else smoothstep(0.,.48,elapsed)
			var gather := 1. if reduced else smoothstep(.22,.85,elapsed)
			focus.scale = Vector3.ONE*.115*focus_size(elapsed,gather,reduced)
			for i in 2:
				var target := Vector3((2*i-1)*lerpf(.28,.145,gather),.28,-.46)
				var reach: Vector3 = target-arms[i].position
				var raised := Quaternion(Vector3(0,-.46,-.2).normalized(),reach.normalized())
				arms[i].quaternion = arms[i].quaternion.slerp(raised,lift)
	flare = maxf(0,flare-dt)
	var tint: Color = COLORS[team]
	if p.armor>0:
		tint = Color("fff459") if p.armor>0.5 else Color("ffa933")
	elif p.recovery>0: tint = tint.lerp(Color("ff6621"),p.recovery/4.0)
	elif p.shield>0: tint = Color.WHITE
	if flare>0 and not reduced: tint = tint.lerp(Color.WHITE,flare*6)
	seams.albedo_color = tint
