extends Node3D

const RigidBatch = preload("res://rigid_batch.gd")
const FlushFaces = preload("flush_faces.gd")
const Catalog = preload("res://arena_catalog.gd")
# Beyond the longest view distance even from the outer flight boundary.
const HORIZON := 6000

# Map scripts use world metres. Group repeated pieces into cells and share
# collision shapes. Small props share body nodes with their neighbours.
# "solid" distinguishes architectural pieces used by the minimap. Both
# architecture and dressing obstruct the pilot, weapon rays and grapple.
var gates: Array[Vector3] = []
var alternatives := []
var survey: Callable
var stops := []
var walks := []
var channels := []
var floor_limit := -90.
var footprints: Array[AABB] = []
var parts := 0
var solids := 0
var _cells := {}
var _shapes := {}
var _hulls := {}
var _meshes := {}
var _bodies := {}
var _moving_bodies := {}
var _paints := {}
var _materials := {}
var _surfaces := {}
var _fine := []
var _markers := []
var _render := true
var _fluids := []
var _cloudbank: MultiMeshInstance3D
var _wheel: Node3D
var _rotors := {}

func rotate_detail(centre: Vector3,angular_velocity: Vector3):
	_moving_bodies.clear()
	_wheel = Node3D.new()
	_wheel.position = centre
	add_child(_wheel)
	_rotors[_wheel] = angular_velocity

func fixed_detail():
	_wheel = null

func _physics_process(dt: float):
	for component in _rotors:
		component.rotation += _rotors[component]*dt

func build():
	pass

# Keep invisible limits out of weapon, grapple and wall-run queries.
func flight_bounds(id: int, bottom: float):
	floor_limit = bottom
	enclose(self,Vector2.ONE*Catalog.LIMITS[id],bottom)

static func enclose(parent: Node3D, half_size: Vector2, bottom: float, centre := Vector2.ZERO):
	# Finite walls let the broad phase skip distant limits. Overlap every
	# corner by several ticks of travel at 400 m/s (6.67 metres per tick).
	const THICKNESS := 32.
	var half := Vector3(half_size.x,(Catalog.CEILING-bottom)*.5,half_size.y)
	var shell := StaticBody3D.new()
	shell.collision_layer = Catalog.FLIGHT_BARRIER
	shell.collision_mask = 0
	shell.position = Vector3(centre.x,bottom+half.y,centre.y)
	parent.add_child(shell)
	for axis in 3:
		var size := (half+Vector3.ONE*THICKNESS)*2.
		size[axis] = THICKNESS
		var shape := BoxShape3D.new()
		shape.size = size
		for side in [-1.,1.]:
			var offset := Vector3.ZERO
			offset[axis] = side*(half[axis]+THICKNESS*.5)
			var owner_id := shell.create_shape_owner(shell)
			shell.shape_owner_set_transform(owner_id,Transform3D(Basis.IDENTITY,offset))
			shell.shape_owner_add_shape(owner_id,shape)

# Intersect the existing foundations below their lowest usable surface.
func landscape(height: float, paint: String):
	box(Vector3(0,height-8,0),Vector3(HORIZON*2,16,HORIZON*2),paint)

func flight(points: Array):
	gates.assign(points)

func channel(at: Vector3):
	channels.append(at)

func stop_at(title: String, at: Vector3):
	stops.append({"name":title,"floor":at})

func walk_line(points: Array):
	walks.append(points)

func _hit(at: Vector3, basis: Basis, size: Vector3, kind: String, mesh: Mesh, structure: bool):
	var zone := (at/32.).floor()
	var bodies := _moving_bodies if _wheel else _bodies
	var host: StaticBody3D = bodies.get(zone)
	if not host:
		host = StaticBody3D.new()
		bodies[zone] = host
		if _wheel: _wheel.add_child(host)
		else: add_child(host)
	# Analytic rods share across segment counts. Each other convex shape
	# uses the exact vertices of its source mesh, scaled to the placed size.
	var key: Variant = kind if kind=="box" or kind=="cyl" else mesh
	var sizes: Dictionary = _shapes.get_or_add(key,{})
	var shape: Shape3D = sizes.get(size)
	if not shape:
		if kind=="box":
			shape = BoxShape3D.new()
			shape.size = size
		elif kind=="cyl":
			shape = CylinderShape3D.new()
			shape.radius = size.x*.5
			shape.height = size.y
		else:
			shape = ConvexPolygonShape3D.new()
			if not _hulls.has(mesh):
				var found := {}
				for point in mesh.get_faces():
					found[point] = true
				_hulls[mesh] = PackedVector3Array(found.keys())
			shape.points = Transform3D(Basis.from_scale(size),Vector3.ZERO)*(_hulls[mesh] as PackedVector3Array)
		sizes[size] = shape
	var owner_id := host.create_shape_owner(host)
	host.shape_owner_set_transform(owner_id,Transform3D(basis,at-_wheel.position if _wheel else at))
	host.shape_owner_add_shape(owner_id,shape)
	solids += 1
	if structure and size.y>=1. and maxf(size.x,size.z)>3 and maxf(size.x,size.z)<390.:
		footprints.append(Transform3D(basis,at)*AABB(-size*.5,size))

