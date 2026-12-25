extends SceneTree

# Camera-space rest positions in metres. The weapon axis is local -X.
const CARRY = {
	"grapple": Vector3(.19,-.205,-.415),
	"launcher": Vector3(.235,-.15,-.37),
	"sniper": Vector3(.18,-.175,-.39),
	"shotgun": Vector3(.16,-.14,-.32),
	"mirage": Vector3(.16,-.145,-.35),
	"marksman":Vector3(.17,-.167,-.38),"autocannon":Vector3(.21,-.19,-.44),
	"demolisher": Vector3(.205,-.17,-.42),"whip":Vector3(.167,-.115,-.435),
	"minigun": Vector3(.185,-.275,-.58),
	"revolver": Vector3(.15,-.115,-.36),
	"frontier": Vector3(.15,-.115,-.36),
	"katana": Vector3(0,-.14,-.49),
}
const SIGHTS = {"marksman":.104,"autocannon":.14,"demolisher":.14,"grapple":.095,"launcher":.145,"sniper":.104,"shotgun":.069,"mirage":.074,"minigun":.21,"revolver":.056,"frontier":.056,"katana":.14}
const ITEMS = ["sniper","marksman","autocannon","launcher","revolver","frontier","shotgun","mirage","demolisher","whip","minigun","katana","grapple","sentry","beacon","coin","hammer","web","grenade","wings","winch"]
const TEXTURED = ["sniper","marksman","autocannon","launcher","revolver","frontier","shotgun","mirage","demolisher","whip","minigun","sentry"]
var cam := Camera3D.new()
var contour := MeshInstance3D.new()
var dest := ""
var draw := false
var turns := false

func _initialize():
	run.call_deferred()

func setup():
	root.msaa_3d = Viewport.MSAA_4X
	root.add_child(cam)
	cam.current = true
	cam.near = .005
	cam.far = 32
	cam.fov = 58
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("dae0e8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f2ebff")
	env.ambient_light_energy = .71
	cam.environment = env
	for p in [Vector3(-2,4,3),Vector3(3,2,-3)]:
		var sun := DirectionalLight3D.new()
		root.add_child(sun)
		sun.position = p
		sun.look_at(Vector3.ZERO)
		sun.light_energy = .85
	var shader := ShaderMaterial.new()
	shader.shader = Shader.new()
	shader.shader.code = FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/../rogue-ink-01/contour.gdshader")
	contour.mesh = QuadMesh.new()
	contour.mesh.size = Vector2(2,2)
	contour.material_override = shader
	contour.extra_cull_margin = 12
	cam.add_child(contour)
	contour.position.z = -1

func capture(key: String):
	if not draw:
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	assert(img.save_png(dest.path_join(key+".png"))==OK)

