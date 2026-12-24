extends RefCounted

const METAL = preload("res://surfaces/Metal009_1K-JPG_NormalGL.jpg")
const WEAVE = preload("res://surfaces/Fabric036_1K-JPG_NormalGL.jpg")
const METAL_ROUGH = preload("res://surfaces/Metal009_1K-JPG_Roughness.jpg")
const WEAVE_ROUGH = preload("res://surfaces/Fabric036_1K-JPG_Roughness.jpg")

# Object-space projection also covers lofted parts that have no UVs.
static func coat(mat: StandardMaterial3D, repeats: float, fabric := false):
	mat.roughness = 1. if fabric else .83
	mat.metallic = 0. if fabric else .34
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE*repeats
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.normal_texture = WEAVE if fabric else METAL
	mat.normal_scale = .55 if fabric else .24
	preload("res://graphics.gd").finish(mat,WEAVE_ROUGH if fabric else METAL_ROUGH)

static func bevel(size: Vector3, radius: float) -> float:
	return minf(radius,size[size.min_axis_index()]*.225)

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
	var r := bevel(size,radius)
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

# Replace just the flat centre of each cut face. Keep the bevel triangles,
# local concrete projection, tangents and the shared source mesh intact.
static func cut_faces(source: Mesh, to_local: Transform3D, cuts: Dictionary) -> ArrayMesh:
	var data := source.surface_get_arrays(0)
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var keep := PackedInt32Array()
	var replaced := {}
	for i in range(0,indices.size(),3):
		var index := indices[i]
		var n := normals[index]
		var axis := n.abs().max_axis_index()
		var face := axis*2+int(n[axis]>0.)
		if cuts.has(face) and absf(n[axis])>.99999 and normals[indices[i+1]]==n and normals[indices[i+2]]==n:
			replaced[face] = index
		else:
			keep.append(indices[i])
			keep.append(indices[i+1])
			keep.append(indices[i+2])
	for face in replaced:
		var index: int = replaced[face]
		for poly: PackedVector3Array in cuts[face]:
			var start := vertices.size()
			vertices.append_array(to_local*poly)
			for j in poly.size():
				normals.append(normals[index])
				for slot in [Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
					if data[slot]!=null: data[slot].append(data[slot][index])
				if data[Mesh.ARRAY_TANGENT]!=null:
					for k in 4: data[Mesh.ARRAY_TANGENT].append(data[Mesh.ARRAY_TANGENT][index*4+k])
				if j>=2:
					keep.append(start)
					keep.append(start+j-1)
					keep.append(start+j)
	if keep.is_empty(): return null
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_INDEX] = keep
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return result
