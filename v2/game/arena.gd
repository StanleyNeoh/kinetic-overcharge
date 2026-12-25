extends Node3D

const WHITE = Color("e2e6eb")
const SHADE = Color("929db1")
const DARK = Color("222d42")
const INK = Color("111928")
const ORANGE = Color("ff521b")
const BLUE = Color("3652da")
const LIME = Color("ccff47")
const ICE = Color("52f8ff")
const LIMIT := 800
const Catalog = preload("res://arena_catalog.gd")
const CEILING := Catalog.CEILING
const START = Vector3(0, 12.903, 96)
const GATE_RADIUS := 5.7
const GATES = [
	Vector3(0, 13, 77), Vector3(0, 6, 40), Vector3(0, 11, 0),
	Vector3(22, 10, -17), Vector3(55, 8, -23), Vector3(74, 7, -24),
	Vector3(74, 9, 23), Vector3(59, 11, 59)
]
const CLASSIC := 1
const STARTS = [Vector3(-84,0.903,0), START, Vector3(460,820.903,437)]
const RADII = [3.7, GATE_RADIUS, 16.0]
const ROUTES = [
	[Vector3(-60,2,0), Vector3(-35,2,0), Vector3(0,-3.5,0),
		Vector3(35,2,0), Vector3(60,2,0), Vector3(84,2,0)],
	GATES,
	[Vector3(460,814,380), Vector3(425,790,302), Vector3(360,745,240),
		Vector3(265,700,190), Vector3(192,660,103), Vector3(150,620,-5),
		Vector3(168,565,-125), Vector3(228,500,-232), Vector3(318,420,-310),
		Vector3(455,355,-340)]
]
var arena_id := 0
const District = preload("res://district/arena.gd")
const Course = preload("res://district/course.gd")
var district: District
# Home can restore the local map selection without constructing the world.
var pending := false
var training_world := false
var enable_occlusion := false
var training_range := false
var training_course := false
var custom := {}
var route := CLASSIC
var points: Array = GATES
var start_point: Vector3 = START
var radius: float = GATE_RADIUS
const CHANNELS = [
	Vector3(-38,0,34), Vector3(38,0,-34),
	Vector3(0,0,192), Vector3(0,0,-192),
	Vector3(192,0,0), Vector3(-192,0,0),
	Vector3(460,0,460), Vector3(-460,0,-460),
	Vector3(-460,0,460), Vector3(460,0,-460),
	Vector3(340,140,0), Vector3(-340,140,0),
	Vector3(600,320,0), Vector3(-600,320,0),
	Vector3(460,820,460), Vector3(-460,820,-460),
	Vector3(-460,1220,460), Vector3(460,1220,-460)
]
const Finish = preload("res://surfaces/finish.gd")
const FlushFaces = preload("res://district/flush_faces.gd")
const BEVEL := .105
var shells := {}
var materials := {}
var slabs := {}
var footprints: Array[AABB] = []
var gates := []
var static_blocks: Array[MeshInstance3D] = []
var detailed_blocks: Array[GeometryInstance3D] = []
const BLOCK_CELL := 180.
var block_colors := {}
var basic_blocks: Node3D
var collecting := false
var trim_poses := {}

func box_material(color: Color, solid: bool) -> Material:
	if solid and color in [WHITE,SHADE,DARK,INK,ORANGE,BLUE] and not slabs.has(color):
		var slab := ShaderMaterial.new()
		slab.shader = preload("res://concrete.gdshader")
		slab.set_shader_parameter("tint",color)
		slab.set_shader_parameter("painted",color not in [WHITE,SHADE])
		slab.set_shader_parameter("aggregate",preload("res://surfaces/Concrete023_1K-JPG_Color.jpg"))
		slab.set_shader_parameter("bumps",preload("res://surfaces/Concrete023_1K-JPG_NormalGL.jpg"))
		slab.set_shader_parameter("grain",preload("res://surfaces/Concrete023_1K-JPG_Roughness.jpg"))
		slabs[color] = slab
	if not color in materials:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		Finish.coat(mat,.32)
		mat.metallic = .18
		mat.roughness = .95
		if color in [ICE, LIME]:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[color] = mat
	return slabs.get(color, materials[color]) if solid else materials[color]

static func instances(mesh: Mesh, transforms: Array[Transform3D]) -> MultiMeshInstance3D:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in transforms.size(): batch.set_instance_transform(i,transforms[i])
	var model := MultiMeshInstance3D.new()
	model.multimesh = batch
	return model

