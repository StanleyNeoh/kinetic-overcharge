extends Node3D

const Assets = preload("res://assets.gd")
const Suit = preload("res://flight_suit.gd")
const Finish = preload("res://surfaces/finish.gd")
const PilotRig = preload("res://pilot_rig.gd")
# The team study's camera is 58 degrees vertical. Keep its silhouette as
# the player changes FOV, and shrink camera-local geometry for wall clearance.
const CARRY := {
	"mirage":Vector3(.16,-.145,-.35),
	"marksman":Vector3(.17,-.167,-.38),"autocannon":Vector3(.21,-.19,-.44),
	"demolisher":Vector3(.205,-.17,-.42), "fangs":Vector3(0,-.165,-.435),
	"grapple":Vector3(.19,-.205,-.415), "launcher":Vector3(.235,-.15,-.37),
	"sniper":Vector3(.18,-.175,-.39), "shotgun":Vector3(.16,-.14,-.32),
	"minigun":Vector3(.185,-.275,-.58), "revolver":Vector3(.15,-.115,-.36),
	"katana":Vector3(0,-.195,-.63), "hammer":Vector3(.44,-.025,-.88)
}
const SIGHTS := {"marksman":.104,"autocannon":.14,"demolisher":.14,"revolver":.094,"shotgun":.069,"minigun":.21}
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
var skin := ""
var role := ""
var model: Node3D
var parts := {}
var rest := {}
var hands := {}
var sleeves := {}
var core := StandardMaterial3D.new()
var arms: Skeleton3D
var sleeve_skin: Skin
var full_gloves: Mesh
var sword_gloves: ArrayMesh
var wrist_poses := {}
var cartridge: MeshInstance3D
var frontier_steel: StandardMaterial3D
var mine_lights: Array[StandardMaterial3D] = []
var aim_weight := 0.

func _init():
	hide()
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for side in [-1,1]:
		hands[side] = Node3D.new()
		sleeves[side] = Node3D.new()
		add_child(hands[side])
		add_child(sleeves[side])
		part(sleeves[side],Vector3(0,0,.085),Vector3(.083,.083,.035),Color("292132"),.014)
		part(sleeves[side],Vector3(0,.042,.085),Vector3(.048,.007,.023),GOLD,.003)
		part(sleeves[side],Vector3(0,.046,.085),Vector3(.036,.005,.013),core,.002)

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

# Fraction of the forearm from the wrist to the rolled jacket sleeve.
const KATANA_SLEEVE_REACH := {1:.78,-1:.59}

# Rogue's sleeve already has a cuff with a light. Fit it to the first-person
# forearm and turn the display toward the camera. Leave the shared rig alone.
func fit_rogue_cuffs():
	var jacket: MeshInstance3D = arms.get_node("Sleeves")
	for surface in jacket.mesh.get_surface_count():
		if jacket.mesh.surface_get_material(surface).resource_name=="Warning yellow":
			jacket.set_surface_override_material(surface,core)
	var skin := sleeve_skin.duplicate() as Skin
	for i in skin.get_bind_count():
		var bone := skin.get_bind_bone(i)
		if bone<0: bone = arms.find_bone(skin.get_bind_name(i))
		var key := arms.get_bone_name(bone)
		if key not in [&"forearm.R",&"forearm.L"]: continue
		var side := 1 if key==&"forearm.R" else -1
		var fit := Basis(Vector3.UP,side*.9)*Basis.from_scale(Vector3(.75,1,.75))
		var offset := Vector3.ZERO
		if weapon=="katana":
			# Bring both rolled sleeves into frame, keeping each cuff at its wrist.
			var wrist := arms.find_bone("wrist"+key.right(2))
			var length := arms.get_bone_rest(wrist).origin.length()
			var reach: float = KATANA_SLEEVE_REACH[side]
			fit.y *= reach
			offset.y = length*(1.-reach)
		skin.set_bind_pose(i,Transform3D(fit,offset)*skin.get_bind_pose(i))
	jacket.skin = skin