func check_item(folder: String, key: String):
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	assert(doc.append_from_file(folder.path_join(key+".glb"),state)==OK)
	var item := doc.generate_scene(state) as Node3D
	root.add_child(item)
	var bounds := AABB()
	var triangles := 0
	for ob in item.find_children("*","MeshInstance3D",true,false):
		var box: AABB = ob.global_transform * ob.get_aabb()
		bounds = box if triangles==0 else bounds.merge(box)
		for i in ob.mesh.get_surface_count():
			var data = ob.mesh.surface_get_arrays(i)
			assert(data[Mesh.ARRAY_COLOR] != null)
			if key in TEXTURED:
				assert(data[Mesh.ARRAY_TEX_UV] != null)
				var finish := ob.mesh.surface_get_material(i) as StandardMaterial3D
				assert(finish and finish.vertex_color_use_as_albedo)
				assert(finish.albedo_texture and finish.albedo_texture.get_size()==Vector2(512,512))
			for p in data[Mesh.ARRAY_VERTEX]:
				assert(p.is_finite())
			triangles += data[Mesh.ARRAY_INDEX].size()/3
	assert(triangles>0)
	print(key," triangles ",triangles," size ",bounds.size)
	var center := bounds.get_center()
	if key=="sentry" or key=="beacon":
		assert(absf(bounds.position.y)<.0001)
	for part in {"sentry":["Swivel","Elevation","Rotor"],"minigun":["Rotor"],
			"beacon":["Sweep"],"grapple":["Reel","Anchor"],"revolver":["Bolt","Magazine"],
			"web":["Cartridge"],"grenade":["Cartridge"],"wings":["Wings"],"winch":["Winch"],
			"frontier":["Hammer","Cylinder"],
			"demolisher":["Drum","GripL"],"whip":["Handle","Lash","GripR","Tip"],
			"marksman":["Bolt","Magazine","GripL"],"autocannon":["Bolt","Magazine","GripL"],
			"mirage":["Bolt","Magazine","GripL"],"shotgun":["Pump"],"hammer":["GripR","GripL"]}.get(key,[]):
		assert(item.find_child(part,true,false) is Node3D)
	if key=="minigun":
		var grip := item.find_child("GripL",true,false) as Node3D
		var rear := item.find_child("GripR",true,false) as Node3D
		assert(grip.position.y>0 and rear.position.y<0 and grip.position.x<rear.position.x)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	contour.visible = true
	var direction := Vector3(-.53,.33,1)
	if key=="beacon": direction = Vector3(-.37,.84,1)
	if key=="hammer": direction = Vector3(-.31,.18,1)
	if key=="coin": direction = Vector3(-.4,.15,1)
	if key=="katana": direction = Vector3(.65,.32,1)
	cam.position = center + direction*3
	cam.look_at(center)
	var ext := Vector2.ZERO
	for i in 8:
		var p := cam.to_local(bounds.get_endpoint(i))
		ext = ext.max(Vector2(abs(p.x),abs(p.y)))
	cam.size = 2.15*max(ext.y,ext.x*9/16)
	contour.material_override.set_shader_parameter("gap_m",cam.size*.009)
	await capture(key)
	if key in TEXTURED and key!="sentry":
		# Match the left-facing inspection drawings without foreshortening.
		var three_quarter := cam.transform
		var original_size := cam.size
		cam.position = center + Vector3(0,0,3)
		cam.look_at(center)
		cam.size = 1.08*maxf(bounds.size.y,bounds.size.x*9/16)
		contour.material_override.set_shader_parameter("gap_m",cam.size*.006)
		await capture(key+"-inspect")
		cam.transform = three_quarter
		cam.size = original_size
		contour.material_override.set_shader_parameter("gap_m",cam.size*.009)
	if key=="minigun":
		cam.position = center+Vector3(.48,.46,1)*3
		cam.look_at(center)
		cam.size *= 1.13
		await capture("handle")
	if turns:
		var radius := Vector2(bounds.size.x,bounds.size.z).length()
		var elev := .32 if key!="beacon" else .62
		cam.size = 1.08*max(radius*9/16,bounds.size.y*cos(elev)+radius*sin(elev))
		contour.material_override.set_shader_parameter("gap_m",cam.size*.009)
		for i in 48:
			var a := TAU*i/48
			cam.position = center+Vector3(sin(a),tan(elev),cos(a))*3
			cam.look_at(center)
			await capture("%s-turn%02d" % [key,i])
	if CARRY.has(key):
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.transform = Transform3D.IDENTITY
		contour.material_override.set_shader_parameter("gap_m",.011)
		var tip := item.find_child("Tip",true,false) as Node3D
		assert(tip and item.find_child("GripR",true,false))
		assert(tip.global_position.x<0 and abs(tip.global_position.z)<.0001)
		for ads in [false,true]:
			var pos: Vector3 = CARRY[key]
			if key=="whip":
				# Compare the hanging cord with the handle at full extension.
				item.position = pos + (Vector3(-.14,.055,-.075) if ads else Vector3.ZERO)
				item.rotation = Vector3(0,-PI/2+.19,-.12 if ads else -.84)
				var cord := item.find_child("Lash",true,false) as Node3D
				cord.rotation.z = -item.rotation.z
				cord.position = tip.position - cord.basis * tip.position
				assert(not item.find_child("GripL",true,false))
				await capture(key+("-aim" if ads else "-ready"))
				continue
			if ads:
				pos = Vector3(0,-SIGHTS[key],pos.z)
				if key=="shotgun":
					pos.z = -.22
			var target := Vector3(0,0,-12)
			var axis := (target-pos).normalized()
			item.transform = Transform3D(Basis.looking_at(axis)*Basis(Vector3.UP,-PI/2),pos)
			var ray := (tip.global_position-pos).normalized()
			var hit := pos + ray*((target.z-pos.z)/ray.z)
			assert(hit.distance_to(target)<.001)
			assert(cam.unproject_position(hit).distance_to(root.size*.5)<.25)
			if key=="katana":
				assert(item.find_child("GripL",true,false))
				assert(is_zero_approx(pos.x))
			elif not ads:
				assert(pos.x>0 and tip.global_position.x>0)
			# The scope overlay replaces the weapon while scoped.
			if not (ads and key=="sniper"):
				await capture(key+("-aim" if ads else "-ready"))
	item.free()

func run():
	var args := OS.get_cmdline_user_args()
	dest = args[1]
	draw = DisplayServer.get_name()!="headless"
	setup()
	turns = args.has("turns") and draw
	var keys = args.slice(2)
	keys.erase("turns")
	if keys.is_empty(): keys = ITEMS
	for key in keys:
		await check_item(args[0],key)
	print("Equipment review PASS ",keys.size())
	quit()
