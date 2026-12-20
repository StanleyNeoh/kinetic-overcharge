extends RefCounted

enum { OVERCHARGE, VERTIGO, FREEFALL, VELOCITY, RIFT, REACTOR,
	UNDERTOW, AVALANCHE, ORBIT, NEON_DISTRICT }

const NAMES = ["Overcharge", "Vertigo", "Freefall", "Velocity", "Rift", "Reactor",
	"Undertow", "Avalanche", "Orbit", "Neon District"]
const TRACKS = ["Sunset Slalom","Polar Express"]
static func climate(id: int) -> int:
	return id if id < NAMES.size() else (VERTIGO if id == 10 else AVALANCHE)

static func title(id: int) -> String:
	return NAMES[id] if id < NAMES.size() else TRACKS[id-NAMES.size()]

const LIMITS = [800,800,800,450,800,380,650,800,800,640,800,800]
const DESCRIPTIONS = [
	"Explore the hub, underpass and high decks.",
	"Climb the towers above a peach sunrise.",
	"Dive between floating limestone islands.",
	"Carry speed through a tight city circuit.",
	"Thread the gaps in a red rock canyon.",
	"Make tight turns inside an industrial complex.",
	"Cross the stormy waterfront.",
	"Glide past a research station in the snow.",
	"Drift through a low-gravity space station.",
	"Chase the lights across a neon skyline."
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

static func builder(id: int) -> Script:
	if id >= NAMES.size(): return preload("res://maps/tracks.gd")
	return load("res://maps/wild.gd" if id in [FREEFALL,RIFT,REACTOR,AVALANCHE] else "res://maps/urban.gd")

static func parse(value: String) -> int:
	if value.is_valid_int(): return value.to_int()
	for id in NAMES.size():
		if value.to_lower().replace("-", " ") == NAMES[id].to_lower(): return id
	return -1