# Group repeated detail with the same lifetime and cull range.
func trim_batch(parent: Node3D, size: Vector3, tint: Color, transforms: Array[Transform3D], cull := true):
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = box_material(tint,false)
	var model := instances(mesh,transforms)
	if cull and size.length() < 24.:
		model.visibility_range_end = Graphics.profile.detail_distance()
		model.visibility_range_end_margin = 6.
		Graphics.profile.decor_range.connect(model.set_visibility_range_end)
	parent.add_child(model)
	if parent != basic_blocks:
		# The headless rendering server does not retain MultiMesh transforms.
		trim_poses[model] = transforms.duplicate()
		# Trim batches have independent placements, including window frames and
		# cover vents. Use the displayed scale for each physical shape.
		var body := StaticBody3D.new()
		for pose in transforms:
			var owner_id := body.create_shape_owner(body)
			body.shape_owner_set_transform(owner_id,pose.orthonormalized())
			var shape := BoxShape3D.new()
			shape.size = pose.basis.get_scale().abs()*size
			body.shape_owner_add_shape(owner_id,shape)
		parent.add_child(body)

# Wait for the builder to finish rotating and placing its parts. Only fixed
# geometry can mask another face. Dynamic obstacles keep their own meshes.
func finish_practice(moving := []):
	var flush := FlushFaces.new()
	for block in get_children():
		if not block is MeshInstance3D or block in moving: continue
		var mesh: Mesh = block.mesh
		if not (mesh is BoxMesh or mesh is ArrayMesh or mesh is QuadMesh): continue
		var bevel := Finish.bevel(mesh.get_aabb().size,BEVEL) if mesh is ArrayMesh else 0.
		flush.collect_block(block,mesh,[block.transform],bevel)
	apply_inlays(flush)
	# A replacement cube would fill the cutouts or widen the bevel of a
	# covering part. Keep both meshes together on every detail setting.
	static_blocks = static_blocks.filter(func(block): return not flush.inlays.has(block))

func apply_inlays(flush: FlushFaces, root_block: MeshInstance3D = null):
	for group in trim_poses:
		flush.collect_block(group,group.multimesh.mesh,trim_poses[group])
	flush.resolve()
	for block in flush.inlays:
		if Graphics.profile.decor_range.is_connected(block.set_visibility_range_end):
			Graphics.profile.decor_range.disconnect(block.set_visibility_range_end)
			block.visibility_range_end = 0.
	for key in flush.cuts:
		var block: GeometryInstance3D = key[1]
		var cuts: Dictionary = flush.cuts[key]
		if block is MultiMeshInstance3D:
			var batch := preload("res://rigid_batch.gd").new()
			var mesh: Mesh = block.multimesh.mesh
			var poses: Array = trim_poses[block]
			for i in poses.size():
				batch.append(mesh,poses[i],Color.WHITE,cuts.get(i*2,{}))
			var model := MeshInstance3D.new()
			if not batch.indices.is_empty(): model.mesh = batch.bake()
			model.material_override = mesh.surface_get_material(0)
			block.get_parent().add_child(model)
			block.free()
		else:
			var local := Transform3D.IDENTITY if block==root_block else block.transform.affine_inverse()
			block.mesh = Finish.cut_faces(block.mesh,local,cuts[0])
	trim_poses.clear()

# Use the same culling cells at both detail levels. A detailed instance must
# share the original mesh (including bevel and UVs) and material. Keep the
# source nodes in place for collision and for switching to Basic.
func batch_detailed_blocks():
	var batches := {}
	for block in static_blocks:
		var shape: Variant = block.mesh.size if block.mesh is BoxMesh else block.mesh
		var key := [(block.position/BLOCK_CELL).round(),shape,block.material_override]
		batches.get_or_add(key,[]).append(block)
	for key in batches:
		var blocks: Array = batches[key]
		if blocks.size()==1:
			detailed_blocks.append(blocks[0])
			continue
		var poses: Array[Transform3D] = []
		for block in blocks:
			poses.append(block.transform)
			block.hide()
		var group := instances(blocks[0].mesh,poses)
		group.material_override = key[2]
		add_child(group)
		detailed_blocks.append(group)

# Basic detail replaces the bevels and concrete shader with flat boxes. Keep
# physics on the originals, and split the visuals into cells for frustum culling.
func build_basic_blocks():
	basic_blocks = Node3D.new()
	add_child(basic_blocks)
	var batches := {}
	for block in static_blocks:
		var key := [(block.position/BLOCK_CELL).round(),block_colors[block]]
		var poses: Array[Transform3D] = batches.get_or_add(key,[] as Array[Transform3D])
		poses.append(Transform3D(block.basis*Basis.from_scale(block.mesh.get_aabb().size),block.position))
	for key in batches:
		trim_batch(basic_blocks,Vector3.ONE,key[1],batches[key],false)
	block_colors.clear()

func show_basic(enabled: bool):
	if enabled and not basic_blocks: build_basic_blocks()
	if basic_blocks: basic_blocks.visible = enabled
	for block in detailed_blocks: block.visible = not enabled

