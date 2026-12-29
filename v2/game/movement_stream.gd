extends RefCounted

const Pilot = preload("res://pilot.gd")
const HOLD_TICKS := 6
const HISTORY := 4
const WINDOW := 12
const MAX_PENDING := 120
var tick := 0
var origin_tick := 0
var origin_ms := Time.get_ticks_msec()
var queued := {}
var held := [0.0, 0.0, Vector2.ZERO, 0]
var missing := 0
var newest := 0
var started := false
var next_tick := 0
var next_command := []
var last_release := -1
var last_auto_tick := -1
var fire_samples := 0

func _init(first_tick := 0):
	tick = first_tick
	origin_tick = first_tick
	newest = first_tick

func receive(last: int, batch: Array):
	if batch.is_empty() or batch.size() > HISTORY or last <= maxi(tick,newest): return
	# Physics can lose ticks while the host loads a map or stalls. A window
	# based only on simulation steps can then reject every subsequent packet.
	# Bound resync by elapsed host time, never by a guest-provided clock.
	if last > tick + WINDOW + missing:
		var elapsed := Time.get_ticks_msec() - origin_ms
		if last > origin_tick + floori(elapsed / (1000.*Pilot.DT)) + WINDOW: return
	for cmd in batch:
		if not cmd is Array or cmd.size()!=4 or not cmd[0] is float or not cmd[1] is float or not cmd[2] is Vector2 or not cmd[3] is int: return
		if not is_finite(cmd[0]) or not is_finite(cmd[1]) or not cmd[2].is_finite(): return
		if absf(cmd[0])>3.15 or absf(cmd[1])>1.57 or cmd[2].length()>1.001 or cmd[3]<0 or cmd[3]>Pilot.INPUT_MASK: return
	# Retain only a bounded tail even if a whole backlog arrives in one poll.
	if last > tick + WINDOW:
		for at in queued.keys():
			if at <= last-WINDOW: queued.erase(at)
	for i in batch.size():
		var at := last - batch.size() + i + 1
		if at > maxi(newest,tick):
			queued[at] = batch[i]
			if not batch[i][3] & Pilot.AUTO_FIRE or batch[i][3] & Pilot.UTILITY:
				last_release = maxi(last_release,at)
	newest = last

# Prefer the latest movement when several samples arrive together. Deliver
# one-shot presses in order without granting extra physics steps.
func prepare():
	if queued.is_empty() or next_command: return
	var edge := false
	fire_samples = 0
	for at in queued.keys():
		var cmd: Array = queued[at]
		if cmd[3] & ~Pilot.HELD_MASK:
			if edge: break
			edge = true
			next_command = cmd
		elif not edge:
			next_command = cmd
		# Movement collapses a batch to one step. Keep only the trailing
		# held trigger samples, bounded even after a long host stall.
		if at > last_release: fire_samples = mini(HISTORY,fire_samples+1)
		next_tick = at
		queued.erase(at)

# Combat and motion must see the same selection and release boundary.
func combat_flags(allow_buffered_fire := false) -> int:
	prepare()
	if next_command:
		var flags: int = next_command[3]
		# Do not replay a tap after the reliable press already fired.
		if next_tick <= last_release: flags &= ~Pilot.AUTO_FIRE
		return flags
	# The first sample was spent on arrival. Spend at most one per host tick.
	if allow_buffered_fire and missing+1 < fire_samples: return held[3]
	return held[3] & ~Pilot.AUTO_FIRE

func holding_fire() -> bool:
	return not next_command and missing < HOLD_TICKS and tick > last_release and held[3] & Pilot.AUTO_FIRE

# Guest time represented by the host's current pose, including held steps.
func motion_tick() -> int:
	return tick + missing

func advance(body: Pilot):
	prepare()
	if next_command:
		var cmd := next_command
		next_command = []
		tick = next_tick
		started = true
		missing = 0
		held = [cmd[0], cmd[1], cmd[2], cmd[3] & Pilot.HELD_MASK]
		body.step(cmd)
	else:
		# Gravity continues, but silence cannot acknowledge a future press.
		missing += 1
		if missing == HOLD_TICKS+1:
			held = [held[0], held[1], Vector2.ZERO, 0]
		body.step(held)

func snapshot(body: Pilot) -> Array:
	var state := body.snapshot()
	# Only append the number of extrapolated steps during an input gap.
	if started and missing: state.append(missing)
	return state

# Guest prediction and snapshot replay use the same tick numbers.
var pending := {}
var corrections := 0
var last_ack := -1
var received_ack := -1
var received_state := []
var view_offset := Vector3.ZERO
var last_applied := -1

# A poll can deliver several full snapshots together. Only the newest
# one needs collision sweeps for every unacknowledged input.
func receive_snapshot(ack: int, values: Array):
	if ack < received_ack: return
	received_ack = ack
	received_state = values

func apply_snapshot(body: Pilot):
	if received_state.is_empty(): return
	reconcile(body,received_ack,received_state)
	received_state = []

func predict(body: Pilot, cmd: Array) -> Array:
	tick += 1
	pending[tick] = cmd
	pending.erase(tick - MAX_PENDING)
	body.step(cmd)
	if body.step_event or body.disabled or body.controlling_rocket():
		view_offset = Vector3.ZERO
	elif view_offset != Vector3.ZERO:
		# Ease only the camera over subsequent simulation ticks. Aim,
		# input, collision and the next prediction use the corrected pose.
		view_offset = view_offset.move_toward(Vector3.ZERO,minf(.18,view_offset.length()*.24+.002))
		if view_offset != Vector3.ZERO:
			var eye := body.position+body.eye_offset
			if body.ray(eye,eye+view_offset): view_offset = Vector3.ZERO
	var batch := []
	for at in range(maxi(tick-HISTORY+1,last_ack+1),tick+1):
		if pending.has(at): batch.append(pending[at])
	return batch

func reconcile(body: Pilot, ack: int, values: Array):
	if ack < last_ack: return
	last_ack = ack
	for key in pending.keys():
		if key > ack: break
		pending.erase(key)
	var extrapolated: int = values.back() if values.size() > Pilot.SERVER_STATE.size() else 0
	var same_life := body.same_life(values)
	# The host is temporarily simulating the previous controls. Don't undo a
	# locally predicted press and then redo it when its packet arrives.
	# With a 30 Hz sender every snapshot may land on a held step. Keep
	# the wait bounded even then, and never postpone a death or respawn.
	if extrapolated > 0 and extrapolated <= HOLD_TICKS and same_life and tick-last_applied <= HOLD_TICKS:
		return
	last_applied = tick
	var previous := body.position
	body.restore(values)
	for key in pending:
		if key > ack+extrapolated: body.step(pending[key])
	var delta := previous-body.position
	if delta.length_squared() > .0001: corrections += 1
	var offset := view_offset+delta
	if not same_life or body.disabled or body.controlling_rocket() or offset.length_squared() >= 16.:
		view_offset = Vector3.ZERO
	elif delta.length_squared() > .000001:
		var eye := body.position+body.eye_offset
		view_offset = Vector3.ZERO if body.ray(eye,eye+offset) else offset
