@tool
extends EditorPlugin

class Artwork extends EditorExportPlugin:
	const Ink = preload("res://ink.gd")
	func _get_name() -> String: return "InkArtwork"

	func include(path: String):
		var bytes := FileAccess.get_file_as_bytes(Ink.source(path))
		if bytes.is_empty():
			push_error("Missing Round 2 asset "+path)
			return
		add_file("res://round-2/"+path,bytes,false)

	func _export_begin(_features, _debug, _path, _flags):
		for section in ["Pilots","Arenas","Equipment"]:
			for image in Ink.collection(section).values(): include(image)
		for role in Ink.ROLES:
			for team in 3: include(Ink.rig_path(role,team))
		for item in Ink.ITEMS: include("equipment/"+item+".glb")
		for file in DirAccess.get_files_at(Ink.source("maps/materials")):
			if file.ends_with(".jpg"): include("maps/materials/"+file)

var artwork := Artwork.new()

func _enter_tree():
	add_export_plugin(artwork)

func _exit_tree():
	remove_export_plugin(artwork)