func box(at: Vector3, size: Vector3, color: Color, solid := true, angle := Vector3.ZERO, floor_bounds := Rect2()) -> Node3D:
	# Only the flat practice floors extend to the visual horizon. Keep
	# collision and occlusion local for precise, inexpensive capsule sweeps.
	var local_size := size
	var local_at := at
	if floor_bounds.has_area():
		var span := Vector2(size.x,size.z)
		var area := floor_bounds.intersection(Rect2(Vector2(at.x,at.z)-span*.5,span))
		local_size = Vector3(area.size.x,size.y,area.size.y)
		local_at = Vector3(area.get_center().x,at.y,area.get_center().y)
	var model := MeshInstance3D.new()
	if solid and minf(size.x,minf(size.y,size.z)) >= .35:
		if not shells.has(size): shells[size] = Finish.shell(size,BEVEL)
		model.mesh = shells[size]
	else:
		var mesh := BoxMesh.new()
		mesh.size = size
		model.mesh = mesh
	# The training field sits behind the ramp and deck. Keep each occluder
	# inside the bevel and the flat mesh used by the Basic detail setting.
	if enable_occlusion and collecting and solid and color.a==1. and size.x*size.y*size.z>=90. and size[size.min_axis_index()]>.5:
		var node := OccluderInstance3D.new()
		var blocker := BoxOccluder3D.new()
		blocker.size = local_size-Vector3.ONE*.25
		node.occluder = blocker
		node.transform = Transform3D(Basis.from_euler(angle),local_at)
		add_child(node)
	model.material_override = box_material(color,solid)
	if floor_bounds.has_area():
		# Draw the markings on the walkable surface at every detail level.
		var floor_paint := model.material_override.duplicate() as ShaderMaterial
		floor_paint.set_shader_parameter("grid_spacing",8. if training_range else 12.)
		model.material_override = floor_paint
	# Only cull small decorative boxes. Keep gates, cover and large landmarks.
	if not solid and size.length() < 24.:
		model.visibility_range_end = Graphics.profile.detail_distance()
		model.visibility_range_end_margin = 6.
		Graphics.profile.decor_range.connect(model.set_visibility_range_end)
	model.position = at
	model.rotation = angle
	if collecting and not floor_bounds.has_area() and (solid or size.length() >= 24.):
		static_blocks.append(model)
		block_colors[model] = color
	add_child(model)
	if solid:
		var bounds := model.transform*AABB(-size*.5,size)
		if bounds.size.y >= 1. and maxf(bounds.size.x,bounds.size.z) < 450.:
			footprints.append(bounds)
	var block := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = local_size
	block.position = local_at-at
	hit.shape = shape
	block.add_child(hit)
	model.add_child(block)
	return model

func label(at: Vector3, words: String, color: Color, scale_px: float, yaw := 0.0):
	var marker := Label3D.new()
	marker.text = words
	marker.font_size = 112
	marker.outline_size = 0
	marker.modulate = color
	marker.pixel_size = scale_px
	marker.position = at
	marker.rotation.y = yaw
	add_child(marker)

func ring(at: Vector3, radius: float, thick: float, depth: float, tint: Color):
	for i in 32:
		var a := TAU * i / 32
		var c := tint if i % 8 else DARK
		var pos := at + Vector3(cos(a), sin(a), 0) * radius
		# The wedges interlock. Recess the four dark joints at both ends.
		var span := depth if i%8 else depth*.94
		box(pos, Vector3(thick if i%8 else thick*.95, radius*0.202,span), c, true, Vector3(0,0,a))

func crossed_gate(index: int, start: Vector3, end: Vector3) -> bool:
	var center: Vector3 = points[index]
	var previous: Vector3 = start_point if index == 0 else points[index-1]
	var normal := previous.direction_to(center)
	var before := normal.dot(start - center)
	var after := normal.dot(end - center)
	if before >= 0 or after < 0:
		return false
	var crossing := start.lerp(end, -before / (after - before))
	return crossing.distance_to(center) < radius

func course(course_id := CLASSIC):
	if pending or training_range or training_course: return
	if not gates.is_empty() and route == course_id: return
	for gate in gates:
		gate.hide()
		gate.queue_free()
	gates.clear()
	route = course_id
	if training_world:
		points = ROUTES[route]
		start_point = STARTS[route]
		radius = RADII[route]
	else:
		var line: Array = custom.courses[route]
		start_point = line[0]
		points = line.slice(1)
		radius = Catalog.tracks(arena_id)[route].radius
	var last := start_point
	for center in points:
		var node := MeshInstance3D.new()
		var hoop := TorusMesh.new()
		hoop.inner_radius = radius
		hoop.outer_radius = hoop.inner_radius * 1.055
		node.mesh = hoop
		add_child(node)
		node.position = center
		node.look_at(last,Vector3.RIGHT if absf(last.direction_to(center).y)>.99 else Vector3.UP)
		node.rotate_object_local(Vector3.RIGHT, PI/2)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		node.material_override = mat
		gates.append(node)
		last = center
	mark_gate(0)

