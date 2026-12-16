extends Node3D

const Armor = preload("res://armor_mesh.gd")
const PALETTE = {
	"Hacker":[Color("00acbd"),Color("69ffff")],
	"Operator":[Color("ec551b"),Color("ffde67")],
	"Rogue":[Color("8343de"),Color("ffa1ff")]
}

func pose(role: String):
	for child in get_children(): child.queue_free()
	var colors: Array = PALETTE[role]
	var suit := Armor.new(colors[0],colors[1])
	var heavy := role=="Operator"
	var rogue := role=="Rogue"
	var hip := Vector3(-0.115,0.906,0) if rogue else Vector3(0,0.981,0)
	var width := 0.52 if heavy else (0.37 if rogue else 0.425)
	for s in [-1,1]:
		var ankle := Vector3(s*0.314,0.108,-s*0.155)
		if rogue: ankle = Vector3(s*0.43,0.108,-s*0.23)
		var knee := ankle.lerp(hip,0.37)+Vector3(s*0.063,0.095,0.081)
		if rogue and s<0: knee.z += 0.14
		suit.thigh(hip+Vector3(s*0.116,0,0),knee)
		suit.shin(knee,ankle)
		suit.frame = Transform3D(Basis(Vector3.UP,0.31*s),ankle)
		suit.boot(Vector3.ZERO)
		suit.frame = Transform3D.IDENTITY
	var torso := Basis(Vector3.UP,0.42 if heavy else -0.34)
	if rogue: torso = Basis(Vector3.FORWARD,-0.29)*torso
	suit.frame = Transform3D(torso,hip)
	suit.plate(Vector3(0,0.284,0),Vector3(width*0.67,0.676,0.28),Armor.INK,1.26)
	suit.plate(Vector3(0,0.024,0),Vector3(0.417,0.126,0.328),Armor.GUNMETAL)
	suit.plate(Vector3(0,0.024,0.167),Vector3(0.112,0.088,0.032),suit.paint)
	for i in 3:
		suit.plate(Vector3(0,0.135+i*0.078,0.075),Vector3(width*0.64,0.089,0.19),Armor.RUBBER,1.12)
	suit.plate(Vector3(0,0.469,0.018),Vector3(width*0.78,0.273,0.355),suit.paint,1.39)
	suit.plate(Vector3(0,0.626,0),Vector3(0.34,0.091,0.32),Armor.INK,1.17)
	for s in [-1,1]:
		suit.link(Vector3(s*0.045,0.41,0.209),Vector3(s*width*0.45,0.57,0.157),0.133,0.097,Armor.WHITE,1.16)
		suit.link(Vector3(s*0.02,0.391,0.217),Vector3(s*0.089,0.466,0.202),0.024,0.022,suit.glow)
		suit.plate(Vector3(s*0.185,0.044,0.088),Vector3(0.084,0.151,0.102),Armor.INK)
		wing(suit,s,heavy,rogue)
		arm(suit,s,width,heavy,rogue)
	suit.frame *= Transform3D(Basis(Vector3.UP,-0.6 if heavy else 0.48),Vector3(0,0.784,0.047))
	helmet(suit,heavy,rogue)
	add_child(suit.bake())

func helmet(m: Armor,heavy: bool,rogue: bool):
	m.plate(Vector3.ZERO,Vector3(0.277,0.301,0.304),Armor.RUBBER,1.1)
	m.plate(Vector3(0,0.02,0.065),Vector3(0.276,0.145,0.244),Armor.INK)
	m.plate(Vector3(0,0.035,0.092),Vector3(0.273,0.061 if heavy else 0.042,0.209),m.glow)
	m.plate(Vector3(0,0.108,0.016),Vector3(0.339,0.134,0.366),m.paint if rogue else Armor.WHITE,0.79)
	m.plate(Vector3(0,-0.088,0.116),Vector3(0.117,0.119,0.115),Armor.GUNMETAL,1.22)
	for i in 3:
		m.plate(Vector3(0,-0.067-i*0.022,0.175),Vector3(0.077-0.009*i,0.01,0.009),Armor.INK)
	for s in [-1,1]:
		m.link(Vector3(s*0.063,-0.126,0.131),Vector3(s*0.131,-0.016,0.087),0.049,0.088,Armor.WHITE)
		m.plate(Vector3(s*0.15,0,0),Vector3(0.069,0.147,0.14),m.paint)
		m.plate(Vector3(s*0.15,0,0.071),Vector3(0.028,0.074,0.017),m.glow)
		if not heavy:
			var tip := Vector3(s*0.291,0.205 if rogue else 0.32,-0.235 if rogue else -0.07)
			m.link(Vector3(s*0.148,0.047,0),tip,0.065,0.076,m.paint,0.15)
			m.link(Vector3(s*0.153,0.058,0.046),tip,0.016,0.015,m.glow)

