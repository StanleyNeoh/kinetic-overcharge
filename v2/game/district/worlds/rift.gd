@tool
extends "res://district/site.gd"

# Red Needle. The river cut, spires and arch share one triangulated sandstone
# surface. Walkers and gliders collide with the exact same eroded profile.

const UP := Vector3.UP
const RUSSET := "bb5039@rock_face_03"
const RED := "e27a48@rock_face_03"
const MARL := "ffc589@rock_face_03"
const PLUM := "904c50@rock_face_03"
const OCHRE := "da8b53@rock_face_03"
const ADOBE := "ffdfa3@concrete_panels"
const IRON := "424052@metal_plate"
const RUST := "bf5032@metal_plate"
const COAL := "292737"
const STEEL := "878392"
const COPPER := "de7941"
const PATINA := "3f998b"
const JADE := "80edd6!"
const SUN := "ffe372!"
const GOLD := "ffbf42"
const WOOD := "824732"
const LOG := "593039"
const PINE := "cc8b51"
const CREAM := "fff0c8"
const WASH := "459eaa"
const RUBY := "ef494a"
const FERN := "368261"
const PEAR := "92ad4f"
const TWINE := "e3b063"
const WINDOW := "ffbd5b!"
const ARCH_Z := -34.
var dice := RandomNumberGenerator.new()
var strata := SurfaceTool.new()

func build():
	dice.seed = 971123
	flight_bounds(Catalog.RIFT,-48.)
	strata.begin(Mesh.PRIMITIVE_TRIANGLES)
	strata.set_smooth_group(-1)
	basin()
	rim()
	arch()
	bake_stone()
	for side in [-1.,1.]:
		for x in [-13.5,13.5]:
			walk_line([Vector3(0,12,side*96),Vector3(x,12,side*96),Vector3(x,12,side*84),Vector3(x,0,side*32),Vector3.ZERO])
		vent(Vector3(side*44,0,4))
	trestle()
	crusher()
	workings()
	stations()
	wash()
	# The side passages remain traversable with solid furnishings.
	walk_line([Vector3(-82.7,0,-58),Vector3(-82.7,0,-13),Vector3(-94,0,-13),
		Vector3(-94,0,5),Vector3(-82.7,0,5),Vector3(-82.7,0,58)])
	walk_line([Vector3(75,0,-53),Vector3(75,0,-47),Vector3(87.2,0,-47),
		Vector3(87.2,0,-39),Vector3(75,0,-39),Vector3(75,0,-33)])
	orchard_road()
	flight([Vector3(-89.25,95.903,-126),Vector3(-37,66,-107),Vector3(-4,39,-58),
		Vector3(0,28,-26),Vector3(0,21,32),Vector3(-3,30,109),Vector3(28,32,170),Vector3(96,36,182),
		Vector3(146,41,126),Vector3(152,42,40),Vector3(155,46,-67),Vector3(83,42,-140),Vector3(3,38,-142)])

func roll(lo: float, hi: float) -> float:
	return dice.randf_range(lo,hi)

func radial(angle: float) -> Vector3:
	return Vector3(cos(angle),0,sin(angle))

func fork(x: float) -> float:
	return sin(.047*x)*13. - 4.*cos(.096*x)

func ground(x: float,z: float) -> float:
	var u := absf(x)
	var w := absf(z)
	var shoulder := 12.*clampf((w-32.)/52.,0.,1.)*(1.-smoothstep(24.,60.,u))*(1.-smoothstep(128.,169.,w))
	var crest := maxf(u-147.-18.*sin(z*.032), w-185.+19.*cos(x*.027))
	var fault := sin(x*.023+z*.038)*.5+sin(z*.057-x*.018)*.36+sin(.122*x+.167*z)*.14
	var beds := 23.*smoothstep(-20.,30.,crest)+52.*smoothstep(36.,56.,crest)
	beds += 47.*smoothstep(80.,102.,crest)+63.*smoothstep(152.,200.,crest)
	var height := shoulder + beds*(1.+fault*.52)
	# Shave the hillside behind the orchard road. Leave the old dry
	# channel and the race wall alone outside the southwest cutting.
	if z>80 and x < -35:
		var cut := (1.-smoothstep(90.,126.,absf(x+z-26.)))*smoothstep(80.,109.,z)
		height = lerpf(height,minf(height,maxf(0.,(z-168.)*1.21)),cut)
	return height

func basin():
	# Dense samples on the alluvial fan include both breaks of grade exactly.
	var axis: Array[int] = []
	for i in range(-460,461,4):
		if absi(i)<=172 or absi(i)%12==4: axis.append(i)
	var above := []
	for z in axis:
		var row := []
		for i in axis.size():
			var x := float(axis[i])
			var p := Vector3(x,ground(x,z),z)
			row.append(p)
			if i==0 or above.is_empty(): continue
			var s := absf(z-fork(x))
			var tint := Color("e4a162").lerp(Color("ffd59a"),1.-smoothstep(8.,27.,s))
			tint = tint.lerp(Color("bb5542"),smoothstep(13.,75.,p.y))
			tint = tint.lerp(Color("7a4351"),smoothstep(100.,180.,p.y))
			tint = tint.darkened(.035+.034*sin(.17*x+.11*z))
			face(above[i-1],above[i],p,tint)
			face(above[i-1],p,row[i-1],tint)
		above = row
	for along: Vector3 in [Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.FORWARD]:
		outer_canyon(axis,along)
	# Coarse cartographic samples only. The actual floor follows the mesh.
	if survey.is_valid():
		for x in range(-432,433,32):
			for z in range(-432,433,32):
				var h := ground(x,z)
				survey.call("box",Vector3(x,h-2,z),Vector3(32,4,32),OCHRE if h<20 else RUSSET,true,Basis.IDENTITY)

# Keep every vertex at the basin seam, then use a coarse strip on each
# side. Extending the fine central grid outwards also subdivides the far
# mountains in every shadow cascade, even when viewed from the hill.
func outer_canyon(axis: Array[int],along: Vector3):
	const SEGMENTS := 32
	var out := UP.cross(along)
	var edge := float(axis.back())
	var inner := PackedVector3Array()
	for offset in axis:
		var point := out*edge+along*offset
		point.y = ground(point.x,point.z)
		inner.append(point)
	for radius: int in range(524,1230,64)+range(1420,2400,192)+[HORIZON]:
		var outer := PackedVector3Array()
		for j in SEGMENTS+1:
			var point := out*radius+along*radius*(2.*j/SEGMENTS-1.)
			point.y = lerpf(ground(point.x,point.z),150.,smoothstep(1200.,2300.,radius))
			outer.append(point)
		# Advance whichever edge has the next vertex along this side.
		var i := 0
		for j in SEGMENTS:
			var p := outer[j+1]
			var tint := Color("bb5542").lerp(Color("7a4351"),smoothstep(100.,180.,p.y))
			while i+1<inner.size() and inner[i+1].dot(along)*radius<=p.dot(along)*edge:
				face(inner[i],outer[j],inner[i+1],tint)
				i += 1
			face(inner[i],outer[j],p,tint)
		inner = outer
		edge = radius

func face(a: Vector3,b: Vector3,c: Vector3,tint: Color):
	strata.set_color(tint)
	strata.add_vertex(a)
	strata.add_vertex(b)
	strata.add_vertex(c)

func bake_stone():
	strata.generate_normals()
	var crust := strata.commit()
	var body := StaticBody3D.new()
	add_child(body)
	var shape := CollisionShape3D.new()
	shape.shape = crust.create_trimesh_shape()
	body.add_child(shape)
	solids += 1
	parts += 1
	if _render:
		var skin := MeshInstance3D.new()
		skin.mesh = crust
		skin.material_override = _finish("rock_face_03",false)
		add_child(skin)
	strata.clear()

func rim():
	for side in [-1.,1.]:
		for j in 13:
			var z := -305.+j*50.+roll(-12,12)
			var x := float(side)*roll(240,270)
			if x<0 and z>85: x = -420.+(x+240.)*.37
			hoodoo(Vector3(x,ground(x,z)-65,z),roll(112,216),roll(24,53),j%3==0)
		for j in 8:
			var x := -190.+j*56.
			var z := float(side)*roll(250,305)
			if z>0 and x<0: x = -42.+(x+190.)*.51
			hoodoo(Vector3(x,ground(x,z)-85,z),roll(134,261),roll(24,54),j%4==2)
	for pt in [Vector3(-125,110,-118),Vector3(-161,143,-35),Vector3(-142,81,28),Vector3(-110,47,68),
			Vector3(-84,41,112),Vector3(-65,66,145),Vector3(-46,32,137),Vector3(-61,47,-83),
			Vector3(64,39,-92),Vector3(91,58,-87),Vector3(93,44,-67),Vector3(106,77,-22),Vector3(104,51,45),
			Vector3(89,33,91),Vector3(63,71,118),Vector3(62,32,-180),Vector3(-34,24,135),
			Vector3(-27,14,68),Vector3(25,20,-66),Vector3(32,16,47),Vector3(-31,31,-95),
			Vector3(35,34,84),Vector3(-43,54,98)]:
		var y := ground(pt.x,pt.z)
		var r := clampf(pt.y*.22,5.,21.)
		hoodoo(Vector3(pt.x,y-r*.9,pt.z),pt.y+r*.9,r,true)
		hoodoo(Vector3(pt.x+r*.8,y-r,pt.z+r*.7),pt.y*.7+r,r*.63,false)

func hoodoo(base: Vector3,h: float,r: float,cap: bool):
	# Each contour follows the same fractures, with thicker lower courses and
	# a hard resistant cap on the narrower pillars.
	var contour := []
	var phase := roll(-.3,.3)
	for j in 11:
		contour.append(radial(TAU*j/11.+phase)*roll(.81,1.12))
	var previous := []
	var palette := ["9c4844","c2603d","df764a","ad4e40","ee925a","ce5b3e","be573e","ffb672","ad4f3e","df7853","ec9558"]
	var radii := [1.64,1.15,.94,.95,.86,.78,.81,.68,.56,1.03,.96,.8]
	var levels := [0.,.19,.32,.43,.46,.64,.67,.68,.83,.86,.96,1.]
	for i in levels.size():
		var y := float(levels[i])
		var w := float(radii[i]) if cap else lerpf(1.38,.73,y)+.06*cos(i*4.)
		var ring := []
		var pivot := base+Vector3(.14*y*r,h*y,-.09*y*r)
		for j in 11:
			ring.append(pivot+contour[j]*w*r*roll(.96,1.04)+UP*sin(j*1.7+y)*.018*h)
		if i>0:
			var tint := Color(palette[i-1])
			for j in 11:
				face(previous[j-1],previous[j],ring[j],tint)
				face(previous[j-1],ring[j],ring[j-1],tint)
				if i==11: face(pivot,ring[j-1],ring[j],Color("f9ae65"))
		previous = ring
	if survey.is_valid(): survey.call("rock",base+UP*h*.5,Vector3(r*2,h,r*2),RED,true,Basis.IDENTITY)

func arch():
	# Sweep an uneven oval from the east foot over the ford to the west.
	# Differently worn bands turn continuously through the curved intrados.
	var previous := []
	for i in 31:
		var a := i*PI/30.
		var pivot := Vector3(cos(a)*45.,sin(a)*54.-3.,ARCH_Z+sin(2.*a)*2.)
		var normal := Vector3(cos(a),sin(a),0)
		var thick := 8.3+11.*pow(cos(a),4)+1.3*cos(a*6.)
		var ring := []
		for j in 16:
			var t := TAU*j/16.
			ring.append(pivot+(normal*cos(t)+Vector3.BACK*sin(t)*1.35)*thick*roll(.88,1.08))
		if i>0:
			for j in 16:
				var tint := Color(["ffcf89","ffc385","ee9055","ffbc78","cf653a","ed9757","b75d42","aa5240","905053","955055","c7683f","eb8352","ffad6c","d3724c","f8a96b","ffcf89"][j])
				face(previous[j-1],previous[j],ring[j],tint)
				face(previous[j-1],ring[j],ring[j-1],tint)
			if survey.is_valid(): survey.call("rock",pivot,Vector3(thick*2,thick*2,thick*2.5),MARL,true,Basis.IDENTITY)
		previous = ring
	rock(Vector3(0,57,ARCH_Z),Vector3(14,6,12),MARL)
	cyl(Vector3(0,59.88,ARCH_Z),2.5,.34,MARL,true)
	stop_at("Kestrel nest",Vector3(1.7,60.05,ARCH_Z))
	for i in 24:
		var p := Vector3(0,60.11+i*.009,ARCH_Z)+radial(i*2.4)*.62
		beam(p,p+radial(i*2.4+1.9)*.69,.054,PINE if i%3==0 else WOOD)
	for i in 3:
		orb(Vector3(0,60.26,ARCH_Z)+radial(i*TAU/3)*.24,Vector3(.29,.42,.31),JADE,false,Vector3(.25,i,.3))

func vent(p: Vector3):
	channel(p)
	cyl(p,5.9,.06,IRON)
	hoop(p+UP*.04,5.85,.12,COPPER,Vector3(PI*.5,0,0))
	hoop(p+UP*.09,4.7,.07,JADE,Vector3(PI*.5,0,0))
	for j in 12:
		var dir := radial(j*TAU/12.)
		beam(p+dir*.42+UP*.04,p+dir*4.4+UP*.04,.1,PATINA)
		var q := p+dir*8.8
		cyl(q+UP*.87,.46,1.74,COPPER)
		for n in 3: cyl(q+UP*(.41+n*.5),.49,.16,JADE)
		for k in [-1.,1.]:
			beam(q+UP*3.3,q+UP*2.45+dir.cross(UP)*k*.48,.089,JADE)


