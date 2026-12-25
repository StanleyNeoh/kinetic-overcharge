@tool
extends EditorPlugin

class Artwork extends EditorExportPlugin:
	const Assets = preload("res://assets.gd")
	const Effects = preload("res://effects.gd")
	const Batches = preload("res://district/batches.gd")
	func _get_name() -> String: return "V2Artwork"

	func include(path: String):
		var bytes := FileAccess.get_file_as_bytes(Assets.source(path))
		if bytes.is_empty():
			push_error("Missing V2 asset "+path)
			return
		add_file("res://assets/"+path,bytes,false)

	func include_model(path: String, lods := false):
		# The editor normally leaves ImporterMesh nodes for the import
		# pipeline. Export needs the same renderable nodes as runtime glTF.
		var converter := GLTFDocumentExtensionConvertImporterMesh.new()
		GLTFDocument.register_gltf_document_extension(converter)
		var packed := Assets.pack_model(path,lods)
		GLTFDocument.unregister_gltf_document_extension(converter)
		var scene := packed.instantiate()
		var meshes := scene.find_children("*","MeshInstance3D",true,false)
		scene.free()
		if meshes.is_empty():
			push_error("No renderable meshes in "+path)
			return
		var temp := "res://.godot/v2-model-%d.scn"%OS.get_process_id()
		if ResourceSaver.save(packed,temp,ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Cannot export model "+path)
			return
		add_file(Assets.scene_path(path),FileAccess.get_file_as_bytes(temp),false)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))

	func include_district(slug: String):
		var site = load("res://district/worlds/"+slug+".gd").new()
		var batches: Batches = site.assemble()
		site.free()
		var temp := "res://.godot/v2-district-%d.res"%OS.get_process_id()
		if not batches or batches.groups.is_empty() or ResourceSaver.save(batches,temp,ResourceSaver.FLAG_COMPRESS)!=OK:
			push_error("Cannot export district "+slug)
			return
		add_file(Batches.PATH%slug,FileAccess.get_file_as_bytes(temp),false)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))

	func _export_begin(features, _debug, path, _flags):
		if "web" in features:
			# The browser needs this script beside the HTML, outside the game pack.
			var source := ProjectSettings.globalize_path("res://addons/v2_assets/web_input.js")
			if DirAccess.copy_absolute(source,path.get_base_dir().path_join("web_input.js")) != OK:
				push_error("Cannot export Web input helpers")
		add_file(Effects.BANK,var_to_bytes(Effects.generate_bank()),false)
		include(Effects.Library.SCORE)
		if FileAccess.file_exists(Assets.source(Effects.Library.RECORDINGS)):
			include(Effects.Library.RECORDINGS)
		for id in Assets.Catalog.NAMES.size():
			add_file(Effects.AMBIENCE%id,Effects.soundscape(id,true).data,false)
			include_district(Assets.Catalog.FOLDERS[id])
		for section in ["Pilots","Arenas","Equipment"]:
			for image in Assets.collection(section).values(): include(image)
		for role in Assets.ROLES:
			for team in 3: include_model(Assets.rig_path(role,team),true)
		for item in Assets.ITEMS: include_model("equipment/"+item+".glb")
		for file in DirAccess.get_files_at(Assets.source("maps/materials")):
			if file.ends_with(".jpg"): include("maps/materials/"+file)

var artwork := Artwork.new()

func _enter_tree():
	add_export_plugin(artwork)

func _exit_tree():
	remove_export_plugin(artwork)