func wing(m: Armor,s: int,heavy: bool,rogue: bool):
	var root := Vector3(s*0.132,0.418,-0.19)
	m.plate(root,Vector3(0.187,0.562,0.269),Armor.GUNMETAL)
	for i in 3:
		var tip := Vector3(s*(0.82+0.053*i),0.983-i*0.291,-0.51)
		if rogue: tip = Vector3(s*(1.013-i*0.087),0.77-0.246*i,-0.69)
		if heavy: tip = Vector3(s*(0.604+0.096*i),0.992-i*0.305,-0.53)
		m.link(root,tip,0.28,0.122,Armor.INK,0.58 if heavy else 0.085)
		var edge := tip+Vector3(0,0.028,0.054)
		m.link(root+Vector3(0,0.041,0.075),edge,0.192,0.096,Armor.WHITE if i==0 else m.paint,0.49 if heavy else 0.085)
		m.link(root+Vector3(0,-0.069,0.093),tip+Vector3(0,-0.026,0.077),0.032,0.021,m.glow,0.43)

func arm(m: Armor,s: int,width: float,heavy: bool,rogue: bool):
	var shoulder := Vector3(s*width*0.58,0.509,0)
	var elbow := Vector3(s*0.362,0.196,0.045)
	var fist := Vector3(s*0.37,-0.118,0.217)
	if heavy:
		elbow = Vector3(s*0.441,0.231,0.16)
		fist = Vector3(0.139,0.421,0.353) if s>0 else Vector3(-0.433,-0.087,0.312)
	elif rogue:
		elbow = Vector3(s*0.464,0.334,-s*0.099)
		fist = Vector3(0.747,0.278,-0.281) if s>0 else Vector3(-0.379,0.553,0.388)
	elif s<0:
		elbow = Vector3(-0.46,0.294,0.153)
		fist = Vector3(-0.367,0.69,0.296)
		var core := fist+Vector3.UP*0.233
		for axis in [Vector3.UP,Vector3.RIGHT,Vector3.BACK]:
			m.link(core-axis*0.072,core+axis*0.072,0.074,0.074,m.glow)
		for i in 8:
			var angle := i*TAU/8
			m.plate(core+Vector3(cos(angle),sin(angle),0)*0.123,Vector3(0.021,0.029,0.02),m.glow)
	var bulk := 1.34 if heavy else 1.0
	m.link(shoulder,elbow,0.168*bulk,0.165*bulk,Armor.RUBBER,0.78)
	m.plate(shoulder,Vector3(0.215,0.211,0.252)*bulk,Armor.WHITE if heavy else m.paint,0.84)
	m.plate(shoulder+Vector3(0,0.01,0.13)*bulk,Vector3(0.132,0.037,0.019)*bulk,m.glow)
	m.link(elbow,fist,0.164*bulk,0.181*bulk,Armor.INK,0.67)
	m.link(elbow.lerp(fist,0.084),elbow.lerp(fist,0.692),0.187*bulk,0.198*bulk,Armor.WHITE,0.83)
	m.link(elbow.lerp(fist,0.737),elbow.lerp(fist,0.823),0.158*bulk,0.171*bulk,m.paint)
	m.plate(fist,Vector3(0.137,0.155,0.141)*bulk,Armor.RUBBER)
	for i in 3:
		m.plate(fist+Vector3((i-1)*0.036,0.016,0.064)*bulk,Vector3(0.035,0.08,0.031)*bulk,Armor.GUNMETAL)

