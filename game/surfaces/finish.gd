extends RefCounted

const METAL = preload("res://surfaces/Metal009_1K-JPG_NormalGL.jpg")
const WEAVE = preload("res://surfaces/Fabric036_1K-JPG_NormalGL.jpg")
const METAL_ROUGH = preload("res://surfaces/Metal009_1K-JPG_Roughness.jpg")
const WEAVE_ROUGH = preload("res://surfaces/Fabric036_1K-JPG_Roughness.jpg")

# Object-space projection also covers lofted parts that have no UVs.
static func coat(mat: StandardMaterial3D, repeats: float, fabric := false):
	mat.roughness = 1. if fabric else .83
	mat.metallic = 0. if fabric else .34
	# Avoid six triplanar texture samples per pixel on WebGL.
	if OS.has_feature("web"): return
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE*repeats
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.normal_enabled = true
	mat.normal_texture = WEAVE if fabric else METAL
	mat.normal_scale = .55 if fabric else .24
	mat.roughness_texture = WEAVE_ROUGH if fabric else METAL_ROUGH

# Rounded faces with a narrow chamfer, preserving the original extents.
static func shell(size: Vector3, radius: float) -> ArrayMesh:
	var box := BoxMesh.new()
	box.size = size
	box.subdivide_width = 2
	box.subdivide_height = 2
	box.subdivide_depth = 2
	var arrays := box.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var faces := PackedVector2Array()
	var half := size*.5
	var r := minf(radius,minf(half.x,minf(half.y,half.z))*.45)
	for i in points.size():
		faces.append(Vector2(1.+absf(normals[i].x),absf(normals[i].y)))
		var direction := points[i].sign()
		var corner := (half-Vector3.ONE*r)*direction
		var outer := (points[i].abs()/half).round()
		var normal := (direction*outer).normalized()
		points[i] = corner + normal*r
		normals[i] = normal
	arrays[Mesh.ARRAY_TEX_UV2] = faces
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh
