extends Control

signal selected(index: int)
const SIZE := 294.
const ORIGIN := Vector2(161,179)
var metres_to_pixels: float:
	get: return SIZE/maxf(plan.size[0],plan.size[1]) if not plan.is_empty() else 1.
const TRACK := Color("ebff92")
const GOLD := Color("ffcf55")
var camera: Camera3D
var plan := {}
var active := -1

func _ready():
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -340
	offset_right = -18
	offset_top = 16
	offset_bottom = 604
	mouse_filter = Control.MOUSE_FILTER_STOP

func _process(_delta: float):
	if visible: queue_redraw()

func point(v: Array) -> Vector2:
	return ORIGIN + Vector2(v[0],v[2])*metres_to_pixels

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in plan.sectors.size():
			if event.position.distance_to(point(plan.sectors[i].center)) < 13:
				selected.emit(i)
				accept_event()
				return

func _draw():
	if plan.is_empty(): return
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO,size),Color("081321e8"))
	draw_string(font,Vector2(14,22),plan.name.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,250,14,GOLD)
	draw_string(font,Vector2(278,22),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,34,14)
	for i in range(-4,5):
		var dx := Vector2(100*metres_to_pixels*i,0)
		var dy := Vector2(0,100*metres_to_pixels*i)
		if absf(dx.x)>145: continue
		draw_line(ORIGIN+dx+Vector2.UP*135,ORIGIN+dx+Vector2.DOWN*135,Color("243649"))
		draw_line(ORIGIN+dy+Vector2.LEFT*135,ORIGIN+dy+Vector2.RIGHT*135,Color("243649"))
	for bridge in plan.bridges:
		draw_line(point(bridge[0]),point(bridge[1]),Color("90a8c2"),3.,true)
	var p := camera.global_position
	for site in plan.sectors:
		var tint := Color("b59bea") if site.at[1]>p.y+55 else (Color("437193") if site.at[1]<p.y-55 else Color("61f3de"))
		var dims := Vector2(site.size[0],site.size[1])*metres_to_pixels
		var rect := Rect2(point(site.center)-dims*.5,dims)
		draw_rect(rect,Color(tint,.42))
		draw_rect(rect,tint,false,1.4)
	for j in plan.route.size()-1:
		var a := point(plan.route[j])
		var b := point(plan.route[j+1])
		if a.distance_to(b)>1.:
			draw_dashed_line(a,b,TRACK,2.,5.)
	for i in plan.sectors.size():
		var pos := point(plan.sectors[i].center)
		draw_circle(pos,10,GOLD if i==active else Color("23374c"))
		draw_string(font,pos+Vector2(-7,4),"%02d"%(i+1),HORIZONTAL_ALIGNMENT_CENTER,14,11,Color.BLACK if i==active else Color.WHITE)
	var centre := ORIGIN+Vector2(p.x,p.z)*metres_to_pixels
	var f := Vector2(-camera.global_basis.z.x,-camera.global_basis.z.z).normalized()
	if Rect2(ORIGIN-Vector2.ONE*149,Vector2.ONE*298).has_point(centre):
		draw_circle(centre,5,Color.BLACK)
		draw_circle(centre,3.5,GOLD)
		draw_line(centre,centre+f*14,GOLD,2.,true)
	draw_string(font,Vector2(15,340),"Altitude  %+.0f m"%p.y,HORIZONTAL_ALIGNMENT_LEFT,290,16)
	draw_string(font,Vector2(15,361),"Click a number to land    /    Grid 100 m",HORIZONTAL_ALIGNMENT_LEFT,290,13)
	for i in 3:
		draw_rect(Rect2(16+i*98,382,10,10),[Color("437193"),Color("61f3de"),Color("b59bea")][i])
		draw_string(font,Vector2(32+i*98,392),["Below","Near","Above"][i],HORIZONTAL_ALIGNMENT_LEFT,70,13)
	for i in plan.sectors.size():
		var site: Dictionary = plan.sectors[i]
		var caption := "%02d   %s" % [i+1,site.name]
		draw_string(font,Vector2(16,415+19*i),caption,HORIZONTAL_ALIGNMENT_LEFT,222,13,GOLD if i==active else Color.WHITE)
		draw_string(font,Vector2(242,415+19*i),"%+.0f m"%site.at[1],HORIZONTAL_ALIGNMENT_RIGHT,60,13)
