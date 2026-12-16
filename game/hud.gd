extends Control

const Pilot = preload("res://pilot.gd")
const A = preload("res://arena.gd")
const L = A.LIME
const W = Color.WHITE
const DIM = Color("b0c2d6")
const BG = Color("101929ec")
var game
var help := true
var font := ThemeDB.fallback_font
var bold := FontVariation.new()

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bold.base_font = font
	bold.variation_embolden = 0.8

func word(at: Vector2, text: String, px := 15, color := W, heavy := false):
	draw_string(bold if heavy else font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func bar(at: Vector2, w: float, pct: float, color: Color):
	draw_rect(Rect2(at,Vector2(w,5)),Color("40506a"))
	draw_rect(Rect2(at,Vector2(w*clampf(pct,0,1),5)),color)

func _draw():
	if not game: return
	var p = game.pilot
	var x := size.x
	var y := size.y
	var center := size/2
	if game.menu:
		draw_rect(Rect2(Vector2.ZERO,size),Color("071023c8"))
		if game.bindings.visible or game.pad_keyboard.visible: return
		draw_rect(Rect2(center-Vector2(222,270),Vector2(444,522)),BG)
		word(center-Vector2(190,230),"KINETIC   /   SESSION",23,L,true)
		word(center+Vector2(-190,211),"UDP 39125   /   WebRTC LAN   /   Leave code blank to create",14,DIM)
		if game.notice>0: word(center+Vector2(-190,234),game.message,14,L)
		return
	draw_rect(Rect2(26,25,280,62),BG)
	draw_rect(Rect2(26,25,5,62),L)
	word(Vector2(46,50),"KINETIC   /   OVERCHARGE",17,W,true)
	var mode := "SOLO    /    " + str(p.tuning).to_upper() + "    /    REAR %.1f" % p.TUNING[p.tuning].rear_blast if game.solo else "FREE PURSUIT"
	if game.tag:
		mode = ("CHASE" if game.hunter==game.multiplayer.get_unique_id() else "EVADE")+"    /    TAGS 2 m   %02d"%game.count
	word(Vector2(46,73),mode,13,L,true)
	draw_rect(Rect2(x-294,25,268,62),BG)
	word(Vector2(x-277,49),"GATES    %02d / 08"%game.gate,14,L,true)
	if game.assisted: word(Vector2(x-161,46),"ASSISTED",12,A.ORANGE,true)
	word(Vector2(x-277,72),"BEST    "+("%.2f"%game.best if game.best else "--.--"),13,DIM)
	word(Vector2(x-161,67),"%06.2f"%game.clock,27,W,true)
	if game.gate<8:
		marker(A.GATES[game.gate],L,"%02d"%(game.gate+1))
	if game.have_other:
		marker(game.opponent.position,A.ICE,"P2")
	var base := Vector2(26,y-100)
	draw_rect(Rect2(base,Vector2(267,74)),BG)
	word(base+Vector2(17,32),"%03d"%ceili(p.hp),25,W,true)
	word(base+Vector2(82,29),"HP   /   "+("IMPACT OFF" if p.safe else "IMPACT ON"),13,DIM)
	bar(base+Vector2(17,47),231,p.hp/100,L if p.hp>30 else A.ORANGE)
	if p.heal>0: bar(base+Vector2(17,58),231,1-p.heal/Pilot.HEAL_DELAY,A.ICE)
	base = Vector2(x-293,y-100)
	draw_rect(Rect2(base,Vector2(267,74)),BG)
	word(base+Vector2(17,30),"FORWARD BLAST" if p.forward_blast != Input.is_action_pressed("hold_invert") else "REAR BLAST",16,W,true)
	var fatal: bool = p.hp <= Pilot.BOOST_COST
	word(base+Vector2(17,55),"%d HP PER BOOST" % Pilot.BOOST_COST,14,L,true)
	if fatal: word(base+Vector2(180,55),"LETHAL",14,A.ORANGE,true)
	base = Vector2(x/2-110,y-86)
	draw_rect(Rect2(base,Vector2(220,60)),BG)
	word(base+Vector2(15,39),"%02d"%roundi(p.velocity.length()),30,W,true)
	word(base+Vector2(63,39),"m/s",15,DIM)
	var state := "GLIDE" if p.deployed else "FREE FALL"
	if p.ground: state = "SLIDE" if p.slide else "GROUND"
	elif p.wall!=Vector3.ZERO: state = "WALL RUN"
	word(base+Vector2(114,36),state,14,L,true)
	draw_circle(center,4,A.INK)
	draw_circle(center,2.4,W)
	draw_arc(center,26,0.3,PI-0.3,45,BG,5,true)
	if p.deployed:
		draw_arc(center,26,0.3,0.301+(PI-0.6)*p.alignment(),45,L,3,true)
	else:
		for radius in [24,28]: draw_arc(center,radius,0.3,PI-0.3,45,W,1,true)
	if p.velocity.length()>4:
		var ahead: Vector3 = game.camera.position+p.velocity
		if not game.camera.is_position_behind(ahead):
			draw_arc(game.camera.unproject_position(ahead),8,0,TAU,25,A.ICE,2,true)
	if help:
		draw_rect(Rect2(26,y-352,337,234),BG)
		var keys: Array = game.bindings.help_keys()
		var labels := ["Move","Jump / walk","Wings / " + ("unlock" if game.bindings.inverted else "lock"),"Slide / air brake","Boost","Toggle blast","Hold to invert","Rear / forward blast","Reset / training","Tag / swap","FOV / help / menu"]
		for i in keys.size():
			word(Vector2(42,y-330+i*19),keys[i],12,L,true)
			word(Vector2(216,y-330+i*19),labels[i],13,W)
	if game.notice>0 or p.outside>0:
		draw_rect(Rect2(x/2-190,26,380,43),BG)
		word(Vector2(x/2-168,54),"RETURN   /   %.1f"%(3-p.outside) if p.outside>0 else game.message,17,L,true)

func marker(at: Vector3, color: Color, title: String):
	var pos: Vector2 = game.camera.unproject_position(at)
	if game.camera.is_position_behind(at):
		pos.x = 12 if game.camera.to_local(at).x<0 else size.x-12
		pos.y = size.y/2
	pos.y -= 42
	pos = pos.clamp(Vector2(35,116),size-Vector2(35,136))
	draw_rect(Rect2(pos-Vector2(21,14),Vector2(42,25)),BG)
	word(pos+Vector2(-10,5),title,14,color,true)
