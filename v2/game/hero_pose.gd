extends Node3D
const PilotRig = preload("res://pilot_rig.gd")


const PALETTE = {
	"Hacker":[Color("00acbd"),Color("69ffff")],
	"Operator":[Color("ec551b"),Color("ffde67")],
	"Rogue":[Color("8343de"),Color("ffa1ff")]
}

var pilot: PilotRig
var current := ""
var turn := 0.

func pose(role: String, team := 2, action := "Portrait"):
	var key := role+str(team)
	if current != key:
		if pilot: pilot.free()
		pilot = PilotRig.new(role,team)
		add_child(pilot)
		current = key
	pilot.preview(action)
	rotation.y = turn