func trestle():
	for sign_x in [-1.,1.]:
		var s := float(sign_x)
		var pier := Vector3(s*54,0,32)
		# The unfinished steel arch bulges toward the ford. Leave the centre open.
		for support in [pier,Vector3(s*94,0,32)]:
			box(support+UP*2,Vector3(11,5,17),PLUM)
			box(support+UP*13,Vector3(6.4,25,10),MARL)
			for j in [-1.,1.]:
				var edge: Vector3 = support+Vector3(0,0,j*5)
				box(edge+UP*12,Vector3(5,18,1.55),OCHRE)
				for y in [6.,21.,23.]:
					box(edge+UP*y,Vector3(6.7,.68,1.86),IRON,false)
		box(Vector3(s*60,34.45,32),Vector3(84,1.1,10.8),IRON)
		for n in 56:
			var p := Vector3((19.+1.5*n)*s,35.095,32)
			box(p,Vector3(.51,.2,6.1),WOOD if n%4==0 else PINE,false)
			for t in [-1.,1.]:
				box(p+Vector3(0,.12,t*2.1),Vector3(.36,.08,.55),STEEL,false)
		for side in [-1.,1.]:
			var z := 32.+float(side)*5.2
			beam(Vector3(s*18,35.3,32+side*2),Vector3(s*102,35.3,32+side*2),.125,STEEL)
			box(Vector3(s*60,34.3,z),Vector3(84,1.82,.7),RUST,false)
			var last := Vector3(18*s,31,z)
			for j in 14:
				var p := Vector3(s*(18+j*6),31.-8.*sin(j*PI/13.),z)
				if j==6: p.y = 21.
				beam(p,Vector3(p.x,34,z),.31,RUST)
				if j>0:
					beam(last,p,.53,RUST,true)
					beam(p,Vector3(last.x,34,z),.3,COPPER)
					beam(last,Vector3(p.x,34,z),.3,IRON)
					beam(Vector3(last.x,36.5,z),Vector3(p.x,36.5,z),.074,STEEL)
				box(p,Vector3(1.32,1.22,1.),RUST,false)
				for k in 4:
					orb(p+Vector3(.34*(k%2*2-1),.33*(floori(k*.5)*2-1),.52*side),Vector3(.19,.19,.19),STEEL)
				beam(Vector3(p.x,34.8,z),Vector3(p.x,36.7,z),.13,IRON)
				if j%3==0: lantern(Vector3(p.x,36.6,z),1.1)
				last = p
			var tip := Vector3(18*s,34,z)
			for j in 6:
				var break_at := tip+Vector3(-s*roll(2.,6.),roll(-5.,1.5),roll(-1,1))
				beam(tip+UP*(j*.32-1),break_at,roll(.09,.28),IRON if j%2 else RUST)
				for k in 5:
					var trailing := break_at+Vector3(.25*s,-.8+roll(-.55,.27),.08*k)
					beam(break_at,trailing,.046,COAL)
					break_at = trailing
			for j in 7:
				box(tip+Vector3(s*(.7+j*1.3),.16,side*.405),Vector3(.73,1.35,.1),GOLD if j%2==0 else COAL,false,Vector3(0,0,-s*.35))
	stop_at("Severed rail",Vector3(-24,35,28.7))
	rig_crane()

func lantern(p: Vector3,h := 1.):
	cyl(p+UP*.43*h,.21*h,.74*h,WINDOW)
	for y in [.1,.8]: cyl(p+UP*y*h,.29*h,.16*h,COAL)
	cyl(p+UP*h,.4*h,.26*h,PATINA,false,Vector3.ZERO,8,.13*h)
	for i in 4:
		var a := p+radial(i*PI*.5)*.22*h
		beam(a,a+UP*h,.029*h,COAL)

func rig_crane():
	var at := Vector3(86,35,32)
	cyl(at+UP*1.2,3.7,2.4,IRON,true)
	cyl(at+UP*2.7,3.2,.6,GOLD,true)
	for j in 4:
		var leg := at+Vector3((j%2)*4-2,3,floori(j*.5)*4-2)
		beam(leg,leg+UP*16,.31,RUST,true)
		for k in 4:
			beam(leg+UP*(4*k),leg+UP*(4*k+4)+Vector3(4-8*(j%2),0,0),.14,COPPER)
			beam(leg+UP*(4*k),leg+UP*(4*k+4)+Vector3(0,0,4-8*floori(j*.5)),.14,COPPER)
	box(at+UP*19,Vector3(7,1,7),IRON)
	box(at+Vector3(6,19,0),Vector3(5,4,6),PATINA)
	for t in [-1.,1.]:
		var arm := at+Vector3(0,18,t*1.7)
		beam(arm,arm+Vector3(-24,9,0),.42,RUST,true)
		beam(arm+UP*4,arm+Vector3(-24,11,0),.39,GOLD)
		beam(arm+Vector3(-24,10,0),arm+Vector3(-24,-3,0),.095,COAL)
		beam(arm+Vector3(-24,-3,0),arm+Vector3(-24,-6,0),.15,STEEL)
		for i in 8:
			beam(arm+Vector3(-3*i,i*1.125,0),arm+Vector3(-3*(i+1),4.+(i+1)*.875,0),.23,GOLD)
			beam(arm+Vector3(-3*(i+1),(i+1)*1.125,0),arm+Vector3(-3*i,4.+i*.875,0),.19,COPPER)
	var bucket := at+Vector3(-24,11,0)
	cyl(bucket,1.45,2.4,RUST,true,Vector3.ZERO,12,1.97)
	cyl(bucket+UP*1.21,1.84,.045,COAL)
	for y in [-.88,.9]: cyl(bucket+UP*y,1.8+y*.28,.19,IRON)
	var tube := bucket+UP*1.25
	var tip := tube+Vector3(1.3,1.35,.33)
	beam(tube,tip,.17,GOLD)
	beam(tip,tip+Vector3(.24,.25,.06),.235,COPPER)
	beam(tip+Vector3(.24,.25,.06),tip+Vector3(.26,.28,.07),.19,JADE)
	stop_at("Crane turntable",at+Vector3(-4.8,0,3))

func crusher():
	box(Vector3(-102,94,-126),Vector3(26,2,16),IRON)
	stop_at("Crusher lip",Vector3(-93,95,-126))
	for x in [-110.,-95.]:
		for z in [-132.,-120.]:
			box(Vector3(x,46,z),Vector3(2.1,94,2.1),RUST)
			for j in 8:
				var p := Vector3(x,j*11.5,z)
				beam(p,Vector3(-205.-x,p.y+11.5,z),.59,IRON)
				beam(p,Vector3(x,p.y+11.5,-252.-z),.55,COPPER)
				box(p+UP*2,Vector3(3.1,1.7,3.1),IRON,false)
	for z in [-132.,-120.]:
		box(Vector3(-95,95.05,z),Vector3(12,.11,1.2),GOLD,false)
		for x in range(-112,-90,3): lantern(Vector3(x,95,z),1.3)
	for x in [-110.,-103.]:
		beam(Vector3(x,98,-131),Vector3(x,98,-121),2.8,IRON,true)
		for j in 14:
			var pt := Vector3(x,98,-132)+radial(TAU*j/14.).rotated(Vector3.RIGHT,PI*.5)*2.82
			beam(pt,pt+Vector3.BACK*12,.28,RUST)
	cyl(Vector3(-106.5,107,-126),4.,10.,COPPER,true,Vector3.ZERO,8,11.)
	cyl(Vector3(-106.5,112,-126),11.5,1.,IRON,true,Vector3.ZERO,8)
	for j in 21:
		rock(Vector3(-106.5,112,-126)+radial(j*2.4)*roll(.4,8.3),Vector3(4,5,4),RED if j%3 else PLUM,false)
	for t in [-1.,1.]:
		beam(Vector3(-106+t*4,86,-120),Vector3(-82+t*4,17,-48),.7,RUST,true)
	plank(Vector3(-106,86,-120),Vector3(-82,17,-48),8,1.2,IRON)
	for n in 33:
		var a := Vector3(-106,86,-120).lerp(Vector3(-82,17,-48),n/33.)
		beam(a-Vector3.RIGHT*4,a+Vector3.RIGHT*4,.44,STEEL)
	for j in 3:
		var base := Vector3(-106,86,-120).lerp(Vector3(-82,17,-48),.28*(j+1))
		box(base*.5+Vector3(base.x*.5,0,base.z*.5),Vector3(4,base.y,4),RUST)

func workings():
	# Two mine portals, a central crosscut to the ford and a blind-looking
	# seam which actually leads to the sample vault at both ends.
	box(Vector3(-84,9,-4),Vector3(43,2,96),PLUM)
	box(Vector3(-98,4,-34),Vector3(22,8,36),RUSSET)
	box(Vector3(-98,4,26),Vector3(22,8,36),RUSSET)
	box(Vector3(-104,4,-4),Vector3(6,8,25),PLUM)
	box(Vector3(-88,4,-4),Vector3(2,8,14),PLUM)
	for z in [-30.,22.]:
		box(Vector3(-68,4,z),Vector3(12,8,44),RED)
	for j in 15:
		var z := j*6.-46.
		var h := 21.+14.*cos(.088*z)+roll(-4,5)
		rock(Vector3(-85,8+h*.45,z),Vector3(roll(38,49),h,roll(19,26)),RUSSET if j%2 else RED)
		rock(Vector3(-90,h*.86+8,z),Vector3(32,h*.72,22),OCHRE if j%4 else PLUM)
		for x in [-109.,-62.]:
			if absf(z+4.)<10.: continue
			rock(Vector3(x,3,z),Vector3(roll(7,14),roll(10,22),roll(11,19)),RUSSET if j%2 else OCHRE)
	for z in range(-52,45,8):
		var crown := Vector3(-80,6.7,z)
		for t in [-1.,1.]:
			var trunk := Vector3(-80+5*t,0,z)
			box(trunk+UP*3.5,Vector3(.54,7,.6),WOOD)
			beam(trunk+UP*3.7,crown+Vector3(2*t,0,0),.24,PINE)
			for y in [1.,5.8]:
				box(trunk+UP*y,Vector3(.62,.23,.65),IRON,false)
				orb(trunk+Vector3(0,y,.34),Vector3(.1,.1,.09),STEEL)
			if z<44:
				for j in 5:
					var a := trunk+Vector3(0,5.8-.6*sin(PI*j/5.),j*1.6)
					beam(a,trunk+Vector3(0,5.8-.6*sin(PI*(j+1)/5.),(j+1)*1.6),.049,COAL)
		box(crown,Vector3(12,.75,.76),PINE)
		beam(crown,crown-UP*1.6,.045,COAL)
		lantern(crown-UP*2.4,.94)
	for i in 151:
		var p := Vector3(-80,0,-59.+i*.81)
		box(p,Vector3(3.2,.1,.23),LOG if i%3 else WOOD,false)
		for side in [-1.,1.]:
			box(p+Vector3(side*.98,.08,0),Vector3(.44,.08,.17),COAL,false)
	for side in [-1.,1.]:
		box(Vector3(-80+side*.98,.17,2),Vector3(.15,.2,122),STEEL,false)
		for x in [-85.,-75.]:
			var foot := Vector3(x,0,-4+side*49)
			box(foot+UP*3.83,Vector3(1.5,7.66,1.5),WOOD)
			for n in 5:
				box(foot+UP*(.45+.74*n),Vector3(1.55,.28,1.55),GOLD if n%2 else COAL,false)
			lantern(foot+UP*7.66,1.62)
		var lintel := Vector3(-80,6,-4+side*49)
		box(lintel,Vector3(9,1.66,.6),COAL)
		sign_text(lintel+Vector3(0,0,side*.34),"RED NEEDLE   /   07",.54,CREAM,PI if side<0 else 0.)
	for z in [-38.,-33.,17.,22.,27.,48.]:
		wagon(Vector3(-80,0,z),z==48.)
		for j in 4:
			rock(Vector3(-76.3,0,z)+radial(2.4*j)*.7,Vector3(1.4,1.3,1.),RED if j%2 else PLUM,false)
	for step in 12:
		var q := Vector3(-89.+.52*step,.09,-14.6+.24*sin(step))
		rock(q,Vector3(.17,.26,.31),JADE if step%4==0 else PATINA,false)
	stop_at("Old workings",Vector3(-78,0,-23))
	vault()

func wagon(p: Vector3,guest: bool):
	box(p+UP*1.41,Vector3(2.7,1.36,3.5),PATINA if guest else RUST)
	for y in [.86,1.95]:
		box(p+UP*y,Vector3(2.81,.19,3.62),IRON,false)
	for side in [-1.,1.]:
		for t in [-1.,1.]:
			var wheel := p+Vector3(side*.98,.55,t*1.03)
			beam(wheel-Vector3.RIGHT*.17,wheel+Vector3.RIGHT*.17,.35,COAL)
			beam(wheel-Vector3.RIGHT*.21,wheel+Vector3.RIGHT*.21,.16,STEEL)
			box(p+Vector3(side*1.36,1.44,t*1.47),Vector3(.1,1.32,.16),IRON,false)
	for j in 24:
		rock(p+Vector3(roll(-1.,1.),2.12,roll(-1.39,1.39)),Vector3(.6,roll(.4,.84),.6),PLUM if j%4 else MARL,false)
	if guest:
		var c := p+Vector3(0,2.59,1.34)
		orb(c,Vector3(.75,.42,.48),RUBY)
		for side in [-1.,1.]:
			orb(c+Vector3(.15*side,.23,.12),Vector3(.1,.13,.1),COAL)
			for j in 3:
				beam(c+Vector3(.24*side,0,0),c+Vector3(.56*side,-.23,j*.16-.16),.036,RUBY)
			beam(c,c+Vector3(.55*side,.27,.13),.07,RUBY)
			orb(c+Vector3(.62*side,.35,.13),Vector3(.25,.21,.17),RUBY)
			orb(c+Vector3(.53*side,.52,.13),Vector3(.14,.26,.11),RUBY)

