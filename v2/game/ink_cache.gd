extends RefCounted

# Editor play has no export pack. Use the project's disposable import cache,
# never the art directory or player profile. Hash the actual inputs so switching
# branches or replacing a GLB while keeping its timestamp invalidates the entry.
var path: String
var signature: String

func _init(file: String, inputs: Array):
	path = "res://.godot/ink-"+file
	signature = Engine.get_version_info().string
	for input in inputs:
		signature += FileAccess.get_sha256(input)

func current() -> bool:
	return FileAccess.file_exists(path) and FileAccess.file_exists(path+".stamp") \
		and FileAccess.get_file_as_string(path+".stamp")==signature

func mark_ready():
	var file := FileAccess.open(path+".stamp",FileAccess.WRITE)
	if file: file.store_string(signature)

func store(bytes: PackedByteArray):
	var file := FileAccess.open(path,FileAccess.WRITE)
	if not file: return
	file.store_buffer(bytes)
	if file.get_error()==OK:
		file.close()
		mark_ready()
