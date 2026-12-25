@tool
extends RefCounted

# A raised finish can compete with its backing at flight distances even
# when the faces are distinct up close. Remove the buried triangles only.
const EPS := .0002
# At 400 m a 24-bit depth buffer with a 5 cm near plane can quantize
# about 19 cm to the same value. Compare within quarter-metre bands.
const RECESS := .20
const FINE_RECESS := .025
const BANDS_PER_METRE := 4.
var planes := {}
var bounds: Array[Rect2] = []
var depths := PackedFloat32Array()
# Each piece keeps the original Site cell key, row offset, transform and tint.
# A face stores its piece index and local side as one integer (6 * index + side).
var pieces: Array = []
var faces: Array[int] = []
# Indexed by cell key, row offset and side. An empty polygon list hides that face.
var cuts := {}
# Practice boxes may switch to an uncut low-detail mesh or be culled.
# Keep both sides of each inlay together.
var inlays := {}
var practice := false

# Site cells identify a shared finish. Practice uses the drawing node as
# its identity because even identically tinted blocks have local textures.
func collect_block(node: GeometryInstance3D, mesh: Mesh, poses: Array, bevel := 0.):
	practice = true
	var size := mesh.get_aabb().size
	if mesh is QuadMesh: size.z = 1.
	var row := []
	for pose: Transform3D in poses:
		row.append(Transform3D(pose.basis*Basis.from_scale(size),pose.origin))
		row.append(Color.WHITE)
	collect([mesh,node,null,false,false,null],row,bevel)

# Face numbers are pairs (-,+) along each local axis. Cylinders only
# contribute their flat ends. Index in world space across material cells.
func collect(key: Array, row: Array, bevel := 0.):
	var cylinder := key[0] as CylinderMesh
	var decal := key[0] is QuadMesh
	if not practice and (key[4] or key[1]=="sky" or not (cylinder or key[0] is BoxMesh)): return
	var axes := range(3)
	if cylinder: axes = [1]
	if decal: axes = [2]
	for i in range(0,row.size(),2):
		var pose: Transform3D = row[i]
		var part := pieces.size()
		pieces.append([key,i,pose,row[i+1],bevel])
		for axis in axes:
			var edge := pose.basis[axis]
			var direction := edge.normalized()
			var span := (pose.basis[(axis+1)%3].abs()+pose.basis[(axis+2)%3].abs())*.5
			var snapped := Vector3i((direction*1000.).round())
			var u := (snapped.abs().max_axis_index()+1)%3
			var v := (u+1)%3
			for side in 2:
				if decal and not side: continue
				var radius := 1.
				if cylinder and side:
					radius = cylinder.top_radius*2.
					if radius==0.: continue
				var sign_f := 1. if side else -1.
				var normal := direction*sign_f
				var centre := pose.origin if decal else pose.origin+edge*(.5*sign_f)
				var point := Vector2(centre[u],centre[v])
				var half := Vector2(span[u],span[v])*radius
				var axis_key := snapped if side else -snapped
				var depth := normal.dot(centre)
				# A raised face can only mask geometry within the thickness
				# of its own solid. Include the preceding band if it reaches it.
				var band := roundi(depth*BANDS_PER_METRE)
				var entry := Vector3(point.x-half.x,bounds.size(),band)
				var bucket := Vector4i(axis_key.x,axis_key.y,axis_key.z,band)
				planes.get_or_add(bucket,[]).append(entry)
				var reach := minf(edge.length(),FINE_RECESS if key[3] else RECESS)
				if roundi((depth-reach-EPS)*BANDS_PER_METRE)<band:
					bucket.w -= 1
					planes.get_or_add(bucket,[]).append(entry)
				depths.append(depth)
				bounds.append(Rect2(point-half,half*2.))
				faces.append(part*6+axis*2+side)