func _model(kind: String, sides: int, ratio: float) -> Mesh:
	var key: Variant = [sides,ratio] if kind=="cyl" else kind
	var cached: Mesh = _meshes.get(key)
	if cached: return cached
	var mesh: Mesh
	match kind:
		"box": mesh = BoxMesh.new()
		"cyl":
			mesh = CylinderMesh.new()
			mesh.height = 1.
			mesh.top_radius = ratio*.5
			mesh.bottom_radius = .5
			mesh.radial_segments = maxi(3,sides)
			mesh.rings = 0
		"rock":
			var base := SphereMesh.new()
			base.radial_segments = 8
			base.rings = 4
			var faces := base.get_faces()
			var tool := SurfaceTool.new()
			tool.begin(Mesh.PRIMITIVE_TRIANGLES)
			tool.set_smooth_group(-1)
			for pt in faces:
				var wobble := .92+.1*sin(pt.dot(Vector3(9.,29.,16.)))
				tool.add_vertex(pt*wobble+Vector3(pt.y*.12,0,0))
			tool.generate_normals()
			mesh = tool.commit()
		_:
			mesh = SphereMesh.new()
			mesh.radial_segments = 12
			mesh.rings = 6
	_meshes[key] = mesh
	return mesh

func _put(kind: String, at: Vector3, size: Vector3, paint: String, solid: bool, basis: Basis, sides := 0, ratio := 1.):
	size = size.abs().max(Vector3.ONE*.002)
	var mesh := _model(kind,sides,ratio)
	if survey.is_valid(): survey.call(kind,at,size,paint,solid,basis)
	var shape_id := "box" if kind=="box" else "hull"
	# Use the mesh silhouette where a round proxy could block empty space
	# beside a faceted tower. Retain analytic sweeps on thin rods.
	if kind=="cyl" and ratio==1. and size.x*(1.-cos(PI/maxi(3,sides)))<.04:
		shape_id = "cyl"
	_hit(at,basis,size,shape_id,mesh,solid)
	parts += 1
	if not _render: return
	if not _paints.has(paint):
		var color := Color(paint.get_slice("@",0).trim_suffix("!"))
		var finish := paint.get_slice("@",1) if "@" in paint else ""
		_paints[paint] = [color,"!" if paint.ends_with("!") else finish]
	var style: Array = _paints[paint]
	var tint: Color = style[0]
	var surface: String = style[1]
	var fine := not solid and size.length_squared()<9.
	var cell := (at/(70. if fine else 148.)).floor()
	var key := [mesh,surface,cell,fine,tint.a<1.,_wheel]
	var batch: Array = _cells.get_or_add(key,[])
	batch.append(Transform3D(basis*Basis.from_scale(size),at-_wheel.position if _wheel else at))
	batch.append(tint)

func _finish(surface: String, transparent: bool) -> StandardMaterial3D:
	var key := [surface,transparent]
	if _materials.has(key): return _materials[key]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = .82
	if transparent:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if surface=="!": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif surface!="":
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE*(.06 if surface in ["rock_face_03","snow_02","aerial_grass_rock"] else .16)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_surfaces[m] = surface
	_materials[key] = m
	return m

