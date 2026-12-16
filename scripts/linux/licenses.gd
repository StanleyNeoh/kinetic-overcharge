extends SceneTree

func _initialize() -> void:
	var output := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	if not output:
		quit(1)
		return
	output.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		output.store_line(component.name)
		for part in component.parts:
			output.store_line(part.license)
			for line in part.copyright:
				output.store_line(line)
	var licenses := Engine.get_license_info()
	for title in licenses:
		output.store_line(title)
		output.store_line(licenses[title])
	output.close()
	quit()
