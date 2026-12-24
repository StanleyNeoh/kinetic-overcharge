extends SceneTree

# Run against the V2 game project with an absolute output directory after --.
const Util = preload("res://movement_utility.gd")
var output: String
var game
var plate = Control.new()
var edge = PackedVector2Array()
var marks = []
var role = ""
var color = Color("89ffd6")

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or not DirAccess.dir_exists_absolute(args[0]):
		printerr("Provide the absolute path to the output folder after --")
		quit(1)
		return
	output = args[0]
	run.call_deferred()

func snap(key):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(output.path_join(key+".png"))!=OK:
		push_error("Could not write "+key)
		quit(1)

func render():
	if edge.is_empty(): return
	plate.draw_colored_polygon(edge,Color(color,.10))
	plate.draw_polyline(edge,Color("09152c"),5,true)
	plate.draw_polyline(edge,color,2.5,true)
	var font = ThemeDB.fallback_font
	var ink = Color("111525",.94)
	plate.draw_rect(Rect2(36,42,306,126),ink)
	plate.draw_rect(Rect2(36,42,5,126),color)
	plate.draw_string(font,Vector2(61,76),"FREE WORLD    /    AIM CHECK",-1,-1,16,color)
	plate.draw_string(font,Vector2(61,112),role.to_upper(),-1,-1,29,Color.WHITE)
	plate.draw_string(font,Vector2(61,144),"Headshot area at spawn",-1,-1,17,Color("cad7ed"))
	for item in marks:
		var at:Vector2 = item[0]
		var tint:Color = item[2]
		plate.draw_line(at+Vector2(6,0),Vector2(974,at.y),ink,4,true)
		plate.draw_line(at+Vector2(6,0),Vector2(974,at.y),tint,1.5,true)
		plate.draw_circle(at,7,ink)
		plate.draw_circle(at,4,tint)
		plate.draw_rect(Rect2(974,at.y-21,262,42),ink)
		plate.draw_string(font,Vector2(992,at.y+6),item[1],-1,-1,18,tint)

func run():
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.go_home()
	game.inventory.role = "Hacker"
	game.hangar.select_mode("solo")
	game.hangar.deploy()
	game.hangar.practice.config.count = 2
	game.hangar.practice.start()
	for i in 20: await physics_frame
	await snap("free-world")
	game.set_physics_process(false)
	game.set_process(false)
	game.team_view.set_process(false)
	game.team_view.emitter.hide()
	game.hud.hide()
	var cam = game.camera
	cam.position = Vector3(0,1.503,42)
	cam.fov = 3.5
	root.add_child(plate)
	plate.draw.connect(render)
	for id in [2,3,4]:
		var b = game.roster[id]
		role = b.combat_role
		var head = Util.head_center(b.position,b)
		# Centre on a visible facial landmark independently of hitbox tuning.
		head.y = {"Operator":1.9,"Hacker":1.56,"Rogue":1.72}[role]
		cam.look_at(head)
		await process_frame
		# Sample actual weapon traces every two pixels at 1280 by 720.
		# Keep both extremes of each scanline to draw the headshot boundary.
		var right = PackedVector2Array()
		var left = PackedVector2Array()
		for y in range(140,586,2):
			var low = 1500
			var high = 0
			for x in range(400,882,2):
				var to = cam.position+cam.project_ray_normal(Vector2(x,y))*15.
				var hit = Util.pilot_contact(cam.position,to,b.position,b)
				if hit.is_finite() and Util.head_hit(hit,b.position,b):
					low = mini(low,x)
					high = maxi(high,x)
			if low<high:
				left.append(Vector2(low,y))
				right.append(Vector2(high,y))
		if left.is_empty():
			push_error("No headshot area for "+role)
			quit(1)
			return
		right.reverse()
		edge = left+right
		edge.append(left[0])
		marks.clear()
		for h in [.216,0.,-.225]:
			var dest = head+Vector3.UP*h
			var to = cam.position+cam.position.direction_to(dest)*15.
			var hit = Util.pilot_contact(cam.position,to,b.position,b)
			var tag = "MISS"
			var tint = Color("d2dbf6")
			if hit.is_finite():
				var critical = Util.head_hit(hit,b.position,b)
				tint = color if critical else Color("ffc460")
				tag = "HEADSHOT" if critical else "BODY HIT"
			marks.append([cam.unproject_position(dest),"%.2f m     %s"%[dest.y,tag],tint])
		print(role," ",marks)
		plate.queue_redraw()
		await snap(role+"-hitbox")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