func mark_gate(index: int):
	for i in gates.size():
		gates[i].visible = i >= index
		gates[i].material_override.albedo_color = LIME if i == index else (ICE if i == index+1 else DARK)

# Each arena integrates the same base elevations and spawn shield into its own terrain.
const COVER_Z := 90.
const COVER_SIZE := Vector3(23,2.4,1)
var spawn_cover: Array[Node3D] = []

func set_spawn_cover(enabled: bool):
	if pending: return
	if enabled == (not spawn_cover.is_empty()): return
	if not enabled:
		for wall in spawn_cover:
			footprints.erase(AABB(wall.position-COVER_SIZE*.5,COVER_SIZE))
			wall.free()
		spawn_cover.clear()
		return
	for side in [-1,1]:
		var at := Vector3(0,12+COVER_SIZE.y*.5,COVER_Z*side)
		var wall := box(at,COVER_SIZE,DARK)
		spawn_cover.append(wall)
		var stripe := box(at+Vector3.UP*1.04,Vector3(23.02,.2,1.02),BLUE if side==1 else ORANGE,false)
		stripe.reparent(wall)
		var plates: Array[Transform3D] = []
		var vents: Array[Transform3D] = []
		for face in [-1,1]:
			for x in [-9,-4.5,0,4.5,9]:
				plates.append(Transform3D(Basis.IDENTITY,Vector3(x,-.12,.51*face)))
				for j in 3:
					vents.append(Transform3D(Basis(Vector3.BACK,-.42),Vector3(x+.24*(j-1),-.16,.55*face)))
		trim_batch(wall,Vector3(4.26,1.67,.055),SHADE,plates)
		trim_batch(wall,Vector3(.105,.47,.03),INK,vents)
		# The shield can be removed mid-match. Never cut the map behind it.
		var flush := FlushFaces.new()
		flush.collect_block(wall,wall.mesh,[Transform3D.IDENTITY],BEVEL)
		flush.collect_block(stripe,stripe.mesh,[stripe.transform])
		apply_inlays(flush,wall)

# Keep interior pools small and unshadowed. The sun handles occlusion.
func fixture(at: Vector3, tint: Color, reach: float, energy: float):
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = tint
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.omni_attenuation = 1.4
	add_child(lamp)

const Graphics = preload("res://graphics.gd")
var environment: Environment
var sunlight: DirectionalLight3D
var local_lights: Array[OmniLight3D] = []
var particles := {}
var reflection: ReflectionProbe

var restore_occlusion := false

func _exit_tree():
	if restore_occlusion: get_viewport().use_occlusion_culling = false

func _ready():
	if pending: return
	enable_occlusion = training_world and not OS.has_feature("web") and DisplayServer.get_name()!="headless"
	if enable_occlusion and not get_viewport().use_occlusion_culling:
		restore_occlusion = true
		get_viewport().use_occlusion_culling = true
	build_arena()
	for child in get_children():
		if child is OmniLight3D: local_lights.append(child)
		if child is CPUParticles3D: particles[child] = child.amount
	Graphics.profile.changed.connect(apply_quality)
	apply_quality()

func apply_quality():
	var quality := Graphics.profile.values
	if district:
		district.apply_graphics(Course.options(quality))
		if district.weather:
			var count := 900 if arena_id == Catalog.AVALANCHE else 3100
			district.weather.amount = count if quality.weather == 2 else count/4
		if district.lamps:
			for lamp in district.lamps.get_children(): lamp.distance_fade_enabled = quality.lights==1
		environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if quality.reflections else Environment.REFLECTION_SOURCE_DISABLED
		sunlight.directional_shadow_max_distance = 623 if quality.shadows==2 else 170
		return
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if quality.reflections else Environment.REFLECTION_SOURCE_DISABLED
	if reflection: reflection.visible = quality.reflections == 2
	environment.fog_enabled = environment.fog_density > 0 and quality.fog
	environment.glow_enabled = bool(quality.glow)
	sunlight.shadow_enabled = bool(quality.shadows)
	sunlight.directional_shadow_max_distance = 235 if quality.shadows == 2 else 85
	sunlight.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if quality.shadows == 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	for lamp in local_lights:
		lamp.visible = bool(quality.lights)
		lamp.distance_fade_enabled = quality.lights == 1
		lamp.distance_fade_begin = lamp.omni_range*2.
		lamp.distance_fade_length = lamp.omni_range
	for emitter: CPUParticles3D in particles:
		var count: int = particles[emitter] if quality.weather == 2 else maxi(1,particles[emitter]/4)
		if emitter.amount != count: emitter.amount = count
		emitter.visible = bool(quality.weather)
		emitter.emitting = bool(quality.weather)

