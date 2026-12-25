@tool
extends Resource

# Editor play and export share one compiler. Store render data only. Each
# site owns its collision, moving parents, materials and quality settings.
const RigidBatch = preload("res://rigid_batch.gd")
const FlushFaces = preload("flush_faces.gd")
const PATH := "res://assets/districts/%s.res"
@export_storage var groups: Array[Dictionary] = []

func compile(cells: Dictionary, rotors: Array):
	var flush := FlushFaces.new()
	for key in cells: flush.collect(key,cells[key])
	flush.resolve()
	# Tapered crystals can have hundreds of different radii. A MultiMesh
	# per unique mesh would submit each crystal separately. Merge singletons
	# in the same cell, keeping moving, fading and transparent parts separate.
	var clusters := {}
	for key in cells:
		var row: Array = cells[key]
		var cuts: Dictionary = flush.cuts.get(key,{})
		if row.size()==2 and key[0] is CylinderMesh and not (key[3] or key[4] or key[5]) and key[1]!="Waterfall":
			cuts.get_or_add(0,{})
		var rotor := rotors.find(key[5])
		if not cuts.is_empty():
			var bucket := [key[1],key[2],key[3],rotor]
			if not clusters.has(bucket): clusters[bucket] = RigidBatch.new()
			for i in cuts:
				clusters[bucket].append(key[0],row[i],row[i+1],cuts[i])
			if cuts.size()*2==row.size(): continue
		groups.append({"surface":key[1],"fine":key[3],"transparent":key[4],"rotor":rotor,
			"mesh":key[0],"instances":instance_buffer(row,cuts)})
	for bucket in clusters:
		if clusters[bucket].indices.is_empty(): continue
		groups.append({"surface":bucket[0],"fine":bucket[2],"transparent":false,"rotor":bucket[3],
			"mesh":clusters[bucket].bake()})

# Headless export doesn't retain MultiMesh transforms. Store the three
# rows of the affine transform followed by RGBA for one bulk upload.
static func instance_buffer(row: Array, cuts: Dictionary) -> PackedFloat32Array:
	var data := PackedFloat32Array()
	data.resize((row.size()/2-cuts.size())*16)
	var offset := 0
	for i in range(0,row.size(),2):
		if cuts.has(i): continue
		var pose: Transform3D = row[i]
		for axis in 3:
			data[offset] = pose.basis.x[axis]
			data[offset+1] = pose.basis.y[axis]
			data[offset+2] = pose.basis.z[axis]
			data[offset+3] = pose.origin[axis]
			offset += 4
		var color: Color = row[i+1]
		data[offset] = color.r
		data[offset+1] = color.g
		data[offset+2] = color.b
		data[offset+3] = color.a
		offset += 4
	return data
