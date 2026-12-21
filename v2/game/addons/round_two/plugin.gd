@tool
extends EditorPlugin

class Artwork extends EditorExportPlugin:
	const Ink = preload("res://ink.gd")
	const Effects = preload("res://effects.gd")
	func _get_name() -> String: return "InkArtwork"

	func include(path: String):
		var bytes := FileAccess.get_file_as_bytes(Ink.source(path))
		if bytes.is_empty():
			push_error("Missing Round 2 asset "+path)
			return
		add_file("res://round-2/"+path,bytes,false)

	func include_model(path: String, lods := false):
		# The editor normally leaves ImporterMesh nodes for the import
		# pipeline. Export needs the same renderable nodes as runtime glTF.
		var converter := GLTFDocumentExtensionConvertImporterMesh.new()
		GLTFDocument.register_gltf_document_extension(converter)
		var packed := Ink.pack_model(path,lods)
		GLTFDocument.unregister_gltf_document_extension(converter)
		var scene := packed.instantiate()
		var meshes := scene.find_children("*","MeshInstance3D",true,false)
		scene.free()
		if meshes.is_empty():
			push_error("No renderable meshes in "+path)
			return
		var temp := "res://.godot/ink-model-%d.scn"%OS.get_process_id()
		if ResourceSaver.save(packed,temp,ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Cannot export Ink model "+path)
			return
		add_file(Ink.scene_path(path),FileAccess.get_file_as_bytes(temp),false)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))

	func _export_begin(_features, _debug, _path, _flags):
		add_file(Effects.BANK,var_to_bytes(Effects.generate_bank()),false)
		for id in Ink.Catalog.NAMES.size():
			add_file(Effects.AMBIENCE%id,Effects.soundscape(id,true).data,false)
		for section in ["Pilots","Arenas","Equipment"]:
			for image in Ink.collection(section).values(): include(image)
		for role in Ink.ROLES:
			for team in 3: include_model(Ink.rig_path(role,team),true)
		for item in Ink.ITEMS: include_model("equipment/"+item+".glb")
		for file in DirAccess.get_files_at(Ink.source("maps/materials")):
			if file.ends_with(".jpg"): include("maps/materials/"+file)

var artwork := Artwork.new()

func _enter_tree():
	add_export_plugin(artwork)

func _exit_tree():
	remove_export_plugin(artwork)
