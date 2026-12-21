extends Node3D

const Ink = preload("res://ink.gd")
const Suit = preload("res://flight_suit.gd")
const Finish = preload("res://surfaces/finish.gd")
const RigidBatch = preload("res://rigid_batch.gd")
# The team study's camera is 58 degrees vertical. Keep its silhouette as
# the player changes FOV, and shrink camera-local geometry for wall clearance.
const CARRY := {
	"grapple":Vector3(.19,-.205,-.415), "launcher":Vector3(.235,-.15,-.37),
	"sniper":Vector3(.18,-.175,-.39), "shotgun":Vector3(.16,-.14,-.32),
	"minigun":Vector3(.185,-.275,-.58), "revolver":Vector3(.15,-.115,-.36),
	"katana":Vector3(.18,-.152,-.58), "hammer":Vector3(.44,-.025,-.88)
}
const SIGHTS := {"shotgun":.069,"minigun":.21}
const RUBBER := Color("231e30")
const LEATHER := Color("594247")
const CUFF := {"Rogue":Color("af3830"),"Hacker":Color("ebe5de"),"Operator":Color("464559")}
const GOLD := Color("ffb721")
const BEACON_LIGHT = GOLD
const DISC_LIGHT = Suit.DISC_LIGHT
var kick := 0.
var swap := 0.
var fold := 0.
var stride := 0.
var hammer_motion := 0.
var fan_weight := 0.
var guard_weight := 0.
var draw_weight := 0.
var strike_age := 1.
var refund_phase := 1.
var previous := {}
var weapon := ""
var role := ""
var model: Node3D
var parts := {}
var rest := {}
var hands := {}
var sleeves := {}
var core := StandardMaterial3D.new()
var fabric := StandardMaterial3D.new()
var cartridge: MeshInstance3D
var aim_weight := 0.

func _init():
	hide()
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fabric.vertex_color_use_as_albedo = true
	fabric.vertex_color_is_srgb = true
	fabric.roughness = .72

func part(parent: Node3D, at: Vector3, size: Vector3, paint, bevel := .004) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = Finish.shell(size,bevel)
	if paint is Color:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = paint
		mat.roughness = .72
		item.material_override = mat
	else: item.material_override = paint
	item.position = at
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(item)
	return item

func panel(batch: RigidBatch, at: Vector3, size: Vector3, tint: Color, bevel := .004, angle := 0.):
	batch.append(Finish.shell(size,bevel),Transform3D(Basis(Vector3.BACK,angle),at),tint)

func rigid(batch: RigidBatch) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = batch.bake()
	item.material_override = fabric
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	return item

func glove(side: int):
	var hand := RigidBatch.new()
	var sleeve := RigidBatch.new()
	var plate: Color = CUFF[role]
	var skin := Color("e6ab86") if role == "Rogue" else RUBBER
	panel(hand,Vector3(.034*side,0,0),Vector3(.052,.103,.086),LEATHER,.012)
	panel(hand,Vector3(.058*side,.003,.003),Vector3(.018,.08,.065),plate)
	for i in 4:
		var y := .035-.023*i
		panel(hand,Vector3(0,y,-.029),Vector3(.079,.022,.038),RUBBER)
		panel(hand,Vector3(-.028*side,y,0),Vector3(.032,.022,.051),skin)
		panel(hand,Vector3(-.017*side,y,.022),Vector3(.04,.021,.022),skin)
		panel(hand,Vector3(.045*side,y,-.034),Vector3(.025,.016,.023),GOLD if role=="Operator" else plate)
	panel(hand,Vector3(.009*side,.018,.038),Vector3(.074,.034,.029),skin,.01,.49*side)
	panel(sleeve,Vector3(0,0,.37),Vector3(.13,.12,.58),plate,.029)
	panel(sleeve,Vector3(0,0,.1),Vector3(.103,.097,.20),RUBBER,.022)
	panel(sleeve,Vector3(0,0,.083),Vector3(.112,.106,.08),LEATHER,.013)
	panel(sleeve,Vector3(0,0,.055),Vector3(.115,.11,.012),GOLD)
	for i in 3:
		sleeve.append(Finish.shell(Vector3(.10,.012,.016),.004),
			Transform3D(Basis(Vector3.UP,-.38*side),Vector3(0,.062,.22+i*.035)),GOLD if role=="Operator" else RUBBER)
	hands[side] = rigid(hand)
	sleeves[side] = rigid(sleeve)
	# The charge indicator is the only sleeve panel that changes colour.
	part(sleeves[side],Vector3(0,0,.13),Vector3(.124,.12,.018),core)