func build_arena():
	if not (training_course or training_range or training_world):
		district = District.new()
		add_child(district)
		district.assemble(arena_id,Course.options(Graphics.profile.values))
		environment = district.env
		sunlight = district.sun
		custom = Course.build(self,district)
		course(CLASSIC if arena_id == 0 else 0)
		return
	var palette: Array = Catalog.SKY[Catalog.climate(arena_id)]
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(palette[0])
	sky.sky_horizon_color = Color(palette[1])
	sky.sky_curve = 0.13
	sky.ground_horizon_color = sky.sky_horizon_color
	env.sky.sky_material = sky
	var climate := Catalog.climate(arena_id)
	var night := climate in [Catalog.NEON_DISTRICT,Catalog.ORBIT,Catalog.REACTOR]
	sky.ground_bottom_color = Color(palette[2]).darkened(.75)
	sky.ground_curve = .25
	sky.sun_angle_max = 8.
	environment = env
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = .18 if night else .38
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 5.
	env.tonemap_exposure = .9
	env.ambient_light_color = Color(palette[2])
	env.ambient_light_energy = .3 if night else .22
	env.fog_density = palette[4]
	env.fog_light_color = Color("c0eaff") if arena_id == Catalog.OVERCHARGE else sky.sky_horizon_color
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	var elevation := -43.
	if climate in [Catalog.VERTIGO,Catalog.RIFT]: elevation = -24.
	if night: elevation = -58.
	sun.rotation_degrees = Vector3(elevation,-32+climate*29,0)
	sun.directional_shadow_blend_splits = true
	sun.shadow_normal_bias = 1.2
	sunlight = sun
	sun.light_color = Color(palette[3])
	sun.light_energy = .31 if night else (.34 if climate == Catalog.AVALANCHE else .46)
	add_child(sun)

	if training_course: return
	if training_range:
		District.Site.enclose(self,Vector2(120,160),0.,Vector2(0,-40))
		preload("res://range_map.gd").build(self)
		finish_practice()
		return
	District.Site.enclose(self,Vector2.ONE*LIMIT,-6.)
	custom = {"channels": CHANNELS}
	# The bridge casts a shadow across the Free World firing line.
	for x in [-3.,0.,3.]:
		fixture(Vector3(x,3.5,33),Color("fff2dd"),6.,1.35)
	collecting = true
	underpass()
	# A static capture gives the central district local reflections on metal.
	if not OS.has_feature("web"):
		var probe := ReflectionProbe.new()
		reflection = probe
		probe.position = Vector3(0,18,0)
		probe.size = Vector3(210,68,240)
		probe.intensity = .48
		probe.update_mode = ReflectionProbe.UPDATE_ONCE
		add_child(probe)
	ring(Vector3(0,24,0),23,4,13,WHITE)
	ring(Vector3(0,24,0),20.5,1.3,8,ORANGE)
	# Meet the first landing at x = +/-33. Each gap beyond it has its own span.
	box(Vector3(0,23,0),Vector3(66,2,7),DARK)
	for s in [-1,1]:
		sector(s)
		outer_district(s)
	for pad in CHANNELS.slice(2):
		launch_pad(pad)
	for i in 3:
		sky_portal(Vector3(0,650+350*i,600-600*i), 118, ICE)
		if i != 1:
			sky_portal(Vector3(0,650+350*i,600*i-600), 118, ICE)
	collecting = false
	finish_practice()
	batch_detailed_blocks()
	Graphics.profile.basic.connect(show_basic.bind(true))
	Graphics.profile.textured.connect(show_basic.bind(false))
	if not Graphics.profile.values.detail: show_basic(true)
	course()

