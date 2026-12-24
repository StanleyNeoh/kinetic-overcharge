extends RefCounted

const Assets = preload("res://assets.gd")
const Catalog = preload("res://arena_catalog.gd")
const RECORDINGS := "audio/reviewed.bank"
const SCORE := "audio/flight.ogg"

# Background, nearby source, centre and audible radius in world metres.
const ARENAS := {
	Catalog.OVERCHARGE: ["flats","factory",Vector3(0,-30,0),185.],
	Catalog.VERTIGO: ["cliffs","bells",Vector3(14,6,63),215.],
	Catalog.FREEFALL: ["forest","mill",Vector3(-82,0,45),135.],
	Catalog.VELOCITY: ["rail","pass",Vector3.ZERO,170.],
	Catalog.RIFT: ["river","arch",Vector3(-78,0,-23),180.],
	Catalog.REACTOR: ["power","reactor",Vector3(0,20,0),125.],
	Catalog.UNDERTOW: ["coast","squall",Vector3(58,0,0),240.],
	Catalog.AVALANCHE: ["snow","ice",Vector3(-100,0,6),140.],
	Catalog.ORBIT: ["interior","airlock",Vector3(-59,0,0),120.],
	Catalog.NEON_DISTRICT: ["rain","street",Vector3(-36,0,20),140.]
}
const REPLACE := {
	"pulse":"boost","Rocket":"explosion","Strike":"melee-hit",
	"Slash":"swing","Heavy slash":"swing","Redirect":"rogue-slash","Parry":"parry-ring",
	"Beacon":"radar-scan","Grapple":"hook","Hammer":"hammer"
}
const PILOTS := ["exhale","effort","yell","pant","breath-release","breath-recover",
	"objective","headshot","monster","ready","backup","laugh-a","laugh-b","sigh","whistle"]
const EXTRA := ["coin-flick","radar-double","lock","reel","draw","boxer","hammer-impact","marker",
	"sole-a","sole-b","sole-c"]

static func local_level(id: int, listener: Vector3) -> float:
	var arena: Array = ARENAS[id]
	return 1. - smoothstep(arena[3]*.15,arena[3],listener.distance_to(arena[2]))

static func score() -> AudioStreamOggVorbis:
	var path := Assets.source(SCORE)
	if not FileAccess.file_exists(path): return null
	var stream := AudioStreamOggVorbis.load_from_file(path)
	if stream: stream.loop = true
	return stream

# Keep source recordings out of source control. A checkout without the local
# edit bank uses the built-in synth. Decode arena loops only when visited.
var data := {}
var streams := {}

func read():
	var path := Assets.source(RECORDINGS)
	if not FileAccess.file_exists(path): return
	var file := FileAccess.open(path,FileAccess.READ)
	if not file: return
	var count := file.get_32()
	if count > 256: return
	for i in count:
		var key := file.get_pascal_string()
		var size := file.get_32()
		if size <= 0 or size > file.get_length() - file.get_position():
			push_warning("Incomplete audio bank")
			data.clear()
			return
		data[key] = file.get_buffer(size)

func sound(key: String, looping := false) -> AudioStreamOggVorbis:
	var name: String = REPLACE.get(key,key)
	if not data.has(name): return null
	if not streams.has(name):
		var stream := AudioStreamOggVorbis.load_from_buffer(data[name])
		if not stream: return null
		stream.loop = looping
		streams[name] = stream
		data[name] = null
	return streams[name]
