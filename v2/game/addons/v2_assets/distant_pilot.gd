@tool
extends RefCounted

# Export only. Use the existing simplified triangles and skin weights.
# At five pixels per metre, tint at the vertices instead of submitting a
# draw per fabric, buckle, iris and highlight. Keep glass in its own pass.
var points := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var bones := PackedInt32Array()
var weights := PackedFloat32Array()
var indices := PackedInt32Array()
var textures := {}

static func build(state: GLTFState, model: Node3D):
	var parts := model.find_children("*","MeshInstance3D",true,false)
	if parts.is_empty(): return
	var first: MeshInstance3D = parts[0]
	var batches := [new(),new()]
	for part in parts:
		if part.skin!=first.skin or part.get_parent()!=first.get_parent() or not part.transform.is_equal_approx(first.transform):
			push_error("Unexpected pilot rig bind transform")
			return
	for entry in state.meshes:
		var mesh: ImporterMesh = entry.mesh
		for i in mesh.get_surface_count():
			var mat: StandardMaterial3D = mesh.get_surface_material(i)
			var glass := mat.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA
			batches[int(glass)].append(mesh,i,mat)
	var distant := ArrayMesh.new()
	for i in batches.size(): batches[i].finish(distant,i==1)
	first.mesh.set_meta(&"distant",distant)

func append(mesh: ImporterMesh, surface: int, mat: StandardMaterial3D):
	var data := mesh.get_surface_arrays(surface)
	var triangles: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	for level in mesh.get_surface_lod_count(surface):
		if mesh.get_surface_lod_size(surface,level)<=.12:
			triangles = mesh.get_surface_lod_indices(surface,level)
	var image: Image
	if mat.albedo_texture:
		if not textures.has(mat.albedo_texture):
			textures[mat.albedo_texture] = mat.albedo_texture.get_image()
		image = textures[mat.albedo_texture]
	var remap := PackedInt32Array()
	remap.resize(data[Mesh.ARRAY_VERTEX].size())
	remap.fill(-1)
	for v in triangles:
		if remap[v]<0:
			remap[v] = points.size()
			points.append(data[Mesh.ARRAY_VERTEX][v])
			normals.append(data[Mesh.ARRAY_NORMAL][v])
			var color := mat.albedo_color
			if image:
				var uv: Vector2 = data[Mesh.ARRAY_TEX_UV][v]
				color *= image.get_pixelv(Vector2i(uv.posmod(1.)*Vector2(image.get_size())))
			colors.append(color)
			for j in 4:
				bones.append(data[Mesh.ARRAY_BONES][v*4+j])
				weights.append(data[Mesh.ARRAY_WEIGHTS][v*4+j])
		indices.append(remap[v])

func finish(mesh: ArrayMesh, glass: bool):
	if points.is_empty(): return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	if glass: mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.surface_set_material(mesh.get_surface_count()-1,mat)