func sector(s: int):
	var accent := ORANGE if s == 1 else BLUE
	var yaw := 0.0 if s == 1 else PI
	var number := "01" if s == 1 else "02"
	var inward := Vector3(0,PI-yaw,0)
	insignia(Vector3(36*s,13,48.5*s),3,s,inward)
	insignia(Vector3(36*s,13,83.5*s),3,s,Vector3(0,yaw,0))
	for lane in [-96,-60,-24,24,60,96]:
		insignia(Vector3(lane,0,126*s),13,s,Vector3(-PI/2,PI-yaw,0))
	for x in [-2.5,2.5]:
		insignia(Vector3(x,-3.5,6*s),4,s,inward)
	for x in [42,62,82]:
		insignia(Vector3(-x*s,32.5,0),12,s,Vector3(-PI/2,PI-yaw,0))
		insignia(Vector3(-x*s,28,7.5*s),3.95,s,inward)
		insignia(Vector3(-x*s,28,10.5*s),3.95,s,Vector3(0,yaw,0))
	label(Vector3(-17.96*s,19,72*s),number,DARK,0.095,PI*0.5*s)
	label(Vector3(-17.94*s,10,72*s),"S E C T O R",DARK,0.014,PI*0.5*s)
	# Surf the outside bank around the pillar field.
	var bank := s*atan(0.5)
	var center := Vector3(128*s,3,0) - Vector3.UP.rotated(Vector3.BACK,bank)
	box(center,Vector3(Vector2(12,6).length(),2,230),DARK,true,Vector3(0,0,bank))
	# Elevated start and a slope joining the main lane.
	box(Vector3(0,6,111*s),Vector3(36,12,46),WHITE)
	box(Vector3(0,12.01,111*s),Vector3(14,0.02,46),DARK,false)
	for side in [-1,1]:
		box(Vector3(side*6,12.03,111*s),Vector3(0.15,0.02,46),ORANGE,false)
		for j in 8:
			box(Vector3(side*3,12.035,s*(89+3*j)),Vector3(1.65,0.03,0.32),WHITE,false,Vector3(0,side*s*0.45,0))
	box(Vector3(0,5.55,70*s),Vector3(30,1,38.3),WHITE,true,Vector3(-s*atan(1.0/3.0),0,0))
	# Sector marker, tunnel, and side wall
	# One mast at 01, twin masts at 02.
	for mast in ([0] if s==1 else [-3,3]):
		box(Vector3(-24*s+mast,44.75,72*s),Vector3(2,9.5,2),DARK)
		box(Vector3(-24*s+mast,50,72*s),Vector3(2,1,2),ICE)
	box(Vector3(-24*s,20,72*s),Vector3(12,40,18),WHITE)
	insignia(Vector3(-24*s,21,63*s),12,s,Vector3(0,PI-yaw,0))
	box(Vector3(-24*s,23,81.05*s),Vector3(12,22,0.1),accent,false)
	label(Vector3(-24*s,24,81.15*s),number,WHITE,0.065,yaw)
	label(Vector3(-24*s,17,81.15*s),"S E C T O R",WHITE,0.012,yaw)
	for x in [26,46]:
		box(Vector3(s*x,6,s*66),Vector3(6,12,35),WHITE)
	box(Vector3(s*36,13,s*66),Vector3(26,2,35),accent)
	for z in [56,76]: fixture(Vector3(s*36,10,s*z),ICE,12.,.8)
	for j in 6:
		box(Vector3(s*36,11.935,s*(51+5*j)),Vector3(13,0.13,0.3),ICE,false)
	# Channel with side openings
	var p: Vector3 = CHANNELS[0 if s==1 else 1]
	for x in [-6,6]:
		box(p+Vector3(x,5,0),Vector3(2,10,12),DARK)
		box(p+Vector3(x,23,0),Vector3(2,6,12),DARK)
		box(p+Vector3(x,24,0),Vector3(2.1,3,12.1),accent,false)
	box(p+Vector3(0,0.1,0),Vector3(10,0.2,12),ICE)
	for j in 3:
		# Mesh chevrons remain visible from either entrance without a fallback glyph.
		for side in [-1,1]:
			var at := p + Vector3(side * 0.75, 4 + j * 6, 0)
			box(at, Vector3(1.9, 0.32, 0.12), ICE, false, Vector3(0, 0, -side * 0.6))
	# Sky district
	# Leave a diagonal ascent from the channel clear of the bridge underside.
	box(Vector3(38*s,23,-16.25*s),Vector3(7,2,7.5),DARK)
	for j in 3:
		var q := Vector3(s*(42+j*20),23,0)
		box(q,Vector3(18,2,25),WHITE)
		box(q+Vector3(0,5,-9*s),Vector3(4,8,3),accent)
		box(q+Vector3(0,9,0),Vector3(18,1,20),WHITE)
		box(q+Vector3(4*s,5,6*s),Vector3(3,8,3),DARK)
		if j:
			box(q-Vector3(s*10,0,0),Vector3(2,2,7 if j==1 else 6),DARK)
			box(q+Vector3(-s*10,9,0),Vector3(2,1,6),DARK)
	# Keep each cluster small enough to cull independently at Low detail.
	var stripes: Array[Transform3D] = []
	var windows: Array[Transform3D] = []
	var lights: Array[Transform3D] = []
	var caps: Array[Transform3D] = []
	for i in 22:
		var x := s * (91 + (i%3)*12) if i < 14 else s * (14+(i-14)*8)
		var z := s * (-104+i*16) if i < 14 else s * (-78 if i%2 else -54)
		# This lot is entirely inside the sector marker.
		if x==22*s and z==-78*s: continue
		var h := 25 + (i*17)%49
		var w := 3 + i%5
		box(Vector3(x,h*0.5,z),Vector3(w,h,w),WHITE if i%3 else DARK)
		caps.append(Transform3D(Basis.from_scale(Vector3(w+.12,5,w+.12)),Vector3(x,h-4,z)))
		for y in [h-6.6,h-1.4]:
			stripes.append(Transform3D(Basis.from_scale(Vector3(w+.16,.24,w+.16)),Vector3(x,y,z)))
		var edge := Vector3(x,0,z)-Vector3.RIGHT*s*(w*.5+.08)
		windows.append(Transform3D(Basis.from_scale(Vector3(.04,3.1,w*.48)),edge+Vector3.UP*(h-4)))
		lights.append(Transform3D(Basis.IDENTITY,edge+Vector3.UP*(h-4)-Vector3.RIGHT*s*.03))
		if i in [3,7,10,13,17,21]:
			trim_batch(self,Vector3.ONE,accent,caps)
			trim_batch(self,Vector3.ONE,INK,stripes)
			trim_batch(self,Vector3.ONE,DARK,windows)
			trim_batch(self,Vector3(.04,2.4,.24),ICE,lights)
			caps.clear()
			stripes.clear()
			windows.clear()
			lights.clear()
	for k in [Vector3(19,0,34),Vector3(-16,0,21),Vector3(59,0,34),Vector3(20,0,93)]:
		var b: Vector3 = k * s
		box(b+Vector3.UP*19,Vector3(5,38,5),WHITE)
		box(b+Vector3.UP*32,Vector3(5.1,8,5.1),accent,false)
	for j in 5:
		box(Vector3(s*(21+j*7),0.53,s*43),Vector3(3,1.06,1.2),accent)