func assemble(render := true):
	_render = render
	build()
	var flush := FlushFaces.new()
	for key in _cells: flush.collect(key,_cells[key])
	flush.resolve()
	# Tapered crystals can have hundreds of different radii. A MultiMesh
	# per unique mesh would submit each crystal separately. Merge singletons
	# in the same cell, keeping moving, fading and transparent parts separate.
	var clusters := {}
	for key in _cells:
		var row: Array = _cells[key]
		var cuts: Dictionary = flush.cuts.get(key,{})
		if row.size()==2 and key[0] is CylinderMesh and not (key[3] or key[4] or key[5]) and key[1]!="Waterfall":
			cuts.get_or_add(0,{})
		if not cuts.is_empty():
			var bucket := [key[1],key[2],key[3],key[5]]
			if not clusters.has(bucket): clusters[bucket] = RigidBatch.new()
			for i in cuts:
				clusters[bucket].append(key[0],row[i],row[i+1],cuts[i])
			if cuts.size()*2==row.size(): continue
		var group := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = key[0]
		mm.instance_count = row.size()/2-cuts.size()
		var instance := 0
		for i in range(0,row.size(),2):
			if cuts.has(i): continue
			mm.set_instance_transform(instance,row[i])
			mm.set_instance_color(instance,row[i+1])
			instance += 1
		group.multimesh = mm
		if key[1]=="Waterfall": _fluids.append(group)
		else: group.material_override = _finish(key[1],key[4])
		if key[1]=="sky":
			_cloudbank = group
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if key[1]=="!" or key[4] or key[3]: group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if key[3]: _fine.append(group)
		if key[5]: key[5].add_child(group)
		else: add_child(group)
	for bucket in clusters:
		if clusters[bucket].indices.is_empty(): continue
		var group := MeshInstance3D.new()
		group.mesh = clusters[bucket].bake()
		if bucket[0]=="Waterfall": _fluids.append(group)
		else: group.material_override = _finish(bucket[0],false)
		if bucket[0]=="!" or bucket[2]: group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if bucket[2]: _fine.append(group)
		if bucket[3]: bucket[3].add_child(group)
		else: add_child(group)
	_meshes.clear()
	set_physics_process(not _rotors.is_empty())
	_cells.clear()
	_shapes.clear()
	_hulls.clear()
	_paints.clear()
	_bodies.clear()
	_moving_bodies.clear()

func quality(district, options: Dictionary):
	if _cloudbank:
		if options.sky and options.volumes:
			var mist := ShaderMaterial.new()
			mist.shader = preload("clouds.gdshader")
			mist.set_shader_parameter("panorama",district.scan("sky"))
			mist.set_shader_parameter("motion",options.motion)
			_cloudbank.material_override = mist
		else:
			_cloudbank.material_override = _finish("sky",false)
	for group in _fluids: group.material_override = district.finish("Waterfall")
	for mat in _surfaces:
		mat.albedo_texture = district.scan(_surfaces[mat]) if options.surfaces else null
	for group in _fine:
		group.visibility_range_end = 134. if options.detail else 62.
		group.visibility_range_end_margin = 12.
	for label in _markers: label.visibility_range_end = 215. if options.detail else 90.

func box(at: Vector3, size: Vector3, paint: String, solid := true, rot := Vector3.ZERO):
	_put("box",at,size,paint,solid,Basis.from_euler(rot))

func cyl(at: Vector3, radius: float, height: float, paint: String, solid := false, rot := Vector3.ZERO, sides := 16, top := -1.):
	var widest := maxf(.001,maxf(radius,top))
	if top<=radius or top<0:
		_put("cyl",at,Vector3(widest*2,height,widest*2),paint,solid,Basis.from_euler(rot),sides,1. if top<0 else top/widest)
	else:
		_put("cyl",at,Vector3(top*2,height,top*2),paint,solid,Basis.from_euler(rot)*Basis(Vector3.RIGHT,PI),sides,radius/top)

func orb(at: Vector3, size: Vector3, paint: String, solid := false, rot := Vector3.ZERO):
	_put("orb",at,size,paint,solid,Basis.from_euler(rot))

func rock(at: Vector3, size: Vector3, paint: String, solid := true, rot := Vector3.ZERO):
	_put("rock",at,size,paint,solid,Basis.from_euler(rot))

func beam(a: Vector3,b: Vector3,radius: float,paint: String,solid := false,sides := 10):
	if a.is_equal_approx(b): return
	_put("cyl",(a+b)*.5,Vector3(2*radius,a.distance_to(b),2*radius),paint,solid,Basis(Quaternion(Vector3.UP,a.direction_to(b))),sides)

func plank(a: Vector3,b: Vector3,width: float,thick: float,paint: String,solid := true):
	if a.is_equal_approx(b): return
	var basis := Basis.looking_at(b-a)
	_put("box",(a+b)*.5-basis.y*thick*.5,Vector3(width,thick,a.distance_to(b)),paint,solid,basis)

