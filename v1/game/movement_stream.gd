extends RefCounted

const Pilot = preload("res://pilot.gd")
const HOLD_TICKS := 6
const HISTORY := 4
const WINDOW := 12
var tick := 0
var queued := {}
var held := [0.0, 0.0, Vector2.ZERO, 0]
var missing := 0
var delay := 3
var last_release := -1
var last_auto_tick := -1

func receive(last: int, batch: Array):
	if batch.is_empty() or batch.size() > HISTORY or last <= tick: return
	# Silence can coincide with a host hitch. Allow up to two extra seconds
	# of drift while the queue is empty, without simulating any extra steps.
	var drift := mini(missing, 120) if queued.is_empty() else 0
	if last > tick + WINDOW + missing + drift: return
	for cmd in batch:
		if not cmd is Array or cmd.size()!=4 or not cmd[0] is float or not cmd[1] is float or not cmd[2] is Vector2 or not cmd[3] is int: return
		if not is_finite(cmd[0]) or not is_finite(cmd[1]) or not cmd[2].is_finite(): return
		if absf(cmd[0])>3.15 or absf(cmd[1])>1.57 or cmd[2].length()>1.001 or cmd[3]<0 or cmd[3]>Pilot.INPUT_MASK: return
	if queued.is_empty() and last > tick + WINDOW:
		tick = last - batch.size()
	for i in batch.size():
		var at := last - batch.size() + i + 1
		if at > tick and not queued.has(at):
			queued[at] = batch[i]
			if not batch[i][3] & Pilot.AUTO_FIRE:
				last_release = maxi(last_release,at)

# Combat resolves before advance(). Honor a queued release on this tick,
# and require a fresh command to sustain fire during a network gap.
func combat_flags() -> int:
	if delay == 0 and queued.has(tick+1):
		var flags: int = queued[tick+1][3]
		# Do not replay a tap after the reliable press already fired.
		if tick+1 <= last_release: flags &= ~Pilot.AUTO_FIRE
		return flags
	return held[3] & ~Pilot.AUTO_FIRE

func advance(body: Pilot):
	if delay > 0:
		if not queued.is_empty():
			missing = 0
			delay -= 1
		else:
			missing += 1
		body.step(held)
		return
	# Keep simulating during silence but let a slower guest catch up.
	if missing <= HOLD_TICKS or not queued.is_empty():
		tick += 1
	if queued.has(tick):
		var cmd: Array = queued[tick]
		queued.erase(tick)
		missing = 0
		held = [cmd[0], cmd[1], cmd[2], cmd[3] & Pilot.HELD_MASK]
		body.step(cmd)
	else:
		missing += 1
		if missing > HOLD_TICKS:
			held = [held[0], held[1], Vector2.ZERO, 0]
		body.step(held)

# Guest prediction and snapshot replay use the same tick numbers.
var pending := {}
var corrections := 0

func predict(body: Pilot, cmd: Array) -> Array:
	tick += 1
	pending[tick] = cmd
	pending.erase(tick - 120)
	body.step(cmd)
	return pending.values().slice(-HISTORY)

func reconcile(body: Pilot, ack: int, values: Array):
	var previous := body.position
	body.restore(values)
	for key in pending.keys():
		if key <= ack: pending.erase(key)
		else: body.step(pending[key])
	if previous.distance_to(body.position) > 0.01:
		corrections += 1
