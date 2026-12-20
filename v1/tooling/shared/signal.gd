# godot --headless --script v1/tooling/shared/signal.gd -- --bind=127.0.0.1 --port=9080
extends SceneTree

const Service = preload("res://v1/game/rtc_signaling.gd")

func _initialize() -> void:
	var address := "127.0.0.1"
	var port := 9080
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--bind="):
			address = arg.trim_prefix("--bind=")
		elif arg.begins_with("--port=") and arg.trim_prefix("--port=").is_valid_int():
			port = arg.trim_prefix("--port=").to_int()
		else:
			printerr("Usage: -- --bind=IP --port=PORT")
			quit(1)
			return
	var service := Service.new()
	if service.start(address, port, false) != OK:
		service.free()
		printerr("Cannot listen at requested signaling endpoint.")
		quit(1)
		return
	root.add_child(service)
	Engine.max_fps = 60
	print("RTC_SIGNAL_READY")
