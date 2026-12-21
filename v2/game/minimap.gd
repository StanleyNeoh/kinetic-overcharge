extends Control

const ALLY := Color("51f5ff")
const FOE := Color("ff795d")
const SELF := Color("ccff47")
const INK := Color("141322")
const RANGE := 200.
var game
var origin: Vector3
var heading: float
var ratio: float
var grid := Node2D.new()
var buildings := MeshInstance2D.new()
var heights := ShaderMaterial.new()
var mapped_arena: Node3D
var mapped_count := -1

func _init():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	grid.show_behind_parent = true
	grid.draw.connect(draw_grid)
	resized.connect(grid.queue_redraw)
	add_child(grid)
	buildings.show_behind_parent = true
	heights.shader = preload("res://footprints.gdshader")
	buildings.material = heights
	add_child(buildings)

func draw_grid():
	grid.draw_rect(Rect2(Vector2.ZERO,size),Color("0a1425ee"))
	for i in range(1,8):
		var a := size.x*i/8.
		grid.draw_line(Vector2(a,0),Vector2(a,size.y),Color("233249"))
		grid.draw_line(Vector2(0,a),Vector2(size.x,a),Color("233249"))

# Geometry is static except when spawn cover is added or removed. Keep the
# original draw order for overlapping floors and store their Y bounds in UV.
func map_buildings(boxes: Array[AABB]):
	mapped_arena = game.arena
	mapped_count = boxes.size()
	if boxes.is_empty():
		buildings.mesh = null
		return
	var points := PackedVector2Array()
	var levels := PackedVector2Array()
	var indices := PackedInt32Array()
	for box in boxes:
		var i := points.size()
		var a := box.position
		var b := box.end
		points.append(Vector2(a.x,a.z))
		points.append(Vector2(b.x,a.z))
		points.append(Vector2(b.x,b.z))
		points.append(Vector2(a.x,b.z))
		for j in 4: levels.append(Vector2(a.y,b.y))
		indices.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = levels
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	buildings.mesh = mesh

func project(point: Vector3) -> Vector2:
	var offset := point-origin
	return size*.5+Vector2(offset.x,offset.z).rotated(heading)*ratio

func pin(point: Vector3) -> Vector2:
	var delta := project(point)-size*.5
	var edge := maxf(absf(delta.x),absf(delta.y))
	return size*.5+delta/maxf(1.,edge/(size.x*.5-9))

func arrow(at: Vector2, angle: float, tint: Color, radius: float):
	var face := Vector2.UP.rotated(angle)*radius
	var side := face.orthogonal()*.72
	var points := PackedVector2Array([at+face,at-face*.8+side,at-face*.36,at-face*.8-side])
	draw_colored_polygon(points,tint)
	points.append(points[0])
	draw_polyline(points,INK,1.5,true)

# Keep the flag tied to the same live contact or fading sighting as the dot.
func pennant(at: Vector2, alpha: float):
	var side := -1 if at.x > size.x-22 else 1
	var tip := at+Vector2(6*side,12 if at.y < 18 else -12)
	draw_line(at,tip,Color(INK,alpha),4.)
	draw_line(at,tip,Color(Color.WHITE,alpha),2.)
	draw_colored_polygon([tip,tip+Vector2(10*side,0),tip+Vector2(0,7)],Color(Color.WHITE,alpha))

func _draw():
	if not game or not visible: return
	var state: Dictionary = game.team_state
	var id := multiplayer.get_unique_id()
	var active: bool = state.get("active",false) and state.players.has(id)
	origin = game.pilot.position
	heading = game.camera.global_rotation.y
	ratio = size.x/(RANGE*2.)
	var center := size*.5
	var bounds := Rect2(Vector2.ZERO,size)
	if game.arena != mapped_arena or mapped_count != game.arena.footprints.size():
		map_buildings(game.arena.footprints)
	buildings.transform = Transform2D(heading,Vector2.ONE*ratio,0.,project(Vector3.ZERO))
	heights.set_shader_parameter("altitude",origin.y)
	draw_arc(center,size.x*.25,0,TAU,64,Color("9dbcd156"),1.,true)
	draw_colored_polygon([center,center+Vector2(-42,-54),center+Vector2(42,-54)],Color("c8ff5124"))
	if active:
		var team: int = state.players[id].team
		if state.settings.mode == "hill" and state.phase == "live":
			draw_arc(pin(Vector3.ZERO),10,0,TAU,32,Color.YELLOW,3.,true)
		if state.settings.mode == "ctf" and state.phase != "sandbox":
			for i in 2:
				var base := pin(game.TeamMatch.BASES[i])
				var tint := ALLY if team == i else FOE
				draw_rect(Rect2(base-Vector2.ONE*7,Vector2.ONE*14),tint,false,2)
				if i in state.get("hammers",{}):
					var hammer := pin(state.hammers[i].position)
					draw_circle(hammer,6,Color.WHITE)
					draw_circle(hammer,4,tint)
				elif not state.carriers[i]: draw_circle(base,3,tint)
				if game.team_view.flag_returns[i] > 0:
					draw_arc(base,12,0,TAU,24,Color.WHITE,2.,true)
		for gun in state.get("beacons",[]):
			if not gun.has("aim") or not gun.revealed: continue
			var point := pin(gun.position)
			var color := ALLY if gun.team == team else FOE
			var barrel := Vector2(gun.aim.x,gun.aim.z).rotated(heading).normalized()*10.
			draw_rect(Rect2(point-Vector2.ONE*6,Vector2.ONE*12),INK)
			draw_rect(Rect2(point-Vector2.ONE*4,Vector2.ONE*8),color)
			draw_line(point,point+barrel,color,3.)
		for key in state.players:
			var p: Dictionary = state.players[key]
			if key == id or not p.online or not p.alive or not p.has("position"): continue
			var carrying: bool = state.settings.mode == "ctf" and state.carriers[1-p.team] == key
			if p.team == team:
				arrow(pin(p.position),heading-p.yaw,ALLY,7)
				if carrying: pennant(pin(p.position),1.)
			elif key in state.contacts or key in state.sightings:
				var sight: Dictionary = state.sightings.get(key,{})
				var scanned: bool = key in state.contacts
				var at: Vector3 = p.position if scanned else sight.position
				var alpha: float = 1.0 if scanned else sight.alpha
				var point := pin(at)
				draw_circle(point,6.5,Color(INK,alpha))
				draw_circle(point,4.6,Color(FOE,alpha))
				if carrying: pennant(point,alpha)
				if absf(at.y-origin.y)>12:
					var up := Vector2.UP*signf(at.y-origin.y)
					draw_line(point+up*6,point+up*10,Color(FOE,alpha),2.)
	else:
		if game.exploring:
			# Show nearby lifts, leaving discoveries for the pilot to find.
			for pad in game.pilot.channels:
				var at := project(pad)
				if not bounds.grow(-7.).has_point(at): continue
				var color := ALLY if pad.y>=origin.y-26 else Color(ALLY,.45)
				draw_circle(at,6.,INK)
				draw_polyline(PackedVector2Array([at+Vector2(-4,2),at+Vector2(0,-3),at+Vector2(4,2)]),color,2.,true)
		elif game.gate < game.arena.points.size():
			draw_arc(pin(game.arena.points[game.gate]),6,0,TAU,24,SELF,2.,true)
		if game.have_other: draw_circle(pin(game.opponent.position),4.,FOE)
	arrow(center,0.,SELF,10)
	draw_rect(bounds,Color("7a9bbf"),false,2)
	draw_string(ThemeDB.fallback_font,Vector2(7,size.y-7),"200 m",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
