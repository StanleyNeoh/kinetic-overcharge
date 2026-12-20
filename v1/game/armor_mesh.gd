extends RefCounted
# Bake the beveled shells of one rigid body part into two draws.
const INK = Color("141a2c")
const RUBBER = Color("252c43")
const GUNMETAL = Color("495875")
const WHITE = Color("d3e1f2")
const RING = [Vector2(1,0.52),Vector2(0.64,1),Vector2(-0.64,1),Vector2(-1,0.52),
	Vector2(-1,-0.52),Vector2(-0.64,-1),Vector2(0.64,-1),Vector2(1,-0.52)]
var paint: Color
var glow: Color
var surfaces := [SurfaceTool.new(), SurfaceTool.new()]
var frame := Transform3D.IDENTITY

func _init(accent: Color, light: Color):
	paint = accent
	glow = light
	for surface in surfaces:
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_smooth_group(-1)

func plate(at: Vector3, size: Vector3, color: Color, taper := 1.0):
	var half := Vector3.UP*size.y*0.5
	link(at-half,at+half,size.x,size.z,color,taper)

func link(a: Vector3, b: Vector3, width: float, depth: float, color: Color, taper := 1.0):
	var surface: SurfaceTool = surfaces[int(color==glow)]
	surface.set_color(color)
	var axis := a.direction_to(b)
	var right := axis.cross(Vector3.BACK).normalized()
	if right.is_zero_approx(): right = Vector3.RIGHT
	var front := right.cross(axis)
	var previous := PackedVector3Array()
	for t in [0.0,0.12,0.88,1.0]:
		var ring := PackedVector3Array()
		var bevel := 0.78 if t==0 or t==1 else 1.0
		var radius := lerpf(1,taper,t)*0.5*bevel
		for p in RING:
			var offset: Vector3 = right*width*p.x + front*depth*p.y
			ring.append(frame*(a.lerp(b,t)+offset*radius))
		for i in 8:
			var j := (i+1)%8
			if t==0: triangle(surface,frame*a,ring[j],ring[i])
			if t==1: triangle(surface,frame*b,ring[i],ring[j])
			if t>0:
				triangle(surface,previous[i],previous[j],ring[j])
				triangle(surface,previous[i],ring[j],ring[i])
		previous = ring

func triangle(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3):
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)

func bake() -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := ArrayMesh.new()
	for i in 2:
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.38
		mat.metallic = 0.23
		if not i: preload("res://surfaces/finish.gd").coat(mat,2.)
		if i: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		surfaces[i].set_material(mat)
		surfaces[i].generate_normals()
		surfaces[i].index()
		surfaces[i].commit(mesh)
	instance.mesh = mesh
	return instance

func thigh(a: Vector3, b: Vector3):
	link(a,b,0.225,0.245,RUBBER,0.72)
	link(a.lerp(b,0.13),a.lerp(b,0.62),0.242,0.254,GUNMETAL,0.88)
	link(a.lerp(b,0.3),a.lerp(b,0.38),0.244,0.259,INK)
	link(a.lerp(b,0.64),a.lerp(b,0.72),0.208,0.22,paint)
	link(a.lerp(b,0.73),a.lerp(b,0.77),0.198,0.212,glow)
	plate(b,Vector3(0.177,0.18,0.193),INK)

func shin(a: Vector3,b: Vector3):
	link(a,b,0.2,0.21,RUBBER,0.72)
	var f := Vector3.BACK
	link(a+f*0.045,a.lerp(b,0.76)+f*0.046,0.19,0.173,WHITE,0.67)
	plate(a+f*0.1,Vector3(0.185,0.158,0.113),paint,0.84)
	plate(a+f*0.159,Vector3(0.105,0.022,0.018),glow)
	link(a.lerp(b,0.22)+f*0.13,a.lerp(b,0.65)+f*0.117,0.047,0.025,GUNMETAL,0.6)
	link(a.lerp(b,0.76),b,0.176,0.196,INK)
	link(a.lerp(b,0.81),a.lerp(b,0.88),0.181,0.201,glow)

func boot(at: Vector3):
	plate(at+Vector3(0,-0.075,0.068),Vector3(0.19,0.065,0.337),INK)
	plate(at+Vector3(0,-0.012,0.062),Vector3(0.19,0.155,0.335),GUNMETAL,0.79)
	plate(at+Vector3(0,-0.027,0.162),Vector3(0.174,0.107,0.15),paint)
	plate(at+Vector3(0,0.027,0.078),Vector3(0.158,0.081,0.075),RUBBER)
	plate(at+Vector3(0,0.055,0.11),Vector3(0.089,0.021,0.018),glow)
