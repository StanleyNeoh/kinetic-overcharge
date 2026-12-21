extends RefCounted

# Combine rigid, indexed triangles with plain or world-triplanar paint.
# Only the positions, normals and tint are needed by these materials.
var points := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()

func append(mesh: Mesh, pose: Transform3D, tint: Color):
	var data := mesh.surface_get_arrays(0)
	var offset := points.size()
	var basis := pose.basis.inverse().transposed()
	var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	points.append_array(pose*vertices)
	for normal: Vector3 in data[Mesh.ARRAY_NORMAL]:
		normals.append((basis*normal).normalized())
		colors.append(tint)
	for index: int in data[Mesh.ARRAY_INDEX]:
		indices.append(index+offset)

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