static func in_channel(at: Vector3, pad: Vector3, training := false) -> bool:
	var delta := at - pad
	if not training or (pad.y == 0 and maxf(absf(pad.x),absf(pad.z)) < 134):
		return absf(delta.x)<5 and absf(delta.z)<6 and delta.y>=0 and delta.y<26
	return absf(delta.x)<16 and absf(delta.z)<16 and delta.y>=0 and delta.y<48

func launch_pad(pad: Vector3):
	box(pad+Vector3.UP*0.1,Vector3(32,0.2,32),ICE)
	if pad.y > 320:
		box(pad-Vector3.UP*4,Vector3(108,8,52),DARK)
		for side in [-1,1]:
			box(pad+Vector3(46*side,1.5,0),Vector3(16,3,52),WHITE)
	for side in [-1,1]:
		var foot := pad+Vector3(19*side,0,19*side)
		box(foot+Vector3.UP*24,Vector3(6,48,6),DARK)
		box(foot+Vector3.UP*43,Vector3(6.2,6,6.2),ICE,false)
		for y in [12,26,40]:
			box(pad+Vector3(3*side,y,0),Vector3(7.5,1.4,0.6),ICE,false,Vector3(0,0,-side*0.6))

# Clipped corners leave a wide sightline down the centre of each climb.
func sky_portal(center: Vector3, radius: float, accent: Color):
	for i in 8:
		var a := i*PI/4
		var offset := Vector3(cos(a),sin(a),0)
		var angle := Vector3(0,0,a)
		var width := radius*0.12
		var span := Vector3(width,radius*.88,24) if i%2 else Vector3(width,radius*.87,23)
		box(center+offset*radius,span,WHITE if i%2 else DARK,true,angle)
		box(center+offset*radius,Vector3(width+2,radius*0.62,27),accent,false,angle)