func vault():
	stop_at("Sample vault",Vector3(-94,0,-4))
	for end in [-16.,8.]:
		box(Vector3(-94,3,end),Vector3(14,6,.56),PLUM)
	for j in range(-15,8):
		for x in [-99.8,-90.]:
			if x>-95 and absf(j+4.)>5.: continue
			var p := Vector3(x,0,j)
			for k in 3:
				var q := p+Vector3(roll(-.6,.6),0,roll(-.4,.4))
				var h := roll(.56,3.2)
				cyl(q+UP*h*.5,.27,h,PATINA if k else JADE,false,Vector3(roll(-.23,.23),j,roll(-.28,.28)),5,.045)
	for x in [-97.,-94.,-91.]:
		desk(Vector3(x,0,-14.9),0,PINE)
		for y in [1.22,1.87,2.52]:
			box(Vector3(x,y,-15.2),Vector3(2.2,.08,.67),WOOD,false)
			for j in 4:
				rock(Vector3(x-.77+.49*j,y+.24,-15.1),Vector3(.39,.45,.39),[JADE,RED,PLUM,GOLD][j],false)
		lantern(Vector3(x+.72,.81,-14.7),.34)
	var jewel := Vector3(-96.8,2.5,-4)
	for side in [-1.,1.]:
		beam(jewel+Vector3(.38*side,.36,0),jewel+Vector3(.38*side,5.5,0),.031,GOLD)
		rock(jewel+Vector3(.36*side,.4,0),Vector3(1.22,1.25,1.1),JADE,false)
	cyl(jewel-UP*.41,.02,1.33,JADE,false,Vector3.ZERO,7,.95)
	hoop(jewel,1.73,.048,GOLD)
	for y in [1.,2.,3.]:
		box(Vector3(-97,y,6.97),Vector3(4,.13,.9),WOOD,false)
		for j in 7: box(Vector3(-98.5+j*.5,y+.26,6.98),Vector3(.46,.42,.52),PINE,false)
	for x in [-94.,-92.]:
		desk(Vector3(x,0,6.65),0,PINE)
		beam(Vector3(x,.86,6.7),Vector3(x+.55,.86,6.4),.049,WOOD)
		beam(Vector3(x-.07,.89,6.56),Vector3(x+.08,.89,6.89),.1,STEEL)
		lantern(Vector3(x-.67,.81,6.54),.39)


func stations():
	fort(Vector3(0,12,-117))
	cafe(Vector3(0,12,117))
	lodge(Vector3(74,0,67))
	pumphouse(Vector3(75,0,-43))
	furnace(Vector3(-77,0,77))

func shell(at: Vector3,title: String,trim: String,pump := false):
	stop_at(title,at)
	# The four basin stations already stand on level sandstone triangles.
	# Only the cliff workshops need a separate finish on the terrace.
	if at.y>12.: box(at-UP*.12,Vector3(16,.26,14),OCHRE)
	box(at+UP*4.48,Vector3(17,.36,15),ADOBE)
	for side in [-1.,1.]:
		var s := float(side)
		var door := at+Vector3(0,0,s*7)
		box(door+UP*3.86,Vector3(16,1.,.48),ADOBE)
		box(door+UP*4.58,Vector3(17.6,.31,.62),trim,false)
		for t in [-1.,1.]:
			var x := float(t)
			# The sills can be vaulted. Keep the shutters open against the wall.
			var wall := door+Vector3(x*4.86,0,0)
			box(wall+UP*.66,Vector3(6.28,1.32,.44),ADOBE)
			box(wall+UP*.23,Vector3(6.32,.46,.51),RUSSET,false)
			box(wall+UP*3.08,Vector3(6.28,.6,.44),ADOBE)
			for k in [-1.,1.]:
				box(wall+Vector3(k*2.24,2.04,0),Vector3(1.8,1.54,.44),ADOBE)
				box(wall+Vector3(k*1.94,2.08,s*.26),Vector3(1.17,1.43,.17),trim,false)
				for j in 6:
					box(wall+Vector3(k*1.94,1.52+.22*j,s*.36),Vector3(1.09,.11,.08),WOOD,false)
			box(wall+UP*1.33,Vector3(3,.16,.84),PINE,false)
			box(door+Vector3(x*1.76,1.64,0),Vector3(.28,3.4,.64),WOOD,false)
			box(door+Vector3(x*2.26,2.18,s*.4),Vector3(.65,.14,.62),WOOD,false)
			lantern(door+Vector3(x*2.26,2.25,s*.45),.58)
		for i in 11:
			beam(door+Vector3(-7.5+1.5*i,4,0),door+Vector3(-7.5+1.5*i,4,.83*s),.145,LOG)
		box(door+Vector3(0,3.74,s*.3),Vector3(4.2,.76,.18),COAL,false)
		sign_text(door+Vector3(0,3.74,s*.415),title.to_upper(),.36,CREAM,PI if s<0 else 0.)
		if pump and s>0:
			box(at+Vector3(8,2.2,0),Vector3(.65,4.4,6),ADOBE)
			for z in [-6.25,6.25]: box(at+Vector3(8,2.2,z),Vector3(.65,4.4,1.5),ADOBE)
		else:
			box(at+Vector3(8*s,2.2,0),Vector3(.51,4.4,14),ADOBE)
		box(at+Vector3(8*s,4.58,0),Vector3(.65,.31,15),trim,false)
		for z in [-4.5,0.,4.5]:
			var beam_at := at+Vector3(3.8*s,4.2,z)
			box(beam_at,Vector3(7.9,.26,.23),WOOD,false)
			beam(beam_at,beam_at-UP*.88,.035,COAL)
			lantern(beam_at-UP*1.25,.43)

func mat(at: Vector3,tint: String):
	box(at+UP*.0275,Vector3(4.6,.055,3.),tint,false)
	for side in [-1.,1.]:
		for j in 4: box(at+Vector3((2.12-.13*j)*side,.06,0),Vector3(.065,.02,3),TWINE if j%2 else COAL,false)
		for j in 14: beam(at+Vector3(side*2.21,.03,-1.4+j*.21),at+Vector3(side*2.47,.028,-1.4+j*.21),.02,CREAM)
	for j in 5:
		box(at+Vector3(-1.2+.6*j,.065,0),Vector3(.4,.02,.4),TWINE,false,Vector3(0,PI*.25,0))

func mug(at: Vector3,tint := CREAM):
	cyl(at+UP*.104,.085,.208,tint)
	cyl(at+UP*.209,.072,.012,LOG)
	hoop(at+Vector3(.089,.116,0),.056,.015,tint,Vector3.ZERO,false,10)

func bench(at: Vector3,tint := WOOD):
	for x in [-1.17,1.17]:
		box(at+Vector3(x,.24,0),Vector3(.11,.48,.62),LOG,false)
	for i in 3: box(at+Vector3(0,.48,-.21+i*.21),Vector3(2.76,.1,.19),tint,false)

func barrel(at: Vector3,tint := PINE):
	cyl(at+UP*.65,.49,1.3,tint,true)
	# The iron lid fades at distance. Leave enough clearance to keep
	# the barrel top behind it throughout its visible range.
	for y in [.09,.38,1.12,1.3]: cyl(at+UP*y,.515,.064,IRON)
	cyl(at+Vector3(.19,1.32,0),.084,.08,COAL)

func fort(at: Vector3):
	shell(at,"Toll fort",RUST)
	for side in [-1.,1.]:
		for j in 9:
			box(at+Vector3(-7.6+1.9*j,5.26,side*7),Vector3(1.14,1.2,.64),MARL,true)
		var tower := at+Vector3(side*10,0,-3)
		cyl(tower+UP*3.78,2.63,7.56,OCHRE,true,Vector3.ZERO,10,2.23)
		cyl(tower+UP*7.51,2.65,.55,RED,true)
		for j in 12:
			box(tower+UP*8.24+radial(j*PI/6.)*2.36,Vector3(.66,1,.59),MARL,false,Vector3(0,-j*PI/6.,0))
		flag(tower+UP*7.78,5.,RUBY)
	mat(at+Vector3(3.9,0,3.4),RUST)
	for j in 3:
		var table := at+Vector3(-6.2+1.8*j,0,1.8)
		desk(table,0,WOOD)
		for i in 4:
			box(table+Vector3(-.52,.846+.074*i,.07),Vector3(.41,.061,.56),[PATINA,LOG,PINE,COAL][i],false,Vector3(0,.12*i,0))
		chair(table+Vector3(0,0,-1.05),PI,PINE)
		mug(table+Vector3(-.04,.81,-.11))
		var scale_at := table+Vector3(.47,.81,.04)
		cyl(scale_at+UP*.42,.032,.84,GOLD)
		beam(scale_at+Vector3(-.35,.74,0),scale_at+Vector3(.35,.74,0),.034,COPPER)
		for side in [-1.,1.]:
			var tray := scale_at+Vector3(.32*side,.33,0)
			cyl(tray,.16,.07,TWINE)
			for k in 3: beam(tray+radial(2.1*k)*.15,tray+UP*.41,.011,GOLD)
	for j in 3:
		barrel(at+Vector3(6.7,0,j*1.5-4.9))
		crate(at+Vector3(5.35,0,j*1.5-4.95),1.24,WOOD)
	bench(at+Vector3(4.31,0,5.3))
	var safe := at+Vector3(-6.85,.91,-4.8)
	box(safe,Vector3(1.67,1.8,1.3),IRON)
	box(safe+Vector3(0,0,.66),Vector3(1.46,1.62,.07),COAL,false)
	wheel(safe+Vector3(0,0,.73),.43,GOLD)
	var bird := safe+UP*1.22
	orb(bird,Vector3(.51,.76,.48),WOOD)
	orb(bird+UP*.28,Vector3(.63,.51,.49),TWINE)
	for s in [-1.,1.]:
		orb(bird+Vector3(.15*s,.33,.19),Vector3(.23,.24,.12),CREAM)
		orb(bird+Vector3(.15*s,.33,.25),Vector3(.11,.14,.08),COAL)
		orb(bird+Vector3(.24*s,0,0),Vector3(.15,.5,.3),LOG)
	cyl(bird+Vector3(0,.21,.24),.01,.14,GOLD,false,Vector3.ZERO,5,.072)
	cyl(bird+UP*.54,.13,.12,GOLD)
	for j in 5: cyl(bird+UP*.66+radial(j*TAU/5.)*.115,.049,.12,GOLD,false,Vector3.ZERO,4,.005)

func flag(at: Vector3,h: float,tint: String):
	beam(at,at+UP*h,.088,WOOD)
	orb(at+UP*h,Vector3(.24,.24,.24),GOLD)
	var p := at+UP*(h-.9)
	for j in 8:
		var q := p+Vector3(.41,.08*sin(j),.21*cos(j*.9))
		beam(p+UP*.72,q+UP*.72,.034,TWINE)
		box((p+q)*.5,Vector3(.48,1.44,.067),tint if j!=2 else CREAM,false,Vector3(0,-atan2(q.z-p.z,.41),0))
		p = q

func wheel(at: Vector3,r: float,tint: String):
	hoop(at,r,r*.092,tint)
	beam(at+Vector3(0,0,-r*.19),at+Vector3(0,0,r*.19),r*.17,STEEL)
	for j in 8:
		beam(at,at+Vector3(cos(j*PI*.25),sin(j*PI*.25),0)*r,.063*r,tint)

func cafe(at: Vector3):
	shell(at,"Copper Pan",PATINA)
	for j in 23:
		plank(at+Vector3(-8.25+.75*j,4.72,-7),at+Vector3(-8.25+.75*j,3.6,-11),.75,.13,PATINA if j%3 else CREAM,false)
	for x in [-7.8,-2.3,2.3,7.8]:
		box(at+Vector3(x,1.81,-10.82),Vector3(.2,3.6,.2),WOOD,true)
	bench(at+Vector3(-5.1,0,-8.7))
	bench(at+Vector3(5.1,0,-8.7))
	var cooker := at+Vector3(-6.92,0,4.7)
	box(cooker+UP*.61,Vector3(1.44,1.22,2.16),IRON)
	cyl(cooker+UP*4.,.22,6.,COAL)
	cyl(cooker+UP*7.,.44,.24,COPPER)
	for j in 6:
		var pan := at+Vector3(-7.54,2.6,-4.+j*1.5)
		beam(pan,pan+UP*.73,.047,WOOD)
		beam(pan-Vector3.RIGHT*.09,pan+Vector3.RIGHT*.09,.39,COPPER)
		beam(pan,pan+Vector3.RIGHT*.11,.31,COAL)
		if j<4: barrel(at+Vector3(-6.8,0,-4.2+j*1.18))
	var counter := at+Vector3(-4.23,0,0)
	box(counter+UP*.56,Vector3(.89,1.12,9),WOOD)
	box(counter+UP*1.14,Vector3(1.18,.13,9.14),PINE,false)
	for j in 7:
		var p := counter+Vector3(0,0,-3.6+1.2*j)
		cyl(p+Vector3(1.2,.38,0),.072,.76,COAL)
		cyl(p+Vector3(1.2,.76,0),.32,.14,PATINA)
		if j==5: continue
		mug(p+Vector3(.2,1.21,0),PATINA)
		cyl(p+Vector3(-.17,1.23,.25),.24,.04,CREAM)
	var stack := counter+Vector3(-.29,1.21,2.4)
	for j in 6: cyl(stack+UP*(.035+.067*j),.241,.055,COPPER)
	cyl(stack+UP*.49,.042,.23,GOLD)
	cyl(stack+UP*.61,.083,.08,GOLD,false,Vector3.ZERO,6)
	for z in [-3.,2.5]:
		var p := at+Vector3(4.9,0,z)
		mat(p,PATINA)
		desk(p,0,PINE)
		for t in [-1.,1.]:
			bench(p+Vector3(0,0,t*1.03))
			mug(p+Vector3(t*.57,.81,t*.22),RUBY)
			cyl(p+Vector3(t*.22,.84,t*.18),.186,.063,CREAM)
			orb(p+Vector3(t*.22,.91,t*.18),Vector3(.25,.14,.19),TWINE)
	flag(at+Vector3(7.5,4.63,-6),6.,PATINA)


