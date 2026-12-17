extends SceneTree

const Ice := preload("res://public_ice.gd")

func _initialize() -> void:
	assert(Ice.relay_config('[{"urls":"turn:localhost:3478","username":"demo","credential":"test"}]').size()==1)
	assert(Ice.relay_config('[{"urls":"turn:localhost:0","username":"demo","credential":"test"}]').is_empty())
	assert(Ice.relay_config('[{"urls":"turn:localhost:3478"}]').is_empty())
	assert(Ice.relay_config('bad input').is_empty())
	var servers := Ice.defaults(1800000000)
	# Known TURN REST vector generated independently with .NET HMACSHA1.
	if servers.size() != 2 or servers[0].urls != ["stun:stun.cloudflare.com:3478"] \
			or servers[1].username != "1800003600" or servers[1].credential != "z/Bi8jOy9koKjoJFa0olBRjSSW8=" \
			or servers[1].urls != ["turn:staticauth.openrelay.metered.ca:80", "turn:staticauth.openrelay.metered.ca:443"]:
		push_error("Expected direct STUN and authenticated Open Relay for one hour")
		quit(1)
		return
	print("PASS public ICE")
	quit()
