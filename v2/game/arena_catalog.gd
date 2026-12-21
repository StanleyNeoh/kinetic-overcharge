extends RefCounted

enum { OVERCHARGE, VERTIGO, FREEFALL, VELOCITY, RIFT, REACTOR,
	UNDERTOW, AVALANCHE, ORBIT, NEON_DISTRICT }

const NAMES = ["Overcharge", "Vertigo", "Freefall", "Velocity", "Rift", "Reactor",
	"Undertow", "Avalanche", "Orbit", "Neon District"]
const FOLDERS = ["overcharge","vertigo","freefall","velocity","rift","reactor",
	"undertow","avalanche","orbit","neon-district"]
const TRIALS = [
	["Hub Circuit","Hard"],["Skyline Drop","Expert"],["Crown Dive","Hard"],
	["Freight Line","Easy"],["Broken Crossing","Hard"],["Core Spiral","Expert"],
	["High Tide","Hard"],["Downhill","Hard"],["Slingshot","Medium"],["Night Shift","Hard"]
]

static func climate(id: int) -> int:
	return id

static func title(id: int) -> String:
	return NAMES[id]

const LIMITS = [800,800,800,510,800,510,650,800,800,640]
const DESCRIPTIONS = [
	"Trace the wreckage from the test ring to the wind tunnels under the salt flats.",
	"Step backstage at the opera or take the tram route beneath the cliffside hotel.",
	"Walk behind the falls, visit the water mill and follow the bamboo to the baths.",
	"Search the postal train and climb down to the workshop under the rails.",
	"Follow the river through the sandstone arch and explore the old mine.",
	"Find a path through the service tunnels around the containment vessel.",
	"Go below deck on a stranded research ship and fly past the lighthouse.",
	"Follow the rescue trail through the snow and explore the glacier.",
	"Leave the berth and explore the ship and its orbital dock.",
	"Step behind the stalls and follow the delivery alleys through the night market."
]
const COLORS = [Color("ccff47"),Color("ffb47a"),Color("62ffda"),Color("ffdc54"),
	Color("ff8765"),Color("5abcff"),Color("73e8ff"),Color("c1ebff"),Color("bcadff"),Color("ff73e4")]

# Zenith, horizon, ambient light, sunlight and distance fog density.
const SKY = [
	["1277e2","62bdf7","c1d5ff","fff3dc",0.00046],
	["756abb","ffbc92","f4c9db","ffe2b5",0.00054],
	["258dc8","bbeeff","d2f8ff","fff1cb",0.00065],
	["125cde","95d7ff","ccdfff","fff8e7",0.00037],
	["683958","ffac79","ffcfac","ffe1a6",0.00068],
	["071024","283c60","93bbff","ffbf92",0.0011],
	["243350","7f9eb6","accee9","c0deff",0.00092],
	["5798c6","acc9e8","d8edff","fff6e5",0.00085],
	["01020a","050619","9ba7de","fff3e1",0.0],
	["140b34","532e79","b8a4ff","ffaacc",0.00082]
]

static func parse(value: String) -> int:
	if value.is_valid_int(): return value.to_int()
	for id in NAMES.size():
		if value.to_lower().replace("-", " ") == NAMES[id].to_lower(): return id
	return -1