func hoop(at: Vector3,radius: float,tube: float,paint: String,rot := Vector3.ZERO,solid := false,segments := 32):
	var basis := Basis.from_euler(rot)
	var a := at+basis.x*radius
	for i in range(1,segments+1):
		var b := at+basis*Vector3(cos(TAU*i/segments),sin(TAU*i/segments),0)*radius
		# Overlap the mitres so a ray cannot slip between adjacent flat caps.
		var overlap := a.direction_to(b)*tube*tan(PI/segments)
		beam(a-overlap,b+overlap,tube,paint,solid)
		a = b

func sign_text(at: Vector3, words: String, height: float, paint: String, yaw := 0.) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.position = at
	label.rotation.y = yaw
	label.font_size = 80
	label.pixel_size = height/64.
	label.modulate = Color(paint.get_slice("@",0).trim_suffix("!"))
	label.outline_size = 4
	label.outline_modulate = Color("131323")
	label.double_sided = false
	_markers.append(label)
	add_child(label)
	return label

func grass(at: Vector3, height: float, paint := "829950"):
	for i in 6:
		var angle := i*2.4
		var dir := Vector3(cos(angle),0,sin(angle))
		var tip := at+height*(dir*.44+Vector3.UP*(.68+.3*cos(i*2.)))
		beam(at+dir*.12*height,tip,.044*height,paint,false,4)

func shrub(at: Vector3,radius: float,paint := "548846"):
	for i in 6:
		var dir := Vector3(cos(i*2.4),.55+.25*sin(i*1.7),sin(i*2.4))
		rock(at+dir*radius*.53,Vector3(1.,.94,1.3)*radius,paint,false,dir)

func tree(at: Vector3,height: float,kind := "pine"):
	var tip := at+Vector3.UP*height
	var trunk := "664933" if kind!="bamboo" else "7c9945"
	var thick := height*(.017 if kind=="bamboo" else .037)
	cyl(at+Vector3.UP*height*.39,thick,height*.78,trunk,false,Vector3.ZERO,9,thick*.56)
	match kind:
		"pine":
			for n in 4:
				cyl(at+Vector3.UP*height*(.38+.14*n),height*(.25-.038*n),height*.38,["183e40","255046","356959","517d60"][n],false,Vector3(0,n,0),10,0.)
		"palm","bamboo":
			for j in 9:
				var axis := Vector3(cos(2.4*j),0,sin(2.4*j))
				var start := tip-Vector3.UP*height*(.24 if kind=="palm" else .18+j*.058)
				var pivot := start+(axis*.18+Vector3.UP*(.13+.07*sin(j)))*height
				var end := pivot+(axis*.17-Vector3.UP*.14)*height
				plank(start,pivot,.092*height,.012*height,"51864a",false)
				plank(pivot,end,.058*height,.012*height,"88a941",false)
				cyl(at+Vector3.UP*height*(.06+.075*j),thick*1.15,height*.019,"9b8651",false)
		_:
			for j in 7:
				var axis := Vector3(cos(2.4*j),0,sin(2.4*j))
				var pivot := at+(axis*.16+Vector3.UP*(.51+j*.05))*height
				var end := pivot+(axis*.10+Vector3.UP*.15)*height
				beam(at+Vector3.UP*.37*height,pivot,thick*.52,trunk)
				beam(pivot,end,thick*.33,trunk)
				if kind!="dead":
					rock(end,Vector3(.55,.31,.51)*height,["397644","62954c","80a544"][j%3],false,Vector3(.12,j,.14))

func _fixture(at: Vector3, yaw: float, offset: Vector3, size: Vector3, tint: String, solid := false):
	box(at+offset.rotated(Vector3.UP,yaw),size,tint,solid,Vector3(0,yaw,0))

func chair(at: Vector3, yaw := 0., paint := "586179"):
	_fixture(at,yaw,Vector3(0,.48,0),Vector3(.54,.12,.52),paint)
	_fixture(at,yaw,Vector3(0,.775,.23),Vector3(.54,.53,.075),paint)
	_fixture(at,yaw,Vector3(0,.99,.27),Vector3(.42,.022,.02),"b9b2ac")
	_fixture(at,yaw,Vector3(0,.417,0),Vector3(.515,.04,.49),"282937")
	_fixture(at,yaw,Vector3(0,.294,.183),Vector3(.4,.034,.038),"525565")
	for x in [-.205,.205]:
		_fixture(at,yaw,Vector3(x,.65,.275),Vector3(.03,.266,.03),"898690")
		for z in [-.19,.19]:
			_fixture(at,yaw,Vector3(x,.22,z),Vector3(.04,.46,.04),"333544")
			_fixture(at,yaw,Vector3(x,.04,z),Vector3(.054,.074,.054),"727582")

