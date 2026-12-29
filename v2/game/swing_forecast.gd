extends RefCounted

const Pilot = preload("res://pilot.gd")
const DT = Pilot.DT
var points := PackedVector3Array()
var taut := PackedByteArray()
var impact := 0
var intercept := -1
var updated := -10
var hit := KinematicCollision3D.new()

# Reuse the pilot capsule and test-only sweeps. Keep simulated anchors private.
func refresh(body: Pilot) -> bool:
	var frame := Engine.get_physics_frames()
	if frame - updated < 3: return false
	updated = frame
	impact = 0
	intercept = -1
	points.clear()
	taut.clear()
	var state := {"position":body.position,"velocity":body.velocity,"anchor":body.anchor,
		"anchor_velocity":body.anchor_velocity,"anchor_mobility":body.anchor_mobility,
		"anchor_id":body.anchor_id,
		"motion_dt":body.motion_dt,"rope_length":body.rope_length,
		"reel_speed":0.}
	var transform := body.global_transform
	var attached := body.tethered
	var dt := body.motion_dt
	for i in 90:
		state.velocity = Pilot.air_step(state.velocity,body.air_wish,body.air_accel,body.air_limit,dt,body.gravity)
		if attached:
			var radial: Vector3 = state.anchor.direction_to(state.position)
			# Predict releasing Aim now, keeping the current rope length and momentum.
			Pilot.Utility.solve_line(state,false,Pilot.Utility.mobility(body,radial),radial)
			state.anchor += state.anchor_velocity*dt
		state.velocity = Pilot.limit_speed(state.velocity,dt)
		var travel: Vector3 = state.velocity*dt
		if i < body.evade_ticks: travel += body.evade_velocity*dt
		transform.origin = state.position
		if body.test_move(transform,travel,hit):
			travel = hit.get_travel()
			var normal := hit.get_normal()
			impact = 1 if normal.y > .65 else (3 if -state.velocity.dot(normal)>22. else 2)
		state.position += travel
		points.append(state.position)
		taut.append(int(attached and state.position.distance_to(state.anchor) >= state.rope_length-.01))
		if impact: break

	return true

# Lead visible pilots at their current speed. The ring signals reach, never auto-aim.
func consider(body: Pilot, target: Vector3, velocity: Vector3, reach: float):
	for i in (points.size() if intercept < 0 else intercept):
		var end := target + velocity*DT*(i+1)
		if points[i].distance_squared_to(end) > reach*reach: continue
		if body.ray(points[i],end): continue
		intercept = i
		break
