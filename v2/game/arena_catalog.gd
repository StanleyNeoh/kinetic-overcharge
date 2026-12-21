extends RefCounted

enum { OVERCHARGE, VERTIGO, FREEFALL, VELOCITY, RIFT, REACTOR,
	UNDERTOW, AVALANCHE, ORBIT, NEON_DISTRICT }

const NAMES = ["Overcharge", "Vertigo", "Freefall", "Velocity", "Rift", "Reactor",
	"Undertow", "Avalanche", "Orbit", "Neon District"]
const FOLDERS = ["overcharge","vertigo","freefall","velocity","rift","reactor",
	"undertow","avalanche","orbit","neon-district"]
const Flights = preload("res://district/flights.gd")

static func tracks(id: int) -> Array:
	return Flights.TRACKS[FOLDERS[id]]

static func climate(id: int) -> int:
	return id

static func title(id: int) -> String:
	return NAMES[id]

# Keep human scale. Each square flight boundary has twice its original area.
const CEILING := 1600
const FLIGHT_BARRIER := 4
const LIMITS = [800*sqrt(2.),800*sqrt(2.),800*sqrt(2.),510*sqrt(2.),800*sqrt(2.),
	510*sqrt(2.),650*sqrt(2.),800*sqrt(2.),800*sqrt(2.),640*sqrt(2.)]
const DESCRIPTIONS = [
	"Follow the wind tunnels beneath the salt flats. Ride the launch sled or climb the service tower beside the orange rocket.",
	"Step backstage at the opera and take the tram below the hotel. Cross the luthiers’ quarter to climb the giant organ.",
	"Follow the mill stream through the falls to the baths. The potters’ stair leads to a porcelain teapot above the clouds.",
	"Explore the postal train and its inspection pit. Ride the rack railway or head for the theatre and the raised drawbridge.",
	"Follow the river through the sandstone arch. The old mine hides a vault and apricot markets climb the canyon wall.",
	"Find the side tunnels beneath the containment drum. Climb past the roof to the lightning collector.",
	"Go below deck on the stranded ship. Follow the fish road to a storm station tethering an enormous manta kite.",
	"Walk the blue gallery through the glacier. Follow the mountain mail service up to the courier balloon.",
	"Walk the Moth from bridge to engine room. Orbit an orchard, a rescue hangar and a listening station shaped like a whale.",
	"Duck into the night market and the cinema. Follow the canal lights or climb past the bell pavilion to the moon observatory."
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
