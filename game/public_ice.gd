extends RefCounted

# Public static auth published at https://www.metered.ca/tools/openrelay/
const PUBLIC_SECRET := "openrelayprojectsecret"

static func servers(now: int = int(Time.get_unix_time_from_system())) -> Array:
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