func lodge(at: Vector3):
	shell(at,"Quarry lodge",WOOD)
	for side in [-1.,1.]:
		var s := float(side)
		plank(at+Vector3(0,5,8.7*s),at+UP*6.8,18,.34,RUST)
		for j in 25:
			beam(at+Vector3(-8.8+j*.73,5,8.7*s),at+Vector3(-8.8+j*.73,6.8,0),.058,COPPER)
		for j in 3:
			locker(at+Vector3(7.24,0,s*(2.68+j*1.03)),-PI*.5,PATINA)
			var cot := at+Vector3(-5.89,0,-4.+j*4.)
			box(cot+Vector3(1.35*s,1.28,.72),Vector3(.11,2.56,.11),WOOD,false)
			box(cot+Vector3(1.35*s,1.28,-.72),Vector3(.11,2.56,.11),WOOD,false)
			var bed := cot+UP*(1.18+.72*s)
			box(bed,Vector3(2.84,.15,1.58),WOOD)
			box(bed+UP*.176,Vector3(2.65,.24,1.48),CREAM,false)
			box(bed+Vector3(.4,.24,0),Vector3(1.88,.16,1.55),[PATINA,RUST,PEAR][j],false)
			orb(bed+Vector3(-.93,.34,0),Vector3(.58,.23,1.13),CREAM)
			beam(bed+Vector3(1.,.41,-.65),bed+Vector3(1.,.41,.65),.15,TWINE)
			for t in [-.4,.4]:
				beam(bed+Vector3(1,.41,t),bed+Vector3(1,.41,t+.057),.16,COAL)
			lamp(bed+Vector3(-1.21,1.12,0))
	var table := at+Vector3(3.98,0,.5)
	mat(table,RUST)
	cyl(table+UP*.42,.19,.84,WOOD)
	cyl(table+UP*.88,1.05,.11,PINE,true)
	for j in 4:
		var seat := table+radial(j*PI*.5)*1.46
		chair(seat,PI*.5-j*PI*.5,WOOD)
		var cards := table+UP*.94+radial(j*PI*.5)*.54
		card(cards,j%2==0)
		for k in 4: cyl(table+UP*(.95+k*.04)+radial(j*PI*.5+.91)*.36,.075,.037,GOLD if j==2 else RUBY)
	card(table+Vector3(.65,.94,.46),true)
	mug(table+Vector3(.56,.956,.49),PATINA)
	for z in [-5.8,5.8]:
		crate(at+Vector3(-3,0,z),.91,WOOD)
		lantern(at+Vector3(-3,.91,z),.61)
	bench(at+Vector3(4.5,0,-5.8))

func card(p: Vector3,red: bool):
	box(p,Vector3(.23,.017,.32),CREAM,false)
	var lettering := sign_text(p+UP*.016,"A",.165,RUBY if red else COAL)
	lettering.rotation.x = -PI*.5

func pumphouse(at: Vector3):
	shell(at,"North pump",PATINA,true)
	for x in [-6.,-3.5]:
		var tank := at+Vector3(x,0,-3.1)
		cyl(tank+UP*1.54,1.06,3.08,PATINA,true)
		orb(tank+UP*3.03,Vector3(2.12,.72,2.12),PATINA)
		for y in [.18,2.2,3.]:
			cyl(tank+UP*y,1.11,.12,COPPER)
		beam(tank+UP*3.3,tank+UP*4.1,.23,COPPER)
		var gauge := tank+Vector3(0,1.67,1.09)
		beam(gauge,gauge+Vector3.BACK*.22,.41,IRON)
		beam(gauge,gauge+Vector3.BACK*.25,.35,CREAM)
		beam(gauge+Vector3.BACK*.27,gauge+Vector3(.29,.08,.27),.022,RUBY)
		wheel(gauge-UP*.79,.27,RUBY)
	box(at+Vector3(-4.6,.48,1.13),Vector3(4.6,.96,2),IRON)
	wheel(at+Vector3(-4.7,2.19,2.24),1.64,PATINA)
	for j in 5:
		var p := at+Vector3(4.6,0,j-2)
		beam(p+UP*.18,p+UP*3.67,.23,COPPER,true)
		beam(p+UP*3.67,p+Vector3(3.41,3.67,0),.23,COPPER)
		orb(p+UP*3.67,Vector3(.52,.52,.52),COPPER)
		for y in [.33,2.54,3.22]: cyl(p+UP*y,.27,.17,PATINA)
	for x in [3.,5.]:
		var table := at+Vector3(x,0,5.79)
		desk(table,0,WOOD)
		box(table+UP*.83,Vector3(1.,.025,.7),CREAM,false)
		for i in 9:
			box(table+Vector3(-.4+i*.1,.85,0),Vector3(.045,.01,.54*absf(cos(i))),PATINA,false)
		mug(table+Vector3(.66,.82,-.1))
		chair(table+Vector3(0,0,-1.),PI,WOOD)
	var bend := at+Vector3(-4.55,1.,35.)
	beam(at+Vector3(-4.55,1.,2.3),bend,.46,COPPER,true)
	beam(bend,bend-UP*1.2,.48,PATINA)
	orb(bend,Vector3(1.02,1.02,1.02),COPPER)
	for n in 6:
		var clamp_at := bend-Vector3.BACK*(5.*n+.86)
		beam(clamp_at,clamp_at-Vector3.BACK*.24,.58,PATINA)
		box(clamp_at-UP*.69,Vector3(1.34,.74,.58),MARL,true)
	cistern(at+Vector3(13,0,0))

func cistern(at: Vector3):
	stop_at("Hidden cistern",at-Vector3.RIGHT*.8)
	box(at+Vector3(5.3,2.4,0),Vector3(1,4.8,15),OCHRE)
	box(at+UP*4.45,Vector3(11,.68,15),OCHRE)
	for z in [-7.,7.]:
		box(at+Vector3(0,2.4,z),Vector3(10,4.8,.81),RED)
		bench(at+Vector3(-1.,0,z*.8),PATINA)
		for j in 4:
			var roll_at := at+Vector3(-2.+j*.54,.68,z*.8)
			beam(roll_at-Vector3.BACK*.25,roll_at+Vector3.BACK*.25,.163,CREAM if j%2 else TWINE)
	for i in 4:
		rock(at+Vector3(5,2,i*5.-7.5),Vector3(6.,12.,8.),RED if i%2 else OCHRE)
	cyl(at+Vector3(2.,.2,0),1.86,.4,PATINA,true)
	cyl(at+Vector3(2.,.41,0),1.72,.052,WASH)
	hoop(at+Vector3(2.,.46,0),1.78,.083,CREAM,Vector3(PI*.5,0,0))
	for j in 16:
		cyl(at+Vector3(2.,.53,0)+radial(j*PI*.125)*1.78,.093,.09,TWINE if j%2 else PATINA)
	var duck := at+Vector3(1.2,.56,.72)
	orb(duck,Vector3(.54,.33,.37),GOLD)
	orb(duck+Vector3(-.17,.19,0),Vector3(.29,.29,.29),GOLD)
	orb(duck+Vector3(-.33,.17,0),Vector3(.23,.09,.17),RUBY)
	for t in [-1.,1.]:
		orb(duck+Vector3(-.24,.225,.11*t),Vector3(.049,.046,.048),COAL)
		lantern(at+Vector3(-4.43,0,t*2.61),.91)

func furnace(at: Vector3):
	stop_at("Casting floor",at)
	box(at+Vector3(0,4.2,7),Vector3(21,8.4,.84),RUSSET)
	for x in [-10.,10.]:
		for z in [-7.,0.,7.]:
			var pillar := at+Vector3(x,0,z)
			box(pillar+UP*4.3,Vector3(.62,8.6,.62),IRON)
			beam(pillar+UP*5.,pillar+Vector3(-x*.35,8.5,0),.24,COPPER)
	plank(at+Vector3(0,9.,7.7),at+Vector3(0,7.7,-8.),22.,.38,RUST)
	for j in 21:
		beam(at+Vector3(-10.+j,9.,7.7),at+Vector3(-10.+j,7.75,-8.),.1,COPPER)
	var forge := at+Vector3(-5.4,0,3.7)
	cyl(forge+UP*3,2.63,6.,RUSSET,true)
	cyl(forge+UP*14.,1.95,18.,IRON,true,Vector3.ZERO,14,1.4)
	for i in 6: cyl(forge+UP*(5.+i*3.5),2.24-i*.1,.41,COPPER)
	for i in 4: cyl(forge+UP*(.35+i*1.1),2.75,.22,COAL)
	box(forge+Vector3(0,1.73,-2.58),Vector3(2.4,2.88,.39),COAL,false)
	box(forge+Vector3(0,1.49,-2.79),Vector3(1.86,1.91,.11),"ff7218!",false)
	box(forge+Vector3(0,.51,-6.),Vector3(2.2,1.02,7.),IRON)
	box(forge+Vector3(0,1.037,-6.),Vector3(1.64,.04,7.),WINDOW,false)
	for j in 27:
		orb(forge+Vector3(roll(-.82,.82),1.07,roll(-9.5,-3.1)),Vector3(.08,.03,roll(.1,.66)),SUN)
	for i in 4:
		var table := at+Vector3(5.3,0,3.95-i*2.4)
		desk(table,0,PINE)
		box(table+UP*.88,Vector3(1.66,.14,.71),COAL,false)
		for j in 6:
			var block := table+Vector3(-.66+.26*j,1,0)
			if i<3: box(block,Vector3(.18,.12,.41),COPPER,false)
		barrel(table+Vector3(2.5,0,0),STEEL)
	var fish := at+Vector3(5.3,1.069,-3.25)
	orb(fish,Vector3(.88,.19,.44),COPPER)
	for j in [-1.,1.]:
		orb(fish+Vector3(.46,0,j*.12),Vector3(.32,.17,.16),COPPER,false,Vector3(0,-.69*j,0))
		orb(fish+Vector3(-.06,.07,j*.18),Vector3(.16,.09,.17),GOLD)
	orb(fish+Vector3(-.26,.09,0),Vector3(.08,.04,.08),COAL)


func wash():
	stream()
	# A dry halo of gravel outlines the missing western reach of the river.
	for i in 96:
		var x := roll(-58.,-5.)
		var p := Vector3(x,.018,fork(x)+roll(-9.,9.))
		rock(p,Vector3(roll(.17,.94),roll(.055,.24),roll(.24,.63)),MARL if i%3 else RED,false,Vector3(.16,x,.1))
	skull(Vector3(-25,.37,-3))
	stop_at("Bleached bones",Vector3(-24,0,-1))
	for side in [-1.,1.]:
		var s := float(side)
		outpost(s)
		for k in 6:
			var p := Vector3((k*6.+15.)*s,0,s*(15.+6.*sin(k*.62)))
			if k==0 or (s<0 and k>1): continue
			copse(p,k+2)
		for i in 22:
			var x := s*roll(18.,48.)
			var z := roll(28.,125.)*(-1. if i%2 else 1.)
			var p := Vector3(x,ground(x,z)-.31,z)
			rock(p,Vector3(roll(2.,8.),roll(1.3,4.7),roll(1.,5.)),RED if i%2 else OCHRE,true,Vector3(.16,roll(-2,2),.21))
			grass(p+Vector3(0,.18,1.73),roll(.48,1.3),PEAR)
			if i%3==0:
				agave(p+Vector3(1.,.2,-1.5),roll(.5,1.76))
		for k in 26:
			var x := s*roll(111.,170.)
			var z := roll(-151.,159.)
			copse(Vector3(x,ground(x,z)-.42,z),k+1)
		for k in 14:
			var z := roll(135.,195.)*s
			var x := roll(-108.,108.)
			var p := Vector3(x,ground(x,z)-.41,z)
			copse(p,k+2)
		for x in [-24.,24.]:
			var tint := PATINA if s>0 else RUST
			var foot := Vector3(x,12,s*102)
			barrel(foot,tint)
			barrel(foot+Vector3(1.03,0,.1))
			crate(foot+Vector3(.25,1.32,0),.85,PINE,false)
	# Low cover faces the hill. The breaks leave both shoulders available.
	for p in [Vector3(-21.,0,12.),Vector3(-29.,0,8.),Vector3(25.,0,-12.),Vector3(29.,0,-6.),
			Vector3(21.,0,18.),Vector3(-22.,0,-17.),Vector3(-36.,0,23.),Vector3(32.,0,15.)]:
		rock(p,Vector3(7.4,4.8,4.41),RUSSET,true,Vector3(.19,p.z,.09))
		rock(p+Vector3(-1,1.13,0),Vector3(5.,2.6,4.34),OCHRE,true,Vector3(.18,p.z,.03))
		for j in 6:
			var q: Vector3 = p+radial(1.16*j)*3.23
			grass(q,roll(.34,.78),PEAR)
			rock(q,Vector3(.74,.62,1.2),MARL if j%2 else PLUM,false)
		agave(p+Vector3(2.78,0,1.99),.93)
	cactus(Vector3(24,0,12),5.3)
	cactus(Vector3(-26,0,15),4.1)
	cactus(Vector3(22,0,-19),5.9)
	cactus(Vector3(-25,0,-13),6.2)
	for p in [Vector3(-65,0,58),Vector3(-66,0,-62),Vector3(67,0,56),Vector3(91,0,-59),Vector3(-32,0,23),Vector3(92,0,79)]:
		tree(p,roll(5.,11.),"dead")
		copse(p+Vector3(2,0,1.7),2)
	# Haul marks between the south wagon and the casting floor.
	for x in [-81.2,-78.8]:
		for j in 20:
			var p := Vector3(x+sin(j*.24)*1.25,.03,62.+.42*j)
			box(p,Vector3(.37,.033,.18),WOOD,false,Vector3(0,.38*sin(j*.24),0))

