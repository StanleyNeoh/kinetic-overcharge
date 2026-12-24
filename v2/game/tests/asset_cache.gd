extends SceneTree

const Cache = preload("res://asset_cache.gd")

func _initialize():
	var file := "cache-test-%d.bin"%OS.get_process_id()
	var input := "user://"+file
	var contents := FileAccess.open(input,FileAccess.WRITE)
	contents.store_string("v1")
	contents.close()
	var first := Cache.new(file,[input])
	first.store(PackedByteArray([1,2,3]))
	var same := Cache.new(file,[input])
	var hit := same.current() and FileAccess.get_file_as_bytes(same.path)==PackedByteArray([1,2,3])
	contents = FileAccess.open(input,FileAccess.WRITE)
	contents.store_string("v2")
	contents.close()
	var changed := Cache.new(file,[input])
	var miss := not changed.current()
	for path in [input,first.path,first.path+".stamp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not hit or not miss:
		push_error("Expected an unchanged hit and a miss for a same-length edit.")
		quit(1)
		return
	print("ASSET CACHE COMPLETE")
	quit()
