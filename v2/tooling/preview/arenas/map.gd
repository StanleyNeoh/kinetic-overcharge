extends Control

signal selected(index: int)
const SIZE := 294.
const ORIGIN := Vector2(161,179)
const SCALE := SIZE/5600.
const TRACK := Color("6c85a699")
const GOLD := Color("ffcf55")
var camera: Camera3D
var plan := {}
var active := -1

func _ready():
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -340
	offset_right = -18
	offset_top = 16
	offset_bottom = 432
	mouse_filter = Control.MOUSE_FILTER_STOP

func _process(_delta: float):
	if visible: queue_redraw()

func point(v: Array) -> Vector2:
	return ORIGIN + Vector2(v[0],v[2])*SCALE

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in plan.sectors.size():
			if event.position.distance_to(point(plan.sectors[i].at)) < 13:
				selected.emit(i)
				accept_event()
				return

func _draw():
	if plan.is_empty(): return
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO,size),Color("081321e8"))
	draw_string(font,Vector2(14,22),plan.name.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,250,14,GOLD)
	draw_string(font,Vector2(278,22),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,34,14)
	for i in range(-5,6):
		var dx := Vector2(500*SCALE*i,0)
		var dy := Vector2(0,500*SCALE*i)
		draw_line(ORIGIN+dx+Vector2.UP*135,ORIGIN+dx+Vector2.DOWN*135,Color("243649"))
		draw_line(ORIGIN+dy+Vector2.LEFT*135,ORIGIN+dy+Vector2.RIGHT*135,Color("243649"))
	for pair in plan.routes:
		draw_line(point(plan.sectors[pair[0]].at),point(plan.sectors[pair[1]].at),TRACK,1.5,true)
	var p := camera.global_position
	for deck in plan.decks:
		var dy: float = deck.at[1]-p.y
		if absf(dy)>420: continue
		var tint := Color("b59bea") if dy>115 else (Color("437193") if dy< -115 else Color("61f3de"))
		var dims := Vector2(deck.size[0],deck.size[2])*SCALE
		draw_rect(Rect2(point(deck.at)-dims*.5,dims),tint)
	for i in plan.sectors.size():
		var pos := point(plan.sectors[i].at)
		draw_circle(pos,10,GOLD if i==active else Color("23374c"))
		draw_string(font,pos+Vector2(-7,4),"%02d"%(i+1),HORIZONTAL_ALIGNMENT_CENTER,14,11,Color.BLACK if i==active else Color.WHITE)
	var centre := ORIGIN+Vector2(p.x,p.z)*SCALE
	var f := Vector2(-camera.global_basis.z.x,-camera.global_basis.z.z).normalized()
	if centre.distance_to(ORIGIN)<151:
		draw_circle(centre,5,Color.BLACK)
		draw_circle(centre,3.5,GOLD)
		draw_line(centre,centre+f*14,GOLD,2.,true)
	draw_string(font,Vector2(15,340),"Altitude  %+.0f m"%p.y,HORIZONTAL_ALIGNMENT_LEFT,290,16)
	draw_string(font,Vector2(15,361),"Click a number to land    /    Grid 500 m",HORIZONTAL_ALIGNMENT_LEFT,290,13)
	for i in 3:
		draw_rect(Rect2(16+i*98,382,10,10),[Color("437193"),Color("61f3de"),Color("b59bea")][i])
		draw_string(font,Vector2(32+i*98,392),["Below","Near","Above"][i],HORIZONTAL_ALIGNMENT_LEFT,70,13)