func outpost(s: float):
	var colour := PATINA if s>0 else RUST
	for side in [-1.,1.]:
		var x := float(side)
		var stump := Vector3(18*x,12,94*s)
		flag(stump,6.2,"3dd2ea" if s>0 else RUBY)
		rock(stump+Vector3(1.2*x,.28,0),Vector3(5.,3.6,4.3),RUSSET)
		rock(stump+Vector3(.8*x,1.18,.6),Vector3(4.3,2.1,3.6),MARL)
		lantern(stump+Vector3(-.64*x,0,-s*1.7),1.34)
		cactus(stump+Vector3(4.16*x,0,1.),4.9)
		agave(stump+Vector3(1.04*x,0,-s*2.2),1.19)
		crate(stump+Vector3(0,0,3.8*s),1.44,colour)
		barrel(stump+Vector3(-1.22*x,0,4.13*s))
		var p := Vector3(19*x,12,85*s)
		# The guard rail has fallen apart farther down the trail.
		for j in 6:
			var z := (84.-j*7.)*s
			var q := Vector3(x*(18.6+1.21*sin(j)),ground(18.,z),z)
			beam(q,q+UP*1.14,.146,WOOD)
			if j%4!=0:
				beam(p+UP*.88,q+UP*.88,.095,PINE)
				beam(p+UP*.43,q+UP*.43,.071,LOG)
			p = q
			if j%2==0: lantern(p+UP*1.1,.61)
			grass(q+Vector3(.43,.01,-.2),.68,PEAR)
			rock(q- .21*UP,Vector3(1.1,.81,1.61),RUSSET,false)
		# Distinct near silhouettes on the two upper terraces.
		if s>0:
			var rack := Vector3(x*20.8,12,108)
			for t in [-1.,1.]:
				box(rack+Vector3(1.8*t,1.46,0),Vector3(.24,2.92,.21),WOOD)
				box(rack+Vector3(1.8*t,1.46,2),Vector3(.24,2.92,.21),WOOD)
			for j in 10:
				plank(rack+Vector3(-1.94+.42*j,3.15,-.43),rack+Vector3(-1.94+.42*j,2.87,2.6),.42,.12,colour if j%2 else CREAM,false)
			bench(rack+Vector3(0,0,1.5))
			crate(rack,1.12,PINE)
		else:
			var post := Vector3(x*20,12,-107)
			cyl(post+UP*3,1.31,6.,WOOD,true)
			for y in [1.,1.32,4.76,5.54]: cyl(post+UP*y,1.36,.26,IRON)
			cyl(post+UP*6.62,2.,1.3,colour,false,Vector3.ZERO,8,.18)
			beam(post+UP*3.66,post+UP*3.66+Vector3(0,0,5),.28,WOOD)
			lantern(post+Vector3(0,3.86,4.),1.72)
		for j in 32:
			var z := (31.+roll(1.,52.))*s
			var q := Vector3(x*roll(4.5,12.),ground(9.,z)+.015,z)
			rock(q,Vector3(.11,.062,.27),MARL if j%3 else RED,false,Vector3(0,.13,0))

func stream():
	# Overlapping lenses follow the wet reach. Shingle breaks up the edges.
	for i in 54:
		var x := 29.+1.73*i
		var z := fork(x)
		var width := minf(7.5+2.8*sin(.145*x),1.45+i*.44)
		var p := Vector3(x,.027,z)
		orb(p,Vector3(width*1.14,.046,width*1.77),WASH)
		orb(p+Vector3(.24,.021,.1),Vector3(width*.71,.042,width*1.17),PATINA)
		for k in 2:
			var q := p+Vector3(roll(-.8,.8),.059,roll(-.64,.64)*width)
			beam(q,q+Vector3(roll(.3,1.74),0,.37*cos(x*.051)),.033,"bcf5dc")
		for side in [-1.,1.]:
			var shingle := p+Vector3(roll(-.7,.7),0,width*side*roll(.79,1.12))
			if absf(shingle.x-44)<7. and absf(shingle.z-4.)<7.: shingle.z += 10.
			rock(shingle,Vector3(roll(.31,1.72),roll(.21,.78),roll(.58,1.42)),PLUM if i%2 else MARL,false,Vector3(.09,x,.13))
			if i%3==0:
				grass(shingle+Vector3(.32,0,0),roll(.73,1.84),FERN)
				for j in 3:
					var reed := shingle+radial(j*2.4)*.49
					var top := reed+UP*roll(.54,1.57)
					beam(reed,top,.036,PEAR)
					beam(top,top+UP*.26,.068,TWINE)
	for x in [59.,78.,96.,115.]:
		var p := Vector3(x,0,fork(x)+12.)
		tree(p,8.+2.*sin(x),"broadleaf")
		shrub(p+Vector3(1.42,0,0),1.95,FERN)
		shrub(p-Vector3.RIGHT*1.63,1.03,PEAR)
	# A large paddle pump draws the thin current into the water main.
	var hub := Vector3(70.45,2.37,-8.)
	wheel(hub,2.47,WOOD)
	wheel(hub-Vector3.BACK*1.43,2.47,PINE)
	beam(hub+Vector3.BACK*1.12,hub-Vector3.BACK*2.7,.23,COPPER,true)
	for j in 16:
		var angle := j*PI/8.
		var p := hub+Vector3(cos(angle),sin(angle),0)*2.37
		box(p-Vector3.BACK*.716,Vector3(.73,.16,1.83),WOOD if j%3 else PATINA,false,Vector3(0,0,angle))
	for z in [-2.38,.92]:
		box(hub+Vector3(0,-1.17,z),Vector3(.61,2.78,.49),WOOD)

func skull(p: Vector3):
	orb(p,Vector3(1.12,.78,.84),CREAM)
	orb(p+Vector3(0,-.21,.44),Vector3(.59,.52,.84),CREAM)
	for s in [-1.,1.]:
		orb(p+Vector3(s*.29,.03,.32),Vector3(.24,.26,.19),COAL)
		orb(p+Vector3(s*.1,-.16,.79),Vector3(.102,.13,.068),COAL)
		beam(p+Vector3(.44*s,0,0),p+Vector3(.91*s,.24,0),.113,TWINE)
		beam(p+Vector3(.91*s,.24,0),p+Vector3(1.09*s,.68,0),.067,CREAM)
	cyl(p+UP*.38,.62,.089,PINE)
	cyl(p+UP*.59,.37,.39,PINE,false,Vector3.ZERO,15,.26)
	cyl(p+UP*.49,.37,.1,LOG)
	for j in 4:
		beam(p+Vector3(-1.7,.11,-.46*j),p+Vector3(-2.41,.09,-.5*j),.08,CREAM)

func copse(p: Vector3,n: int):
	# Keep the service lane clear without changing the seeded foliage
	# sequence used by the rest of the valley.
	if p.z>87 and p.z<153 and p.x < -99 and p.x > -132: p.x -= 38.
	var scale_m := roll(.83,1.86)
	if n%3==0: cactus(p,scale_m*3.65)
	if n%3==1: shrub(p,scale_m*1.32,FERN if n%2 else PEAR)
	if n%3==2: agave(p,scale_m)
	for i in 3:
		var q := p+radial(i*2.4)*roll(.83,2.48)
		grass(q,scale_m*roll(.4,1.1),TWINE if n%2 else PEAR)
		rock(q,Vector3(.91,.62,1.18)*scale_m,RED if i%2 else RUSSET,false,Vector3(0,n,.15))

func cactus(p: Vector3,h: float):
	var w := .057*h
	var cap := p+UP*h
	cyl(p+UP*h*.5,w,h,FERN,false,Vector3.ZERO,10)
	orb(cap,Vector3.ONE*w*1.99,FERN)
	for i in 7:
		var q := p+radial(i*TAU/7.)*.965*w
		beam(q,q+UP*h,.009*h,PEAR)
	for s in [-1.,1.]:
		var d := radial(.43+p.z)*float(s)
		var joint := p+UP*roll(.28,.55)*h
		var elbow := joint+d*h*roll(.14,.23)
		var tip := elbow+UP*h*roll(.19,.41)
		beam(joint,elbow,.84*w,FERN)
		orb(elbow,Vector3.ONE*w*1.7,FERN)
		beam(elbow,tip,.84*w,FERN)
		orb(tip,Vector3.ONE*w*1.67,FERN)
		for i in 4:
			var bud := tip+UP*w*.63+radial(i*PI*.5)*w*.44
			orb(bud,Vector3(.47,.72,.47)*w,RUBY,false,Vector3(.28,i,0))
		orb(tip+UP*w*.91,Vector3.ONE*w*.51,GOLD)

func agave(p: Vector3,h: float):
	for i in 12:
		var dir := radial(i*2.4)
		var stem := p+dir*h*.14
		var tip := p+ (dir*(.97-.05*i)+UP*(.35+.06*i))*h
		var mid := stem.lerp(tip,.58)+dir*h*.15
		plank(stem,mid,.19*h,.087*h,FERN,false)
		plank(mid,tip,.115*h,.069*h,PEAR,false)

# Apricot Express. Every pitch is a short southward hop from the western
# end of a street to the eastern end of the next one. No charge is needed.
const TRADES := ["Fruit press","Packing house","Dye works","Water court","Apricot nursery",
	"Bell foundry","Map room","Sail loft","Signal school","Night kitchen","Summit station"]
const LIVERIES := [RUBY,PATINA,RUBY,WASH,FERN,GOLD,COPPER,CREAM,PATINA,RUST,GOLD]

func orchard_road():
	var yard := Vector3(-114,0,112)
	stop_at(TRADES[0],yard)
	for s in [-1,1]:
		var marker := Vector3(-17.8,ground(-17.8,81*s),81*s)
		road_sign(marker,"<  ORCHARD" if s>0 else "ORCHARD  >",0. if s>0 else PI)
		apricot(marker+UP*4.51,.71)
	walk_line([yard-Vector3.BACK*16,yard,yard+Vector3.BACK*10])
	for side in [-1,1]:
		for i in 6:
			var foot := yard+Vector3(side*7,0,-16+i*5)
			lantern(foot,1.2)
			if i%2: copse(foot+Vector3(2*side,0,0),i)
			else: barrel(foot+Vector3(2*side,0,0),PATINA)
		flag(yard+Vector3(side*7,0,10),8.,RUBY)
	juice_press(yard+Vector3(5,0,-6))
	for p in [Vector3(-90,0,90),Vector3(-114,0,93),Vector3(-114,0,118)]:
		road_sign(p-Vector3.RIGHT*3,"APRICOTS",PI)
	high_vent(yard+Vector3.BACK*18)
	for i in range(1,11):
		var p := Vector3(-99-i*30,40*i,125+i*28)
		var tint: String = LIVERIES[i]
		ledge(p,i,tint)
		var home := p+Vector3(33,0,0)
		shell(home,TRADES[i],tint)
		workshop(home,i,tint)
		var deck := p+Vector3(-34,3,0)
		trade_yard(deck,i,tint)
		if i<10: high_vent(p+Vector3(-15,0,5))
		else: summit(p)
		# The through-house route joins the apron, the western ramp and
		# the work yard without touching the automatic launch volume.
		walk_line([home+Vector3.BACK*10,home-Vector3.BACK*10,p+Vector3(15,0,-10),
			p+Vector3(15,0,-3),p+Vector3(-18,0,-3),p+Vector3(-18,0,-12.6),p+Vector3(-23,0,-12.6),p+Vector3(-23,0,-11),
			p+Vector3(-23,3,-2.84),p+Vector3(-23,3,7)])

func road_sign(p: Vector3,words: String,yaw: float):
	box(p+UP*1.52,Vector3(.2,3.04,.2),WOOD)
	box(p+UP*2.59,Vector3(4,1.1,.28),COAL)
	sign_text(p+UP*2.59+Vector3.BACK*.16*signf(cos(yaw)),words,.39,CREAM,yaw)
	lantern(p+UP*3.12,.65)

func high_vent(p: Vector3):
	channel(p)
	cyl(p,5.8,.04,IRON)
	for r in [4.9,5.55]: hoop(p+UP*.01,r,.054,JADE,Vector3(PI*.5,0,0))
	for j in [-1,1]:
		for k in 3:
			var tip := p+Vector3(0,.036,k*2)
			beam(tip,tip+Vector3(j*2.5,0,-1.6),.085,GOLD)
		for z in [-6,0,6]:
			var lamp_at := p+Vector3(j*6.4,0,z)
			cyl(lamp_at+UP*.63,.31,1.26,COPPER)
			for y in [.2,.6,1.]: cyl(lamp_at+UP*y,.33,.17,JADE)
			lantern(lamp_at+UP*1.26,.77)

