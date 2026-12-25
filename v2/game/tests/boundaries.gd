extends SceneTree

const Catalog = preload("res://arena_catalog.gd")
const Arena = preload("res://arena.gd")
const Site = preload("res://district/site.gd")
const Pilot = preload("res://pilot.gd")
const Teams = preload("res://team_match.gd")
var pilot := Pilot.new()
var checks := 0
var failures := 0
var decks := {}

func _initialize():
	run.call_deferred()

func check(ok: bool, note: String):
	checks += 1
	if ok: return
	failures += 1
	printerr("FAIL ",Catalog.NAMES[pilot.arena_id]," ",note)

func charge(start: Vector3, direction: Vector3):
	pilot.spawn = start
	pilot.reset()
	var hp := pilot.hp
	pilot.velocity = direction.normalized()*Pilot.MAX_SPEED
	for tick in 3:
		pilot.resolve_motion(0)
	check(not pilot.out_of_bounds(pilot.position),"escaped from %s to %s" % [start,pilot.position])
	check(pilot.velocity.length()<.1,"kept moving through limit at "+str(start))
	check(pilot.hp==hp,"impact damage at "+str(start))

# Catch large coincident floor finishes such as the snow over the rock
# ridges. For round caps use only the central square inside the rim.
func inspect_deck(kind: String, at: Vector3, size: Vector3, paint: String, solid: bool, basis: Basis):
	if not solid or kind not in ["box","cyl"] or absf(basis.y.y)<.999999: return
	if kind=="box" and maxf(absf(basis.x.x),absf(basis.x.z))<.999999: return
	var span := Vector2(size.x,size.z)
	if kind=="cyl": span *= .65
	elif absf(basis.x.z)>.99: span = Vector2(size.z,size.x)
	if span.x*span.y<16.: return
	var top := roundi((at.y+size.y*.5)*1000)
	var rect := Rect2(Vector2(at.x,at.z)-span*.5,span)
	var level: Array = decks.get_or_add(top,[])
	for other in level:
		if other.paint==paint: continue
		check(rect.intersection(other.rect).get_area()<16.,"overlapping deck finishes at %s and %s" % [at,other.at])
	level.append({"paint":paint,"rect":rect,"at":at})

func practice():
	pilot.arena_id = 0
	pilot.lower_limit = -1.
	for school in [true,false]:
		var arena := Arena.new()
		arena.training_range = school
		arena.training_world = not school
		root.add_child(arena)
		await physics_frame
		var centre := Vector3(0,500,-40 if school else 0)
		for axis: Vector3 in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			var extent := (120 if axis.x else 160) if school else Arena.LIMIT
			charge(centre+axis*(extent-3),axis)
			check((pilot.position-centre).dot(axis)<extent,"practice perimeter "+str(axis))
			# Check the actual floor, including both narrow spans alongside
			# the underpass, without relying on the invisible bottom barrier.
			var point := Vector3(0,0,centre.z)+axis*(extent-5)
			var hit := pilot.ray(point+Vector3.UP*.5,point-Vector3.UP)
			check(not hit.is_empty(),"missing practice floor at "+str(point))
		for x in [-1,1]:
			for z in [-1,1]:
				var corner := Vector3(115*x,0,155*z-40) if school else Vector3(795*x,0,795*z)
				charge(corner+Vector3.UP*4,Vector3.DOWN)
				check(pilot.ground and absf(pilot.position.y-.9)<.03,"practice corner "+str(corner))
		arena.free()

func terrain(edge: float, bottom: float):
	# Probe the world itself (mask 1), independent of the pilot barriers.
	# Sample the interior as well as the full perimeter and former slab edges.
	for x in range(-16,17):
		for z in range(-16,17):
			var p := Vector3(x,0,z)*(edge/16.)
			var hit := pilot.ray(p+Vector3.UP*Catalog.CEILING,p+Vector3.UP*(bottom-1.))
			check(not hit.is_empty(),"hole at "+str(p))

func respawns() -> bool:
	var teams := Teams.new()
	var rival := Pilot.new()
	root.add_child(rival)
	rival.arena_id = pilot.arena_id
	rival.lower_limit = pilot.lower_limit
	teams.action(1,"sandbox",{})
	teams.join(1,pilot,"")
	teams.join(2,rival,"")
	for id in [1,2]:
		var p: Dictionary = teams.players[id]
		var body: Pilot = p.body
		# An opponent above the deck can see both sides of the spawn wall.
		teams.players[3-id].body.position = Teams.BASES[p.team]+Vector3.UP*25.
		body.position = Vector3.UP
		body.crouched = id==2
		teams._death(p)
		teams._spawn(p)
		var at := body.position
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = body.collider.shape
		query.collision_mask = body.collision_mask
		query.transform.origin = at
		check(not body.out_of_bounds(at) and body.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty(),
			"blocked or out-of-bounds respawn at "+str(at))
		for tick in 10: body.step([0.,0.,Vector2.ZERO,0])
		check(body.ground and body.position.distance_to(at)<.1,"unstable respawn at "+str(at))
		if pilot.arena_id==Catalog.OVERCHARGE:
			check(at.y<Teams.DECK_Y,"use free ground cover when the deck is exposed")
	teams.clear()
	rival.free()
	return true

func run():
	root.add_child(pilot)
	for id in Catalog.NAMES.size():
		var site: Site = load("res://district/worlds/"+Catalog.FOLDERS[id]+".gd").new()
		root.add_child(site)
		pilot.arena_id = id
		decks.clear()
		site.survey = inspect_deck
		site.assemble(false)
		pilot.lower_limit = site.floor_limit
		await physics_frame
		check(respawns(),"team respawns completed")
		var limit: float = Catalog.LIMITS[id]
		var edge := limit-3.
		var high := Vector3.UP*(Catalog.CEILING-3.)
		if id!=Catalog.ORBIT: terrain(edge,site.floor_limit)
		charge(high,Vector3.UP)
		for x in [-1,0,1]:
			for z in [-1,0,1]:
				if x==0 and z==0: continue
				var dir := Vector3(x,0,z)
				var side := dir*edge+Vector3.UP*600
				charge(side,dir)
				charge(dir*edge+high,dir+Vector3.UP)
				check(pilot.ray(side,side+dir*10).is_empty(),"grapple attached to flight limit")
				# Dive at the perimeter, including all four corners. Orbit's
				# lower limit leaves open space below the Nadir course.
				var hit := pilot.ray(side,dir*edge+Vector3.UP*(site.floor_limit-1.))
				if id==Catalog.ORBIT:
					charge(dir*edge+Vector3.UP*(site.floor_limit+4.),Vector3.DOWN)
				else:
					check(not hit.is_empty(),"missing terrain below "+str(side))
					if hit and hit.normal.y>.999:
						charge(hit.position+Vector3.UP*4,Vector3.DOWN)
						check(pilot.ground and absf(pilot.position.y-hit.position.y-.9)<.03,"landed below "+str(hit.position))
		site.free()
	await practice()
	pilot.free()
	print("BOUNDARIES COMPLETE ",checks," checks, ",failures," failures")
	quit(int(failures>0))