func desk(at: Vector3,yaw := 0.,paint := "896040"):
	_fixture(at,yaw,Vector3(0,.765,0),Vector3(1.8,.09,.86),paint,true)
	_fixture(at,yaw,Vector3(0,.707,0),Vector3(1.74,.035,.79),"302933")
	_fixture(at,yaw,Vector3(0,.537,-.331),Vector3(1.5,.31,.043),paint)
	for x in [-.76,.76]:
		_fixture(at,yaw,Vector3(x,.36,0),Vector3(.085,.72,.74),"424152")
		_fixture(at,yaw,Vector3(x,.037,0),Vector3(.114,.074,.77),"242438")
	_fixture(at,yaw,Vector3(.53,.6,0),Vector3(.4,.22,.76),paint)
	_fixture(at,yaw,Vector3(.53,.59,.39),Vector3(.17,.04,.04),"cec5af")
	_fixture(at,yaw,Vector3(.66,.6,.376),Vector3(.028,.028,.01),"202030")

func console_panel(at: Vector3,yaw := 0.,paint := "424758"):
	_fixture(at,yaw,Vector3(0,.53,-.125),Vector3(1.7,1.06,.62),paint,true)
	_fixture(at,yaw,Vector3(0,1.,.1),Vector3(1.8,.11,.94),paint)
	for side in [-1,1]:
		_fixture(at,yaw,Vector3(.43*side,1.39,-.25),Vector3(.84,.65,.155),"191932")
		_fixture(at,yaw,Vector3(.43*side,1.39,-.167),Vector3(.76,.54,.015),"194062")
		for i in 6:
			var w := .35+.19*sin(i*2.+side)
			_fixture(at,yaw,Vector3(.43*side-.29+w*.5,1.56-.063*i,-.153),Vector3(w,.021,.02),"79eaf1!" if i>0 else "ffc15a!")
			_fixture(at,yaw,Vector3(side*(.12+.124*i),1.07,.29),Vector3(.083,.05,.105),"ffaf47!" if i==5 else "969eb1")
		_fixture(at,yaw,Vector3(.43*side,1.067,.415),Vector3(.66,.03,.042),"cdcdd5")

func locker(at: Vector3,yaw := 0.,paint := "566578"):
	_fixture(at,yaw,Vector3(0,1.,0),Vector3(.85,2.,.63),paint,true)
	_fixture(at,yaw,Vector3(0,1.,.32),Vector3(.77,1.88,.035),"313140")
	_fixture(at,yaw,Vector3(0,1.,.342),Vector3(.74,1.84,.02),paint)
	for i in 4: _fixture(at,yaw,Vector3(0,1.78-i*.061,.36),Vector3(.42,.032,.024),"27283c")
	_fixture(at,yaw,Vector3(.26,1.,.39),Vector3(.04,.21,.1),"c6bcb4")
	_fixture(at,yaw,Vector3(0,1.43,.36),Vector3(.24,.09,.02),"ded9ce")

func crate(at: Vector3,scale_m := 1.,paint := "946540",solid := true):
	var centre := at+Vector3.UP*scale_m*.5
	box(centre,Vector3.ONE*scale_m,paint,solid)
	for x in [-.33,.33]:
		box(centre+Vector3.RIGHT*x*scale_m,Vector3(.065,1.012,1.02)*scale_m,"3e404c",false)
	box(centre+Vector3(0,.19,.506)*scale_m,Vector3(.29,.18,.02)*scale_m,"ded0b3",false)
	for i in 7:
		box(centre+Vector3(.025*i-.1,.18,.518)*scale_m,Vector3(.012+.009*(i%2),.089,.008)*scale_m,"2e2631",false)
	for s in [-1,1]:
		box(centre+Vector3(s*.5,.31,0)*scale_m,Vector3(.01,.1,.36)*scale_m,"282638",false)
		box(centre+Vector3(0,s*.449,0)*scale_m,Vector3(1.014,.085,1.014)*scale_m,"514139",false)

func lamp(at: Vector3,paint := "ffdc91!"):
	box(at,Vector3(1.3,.15,.42),"32313b",false)
	box(at-Vector3.UP*.082,Vector3(1.18,.06,.325),paint,false)
