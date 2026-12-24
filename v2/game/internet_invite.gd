extends RefCounted

# Clipboard text contains IP addresses and short-lived ICE credentials.
# Only share privately. The checksum detects truncation, not impersonation.
const LIMIT := 24000
const MAX_ICE := 32
const PREFIX := "KO-V2-"

static func encode(packet: Dictionary) -> String:
	var body := Marshalls.raw_to_base64(JSON.stringify(packet).to_utf8_buffer())
	var text: String = PREFIX + packet.type + "." + body + "." + body.sha256_text().left(16)
	return text if text.length() <= LIMIT else ""

static func decode(text: String, kind: String) -> Dictionary:
	if text.length() > LIMIT: return {}
	var parts := text.strip_edges().split(".",true,2)
	if parts.size() != 3 or parts[0] != PREFIX + kind: return {}
	var body := parts[1]
	if parts[2] != body.sha256_text().left(16): return {}
	if body.length()%4 or not RegEx.create_from_string("^[a-zA-Z0-9+/]+=*$").search(body): return {}
	var raw := Marshalls.base64_to_raw(body)
	var source := raw.get_string_from_utf8()
	var parsed := JSON.new()
	if parsed.parse(source) != OK: return {}
	var packet = parsed.data
	if not packet is Dictionary or packet.get("type") != kind: return {}
	if not packet.get("code") is String or not RegEx.create_from_string("^[A-Z0-9]{8}\\z").search(packet.code): return {}
	if not packet.get("id") is float or packet.id < 2 or packet.id > 2147483647 or packet.id != floor(packet.id): return {}
	if not packet.get("sdp") is String or not packet.sdp.begins_with("v=0") or not packet.sdp.contains("m=application "): return {}
	if not packet.get("ice") is Array or packet.ice.is_empty() or packet.ice.size() > MAX_ICE: return {}
	for item in packet.ice:
		if not item is Array or item.size() != 3: return {}
		if not item[0] is String or item[0].length() > 64: return {}
		if not item[1] is float or item[1] != 0: return {}
		if not item[2] is String or item[2].length() > 1024 or not item[2].contains("candidate:"): return {}
	return packet
