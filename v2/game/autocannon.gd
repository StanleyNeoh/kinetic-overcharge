extends RefCounted

const GUN := {"name":"Autocannon","reach":150,"power":24,"delay":15,"capacity":16,"reload":138}
const SPEED := 150.
const SPLASH := 4.5
const DAMAGE := 14.
const RADIUS := 5.
const HP := 250
const RECALL_DELAY := 10*60
const RECHARGE := 30*60
const REPAIR := 12.5 / 60.

static func repair(combat, p: Dictionary):
	# Only a destroyed dome gets a full rebuild when its cooldown ends.
	if p.barrier_cd == 1 and p.dome_hp == 0.: p.dome_hp = float(HP)
	elif not p.barrier_cd and p.dome_hp < HP and not combat._owned(p,"Barrier"):
		p.dome_hp = minf(HP,p.dome_hp + REPAIR)

static func fire(combat, p: Dictionary, eye: Vector3, aim: Vector3):
	combat._shot(p,eye,eye+aim,GUN.name,false,false)
	combat._launch(p,"Shell",eye,aim*SPEED,ceili(GUN.reach*60./SPEED))
	if p.has("range_stats"): p.range_stats.shots += 1

static func explode(combat, p: Dictionary, orb: Dictionary, hit: Dictionary, scale: float):
	var at: Vector3 = orb.position
	combat._burst(p,at,"Shell",orb.trail)
	var victim: Dictionary = hit.get("player",{})
	var counted := false
	for q in combat.live:
		if q == victim or q.body.hp <= 0 or (p.team == q.team and not combat.settings.friendly): continue
		var distance := at.distance_to(q.start)
		if distance >= SPLASH or combat.covered(p,at,q.start): continue
		var amount := roundf(DAMAGE*(1.-distance/SPLASH))
		if amount > 0:
			combat._damage(p,q,amount,false,q.shield>0,false,GUN.name)
			counted = counted or not q.shield
	if hit.has("beacon"): combat._damage_beacon(p,hit.beacon,GUN.power)
	if victim:
		combat._damage(p,victim,GUN.power*scale,false,victim.shield>0,false,GUN.name)
		counted = counted or not victim.shield
	if counted and p.has("range_stats"): p.range_stats.hits += 1

static func deploy(combat, p: Dictionary):
	if p.barrier_cd or p.slot != 1 or p.commands.get("slot",1) != 1 or p.body.tool_equipped: return
	var dome: Dictionary = combat._owned(p,"Barrier")
	if dome:
		p.dome_hp = float(dome.hp)
		combat.barriers.erase(dome)
		combat._burst(p,dome.position,"Pickup")
		return
	var normal := Vector3(p.look.x,0,p.look.z).normalized()
	if normal.is_zero_approx(): return
	var at: Vector3 = p.start+normal*2.5
	if p.body.ray(p.start,at): return
	var floor_hit: Dictionary = p.body.ray(at,at+Vector3.DOWN*4.)
	if not floor_hit or floor_hit.normal.y < .7: return
	var center: Vector3 = floor_hit.position
	if p.body.ray(p.start,center+Vector3.UP*.1): return
	combat.barriers.append({"kind":"Barrier","owner":p.id,"team":p.team,"position":center,"hp":maxi(1,floori(p.dome_hp))})
	p.barrier_cd = RECALL_DELAY
	combat._burst(p,center,"Barrier")

# Sweep the outer half-sphere. Only an entry can block fire. A blast that starts
# right on the skin still needs to stop there when it travels into the dome.
static func contact(start: Vector3, end: Vector3, dome: Dictionary, radius: float) -> Vector3:
	var offset: Vector3 = start-dome.position
	var travel := end-start
	var reach := RADIUS+radius
	if offset.length_squared() < RADIUS*RADIUS-.001 or offset.dot(travel) >= 0.: return Vector3.INF
	var length := travel.length()
	if length < .00001: return Vector3.INF
	var direction := travel/length
	var half_chord_sq := reach*reach-offset.cross(direction).length_squared()
	if half_chord_sq < 0.: return Vector3.INF
	var entry := maxf(0.,-offset.dot(direction)-sqrt(half_chord_sq))
	if entry > length+.0001: return Vector3.INF
	var point := start+direction*minf(entry,length)
	return point if point.y >= dome.position.y-radius-.0001 else Vector3.INF

# Blast falloff and melee measure the distance to the curved surface.
static func surface(origin: Vector3, dome: Dictionary) -> Vector3:
	var delta: Vector3 = origin-dome.position
	delta.y = maxf(0.,delta.y)
	return dome.position+(Vector3.UP if delta.is_zero_approx() else delta.normalized())*RADIUS

# Persistent domes can build up over a long match. Send only the center and HP.
# The sign of the fourth component identifies the team.
static func snapshot(domes: Array) -> PackedVector4Array:
	var packed := PackedVector4Array()
	for dome in domes:
		var at: Vector3 = dome.position
		packed.append(Vector4(at.x,at.y,at.z,dome.hp if dome.team == 0 else -dome.hp))
	return packed
