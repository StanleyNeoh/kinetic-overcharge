extends RefCounted

# The district is built from intersecting solids. Where two outward faces
# share a plane, keep the smaller inlay and cut its outline out of the other
# face. This changes only the rendered triangles, never the collision hull.
const EPS := .0002
var planes := {}
var bounds: Array[Rect2] = []
# Each piece keeps the original Site cell key, row offset, transform and tint.
# A face stores its piece index and local side as one integer (6 * index + side).
var pieces: Array = []
var faces: Array[int] = []
# Indexed by cell key, row offset and side. An empty polygon list hides that face.
var cuts := {}

# Face numbers are pairs (-,+) along each local axis. Cylinders only
# contribute their flat ends. Index in world space across material cells.
func collect(key: Array, row: Array):
	var cylinder := key[0] as CylinderMesh
	if not cylinder and not key[0] is BoxMesh: return
	if key[4] or key[1]=="sky": return
	for i in range(0,row.size(),2):
		var pose: Transform3D = row[i]
		var part := pieces.size()
		pieces.append([key,i,pose,row[i+1]])
		for axis in range(1,2) if cylinder else range(3):
			var edge := pose.basis[axis]
			var direction := edge.normalized()
			var span := (pose.basis[(axis+1)%3].abs()+pose.basis[(axis+2)%3].abs())*.5
			var snapped := Vector3i((direction*1000.).round())
			var u := (snapped.abs().max_axis_index()+1)%3
			var v := (u+1)%3
			for side in 2:
				var radius := 1.
				if cylinder and side:
					radius = cylinder.top_radius*2.
					if radius==0.: continue
				var sign_f := 1. if side else -1.
				var normal := direction*sign_f
				var centre := pose.origin+edge*(.5*sign_f)
				var point := Vector2(centre[u],centre[v])
				var half := Vector2(span[u],span[v])*radius
				var axis_key := snapped if side else -snapped
				# Five-millimetre bins put integer millimetres away from
				# rounding boundaries. Only exact matches are cut below.
				var bucket := Vector4i(axis_key.x,axis_key.y,axis_key.z,roundi(normal.dot(centre)*200))
				var group: Array = planes.get_or_add(bucket,[])
				group.append(Vector2(point.x-half.x,bounds.size()))
				bounds.append(Rect2(point-half,half*2.))
				faces.append(part*6+axis*2+side)

func resolve():
	# Sweep the projected faces from left to right on each plane.
	for group: Array in planes.values():
		if group.size()<2: continue
		group.sort()
		for i in group.size()-1:
			var a := int(group[i].y)
			var rect := bounds[a]
			for j in range(i+1,group.size()):
				if group[j].x>=rect.end.x-EPS: break
				var b := int(group[j].y)
				if not rect.intersects(bounds[b]): continue
				var overlap := rect.intersection(bounds[b])
				if minf(overlap.size.x,overlap.size.y)<=EPS: continue
				var first: Array = pieces[faces[a]/6]
				var second: Array = pieces[faces[b]/6]
				var ka: Array = first[0]
				var kb: Array = second[0]
				if ka[5]!=kb[5] or (ka[1]==kb[1] and first[3]==second[3]): continue
				# Never open a hole under a prop that can disappear at a
				# different detail distance, or a separately moving object.
				if ka[3] and kb[3] and ka[2]!=kb[2]: continue
				var trim_first: bool = ka[3] if ka[3]!=kb[3] else rect.get_area()>=bounds[b].get_area()
				if trim_first: subtract(first,faces[a]%6,second,faces[b]%6)
				else: subtract(second,faces[b]%6,first,faces[a]%6)
	planes.clear()
	pieces.clear()
	bounds.clear()
	faces.clear()

static func outline(part: Array, face: int) -> PackedVector3Array:
	var pose: Transform3D = part[2]
	var axis := face/2
	var positive := face%2==1
	var centre := pose.origin+pose.basis[axis]*(.5 if positive else -.5)
	var cylinder := part[0][0] as CylinderMesh
	if cylinder:
		var ring := PackedVector3Array()
		var radius := cylinder.top_radius if positive else cylinder.bottom_radius
		for i in cylinder.radial_segments:
			var angle := TAU*i/cylinder.radial_segments
			ring.append(centre+pose.basis*Vector3(sin(angle)*radius,0,cos(angle)*radius))
		if positive: ring.reverse()
		return ring
	var u := pose.basis[(axis+1)%3]*.5
	var v := pose.basis[(axis+2)%3]*(.5 if positive else -.5)
	return PackedVector3Array([centre-u-v,centre-u+v,centre+u+v,centre+u-v])

func subtract(part: Array, face: int, other: Array, cover: int):
	var pose: Transform3D = part[2]
	var normal := pose.basis[face/2].normalized()*(1. if face%2 else -1.)
	var centre := pose.origin+pose.basis[face/2]*(.5 if face%2 else -.5)
	var mask := outline(other,cover)
	# The plane index is coarse to tolerate distant rotated pieces.
	# Check the vertices before cutting so nearby layers retain their faces.
	for vertex in mask:
		if absf(normal.dot(vertex-centre))>EPS: return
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