func ledge(p: Vector3,i: int,tint: String):
	var west := 44.+(i%3)*1.4
	var east := 45.+cos(i*2.)*2.
	# Meandering beds founded below the eroded terrain. Recessed joints
	# break up the terrace wall, leaving the centre of the landing flush.
	var drop := p.y+4.
	box(p+Vector3((east-west)*.5,-1,-.5),Vector3(west+east,2,27),MARL)
	box(p+Vector3(0,-drop*.5-1,1),Vector3(81,drop,23),RUSSET)
	# Close the fissure at the seam between adjoining terraces.
	if i>1:
		box(p+Vector3(15,-41,-12.5),Vector3(56,2,5),OCHRE)
	for n in 10:
		var toe := p+Vector3(-39+n*8.6,0,roll(-7.,-5.))
		var width := roll(5.,6.8)
		# Adjacent layers can have almost identical radii. Meet at a
		# single height so their coloured side walls never overlap.
		var h := drop/8.
		for k in 8:
			cyl(toe-UP*(2+h*(k+.5)),width+roll(-.6,.6),h,
				[OCHRE,RED,RUSSET,RED,PLUM,OCHRE,RED,RUSSET][k],true,Vector3.ZERO,8)
		for k in 4:
			var q := toe+Vector3(roll(-4,4),-roll(4.,drop),-5.6)
			rock(q,Vector3(roll(2,7),roll(1,5),roll(2,4)),RED if k%2 else PLUM,false)
	var lip := p+Vector3(15,0,-13)
	for s in [-1,1]:
		for j in 4:
			var foot := lip+Vector3(s*7,0,j*2.1)
			cyl(foot+UP*.38,.32,.76,WOOD)
			cyl(foot+UP*.72,.33,.39,JADE)
		flag(lip+Vector3(9*s,0,.3),6.,tint)
		beam(lip+Vector3(s*5,0,1),lip+Vector3(s*5,0,6),.048,PATINA)
	# A tall fascia can be read on approach from the valley.
	box(lip+Vector3(0,-3,-1.2),Vector3(17,3.6,.7),COAL)
	sign_text(lip+Vector3(0,-3,-1.59),"%02d   %s" % [i,TRADES[i].to_upper()],1.35,CREAM,PI)
	for j in range(-8,9):
		box(lip+Vector3(j,-4.6,-1.58),Vector3(.96,.31,.11),tint if j%2 else GOLD,false)
	# Western raised yard, approach on its east edge.
	box(p+Vector3(-35,1.5,1),Vector3(20,3,21),OCHRE)
	box(p+Vector3(-23,1.5,3.9),Vector3(4,3,14.2),OCHRE)
	plank(p+Vector3(-23,0,-11),p+Vector3(-23,3,-3),4,.41,PINE)
	for s in [-1,1]:
		var foot := p+Vector3(-23+2*s,0,-11)
		beam(foot,foot+Vector3(0,3,8),.14,WOOD)
		for j in 5:
			var q := foot+Vector3(0,.75*j,2*j)
			beam(q,q+UP*1.08,.086,WOOD)
		beam(foot+UP,foot+Vector3(0,4,8),.065,COPPER)
	for n in 2:
		var awning := p+Vector3(-2+n*9,0,8)
		stall(awning,tint,i+n)
	for x in [-11.,3.]:
		var plot := p+Vector3(x,0,-10)
		tub_garden(plot,tint,i)
	road_sign(p+Vector3(-5,0,1),"<  RIM",PI)
	for s in [-1,1]:
		bench(p+Vector3(21,0,8*s),tint)
		if s>0: tub_garden(p+Vector3(43,0,s*7),tint,11-i)
	# Pulley frames reach out over the cliff. Leave the landing strip bare.
	for x in [-38.,35.]:
		var pier := p+Vector3(x,0,-11)
		for s in [-1,1]:
			var post := pier+Vector3(2*s,0,0)
			beam(post,post+UP*8,.26,LOG)
			beam(post+UP*3,post+Vector3(0,7,-5),.18,WOOD)
			beam(post+Vector3(0,7,1),post+Vector3(0,7,-6),.27,WOOD)
			beam(post+Vector3(0,7,-6),post+Vector3(0,-5,-6),.059,COAL)
			wheel(post+Vector3(0,7,-6),.63,tint)
		for j in 6:
			box(pier+Vector3(0,-5.2,-7.25+.5*j),Vector3(4.6,.41,.48),PINE,false)
		for j in 3: crate(pier+Vector3(-1.37+j*1.37,-5,-6),1.26,WOOD,false)
		beam(pier+Vector3(-2,7,-6),pier+Vector3(2,7,-6),.2,IRON)

func tub_garden(at: Vector3,tint: String,i: int):
	box(at+UP*.38,Vector3(4,.76,2.1),WOOD)
	box(at+UP*.77,Vector3(3.83,.1,1.91),LOG,false)
	for s in [-1,1]:
		for j in 4:
			box(at+Vector3(-1.5+j,.38,1.06*s),Vector3(.97,.52,.065),tint,false)
		var a := at+Vector3(1.24*s,.81,.2*s)
		agave(a,.63)
		for j in 4:
			var tip := a+radial(j*2.4)*.42+UP*roll(.69,1.3)
			beam(a,tip,.023,FERN)
			for k in 5: orb(tip+radial(k*TAU/5.)*.12,Vector3(.19,.13,.19),RUBY if i%2 else GOLD)
			orb(tip+UP*.05,Vector3(.18,.12,.18),CREAM)
	if i%2: cactus(at+UP*.81,3.6)
	else: tree(at+UP*.8,4.7,"broadleaf")

func stall(p: Vector3,tint: String,wares: int):
	for s in [-1,1]:
		for t in [-1,1]:
			var a := p+Vector3(s*3.1,0,t*2.6)
			beam(a,a+UP*(3.8+t*.4),.109,WOOD)
			beam(a+UP*2.4,a+Vector3(-s,3.76+t*.4,0),.081,LOG)
			if t<0: lantern(a+Vector3(0,2.49,.28),.76)
	for j in 12:
		var a := p+Vector3(-3.3+j*.6,3.36,-2.96)
		plank(a,a+Vector3(0,.9,6),.59,.11,tint if j%3 else CREAM,false)
		box(a-UP*.18,Vector3(.59,.4,.11),tint if j%3 else CREAM,false)
	var table := p-Vector3.BACK
	for j in 3:
		var d := table+Vector3(-1.8+j*1.8,0,0)
		desk(d,0,PINE)
		for k in 4:
			var q := d+Vector3(-.62+k*.41,.81,0)
			match wares%3:
				0: parcel(q,.35)
				1: bottle(q,FERN if k%2 else WASH)
				2: cyl(q+UP*.17,.17,.34,tint,false,Vector3.ZERO,8,.13)
	for j in 4:
		var q := p+Vector3(-2.3+1.54*j,0,1.74)
		if (wares+j)%2: barrel(q)
		else: crate(q,1.23,WOOD,false)

func parcel(q: Vector3,r: float):
	box(q+UP*.36*r,Vector3(1,.72,1)*r,PINE,false)
	for k in 2: box(q+UP*.36*r,Vector3(.12,.74,1.02)*r,CREAM,false,Vector3(0,k*PI*.5,0))
	cyl(q+UP*.745*r,.112*r,.043*r,RUBY,false,Vector3.ZERO,8)

func bottle(q: Vector3,tint: String):
	cyl(q+UP*.21,.121,.42,tint,false,Vector3.ZERO,8)
	cyl(q+UP*.46,.121,.08,tint,false,Vector3.ZERO,8,.061)
	cyl(q+UP*.56,.061,.14,tint,false,Vector3.ZERO,8)
	cyl(q+UP*.64,.065,.05,TWINE,false,Vector3.ZERO,8)
	cyl(q+UP*.24,.124,.16,CREAM,false,Vector3.ZERO,8)


func workshop(p: Vector3,i: int,tint: String):
	# Through doors, two aisles, a samples counter on the right and a
	# working bench below the west shutters. Keep the middle line free.
	var exhibit := p+Vector3(3.6,.81,-3.3)
	desk(exhibit-UP*.81,0,PINE)
	indoor_find(exhibit,i)
	bench(p+Vector3(4,0,5.3),tint)
	mat(p+Vector3(-4,0,3.8),tint)
	var awning := p+Vector3(0,4.69,7.2)
	for n in 14:
		var a := awning+Vector3(-7.8+n*1.2,0,0)
		plank(a,a+Vector3(0,-.66,2.9),1.19,.12,tint if n%3 else TWINE,false)
	for s in [-1,1]:
		for j in 3:
			var rack := p+Vector3(s*7,0,-4+j*4)
			for side in [-1,1]:
				box(rack+Vector3(0,1.65,side*1.84),Vector3(.13,3.3,.15),WOOD,false)
			for n in 3:
				var shelf := rack+UP*(.41+n*1.05)
				box(shelf,Vector3(1,.13,3.75),PINE,false)
				for k in 5:
					var q := shelf+Vector3(0,.065,-1.4+k*.7)
					if (n+k+j+i)%6==0: continue
					match i:
						1,10: parcel(q,.54)
						2,7:
							cyl(q+UP*.31,.17,.62,[PATINA,GOLD,RUBY,FERN,STEEL][k],false,Vector3.ZERO,8)
							for y in [.04,.6]: cyl(q+UP*y,.22,.075,WOOD,false,Vector3.ZERO,8)
						3,4: bottle(q,WASH if k%2 else FERN)
						5: bell(q,.56)
						6,8:
							for m in 3:
								box(q+Vector3(0,.067+m*.14,0),Vector3(.61,.126,.45),[LOG,tint,WOOD][m],false)
						9:
							cyl(q+UP*.07,.275,.14,COPPER,false,Vector3.ZERO,8)
							orb(q+UP*.18,Vector3(.56,.29,.38),TWINE)
		beam(p+Vector3(s*7,0,9.8),p+Vector3(s*7,4,9.8),.14,LOG)
	for n in 4:
		var a := p+Vector3(-3.95,0,-4.5+2.94*n)
		if i==8: console_panel(a,0,WOOD)
		else: desk(a,0,WOOD)
		chair(a+Vector3(0,0,.96),0,tint)
		var q := a+UP*.81
		if i!=8: lantern(q+Vector3(.72,0,-.19),.39)
		match i:
			1,10:
				parcel(q-Vector3.RIGHT*.48,.6)
				box(q+Vector3(.2,.018,0),Vector3(.56,.028,.39),CREAM,false)
				cyl(q+Vector3(.2,.049,0),.063,.025,RUBY)
			2,7:
				for k in 5:
					var v := q+Vector3(-.69+.265*k,.13,0)
					beam(v-Vector3.BACK*.32,v+Vector3.BACK*.32,.132,[tint,FERN,RUBY,TWINE,WASH][k])
			3: for k in 4: bottle(q+Vector3(-.7+.33*k,0,0),WASH)
			4:
				cyl(q+UP*.23,.29,.46,COPPER,false,Vector3.ZERO,8,.39)
				agave(q+UP*.46,.62)
			5: bell(q,.96)
			6:
				box(q+UP*.01,Vector3(1.18,.02,.71),CREAM,false)
				for k in 6:
					beam(q+Vector3(-.52+k*.16,.03,.16*sin(k)),q+Vector3(-.36+k*.16,.03,.16*sin(k+1)),.019,RUBY)
			9:
				mug(q+Vector3(-.63,0,0),CREAM)
				cyl(q+UP*.025,.32,.05,PATINA)
				orb(q+UP*.15,Vector3(.51,.23,.34),TWINE)
	if i%2:
		for side in [-1,1]:
			plank(p+Vector3(0,5,side*7.8),p+UP*(6.1+i*.21),17.3,.25,tint)
			box(p+Vector3(0,4.84,side*7.21),Vector3(16.84,.5,.61),LOG,false)
	else:
		for side in [-1,1]:
			for j in 3:
				var pot := p+Vector3(side*6.9,4.66,-5+j*5)
				cyl(pot+UP*.43,.49,.86,COPPER,false,Vector3.ZERO,8,.64)
				agave(pot+UP*.85,1.23)
	flag(p+Vector3(-7,5,-6),7.,tint)
	roof_trade(p,i)