# The close grip only shows the glove backs and a little of each thumb.
# Keep the skinned forearms and thumbs on the same rig. Filter the exposed
# finger faces once, without editing the shared class mesh.
func katana_gloves(skin: Skin) -> ArrayMesh:
	var fingers := {}
	for i in skin.get_bind_count():
		var bone := skin.get_bind_bone(i)
		var key: String = arms.get_bone_name(bone) if bone>=0 else skin.get_bind_name(i)
		if key.begins_with("finger") and not key.begins_with("finger1"):
			fingers[i] = true
	var result := ArrayMesh.new()
	for surface in full_gloves.get_surface_count():
		var material := full_gloves.surface_get_material(surface)
		var data := full_gloves.surface_get_arrays(surface)
		if material.resource_name=="Ink | skin" or material.resource_name.begins_with("Crease"):
			var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
			var stride: int = bones.size()/data[Mesh.ARRAY_VERTEX].size()
			var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
			var hidden := PackedByteArray()
			hidden.resize(data[Mesh.ARRAY_VERTEX].size())
			for k in bones.size():
				if weights[k]>0 and bones[k] in fingers: hidden[k/stride] = 1
			var keep := PackedInt32Array()
			for j in range(0,indices.size(),3):
				if hidden[indices[j]] or hidden[indices[j+1]] or hidden[indices[j+2]]: continue
				for k in 3: keep.append(indices[j+k])
			if keep.is_empty(): continue
			data[Mesh.ARRAY_INDEX] = keep
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		result.surface_set_material(result.get_surface_count()-1,material)
	return result

# Orient the palm from the knuckles, then curl the fingers around the grip.
func fit_glove(side: int, suffix: String):
	var wrist := arms.get_bone_global_rest(arms.find_bone("wrist"+suffix))
	var index := arms.get_bone_global_rest(arms.find_bone("finger2-1"+suffix))
	var pinky := arms.get_bone_global_rest(arms.find_bone("finger5-1"+suffix))
	var middle := arms.get_bone_global_rest(arms.find_bone("finger3-1"+suffix))
	var along := wrist.origin.direction_to(middle.origin)
	var across := index.origin.direction_to(pinky.origin).slide(along).normalized()
	var frame := Basis(across.cross(along),-across,-along)
	var sword := weapon in ["katana","fangs"]
	var length := SWORD_PALM_LENGTH if sword else .077
	var palm := frame.inverse()*wrist.basis*(length/wrist.origin.distance_to(middle.origin))
	if sword:
		fit_sword_grip(side,suffix,palm)
		return
	wrist_poses[side] = Transform3D(palm,Vector3(.033*side,0,.05))
	for finger in range(2,6):
		for link in 3:
			var bone := arms.find_bone("finger%d-%d%s"%[finger,link+1,suffix])
			var axis := arms.get_bone_global_rest(bone).basis.inverse()*(across*-side)
			arms.set_bone_pose_rotation(bone,arms.get_bone_pose_rotation(bone)*Quaternion(axis.normalized(),[.95,1.05,.65][link]))

# In hilt space +X runs toward the pommel and +Y faces the player.
# Lay each thumb across the wrap and turn the glove backs toward the player.
const SWORD_PALM_LENGTH := .092
const GRIP_ANGLES := [
	Vector3i(80,134,170), Vector3i(245,224,154), Vector3i(219,167,110),
	Vector3i(175,152,122), Vector3i(150,135,113)
]
const THUMB_SLOPE := Vector3(-.88,-.46,.14)
const FINGER_SLOPE := [-.36,.02,.46,1.45]

func sword_grip(side: int) -> Basis:
	# +Z runs from the middle knuckle through the wrist to the elbow.
	var outward := Vector3(.94,-.01,-.34*side).normalized()
	var across := Vector3(0,-1.13,-side).slide(outward).normalized()
	return Basis(outward.cross(across),-across,outward)

