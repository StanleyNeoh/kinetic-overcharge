@tool
extends RefCounted

# Combine rigid, indexed triangles with plain or world-triplanar paint.
# Only the positions, normals and tint are needed by these materials.
var points := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()

func append(mesh: Mesh, pose: Transform3D, tint: Color, cuts := {}):
	var data := mesh.surface_get_arrays(0)
	var offset := points.size()
	var basis := pose.basis.inverse().transposed()
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	points.append_array(pose*vertices)
	var local: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	for normal: Vector3 in local:
		normals.append((basis*normal).normalized())
		colors.append(tint)
	for index: int in data[Mesh.ARRAY_INDEX]:
		if not cuts.is_empty():
			var n := local[index]
			var axis := n.abs().max_axis_index()
			# A steep taper can have a mostly vertical side normal. Only
			# vertices on the flat cap belong to the replacement polygon.
			if cuts.has(axis*2+int(n[axis]>0)) and (mesh is BoxMesh or absf(n.y)>.999999): continue
		indices.append(index+offset)
	for face: int in cuts:
		var normal := pose.basis[face/2].normalized()*(1. if face%2 else -1.)
		for polygon: PackedVector3Array in cuts[face]:
			offset = points.size()
			points.append_array(polygon)
			for i in polygon.size():
				normals.append(normal)
				colors.append(tint)
				if i>=2:
					indices.append(offset)
					indices.append(offset+i-1)
					indices.append(offset+i)

func bake() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result