# Read the next trade from below. Each tradesman keeps a full-size piece
# of equipment or a festival emblem above the front entrance.
func roof_trade(p: Vector3,i: int):
	var q := p+UP*4.65
	match i:
		1:
			beam(q,q+UP*9,.5,LOG)
			apricot(q+UP*9,4.3)
		2:
			for s in [-1,1]: beam(q+Vector3(5*s,0,0),q+Vector3(5*s,17,0),.24,WOOD)
			for j in 9:
				var top := q+Vector3(j-4,16,0)
				var mid := top+Vector3(0,-6,-2)
				plank(top,mid,.98,.12,[RUBY,GOLD,PATINA][j%3],false)
				plank(mid,mid+Vector3(0,-3-2*sin(j),1),.98,.12,CREAM,false)
			beam(q+Vector3(-5,16,0),q+Vector3(5,16,0),.26,LOG)
		3:
			for s in [-1,1]:
				var post := q+Vector3(3*s,0,0)
				beam(post,post+UP*12,.41,IRON)
			cyl(q+UP*14,5.,8.,PATINA,true)
			for k in 4: cyl(q+UP*(11+k*2),5.22,.41,COPPER)
			cyl(q+UP*19,5.7,2.,IRON,false,Vector3.ZERO,12,.31)
		4:
			for k in 5:
				var bed := q+Vector3((k-2)*2.4,0,2*sin(k*2.))
				cyl(bed+UP,1.2,2.,WOOD)
				tree(bed+UP*2,10.+7.*sin(k*.8),"broadleaf")
		5:
			for s in [-1,1]: beam(q+Vector3(6*s,0,0),q+Vector3(6*s,19,0),.61,WOOD)
			box(q+UP*19,Vector3(14,1.52,2.4),LOG)
			bell(q+UP*7,13.)
		6:
			cyl(q+UP*3,5.3,6.,OCHRE,true)
			orb(q+UP*6,Vector3(11,11,11),PATINA)
			beam(q+UP*8,q+Vector3(7,14,-7),1.48,IRON)
			beam(q+Vector3(7,14,-7),q+Vector3(7.8,14.8,-7.8),1.76,GOLD)
		7:
			beam(q,q+UP*25,.4,LOG)
			var edge := q+UP*24
			for k in 10:
				var n := 1.+k*.62
				var tip := edge+Vector3(0,-1.56,.54 if k<5 else -.54)
				plank(edge,tip,n*2,.21,CREAM if k%3 else RUBY)
				edge = tip
			beam(edge-Vector3.RIGHT*7,edge+Vector3.RIGHT*7,.26,WOOD)
		8:
			for k in 4:
				var foot := q+radial(k*PI*.5)*4.2
				beam(foot,q+UP*29,.31,IRON)
				for n in 6: beam(foot.lerp(q+UP*29,n*4./29.),q+UP*(n*4+4),.14,PATINA)
			beam(q,q+UP*29,.22,IRON)
			for n in 6: cyl(q+UP*(3+n*4),4.25-n*.44,.33,IRON)
			lantern(q+UP*28,4.9)
		9:
			for s in [-1,1]:
				var stack := q+Vector3(4*s,0,0)
				cyl(stack+UP*9,1.8,18.,RUSSET,true,Vector3.ZERO,10,1.17)
				for n in 5: cyl(stack+UP*(5+3*n),1.84-.1*n,.46,MARL)
		10:
			cyl(q+UP*8,4.,16.,ADOBE,true,Vector3.ZERO,8)
			cyl(q+UP*19,5.2,6.,PATINA,false,Vector3.ZERO,8,.1)
			var clock_face := q+Vector3(0,11,-4.1)
			beam(clock_face,clock_face+Vector3.FORWARD*.27,3.3,COAL)
			hoop(clock_face+Vector3.FORWARD*.31,3.14,.21,GOLD)
			for k in 12:
				var ray := Vector3(sin(k*PI/6.),cos(k*PI/6.),0)
				beam(clock_face+Vector3.FORWARD*.32+ray*2.36,clock_face+Vector3.FORWARD*.32+ray*2.8,.13,CREAM)
			for k in [Vector3(1.7,.73,0),Vector3(-1.24,1.8,0)]:
				beam(clock_face+Vector3.FORWARD*.34,clock_face+Vector3.FORWARD*.34+k,.12,GOLD)

func bell(at: Vector3,h: float):
	cyl(at+UP*h*.43,.37*h,h*.77,COPPER,false,Vector3.ZERO,10,.19*h)
	cyl(at+UP*h*.11,.41*h,h*.11,GOLD,false,Vector3.ZERO,10)
	orb(at+UP*h*.81,Vector3(.39,.24,.39)*h,GOLD)

func trade_yard(p: Vector3,i: int,tint: String):
	for j in 3:
		var a := p+Vector3(6-6*j,0,-5+3*j)
		var h := 6.+2*j
		match i:
			1,10:
				box(a+UP*.94,Vector3(3.6,.21,2.5),PINE)
				for s in [-1,1]:
					for k in [-1,1]:
						wheel(a+Vector3(s*1.2,.72,k*1.31),.68,COPPER)
						box(a+Vector3(s*1.69,1.48,k*1.12),Vector3(.18,1.13,.18),LOG,false)
					box(a+Vector3(0,1.42,s*1.14),Vector3(3.46,.63,.15),WOOD,false)
				for k in 4: parcel(a+Vector3(-1.25+k*.8,1.05,-.36),.74)
			2,7:
				for side in [-1,1]:
					beam(a+Vector3(side*2.4,0,0),a+Vector3(side*2.4,h,0),.14,LOG)
				for k in 7:
					var q := a+Vector3(-2.4+.68*k,h-.38-.76*sin(k*PI/7.),0)
					var r := a+Vector3(-1.72+.68*k,h-.38-.76*sin((k+1)*PI/7.),0)
					beam(q,r,.057,TWINE)
					var end := (q+r)*.5
					var tip := end+Vector3(0,-h*.47,.94)
					plank(end,tip,.65,.082,[RUBY,CREAM,GOLD,PATINA][(j+k)%4],false)
					if i==7: plank(tip,tip+Vector3(0,-1,-.43),.65,.082,CREAM,false)
				if i==7:
					box(a+UP*.54,Vector3(3.64,1.08,1.83),PATINA)
					for s in [-1,1]:
						wheel(a+Vector3(s*1.1,.52,.99),.51,LOG)
				else:
					cyl(a+UP*.74,1.61,1.48,WOOD,true)
					cyl(a+UP*1.5,1.45,.09,[RUBY,GOLD,PATINA][j])
			3:
				cyl(a+UP*2.5,2.31,5.,PATINA,true)
				for k in 6: cyl(a+UP*(.18+k*.94),2.39,.15,COPPER)
				wheel(a+Vector3(0,2.1,2.36),.89,RUBY)
				cyl(a+UP*5.04,2.16,.08,WASH)
			4:
				tree(a,h,"broadleaf")
				for k in 36:
					var q := a+radial(k*2.4)*h*.208+UP*h*(.62+.19*sin(k*.94))
					orb(q,Vector3(.28,.32,.26),GOLD if k%3 else COPPER)
			5:
				for s in [-1,1]:
					beam(a+Vector3(2*s,0,0),a+Vector3(2*s,h,0),.28,LOG)
					beam(a+Vector3(2*s,0,3),a+Vector3(2*s,h,0),.21,WOOD)
				box(a+UP*h,Vector3(5,.49,1.05),IRON)
				bell(a+UP*(h-4.8),4.82)
				beam(a+UP*1.6,a+UP*(h-3.3),.047,TWINE)
			6:
				for k in 3: beam(a+radial(k*TAU/3.)*1.95,a+UP*3.63,.16,WOOD)
				var head := a+UP*3.8
				var dir := Vector3(.67,.41,.53).rotated(UP,j*.71)
				beam(head-dir,head+dir*2,.37,COPPER)
				beam(head+dir*1.78,head+dir*2.06,.44,IRON)
				beam(head+dir*2.06,head+dir*2.11,.39,JADE)
			8:
				beam(a,a+UP*(h+7),.26,IRON)
				for k in 5:
					var q := a+UP*(h+6-k*1.49)
					beam(q,q+Vector3(1.8*(-1 if k%2 else 1),.7,0),.23,[RUBY,CREAM,GOLD][(j+k)%3])
					orb(q+Vector3(1.8*(-1 if k%2 else 1),.7,0),Vector3.ONE*.64,JADE)
				flag(a+UP*(h+6),3.,tint)
			9:
				cyl(a+UP*.77,2.,1.54,RUSSET,true)
				orb(a+UP*1.52,Vector3(4.,3.8,4.),OCHRE)
				cyl(a+UP*4,.59,3.5,LOG,true)
				box(a+Vector3(0,1.42,1.94),Vector3(1.37,.82,.16),COAL,false)
				box(a+Vector3(0,1.43,2.03),Vector3(1.16,.61,.06),WINDOW,false)
	for j in 4:
		var q := p+Vector3(-7+4*j,0,7)
		if j%2: crate(q,1.32,WOOD,false)
		else: barrel(q,tint)
		lantern(q+UP*1.32,.86)
	outdoor_find(p+Vector3(6,0,-5),i)


func indoor_find(q: Vector3,i: int):
	var p := q+UP*.26
	match i:
		1:
			orb(q+UP*.1,Vector3(1.17,.21,.43),PEAR)
			orb(p-Vector3.RIGHT*.45,Vector3(.33,.39,.33),PEAR)
			orb(p+Vector3(.08,.12,0),Vector3(.65,.67,.46),COPPER)
			for j in 21:
				var a := Vector3(cos(j*.47),sin(j*.47),0)*(.013*j)
				var b := Vector3(cos((j+1)*.47),sin((j+1)*.47),0)*(.013*(j+1))
				beam(p+Vector3(.08,.12,.22)+a,p+Vector3(.08,.12,.22)+b,.026,WOOD)
			for s in [-1,1]:
				var eye := p+Vector3(-.54,.33,.11*s)
				beam(p-Vector3.RIGHT*.45,eye,.026,PEAR)
				orb(eye,Vector3.ONE*.1,COAL)
			apricot(p+Vector3(.1,.56,0),.18)
		2:
			for s in [-1,1]:
				for t in [-1,1]:
					cyl(q+Vector3(.26*s,.15,.15*t),.073,.3,COAL)
			for j in 10: orb(p+Vector3(-.31+j*.069,.13,.09*sin(j*2.4)),Vector3(.37,.47,.42),CREAM)
			orb(p+Vector3(.41,.24,0),Vector3(.32,.39,.31),LOG)
			for s in [-1,1]: orb(p+Vector3(.49,.28,.126*s),Vector3.ONE*.073,CREAM)
		3:
			bottle(q,WASH)
			beam(q+UP*.6,q+UP*1.3,.022,STEEL)
			for j in 4: orb(q+Vector3(j*.14-.21,1.24+.12*sin(j),0),Vector3(.41,.31,.29),STEEL)
			var tip := q+Vector3(0,1.23,.19)
			for step in [Vector3(-.22,-.26,0),Vector3(.21,0,0),Vector3(-.21,-.28,0)]:
				beam(tip,tip+step,.046,SUN)
				tip += step
		4:
			orb(p,Vector3.ONE*.53,CREAM)
			orb(p+UP*.39,Vector3.ONE*.38,CREAM)
			cyl(p+UP*.21,.222,.082,RUBY)
			box(p+Vector3(.13,.1,.23),Vector3(.1,.32,.06),RUBY,false)
			for s in [-1,1]: orb(p+Vector3(s*.08,.42,.162),Vector3.ONE*.045,COAL)
			beam(p+UP*.37,p+Vector3(0,.36,.32),.036,COPPER)
		5:
			orb(p,Vector3(.45,.56,.38),COPPER)
			orb(p+UP*.4,Vector3(.57,.46,.44),COPPER)
			for s in [-1,1]:
				cyl(p+Vector3(.16*s,.65,0),.11,.22,COPPER,false,Vector3.ZERO,5,.001)
				orb(p+Vector3(s*.131,.43,.19),Vector3(.11,.061,.062),JADE)
			orb(p+Vector3(0,.164,.22),Vector3.ONE*.15,JADE)
			beam(p,p+Vector3(.45,.28,-.08),.065,COPPER)
		6:
			box(q+UP*.05,Vector3(1.47,.1,.76),OCHRE,false)
			for j in 17:
				rock(q+Vector3(.61*cos(j*PI/16.),.12+.55*sin(j*PI/16.),-.19),Vector3(.19,.23,.2),MARL,false)
			for s in [-1,1]:
				box(p+Vector3(.46*s,.09,.23),Vector3(.52,.083,.15),RUST,false)
				box(p+Vector3(.53*s,-.07,.23),Vector3(.07,.26,.1),IRON,false)
		7:
			cyl(q+UP*.12,.29,.24,WOOD,false,Vector3.ZERO,8,.46)
			beam(p,p+UP*.85,.022,LOG)
			for j in 7:
				box(p+Vector3(.038*j,.78-j*.1,0),Vector3(.075+j*.075,.102,.043),PATINA if j%2 else CREAM,false)
		8:
			orb(p,Vector3(.69,.41,.56),RUBY)
			for s in [-1,1]:
				for j in 3:
					beam(p,p+Vector3(.24*(j-1),-.24,.33*s),.028,COAL)
					orb(p+Vector3(.18*(j-1),.17,.116*s),Vector3.ONE*.092,COAL)
			orb(p+Vector3(.35,0,0),Vector3.ONE*.25,COAL)
		9:
			orb(p,Vector3(.86,.52,.59),TWINE)
			for s in [-1,1]: hoop(p+Vector3(s*.146,.05,.29),.12,.018,COAL,Vector3.ZERO,false,14)
			beam(p+Vector3(-.04,.06,.29),p+Vector3(.04,.06,.29),.022,COAL)
		10:
			var watch := p+UP*1.34
			beam(watch,watch+UP*1.91,.034,GOLD)
			beam(watch,watch+Vector3.BACK*.12,.39,GOLD)
			beam(watch,watch+Vector3.BACK*.14,.34,CREAM)
			for j in 12: orb(watch+Vector3(.28*cos(j*PI/6.),.28*sin(j*PI/6.),.15),Vector3.ONE*.053,COAL)
			wings(watch)

func wings(p: Vector3):
	for s in [-1,1]:
		for j in 5:
			var a := p+Vector3(.36*s,.16-j*.07,0)
			beam(a,a+Vector3(s*(.54-.063*j),.32-.09*j,0),.067,CREAM)