func outer_district(s: int):
	var accent := ORANGE if s == 1 else BLUE
	# North and south climb through three rising portals. East and west have
	# a low bypass below the launch decks and an upper route over the spires.
	for i in 3:
		var center := Vector3(0,92+100*i,(300+160*i)*s)
		sky_portal(center,70,accent)
		for side in [-1,1]:
			# Carry the middle portal over the east-west express lane.
			var z := center.z
			if i == 1:
				z -= 70*s
				box(Vector3(70*side,center.y,z+35*s),Vector3(12,12,70),DARK)
			box(Vector3(70*side,center.y/2,z),Vector3(12,center.y,18),DARK)
	for x in [340,600]:
		var h := 140 if x == 340 else 320
		box(Vector3(x*s,h-5,0),Vector3(62,10,246),DARK)
		for side in [-1,1]:
			var base := Vector3(x*s,0,106*side)
			# Stop at the underside of the ten-metre deck, including the end wall.
			box(base+Vector3.UP*(h-10)*.5,Vector3(56,h-10,34),WHITE)
			box(base+Vector3.UP*(h-30),Vector3(59,18,37),accent,false)
			box(base+Vector3.UP*(h+25),Vector3(20,50,20),accent)
	# Keep a continuous square express lane at ±460, with gaps between
	# the towers to cut back diagonally towards the hub.
	for side in [-1,1]:
		for tower in [Vector3(214,90,250),Vector3(340,220,340),Vector3(255,148,625),
				Vector3(610,390,275),Vector3(575,530,575),Vector3(688,285,635)]:
			var base: Vector3 = Vector3(tower.x*s,0,tower.z*side)
			var h: float = tower.y
			box(base+Vector3.UP*h*0.5,Vector3(54,h,54),WHITE)
			box(base+Vector3.UP*(h-24),Vector3(57,34,57),accent,false)
			box(base+Vector3.UP*(h+20.25),Vector3(30,40.5,30),DARK)
			box(base+Vector3.UP*(h+42),Vector3(30,3,30),ICE)
		box(Vector3(600*s,245,426*side),Vector3(30,8,302),DARK)
		box(Vector3(600*s,249.0375,426*side),Vector3(9,.075,301.8),accent,false)
	# Perimeter banks lead back into free flight. Striped beacons mark
	# the corners at altitude without closing off the recovery space.
	for yaw in [0.0,PI/2]:
		var turn := Basis(Vector3.UP,yaw)
		var roll := atan(0.5)*s
		var center := Vector3(768*s,16,0)-Vector3.UP.rotated(Vector3.BACK,roll)
		box(turn*center,Vector3(Vector2(64,32).length(),2,1472),DARK,true,Vector3(0,yaw,roll))
		box(turn*Vector3(LIMIT*s,32,0),Vector3(4,2,1600),ORANGE,false)
		for y in [400,800,1200,CEILING]:
			box(turn*Vector3(LIMIT*s,y,0),Vector3(2,2,1600),ORANGE,false)
		var corner: Vector3 = turn*Vector3(LIMIT*s,0,LIMIT*s)
		box(corner+Vector3.UP*800,Vector3(6,1600,6),ORANGE,false)
		for y in [400,800,1200,CEILING]:
			box(corner+Vector3.UP*y,Vector3(16,32,16),ICE,false)

static func below_course(at: Vector3) -> bool:
	return at.y < -1 and (absf(at.x)>36 or absf(at.z)>6 or at.y < -6)

func underpass():
	box(Vector3(0,-7,0), Vector3(24,2,12), DARK)
	box(Vector3(0,-0.5,0), Vector3(24,1,12), SHADE)
	for s in [-1,1]:
		# Recessed strip housings and floor guides follow the existing passage.
		box(Vector3(0,-5.97375,4.7*s),Vector3(23.8,.0525,.1),ORANGE,false)
		box(Vector3(0,-1.04,5.5*s),Vector3(23.8,.1,.95),INK,false)
		for k in [-1,1]:
			box(Vector3(6*k,-1.105,5.5*s),Vector3(5,.04,.14),ICE,false)
		var extent := District.Site.HORIZON
		var bounds := Rect2(-LIMIT,-LIMIT,2*LIMIT,2*LIMIT).grow(2.)
		box(Vector3(0,-4,(extent+6)*.5*s),Vector3(extent*2,8,extent-6),SHADE,true,Vector3.ZERO,bounds)
		box(Vector3((extent+36)*.5*s,-4,0),Vector3(extent-36,8,12),SHADE,true,Vector3.ZERO,bounds)
		# Place the top face exactly between the street and the passage floor.
		var tilt: float = s*atan(0.25)
		var center := Vector3(24*s,-3,0) - Vector3.UP.rotated(Vector3.BACK,tilt)
		box(center,Vector3(Vector2(24,6).length(),2,12.2),DARK,true,Vector3(0,0,tilt))
		fixture(Vector3(s*6,-3,s*4.8),ICE,5.,.62)
		for i in range(-10,11,5):
			box(Vector3(i,-3.5,s*5.96),Vector3(0.25,4,0.08),ICE,false)

# Flush paint on an existing face. The quad adds no thickness or collision.
func insignia(at: Vector3, width: float, s: int, angle: Vector3):
	var marker := MeshInstance3D.new()
	var face := QuadMesh.new()
	face.size = Vector2(width, width * 0.64)
	marker.mesh = face
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://sector.gdshader")
	paint.set_shader_parameter("accent", ORANGE if s == 1 else BLUE)
	paint.set_shader_parameter("twin", s == -1)
	marker.material_override = paint
	marker.position = at
	marker.rotation = angle
	add_child(marker)