func fit_sword_grip(side: int, suffix: String, palm: Basis):
	# Pose in sword space once on equip. The wrist carries the entire grip
	# through guard, charge and slash without stretching the finger bones.
	var grip := sword_grip(side)
	var knuckle := Vector3(-.014,.034,-.018*side)
	var offset := knuckle+grip.z*SWORD_PALM_LENGTH
	wrist_poses[side] = Transform3D(palm,grip.inverse()*offset)
	arms.set_bone_global_pose(arms.find_bone("wrist"+suffix),Transform3D(grip*palm,offset))
	for digit in GRIP_ANGLES.size():
		for link in 3:
			var bone := arms.find_bone("finger%d-%d%s"%[digit+1,link+1,suffix])
			var pose := arms.get_bone_global_pose(bone)
			var angle := deg_to_rad(GRIP_ANGLES[digit][link])
			var slope: float = THUMB_SLOPE[link] if digit==0 else FINGER_SLOPE[digit-1]
			var direction := Vector3(slope,cos(angle),side*sin(angle))
			var turn := Quaternion(pose.basis.y.normalized(),direction.normalized())
			pose.basis = Basis(turn)*pose.basis
			# Distribute opposition down the thumb so its pad rests on the wrap.
			if digit==0: pose.basis *= Basis(Vector3.UP,-side*.46)
			arms.set_bone_global_pose(bone,pose)

func pose_arm(side: int, hand: Node3D, sleeve: Node3D, centered: float):
	var suffix := ".R" if side==1 else ".L"
	var upper := arms.find_bone("upperarm"+suffix)
	var forearm := arms.find_bone("forearm"+suffix)
	var wrist := arms.find_bone("wrist"+suffix)
	if not hand.visible:
		# Both arms share a skin. Fold the unused chain behind the camera.
		arms.set_bone_global_pose(upper,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.01),Vector3.BACK))
		return
	var wrist_pose: Transform3D = hand.transform*wrist_poses[side]
	var at := wrist_pose.origin
	var elbow := Vector3(side*.53,-.46,-.11)
	var outward := at.direction_to(elbow)
	# Align the forearm with the back of the hand at rest. Let the elbow
	# drop during cuts so the sleeve stays clear of the camera.
	if weapon=="katana": outward = outward.slerp(hand.basis.z,lerpf(.4,1.,centered))
	sleeve.transform = Transform3D(Basis.looking_at(-outward),at)
	elbow = at+outward*(.25 if weapon=="katana" else .31)
	var seam := elbow
	if role=="Rogue" and weapon=="katana": seam = at.lerp(elbow,KATANA_SLEEVE_REACH[side])
	PilotRig.fit_segment(arms,upper,forearm,seam+outward*.31,seam)
	PilotRig.fit_segment(arms,forearm,wrist,elbow,at)
	arms.set_bone_global_pose(wrist,wrist_pose)

