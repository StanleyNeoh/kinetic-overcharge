extends RefCounted

# One attempt spans signaling, transport and game registration. Only pass
# local labels, counts and engine errors here. Never dump packets or URLs.
static var sequence := 0
var attempt := 0
var started := 0
var role := ""
var transport := ""
var stage := ""

func begin(hosting: bool, kind: String, details := ""):
	sequence += 1
	attempt = sequence
	started = Time.get_ticks_msec()
	role = "host" if hosting else "guest"
	transport = kind
	stage = "setup"
	event("start","version=%s %s" % [ProjectSettings.get_setting("application/config/version"),details])

func event(name: String, details := ""):
	if not attempt: return
	print("NET %sZ attempt=%d role=%s transport=%s elapsed_ms=%d stage=%s event=%s%s" % [
		Time.get_datetime_string_from_system(true),attempt,role,transport,
		Time.get_ticks_msec()-started,stage,name," "+details.strip_edges() if details else ""])

func finish(reason: String, details := ""):
	if reason:
		event("failed",'reason="%s" %s' % [reason,details])
	else:
		event("closed",details)
	attempt = 0

func error(operation: String, result: Error, id := 0) -> bool:
	if result == OK: return false
	var peer := " peer=%d" % id if id else ""
	event("error",'operation=%s%s code=%d error="%s"' % [operation,peer,result,error_string(result)])
	return true

func websocket(socket: WebSocketPeer) -> String:
	var state := socket.get_ready_state()
	var summary: String = "websocket=" + ["connecting","open","closing","closed"][state]
	if state == WebSocketPeer.STATE_CLOSED:
		summary += " close_code=%d" % socket.get_close_code()
	return summary
