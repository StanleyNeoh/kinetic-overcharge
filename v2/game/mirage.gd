extends RefCounted

# A second damageable body, without a second roster seat, score or objective.
# The pilot node bound to the network peer always represents the controlled body.
const Pilot = preload("res://pilot.gd")
const GUN := {"name":"Mirage","reach":25,"power":10,"delay":5,"capacity":30,"reload":90}
const LIFE := 900
const RECHARGE := 22*60
const SWITCH_DELAY := 30
const BODY_EFFECTS := ["look","reload","cooldown","smoke_blind","flash","flash_immunity","blind",
	"burn_owner","burn_until","shield","slow","freeze","spray"]
var actor: Dictionary
var image: Dictionary
var ticks := 0
var wait := 0
var side_b := false
var strafe := 1.
var last_seen := Vector3.ZERO
var seeing := false

static func discard(p: Dictionary):
	if not p.get("mirage"): return
	var body: Pilot = p.mirage.actor.body
	if is_instance_valid(body): body.queue_free()
	p.mirage.image.erase("decoy")
	p.mirage = null

func deploy(p: Dictionary, combat):
	var body := Pilot.new()
	body.name = "Mirage"
	body.top_level = true
	p.body.add_child(body,true)
	for key in ["arena_id","modifier_id","channels","lower_limit","tuning","online"]:
		body.set(key,p.body.get(key))
	actor = {"id":-p.id,"slot_id":p.slot_id,"role":"Hacker","team":p.team,"body":body,
		"alive":true,"look":p.look,"start":p.start,"image_of":p.id,"spawn_id":p.get("spawn_id",0)}
	combat.register(actor)
	actor.slot = 1
	actor.loadout = {"shotgun":"Mirage"}
	body.restore(p.body.snapshot())
	body.tool_id = actor.id
	body.tethered = false
	body.hook_flying = false
	actor.ammo = p.ammo.duplicate()
	for key in BODY_EFFECTS: actor[key] = p[key]
	image = {"team":p.team,"owner":p.id,"decoy":{"position":body.position}}
	strafe = 1. if p.slot_id%2 else -1.
	p.mirage_cd = RECHARGE

func swap(p: Dictionary, combat):
	if wait or actor.body.hp <= 0 or p.body.hp <= 0: return
	var pose: Array = p.body.snapshot()
	p.body.restore(actor.body.snapshot())
	actor.body.restore(pose)
	var rounds: int = p.ammo[1]
	p.ammo[1] = actor.ammo[1]
	actor.ammo[1] = rounds
	for key in BODY_EFFECTS:
		var previous = p[key]
		p[key] = actor[key]
		actor[key] = previous
	p.start = p.body.position
	actor.start = actor.body.position
	image.decoy.position = actor.start
	p.commands.erase("fire")
	p.shot_ticks = 0
	# Opponents track the body they hit or locked on to, even after a swap.
	for observer in combat.players.values():
		if absi(observer.target) == p.id: observer.target *= -1
		for lock in observer.locked:
			if not lock.coin and absi(lock.key) == p.id: lock.key *= -1
		var seen: Dictionary = observer.focus
		var former = seen.get(p.id)
		if seen.has(actor.id): seen[p.id] = seen[actor.id]
		else: seen.erase(p.id)
		if former: seen[actor.id] = former
		else: seen.erase(actor.id)
	for orb in combat.orbs:
		if orb.kind == "Missile" and absi(orb.target) == p.id: orb.target *= -1
	p.switch_seq += 1
	p.switch_view = Vector2(atan2(-p.look.x,-p.look.z),asin(clampf(p.look.y,-1.,1.)))
	side_b = not side_b
	wait = SWITCH_DELAY
	seeing = false
	strafe *= -1.

func prepare(p: Dictionary, combat):
	ticks += 1
	wait = maxi(0,wait-1)
	actor.start = actor.body.position
	actor.body.equip_mobility("Wings" if p.body.wings_enabled else "Grapple",false)
	# Deployment copied this tick's already-reduced player timers.
	if ticks > 1:
		for key in combat.TIMERS:
			if actor[key] > 0: actor[key] -= 1
	if actor.reload == 1: actor.ammo[1] = GUN.capacity
	actor.blind = maxi(actor.smoke_blind,actor.flash)
	if "body_switch" in p.commands: swap(p,combat)

func perceive(combat, eye: Vector3):
	seeing = false
	var nearest := 50.
	if actor.blind: return
	for q in combat.live:
		if q.team == actor.team or q.body.hp <= 0: continue
		var delta: Vector3 = q.start-eye
		var distance := delta.length()
		if distance >= nearest or actor.look.dot(delta) < .25*distance: continue
		if actor.body.ray(eye,q.start) or combat._smoke(actor,eye,q.start): continue
		nearest = distance
		last_seen = q.start
		seeing = true

func move(combat):
	var body: Pilot = actor.body
	if body.hp <= 0: return
	var eye := body.position+body.eye_offset
	if ticks%8 == 1 or not seeing and ticks%8 == 4: perceive(combat,eye)
	if seeing and not actor.blind:
		var aim := eye.direction_to(last_seen)
		if not aim.is_zero_approx(): actor.look = actor.look.slerp(aim,.22).normalized()
	var heading := atan2(-actor.look.x,-actor.look.z)
	var flags := 0
	if ticks%90 == 0: strafe *= -1.
	if not seeing:
		actor.look = actor.look.rotated(Vector3.UP,strafe*.012)
		flags |= Pilot.SPRINT
	var motion := Vector2(strafe if seeing else .18*strafe,-.45 if seeing else -1.).normalized()
	if body.ground:
		var ahead := Vector3(motion.x,0,motion.y).rotated(Vector3.UP,heading)
		if body.ray(body.position,body.position+ahead*1.7):
			strafe *= -1.
			flags |= Pilot.JUMP
		elif ticks%127 == 0: flags |= Pilot.JUMP
	elif body.velocity.y < -5. and body.wings_enabled: flags |= Pilot.WING
	body.step([heading,asin(clampf(actor.look.y,-1.,1.)),motion,flags])
	image.decoy.position = body.position

func public_state() -> Dictionary:
	var body: Pilot = actor.body
	return {"slot_id":actor.slot_id,"slow":0.,"casting":"","role":"Hacker","team":actor.team,"position":body.position,"velocity":body.velocity,
		"axis":body.axis,"yaw":atan2(-actor.look.x,-actor.look.z),"deployed":body.deployed,
		"ground":body.ground,"crouched":body.crouched,"mobility":"Wings" if body.wings_enabled else "Grapple","prop":"mirage","pulse_seq":0,
		"redirect_seq":0,"freeze":0,"armor":0,"shield":actor.shield/60.,"recovery":0}

func hud() -> Dictionary:
	return {"hp":ceili(actor.body.hp),"ammo":actor.ammo[1],"b":side_b,
		"remaining":(LIFE-ticks)/60.,"wait":wait/60.}
