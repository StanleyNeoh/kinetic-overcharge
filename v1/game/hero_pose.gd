extends Node3D

const Suit = preload("res://flight_suit.gd")
const PALETTE = {
	"Hacker":[Color("00acbd"),Color("69ffff")],
	"Operator":[Color("ec551b"),Color("ffde67")],
	"Rogue":[Color("8343de"),Color("ffa1ff")]
}

var suit: Suit

func pose(role: String):
	if suit and suit.role == role: return
	if suit:
		remove_child(suit)
		suit.queue_free()
	var heavy := role == "Operator"
	var rogue := role == "Rogue"
	suit = Suit.new({"role":role,"team":int(heavy),"position":Vector3(0,1,0),"pulse_seq":0,"redirect_seq":0})
	add_child(suit)
	suit.seams.albedo_color = PALETTE[role][1]
	suit.rotation.y = PI + (.32 if heavy else (-.42 if rogue else -.24))
	suit.scale = Vector3.ONE * (1.04 if heavy else (1.11 if rogue else 1.06))
	for i in 2:
		var side := 2*i-1
		suit.legs[i].rotation = Vector3(.2*side,0,side*(.33 if rogue else .18))
		suit.arms[i].rotation = Vector3(.38+.22*side,0,side*(.39 if heavy else .28))
		suit.wings[i].rotation = Vector3(0,-side*.35,-side*1.02)
	if rogue:
		suit.sword.show()
		suit.sword.position = suit.arms[1].transform*Vector3(0,-.37,-.125)
		suit.sword.rotation = Vector3(.61,0,-.64)