func fit_weapon(key: String, pilot: String, selected := ""):
	if weapon == key and role == pilot and skin == selected: return
	skin = selected
	if model: model.free()
	weapon = key
	fan_weight = 0.
	if role != pilot:
		role = pilot
		if arms: arms.free()
		arms = PilotRig.limbs(role,["Gloves","Sleeves"])
		add_child(arms)
		full_gloves = arms.get_node("Gloves").mesh
		sword_gloves = null
		sleeve_skin = arms.get_node("Sleeves").skin
	if role=="Rogue":
		fit_rogue_cuffs()
		var gloves: MeshInstance3D = arms.get_node("Gloves")
		if key=="katana" and not sword_gloves: sword_gloves = katana_gloves(gloves.skin)
		gloves.mesh = sword_gloves if key=="katana" else full_gloves
	arms.reset_bone_poses()
	fit_glove(-1,".L")
	fit_glove(1,".R")
	parts.clear()
	rest.clear()
	mine_lights.clear()
	model = Assets.equipment(key,skin)
	add_child(model)
	if key=="katana":
		# Trio reference, ink-hands-ready-2. Stack both hands under the guard.
		model.find_child("GripR",true,false).position.x = .065
		model.find_child("GripL",true,false).position.x = .141
	for node in model.find_children("*","MeshInstance3D",true,false):
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if key == "revolver" and skin == "Frontier":
			# Keep the flutes readable in shadow without brightening other pilots' guns.
			for i in node.mesh.get_surface_count():
				var finish: StandardMaterial3D = node.mesh.surface_get_material(i)
				if finish.resource_name != "Ink Machined": continue
				if not frontier_steel:
					frontier_steel = finish.duplicate()
					frontier_steel.metallic = .1
					frontier_steel.albedo_color = Color(1.85,1.85,1.72)
					frontier_steel.emission_enabled = true
					frontier_steel.emission = Color("dadeff")
					frontier_steel.emission_energy_multiplier = .16
				node.set_surface_override_material(i,frontier_steel)
	for key_name in ["Drum","FangR","FangL","Magazine","Bolt","Cylinder","Hammer","Pump","Reel","Rotor","GripL","GripR","Blade"]:
		var node := model.find_child(key_name,true,false) as Node3D
		if node:
			parts[key_name] = node
			rest[key_name] = node.transform
	if key == "fangs": Suit.fang_finish(parts)
	if key == "revolver":
		cartridge = part(model,Vector3.ZERO,Vector3(.045,.015,.015),GOLD)
		cartridge.hide()
	if key == "demolisher":
		# A raised counter on the breech stays visible at the hip and through the sight.
		var panel := part(model,Vector3(.045,.065,0),Vector3(.052,.025,.09),Color("171522"),.004)
		panel.rotation.z = -.32
		var limit := preload("res://demolisher.gd").MINE_LIMIT
		for i in limit:
			var light := StandardMaterial3D.new()
			light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mine_lights.append(light)
			var z := (.5*(limit-1)-i)*.079/limit
			part(panel,Vector3(.002,.012,z),Vector3(.034,.008,.011),light,.002)

