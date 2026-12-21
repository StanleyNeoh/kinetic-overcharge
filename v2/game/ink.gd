extends RefCounted

# Read the same source files as the V2 field kit. The export plugin includes
# only the selected runtime files under res://round-2/ in a standalone PCK.
const Catalog = preload("res://arena_catalog.gd")
const ROLES = ["Hacker","Operator","Rogue"]
const ITEMS = ["sniper","shotgun","launcher","minigun","katana","revolver",
	"grapple","beacon","coin","hammer","sentry"]
const ART = {
	"Pilots": {
		"The lineup":"characters/trio/ink.png",
		"Early Start":"storyboard/early-start-01.png",
		"Hacker":"characters/hacker/ink-02/pose.png",
		"Operator":"characters/operator/ink-02/pose.png",
		"Rogue":"characters/rogue/ink-02/pose.png",
		"Blue team":"characters/trio/ink-02-blue.png",
		"Red team":"characters/trio/ink-02-red.png"
	},
	"Equipment": {
		"Ready  /  Long range":"characters/trio/ink-hands-ready.png",
		"Ready  /  Close range":"characters/trio/ink-hands-ready-2.png",
		"On target  /  Long range":"characters/trio/ink-hands-aim.png",
		"On target  /  Close range":"characters/trio/ink-hands-aim-2.png",
		"Grapple":"characters/trio/ink-hands-grapple-ready.png",
		"Fan fire":"characters/trio/ink-hands-fan-shot.png",
		"Field tools":"equipment/utilities.png",
		"Power hammer":"equipment/power-hammer.png"
	}
}
static var models := {}

static func preview(id: int) -> Texture2D:
	var key: String = Catalog.FOLDERS[id]
	var path := "res://previews/"+key+".jpg"
	if ResourceLoader.exists(path): return load(path)
	return painting("maps/"+key+"/study-01.png")

static func collection(section: String) -> Dictionary:
	if section != "Arenas": return ART[section]
	var result := {}
	for i in Catalog.NAMES.size():
		result[Catalog.NAMES[i]] = "maps/"+Catalog.FOLDERS[i]+"/study-01.png"
	return result

static func rig_path(role: String, team: int) -> String:
	var key := role.to_lower()
	return "characters/%s/ink-02/%s%s.glb"%[key,key,["-blue","-red",""][team]]

static func source(path: String) -> String:
	if OS.has_feature("template") or FileAccess.file_exists("res://round-2/"+path): return "res://round-2/"+path
	# Windows builds use a staged game while the editor holds the WebRTC DLL.
	if OS.has_environment("KO_INK_ART"): return OS.get_environment("KO_INK_ART").path_join(path)
	return ProjectSettings.globalize_path("res://../concepts/round-2/"+path)

static func painting(path: String, mipmaps := false) -> Texture2D:
	var image := Image.load_from_file(source(path))
	if image == null or image.is_empty():
		push_error("Missing Round 2 image "+path)
		return null
	if mipmaps: image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

static func load_scene(path: String, lods := false) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	# Export runs inside the editor. Never extract embedded textures beside
	# the original artwork or create dependencies on local image files.
	state.handle_binary_image_mode = GLTFState.HANDLE_BINARY_IMAGE_MODE_EMBED_AS_UNCOMPRESSED
	var error := doc.append_from_file(source(path),state)
	if error != OK:
		push_error("Cannot read "+path+" ("+error_string(error)+")")
		return Node3D.new()
	if lods:
		for item in state.meshes:
			item.mesh.generate_lods(25.,60.,[])
	var root := doc.generate_scene(state)
	if lods: preload("res://addons/round_two/distant_pilot.gd").build(state,root)
	return root

static func scene_path(path: String) -> String:
	return "res://round-2/"+path.get_basename()+".scn"

static func pack_model(path: String, lods := false) -> PackedScene:
	var root := load_scene(path,lods)
	var packed := PackedScene.new()
	var error := packed.pack(root)
	root.free()
	if error != OK: push_error("Cannot pack "+path)
	return packed

static func source_model(path: String) -> PackedScene:
	if DisplayServer.get_name()=="headless" or OS.has_feature("template"): return pack_model(path)
	var pilot := path.begins_with("characters/")
	var inputs := [source(path),"res://ink.gd"]
	if pilot: inputs.append("res://addons/round_two/distant_pilot.gd")
	var cache := preload("res://ink_cache.gd").new(path.get_file().get_basename()+".scn",inputs)
	if cache.current():
		var cached := ResourceLoader.load(cache.path)
		if cached is PackedScene: return cached
	var packed := pack_model(path,pilot)
	if ResourceSaver.save(packed,cache.path)==OK: cache.mark_ready()
	return packed

# Share geometry and materials. Skeletons, animation players and prop pivots
# belong to individual instances, even for several bots on the same team.
static func model(path: String) -> Node3D:
	if not models.has(path):
		var scene := scene_path(path)
		models[path] = load(scene) if FileAccess.file_exists(scene) else source_model(path)
	return models[path].instantiate()

static func equipment(key: String) -> Node3D:
	return model("equipment/"+key+".glb")

static func weapon_key(weapon: String) -> String:
	return {"Rocket launcher":"launcher","Power hammer":"hammer"}.get(weapon,weapon.to_lower())