func outdoor_find(a: Vector3,i: int):
	match i:
		1:
			var q := a+Vector3(0,1.05,.53)
			box(q+UP*.1,Vector3(.8,.2,.81),PINE,false)
			for s in [-1,1]:
				box(q+Vector3(.42*s,.3,0),Vector3(.09,.58,.81),WOOD,false,Vector3(0,0,-.3*s))
				orb(q+Vector3(.1*s,.59,.18),Vector3.ONE*.063,COAL)
			orb(q+UP*.34,Vector3.ONE*.39,GOLD)
			orb(q+UP*.54,Vector3.ONE*.45,GOLD)
			orb(q+Vector3(0,.5,.22),Vector3(.18,.12,.18),COPPER)
		2:
			var q := a+Vector3(0,5.31,.54)
			for n in 9:
				box(q+UP*(.18*n-.72),Vector3(.23+.34*mini(n,8-n),.19,.082),RUBY if n%2 else CREAM,false)
			for j in 6:
				beam(q-UP*(.7+j*.33),q-UP*(1.03+j*.33),.021,TWINE)
				box(q-UP*(1.03+j*.33),Vector3(.27,.12,.08),GOLD,false)
		3:
			var q := a+Vector3(0,5.24,2.02)
			orb(q,Vector3(.73,.42,.64),PEAR)
			for s in [-1,1]:
				orb(q+Vector3(.21*s,.22,.13),Vector3.ONE*.21,FERN)
				orb(q+Vector3(.21*s,.23,.22),Vector3.ONE*.096,COAL)
				orb(q+Vector3(.39*s,-.11,0),Vector3(.26,.24,.54),FERN)
			beam(q,q+Vector3(.17,-.11,.66),.042,RUBY)
		4:
			var q := a+Vector3(0,.26,1.24)
			orb(q,Vector3(.58,.5,.74),GOLD)
			for s in [-1,1]:
				for j in 4:
					var elbow := q+Vector3(.45*s,.11,j*.21-.3)
					beam(q,elbow,.032,GOLD)
					beam(elbow,elbow+Vector3(.21*s,-.36,0),.032,GOLD)
		5:
			var q := a+Vector3(0,.27,1.81)
			rock(q-UP*.14,Vector3(.94,.38,.83),PLUM,false)
			beam(q,q+UP*.69,.065,STEEL)
			for s in [-1,1]:
				var heel := q+Vector3(s*.18,.7,0)
				beam(q+UP*.69,heel,.06,STEEL)
				beam(heel,heel+UP*.74,.055,STEEL)
		6:
			var q := a+Vector3(0,.16,.78)
			cyl(q,.57,.3,GOLD)
			cyl(q+UP*.16,.5,.035,CREAM)
			for s in [-1,1]: beam(q+UP*.19,q+Vector3(.29*s,.2,.29),.042,RUBY)
		7:
			for j in 8: cyl(a+Vector3(-.67+j*.19,.63,.951),.019,.33,CREAM,false,Vector3.ZERO,4,.099)
			cyl(a+Vector3(0,1.37,.52),.39,.64,STEEL,false,Vector3.ZERO,4,.01)
		8:
			var q := a+Vector3(0,3,.38)
			for j in 14:
				var arc := PI*(.34+j*.096)
				orb(q+Vector3(.76*cos(arc),.76*sin(arc),0),Vector3.ONE*(.15+.22*sin(j*PI/13.)),GOLD)
			for j in 5: beam(q,q+Vector3(.41*sin(j*TAU/5.),.41*cos(j*TAU/5.),0),.072,SUN)
		9:
			var q := a+Vector3(0,.11,2.54)
			for j in 10:
				var b := q+Vector3(-.8+j*.15,0,.18*sin(j*.55))
				orb(b,Vector3(.28,.21,.27)*(.44+j*.09),RUBY)
				orb(b+UP*(.05+j*.009),Vector3.ONE*.094,GOLD)
				if j==4 or j==8:
					for s in [-1,1]: beam(b,b+Vector3(.14,-.072,.33*s),.051,RUBY)

func juice_press(p: Vector3):
	for s in [-1,1]:
		beam(p+Vector3(s,0,0),p+Vector3(s,3,0),.18,RUBY)
	box(p+UP*3,Vector3(2.38,.28,.56),RUBY)
	cyl(p+UP*.62,.76,1.24,WOOD,true)
	cyl(p+UP*2.5,.083,2.23,STEEL)
	cyl(p+UP*1.66,.68,.14,IRON)
	wheel(p+UP*3.57,.57,RUBY)
	for j in 12: apricot(p+UP*1.32+radial(j*2.4)*(.17+.044*j),.13)

func apricot(q: Vector3,r: float):
	for s in [-1,1]: orb(q+Vector3(.24*s,0,0)*r,Vector3(1.57,1.96,1.88)*r,GOLD)
	beam(q+UP*r*.79,q+UP*r*1.4,.094*r,LOG)
	orb(q+Vector3(.39,1.24,0)*r,Vector3(1.1,.42,.46)*r,FERN,false,Vector3(0,0,.21))



# The steam train waits on the southern track. The north side is a wide
# promenade with level boarding aprons at the cars and a view of the mine.
func summit(p: Vector3):
	var start := p+Vector3(42,0,0)
	var berth := start+Vector3(212,0,0)
	box(start+Vector3(98,-.77,0),Vector3(196,1.46,18),IRON)
	for j in 7:
		var pier := start+Vector3(28*j,0,0)
		var h := 410.-ground(pier.x,pier.z)
		box(pier-UP*(h+1.5)*.5,Vector3(6,h-1.5,12),RUSSET)
		for y in [3.,12.,19.,22.]: box(pier-UP*y,Vector3(7.4,.81,13.3),MARL,false)
		for s in [-1,1]:
			var q := pier+Vector3(0,0,s*8.6)
			beam(q+Vector3(0,-18,-s*4),q+Vector3(14,-1,0),.62,RUST)
			beam(q+Vector3(28,-18,-s*4),q+Vector3(14,-1,0),.62,RUST)
			box(q+Vector3(14,-1,0),Vector3(28,1.86,.65),RUST,false)
			for k in 7:
				var joint := q+Vector3(k*4,-9+1.14*minf(k,7-k),0)
				beam(joint,q+Vector3(k*4,-1,0),.17,COPPER)
				beam(joint,q+Vector3(k*4+4,-1,0),.22,GOLD)
				beam(joint,q+Vector3(k*4+4,-9+1.14*minf(k+1,6-k),0),.27,IRON)
				if k%3==2: continue
				var post := q+Vector3(k*4,0,0)
				beam(post,post+UP*1.2,.11,WOOD)
				beam(post+UP*1.1,post+Vector3(4,1.1,0),.076,COPPER)
			lantern(q+UP*1.2,1.14)
		if j>0:
			var plot := pier+Vector3(0,0,-7.2)
			bench(plot,PINE)
			for s in [-1,1]:
				cyl(plot+Vector3(2.4*s,.52,0),.6,1.04,COPPER)
				tree(plot+Vector3(2.4*s,1.04,0),5.8,"broadleaf")
	# Cross ties and the two polished rail heads.
	for j in 164:
		box(start+Vector3(j*1.19,.072,3.5),Vector3(.51,.144,4.2),WOOD,false)
	for s in [-1,1]: box(start+Vector3(98,.2,3.5+1.37*s),Vector3(196,.18,.17),STEEL,false)
	var engine := start+Vector3(153,0,3.5)
	for j in 6:
		var car := engine-Vector3.RIGHT*(22+j*20)
		coach(car,j)
		if j==2: stop_at("Apricot Express",car+UP*1.75)
	steam_engine(engine)
	box(berth-UP*1.5,Vector3(35,3,43),OCHRE)
	stop_at("Festival berth",berth)
	for s in [-1,1]:
		var foot := berth+Vector3(0,0,s*16)
		box(foot-UP*161,Vector3(13,320,9),RUSSET)
		for k in 5:
			var q := foot+Vector3(5*k-10,0,0)
			if k%2: juice_press(q)
			else: tub_garden(q,FERN,4)
		balloon(foot+Vector3(0,56,s*33),.47,foot)
	var basket := berth+Vector3(5,0,0)
	box(basket-UP*.08,Vector3(10,.24,10),WOOD)
	hoop(basket+UP*10,4.8,.22,LOG,Vector3(PI*.5,0,0))
	for s in [-1,1]:
		box(basket+Vector3(0,.87,s*5),Vector3(10,1.5,.26),PINE)
		for t in [-1,1]:
			box(basket+Vector3(t*5,.87,s*3.36),Vector3(.26,1.5,3.4),PINE)
			var corner := basket+Vector3(t*4.81,0,s*4.81)
			beam(corner,corner+UP*11,.19,WOOD)
			beam(corner+UP*10,basket+Vector3(t*3.4,10,s*3.4),.19,WOOD)
			lantern(corner+UP*2.81,1.83)
		for j in 4:
			box(basket+Vector3(0,.4+.34*j,s*4.81),Vector3(9.67,.12,.21),LOG,false)
	desk(basket+Vector3(0,.04,3.54))
	apricot(basket+Vector3(0,1.27,3.54),.41)
	wings(basket+Vector3(0,1.27,3.54))
	balloon(basket+UP*10,1.,basket+UP*10)
	walk_line([start+Vector3(0,0,-4),berth+Vector3(-5,0,-4),berth-Vector3.RIGHT*5,basket])
	walk_line([engine+Vector3(-62,0,-5),engine+Vector3(-62,1.75,-1.88),engine+Vector3(-62,1.75,1.88)])

func coach(p: Vector3,i: int):
	var tint: String = [FERN,PATINA,RUBY][i%3]
	box(p+UP*1.45,Vector3(18,.6,4.6),WOOD)
	box(p+UP*5.73,Vector3(18.7,.23,5.1),tint)
	for s in [-1,1]:
		plank(p+Vector3(0,0,5*s),p+Vector3(0,1.75,2*s),3,.21,PINE)
		for t in [-1,1]:
			var q := p+Vector3(s*5.18,0,t*2.23)
			box(q+UP*2.33,Vector3(7.45,1.16,.17),tint)
			box(q+UP*5.22,Vector3(7.45,.84,.19),tint)
			for k in 5:
				box(q+Vector3(-3.66+1.83*k,3.87,0),Vector3(.16,2,.17),PINE,false)
			for y in [2.68,4.84]: box(q+UP*y,Vector3(7.52,.12,.28),GOLD,false)
			for k in [5.67,7.3]: wheel(p+Vector3(k*s,.94,1.38*t),.65,IRON)
		box(p+Vector3(s*8.86,3.69,0),Vector3(.18,4,4.54),WOOD)
		beam(p+Vector3(s*8.92,1,0),p+Vector3(s*10.12,1,0),.28,IRON)
		for k in 3:
			var item := p+Vector3((2.81+2.34*k)*s,1.75,0)
			if i%3==0:
				for t in [-1,1]:
					bench(item+Vector3(0,0,t*1.54),tint)
					if k==0: lantern(item+Vector3(0,.54,t*1.54),.41)
			elif i%3==1:
				for t in [-1,1]: barrel(item+Vector3(0,0,t*1.53),PATINA)
				crate(item,1.32,WOOD,false)
			else:
				desk(item,0,PINE)
				mug(item+Vector3(.52,.81,0),tint)
				for t in [-1,1]: chair(item+Vector3(0,0,t*1.08),0. if t>0 else PI,tint)
			lamp(item+UP*3.65)
		sign_text(p+Vector3(0,5.31,s*2.26),"APRICOT   %02d"%(i+1),.35,CREAM,PI if s<0 else 0.)

func steam_engine(p: Vector3):
	box(p+UP*1.84,Vector3(23,.58,4.66),RUBY)
	beam(p+Vector3(-7,4,0),p+Vector3(10,4,0),1.74,COAL,true)
	for k in 9:
		var q := p+Vector3(-6+2*k,4,0)
		beam(q,q+Vector3.RIGHT*.18,1.81,COPPER)
	beam(p+Vector3(10,4,0),p+Vector3(10.6,4,0),1.46,IRON)
	beam(p+Vector3(10.6,4,0),p+Vector3(10.8,4,0),.72,SUN)
	cyl(p+Vector3(8,7,0),.71,4.,COAL)
	cyl(p+Vector3(8,9,0),.77,1.83,IRON,false,Vector3.ZERO,12,1.58)
	cyl(p+Vector3(8,10,0),1.64,.32,COPPER)
	for s in [-1,1]:
		var q := p+Vector3(-9.3,0,s*2.1)
		box(q+UP*2.83,Vector3(4.43,1.41,.28),PATINA)
		for t in [-1,1]: box(q+Vector3(2*t,4.8,0),Vector3(.26,4.6,.28),WOOD)
		for k in 7:
			wheel(p+Vector3(-9+k*3,1.54,1.57*s),1.26,RUBY)
		beam(p+Vector3(-3,1.97,1.82*s),p+Vector3(9,1.97,1.82*s),.16,STEEL)
	box(p+Vector3(-9.2,7.15,0),Vector3(5.57,.31,5.11),PATINA)
	console_panel(p+Vector3(-8,2.13,0),-PI*.5,WOOD)
	bell(p+Vector3(0,5.69,0),2.1)

func balloon(q: Vector3,s: float,moor: Vector3):
	var heart := q+UP*42*s
	for j in 14:
		var d := radial(j*TAU/14.)
		var at := heart+d*14*s
		orb(at,Vector3(22,57,22)*s,["ff932b","ffb134","ff8428","ffa738"][j%4])
		var heel := moor+d*4.8*s
		beam(heel,q+(d*13+UP*16)*s,.19*s,TWINE)
		beam(q+(d*13+UP*16)*s,q+(d*15+UP*18)*s,.26*s,LOG)
		lantern(q+(d*13+UP*16)*s,2.1*s)
	orb(heart,Vector3(44,60,44)*s,GOLD)
	var bud := heart+UP*28*s
	beam(bud,bud+Vector3(3,11,0)*s,1.29*s,LOG)
	for j in 3:
		var d := radial(j*2.4)
		var root := bud+UP*6*s
		var tip := root+(d*23+UP*6)*s
		orb((root+tip)*.5,Vector3(25,5,12)*s,FERN if j%2 else PEAR,false,Vector3(0,-j*2.4,.25))
		beam(root,tip,.5*s,FERN)
