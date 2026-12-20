extends RefCounted

# Public static auth published at https://www.metered.ca/tools/openrelay/
const PUBLIC_SECRET := "openrelayprojectsecret"
const RELAY_FILE := "user://turn.json"

# A private relay can be rotated without exporting another client. Never log the file.
static func relay_config(text: String) -> Array:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Array: return []
	var result := []
	for server in json.data:
		if not server is Dictionary: return []
		for field in ["username","credential"]:
			if not server.get(field) is String or server[field].is_empty(): return []
		var urls = server.get("urls")
		if urls is String: urls = [urls]
		if not urls is Array or urls.is_empty(): return []
		for url in urls:
			if not url is String or not RegEx.create_from_string("^turn:[a-zA-Z0-9.-]+:[0-9]{1,5}(\\?transport=udp)?$").search(url): return []
			var port := int(url.get_slice("?",0).get_slice(":",2))
			if port < 1 or port > 65535: return []
		result.append({"urls":urls,"username":server.username,"credential":server.credential})
	return result

static func defaults(now: int) -> Array:
	var expiry := str(now + 3600)
	var mac := Crypto.new().hmac_digest(
		HashingContext.HASH_SHA1, PUBLIC_SECRET.to_utf8_buffer(), expiry.to_utf8_buffer()
	)
	return [
		{"urls": ["stun:stun.cloudflare.com:3478"]},
		{
			"urls": [
				"turn:staticauth.openrelay.metered.ca:80",
				"turn:staticauth.openrelay.metered.ca:443",
			],
			"username": expiry,
			"credential": Marshalls.raw_to_base64(mac),
		},
	]

static func servers(now: int = int(Time.get_unix_time_from_system())) -> Array:
	var standard := defaults(now)
	if FileAccess.file_exists(RELAY_FILE):
		var relays := relay_config(FileAccess.get_file_as_string(RELAY_FILE))
		if not relays.is_empty(): return [standard[0]] + relays
		push_warning("Invalid private TURN configuration. Using public ICE defaults.")
	return standard