func present(dt: float, info: Dictionary, options: Dictionary,
		fov: float, tint: Color, hp: float, velocity: Vector3, slot: int, boost_lethal: bool,
		pilot := "Hacker", aiming := false):
	var next: String = Assets.weapon_key(info.get("weapon","Grapple"))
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
	if swap <= .66 or not model or weapon=="katana" or next=="grapple": fit_weapon(next,pilot,info.get("skin",""))
	var progress: float = 1.-info.reload/info.reload_duration if info.reload>0 else 0.
	fold = 0. if reduced else move_toward(fold,smoothstep(0.,.22,progress)*(1.-smoothstep(.78,1.,progress)),dt*12.)
	var bob := 0. if reduced else minf(1.,velocity.length()/9.)
	stride += dt*minf(velocity.length(),10.)
	var extent := tan(deg_to_rad(.5*fov))/tan(deg_to_rad(29.))
	scale = Vector3(extent,extent,1)*.25
	position = Vector3(sin(stride)*bob*.0015,-.095*dip+.0015*bob*cos(2*stride),.012*kick)
	# A boost still pushes the katana back, but never tips it into the reticle.
	rotation = Vector3.ZERO if weapon=="katana" else Vector3(kick*.12,.21*fold,.65*fold)
	rotation.x -= dip*.36
	core.albedo_color = Color("ff604c") if boost_lethal or info.ammo <= 0 else tint
	if info.get("beacon_loaded",false): core.albedo_color = GOLD
	elif info.get("disc_active",false): core.albedo_color = Color("67ddff")
	elif info.get("blade",{}).get("guard",false) and not boost_lethal:
		core.albedo_color = Color("393546").lerp(Color("67ddff"),info.guard_meter)
	if options.dim: core.albedo_color = core.albedo_color.darkened(.35)
	var at: Vector3 = CARRY[weapon]
	aim_weight = move_toward(aim_weight,float(aiming and SIGHTS.has(weapon)),dt*12.)
	at = at.lerp(Vector3(0,-SIGHTS.get(weapon,.1),-.22 if weapon=="shotgun" else at.z),aim_weight)
	var axis := at.direction_to(Vector3(0,0,-12))
	model.transform = Transform3D(Basis.looking_at(axis)*Basis(Vector3.UP,-PI/2),at)
	var centered_grip := 0.
	var slap := 0.
	if weapon=="demolisher":
		var count: int = info.get("mine_count",0)
		var hold: float = info.get("mine_hold",0.) if count else 0.
		for i in mine_lights.size():
			var light := Color("29efff") if i < count else Color("393546")
			if hold*mine_lights.size() > i: light = Color("ff8d36")
			mine_lights[i].albedo_color = light.darkened(.35) if options.dim else light
		parts.Drum.rotation.x = 0. if reduced else TAU*((info.ammo+kick)/info.capacity+progress)
		parts.Drum.position.y = rest.Drum.origin.y-.13*fold
	if weapon=="fangs": Suit.fang_pose(parts,rest,info.get("blade",{}),reduced)
	if weapon=="minigun" and not reduced: parts.Rotor.rotation.x += dt*info.get("charge",0.)*18.
	if weapon=="shotgun": parts.Pump.position.x = rest.Pump.origin.x+.1*sin(kick*PI)
	if weapon in ["mirage","marksman","autocannon"] or (weapon == "revolver" and parts.has("Bolt")):
		parts.Bolt.position.x = rest.Bolt.origin.x+.032*kick
		parts.Magazine.position = rest.Magazine.origin+Vector3(-.05,-.21,0)*fold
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
	if weapon=="revolver" and parts.has("Hammer"):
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
		# Keep the tip below the reticle with room for movement bob.
		var raised := maxf(guard_weight,draw_weight)
		centered_grip = 1.-raised
		model.position = at + Vector3(.33*draw_weight,0,.05*raised)
		var yaw := lerpf(.37*draw_weight,.85,guard_weight)
		var pitch := lerpf(.175,.105,raised)
		var roll := .58*raised
		if not reduced and b.get("follow",0)>0:
			var motion := Suit.blade_motion(b)
			# Keep the full lateral cut but limit the rise of the first-person
			# hilt and blade independently of the world-space attack.
			centered_grip *= 1.-motion.weight
			var arc: Vector3 = motion.orbit*Vector3(.37,.05,.37)
			model.position = model.position.lerp(Vector3(0,-.18,-.29)+arc,motion.weight)
			yaw = lerpf(yaw,atan2(-motion.across.x,motion.forward),motion.weight)
			pitch = lerpf(pitch,.055+.07*motion.across.y,motion.weight)
			roll *= 1.-motion.weight
		model.rotation = Vector3(0,-PI/2+yaw,-pitch)
		model.rotate_object_local(Vector3.RIGHT,roll)
		# Broaden the spine when seen edge-on in the ready pose.
		parts.Blade.scale.z = lerpf(1.,1.4,centered_grip)
	for side in [-1,1]:
		var hand: Node3D = hands[side]
		var sleeve: Node3D = sleeves[side]
		var marker := "GripR" if side==1 else "GripL"
		hand.visible = marker in parts or (weapon=="revolver" and parts.has("Hammer") and fan_weight>.01)
		sleeve.visible = hand.visible and role!="Rogue"
		if not hand.visible:
			pose_arm(side,hand,sleeve,centered_grip)
			continue
		hand.rotation = Vector3.ZERO
		if marker in parts: hand.position = model.transform*parts[marker].position
		if side == -1:
			if weapon=="shotgun": hand.position.z += .1*sin(kick*PI)
			if weapon=="minigun": hand.rotation.z = PI/2
			if weapon in ["marksman","autocannon","sniper","shotgun","launcher","demolisher","mirage","grapple"]: hand.rotation.x = 1.25
			if weapon=="revolver":
				hand.position = model.position+Vector3(-.33,-.34,0).lerp(Vector3(-.04,.058-.06*slap,.025),fan_weight)
				hand.rotation.z = -PI/2
		if weapon=="katana": hand.basis = model.basis*sword_grip(side)
		if weapon=="fangs":
			var fang: Node3D = parts["FangR" if side==1 else "FangL"]
			hand.basis = model.basis*fang.basis*Basis(Vector3.UP,-side*.21)*Basis(Vector3.FORWARD,.54)*sword_grip(side)
		pose_arm(side,hand,sleeve,centered_grip)