func fit_weapon(key: String, pilot: String):
	if weapon == key and role == pilot: return
	if model: model.free()
	weapon = key
	if role != pilot or hands.is_empty():
		role = pilot
		for side in [-1,1]:
			if hands.has(side):
				hands[side].free()
				sleeves[side].free()
			glove(side)
	parts.clear()
	rest.clear()
	model = Ink.equipment(key)
	add_child(model)
	for node in model.find_children("*","MeshInstance3D",true,false):
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for key_name in ["Cylinder","Hammer","Pump","Reel","Rotor","GripL","GripR"]:
		var node := model.find_child(key_name,true,false) as Node3D
		if node:
			parts[key_name] = node
			rest[key_name] = node.transform
	if key == "revolver":
		cartridge = part(model,Vector3.ZERO,Vector3(.045,.015,.015),GOLD)
		cartridge.hide()

func present(dt: float, info: Dictionary, options: Dictionary,
		fov: float, tint: Color, hp: float, velocity: Vector3, slot: int, boost_lethal: bool,
		pilot := "Hacker", aiming := false):
	var next: String = Ink.weapon_key(info.get("weapon","Grapple"))
	if info.is_empty(): info = {"slot":slot-1,"reload":0,"ammo":hp,"capacity":100}
	if not previous.is_empty():
		if previous.slot != info.slot or previous.get("weapon","") != info.get("weapon",""):
			swap = 1.
			kick = 0.
		elif next == "hammer" and info.cooldown > previous.cooldown: hammer_motion = 1.
		elif next == "revolver" and info.get("refund_seq",0)>previous.get("refund_seq",0):
			kick = 1.
			strike_age = 0.
			refund_phase = 1. if info.get("refund_fan",false) else 0.
		elif info.ammo < previous.ammo:
			kick = 1.
			strike_age = 0.
	previous = info
	var reduced: bool = options.reduced
	kick = 0. if reduced else maxf(0.,kick-dt*4.5)
	swap = 0. if reduced else move_toward(swap,0.,dt/.28)
	var dip := smoothstep(0.,.34,1.-swap)*smoothstep(0.,.66,swap)
	if swap <= .66 or not model or weapon=="katana" or next=="grapple": fit_weapon(next,pilot)
	var progress: float = 1.-info.reload/info.reload_duration if info.reload>0 else 0.
	fold = 0. if reduced else move_toward(fold,smoothstep(0.,.22,progress)*(1.-smoothstep(.78,1.,progress)),dt*12.)
	var bob := 0. if reduced else minf(1.,velocity.length()/9.)
	stride += dt*minf(velocity.length(),10.)
	var extent := tan(deg_to_rad(.5*fov))/tan(deg_to_rad(29.))
	scale = Vector3(extent,extent,1)*.25
	position = Vector3(sin(stride)*bob*.0015,-.095*dip+.0015*bob*cos(2*stride),.012*kick)
	rotation = Vector3(kick*.12-dip*.36,.21*fold,.65*fold)
	core.albedo_color = Color("ff604c") if boost_lethal or info.ammo <= 0 else tint
	if info.get("beacon_loaded",false) or info.get("disc_active",false): core.albedo_color = GOLD
	if options.dim: core.albedo_color = core.albedo_color.darkened(.35)
	var at: Vector3 = CARRY[weapon]
	aim_weight = move_toward(aim_weight,float(aiming and SIGHTS.has(weapon)),dt*12.)
	at = at.lerp(Vector3(0,-SIGHTS.get(weapon,.1),-.22 if weapon=="shotgun" else at.z),aim_weight)
	var axis := at.direction_to(Vector3(0,0,-12))
	model.transform = Transform3D(Basis.looking_at(axis)*Basis(Vector3.UP,-PI/2),at)
	var release := 0.
	var slap := 0.
	if weapon=="minigun" and not reduced: parts.Rotor.rotation.x += dt*info.get("charge",0.)*18.
	if weapon=="shotgun": parts.Pump.position.x = rest.Pump.origin.x+.1*sin(kick*PI)
	if weapon=="grapple":
		if aiming and not reduced: parts.Reel.rotation.z += dt*8.
		if info.has("strike_time") and not reduced:
			var t: float = info.strike_time
			var reach := smoothstep(0.,.07,t)-smoothstep(.09,.32,t)
			position += Vector3(-.03,.01,-.16)*reach
			rotation += Vector3(.18,.23,-.44)*reach
	if weapon=="hammer":
		hammer_motion = maxf(0.,hammer_motion-dt/.38)
		var swing := sin(PI*hammer_motion)*(.25 if reduced else 1.)
		model.rotation = Vector3(-.3-swing*1.1,-.35,.16+.72*swing)
		model.position.x -= .3*swing
	if weapon=="revolver":
		var fanning: bool = info.get("fanning",false)
		var ready: bool = info.reload==0 and (fanning or info.get("fan",0)>0)
		fan_weight = move_toward(fan_weight,float(ready),dt*8.)
		var cycle := strike_age/(.08333 if fanning else .24)
		var cock := smoothstep(.19,.74,cycle)
		if fanning and not reduced: slap = sin(PI*clampf((cycle-.08)/.89,0.,1.))
		parts.Hammer.rotation.z = -.62*cock
		parts.Cylinder.position.z = -.09*fold
		parts.Cylinder.rotation.x = 0. if reduced else TAU*((info.ammo+1.-cock)/6.+progress)
		rotation.z -= .24*fan_weight
		strike_age += dt
		refund_phase = 1. if ready or reduced or info.reload>0 else minf(1.,refund_phase+dt/.2)
		cartridge.visible = refund_phase<1.
		cartridge.position = Vector3(.13,.015,-.06).lerp(Vector3(-.07,.015,0),refund_phase)
	if weapon=="katana":
		var b: Dictionary = info.get("blade",{})
		guard_weight = move_toward(guard_weight,float(b.get("guard",false)),dt*13.)
		draw_weight = move_toward(draw_weight,info.get("charge",0.),dt*7.)
		model.position += Vector3(.15*draw_weight-.18*guard_weight,.06*draw_weight,0)
		# The blade runs along local -X. Bring the point in toward the sightline.
		var yaw := lerpf(.08,.37,draw_weight)
		model.rotation = Vector3(0,-PI/2+lerpf(yaw,.85,guard_weight),0)
		model.rotate_object_local(Vector3.BACK,-lerpf(.42,.88,maxf(guard_weight,draw_weight)))
		model.rotate_object_local(Vector3.RIGHT,.48)
		if not reduced and b.get("follow",0)>0:
			var motion := Suit.blade_motion(b)
			var direction: Vector3 = (motion.across+Vector3(0,.36,-motion.forward)).normalized()
			release = motion.release
			model.position = model.position.lerp(Vector3(0,-.11,-.29)+motion.orbit*.37,motion.weight)
			model.quaternion = model.quaternion.slerp(Quaternion(Vector3.LEFT,direction),motion.weight)
	for side in [-1,1]:
		var hand: Node3D = hands[side]
		var sleeve: Node3D = sleeves[side]
		var marker := "GripR" if side==1 else "GripL"
		hand.visible = marker in parts or (weapon=="revolver" and fan_weight>.01)
		sleeve.visible = hand.visible
		if not hand.visible: continue
		hand.rotation = Vector3.ZERO
		if marker in parts: hand.position = model.transform*parts[marker].position
		if side == -1:
			if weapon=="shotgun": hand.position.z += .1*sin(kick*PI)
			if weapon=="minigun": hand.rotation.z = PI/2
			if weapon in ["sniper","shotgun","launcher","grapple"]: hand.rotation.x = 1.25
			if weapon=="revolver":
				hand.position = model.position+Vector3(-.33,-.34,0).lerp(Vector3(-.04,.058-.06*slap,.025),fan_weight)
				hand.rotation.z = -PI/2
		if weapon=="katana":
			# Keep the finger row parallel to the handle throughout the cut.
			hand.quaternion = Quaternion(Vector3.BACK,model.basis.x.normalized()) * Quaternion(Vector3.RIGHT,PI/2)
			if side<0: hand.position = hand.position.lerp(Vector3(-.32,-.23,-.41),release)
		sleeve.position = hand.position + Vector3(.032*side,-.018,.017)
		var elbow := Vector3(side*.53,-.46,-.11)
		sleeve.basis = Basis.looking_at(sleeve.position-elbow)