func resolve():
	# Sweep the projected faces from left to right on each plane.
	for bucket: Vector4i in planes:
		var group: Array = planes[bucket]
		if group.size()<2: continue
		var oblique := absi(bucket.x)+absi(bucket.y)+absi(bucket.z)>1000
		group.sort()
		for i in group.size()-1:
			var entry: Vector3 = group[i]
			var a := int(entry.y)
			var rect := bounds[a]
			for j in range(i+1,group.size()):
				var next: Vector3 = group[j]
				if next.x>=rect.end.x-EPS: break
				var b := int(next.y)
				if not rect.intersects(bounds[b]): continue
				if entry.z!=bucket.w and next.z!=bucket.w: continue
				var delta := depths[b]-depths[a]
				if absf(delta)>RECESS+EPS: continue
				var overlap := rect.intersection(bounds[b])
				if minf(overlap.size.x,overlap.size.y)<=EPS: continue
				var first: Array = pieces[faces[a]/6]
				var second: Array = pieces[faces[b]/6]
				var ka: Array = first[0]
				var kb: Array = second[0]
				if ka[5]!=kb[5] or (ka[1]==kb[1] and first[3]==second[3]): continue
				# Nearly identical rotations at altitude can give different
				# plane constants. Measure both centres along the same normal.
				if oblique:
					var axis: Vector3 = first[2].basis[faces[a]%6/2]
					var normal := axis.normalized()*(1. if faces[a]%2 else -1.)
					delta = normal.dot(centre_of(second,faces[b]%6)-centre_of(first,faces[a]%6))
					if absf(delta)>RECESS+EPS: continue
				# Depth resolution falls with distance squared. Small details
				# disappear before their distinct layers can compete. Keep
				# them instanced, but always handle truly coincident faces.
				if absf(delta)>EPS and not practice:
					if (ka[3] or kb[3]) and absf(delta)>FINE_RECESS: continue
					if overlap.size.length_squared()<absf(delta)*4.: continue
				# Never open a hole under a prop that can disappear at a
				# different detail distance, or a separately moving object.
				if ka[3] and kb[3] and ka[2]!=kb[2]: continue
				var trim_first: bool = ka[3] if ka[3]!=kb[3] else rect.get_area()>=bounds[b].get_area()
				if absf(delta)>EPS:
					trim_first = delta>0.
					if ka[3]!=kb[3] and trim_first!=ka[3]: continue
				elif ka[0] is QuadMesh or kb[0] is QuadMesh:
					trim_first = kb[0] is QuadMesh
				if trim_first: subtract(first,faces[a]%6,second,faces[b]%6,delta)
				else: subtract(second,faces[b]%6,first,faces[a]%6,-delta)
	planes.clear()
	pieces.clear()
	bounds.clear()
	depths.clear()
	faces.clear()

static func centre_of(part: Array, face: int) -> Vector3:
	var pose: Transform3D = part[2]
	if part[0][0] is QuadMesh: return pose.origin
	return pose.origin+pose.basis[face/2]*(.5 if face%2 else -.5)

static func outline(part: Array, face: int, inset := 0.) -> PackedVector3Array:
	var pose: Transform3D = part[2]
	var axis := face/2
	var positive := face%2==1
	var centre := centre_of(part,face)
	var cylinder := part[0][0] as CylinderMesh
	if cylinder:
		var ring := PackedVector3Array()
		# A tapered cap cuts only its cross-section at the backing plane.
		var t := clampf(inset/pose.basis.y.length(),0.,1.)
		var radius := lerpf(cylinder.bottom_radius,cylinder.top_radius,1.-t if positive else t)
		if radius==0.: return ring
		for i in cylinder.radial_segments:
			var angle := TAU*i/cylinder.radial_segments
			ring.append(centre+pose.basis*Vector3(sin(angle)*radius,0,cos(angle)*radius))
		if positive: ring.reverse()
		return ring
	var u := pose.basis[(axis+1)%3]*.5
	var v := pose.basis[(axis+2)%3]*(.5 if positive else -.5)
	if part[4]:
		u -= u.normalized()*part[4]
		v -= v.normalized()*part[4]
	return PackedVector3Array([centre-u-v,centre-u+v,centre+u+v,centre+u-v])

func subtract(part: Array, face: int, other: Array, cover: int, delta: float):
	if part[0][0] is QuadMesh: return
	if other[0][0] is QuadMesh and absf(delta)>EPS: return
	var pose: Transform3D = part[2]
	var front: Transform3D = other[2]
	# A detached plate must leave an intact surface behind the air gap.
	if delta>front.basis[cover/2].length()+EPS: return
	var normal := pose.basis[face/2].normalized()*(1. if face%2 else -1.)
	var centre := centre_of(part,face)
	var mask := outline(other,cover,maxf(0.,delta))
	if mask.is_empty(): return
	for vertex in mask:
		if absf(normal.dot(vertex-centre)-delta)>EPS: return
	if practice:
		inlays[part[0][1]] = true
		inlays[other[0][1]] = true
	var pieces_at_face: Dictionary = cuts.get_or_add(part[0],{}).get_or_add(part[1],{})
	var polygons: Array = pieces_at_face.get_or_add(face,[outline(part,face)])
	var result := []
	for polygon: PackedVector3Array in polygons:
		# Both outlines are clockwise convex polygons. Each outside strip
		# is final. Only the inside portion needs the next clipping plane.
		var remaining := polygon
		var start := result.size()
		for j in mask.size():
			var edge := mask[j]-mask[j-1]
			var plane := Plane(normal.cross(edge).normalized(),mask[j])
			var outside := Geometry3D.clip_polygon(remaining,-plane)
			if outside.size()>=3: result.append(outside)
			remaining = Geometry3D.clip_polygon(remaining,plane)
			if remaining.size()<3:
				result.resize(start)
				result.append(polygon)
				break
	pieces_at_face[face] = result
