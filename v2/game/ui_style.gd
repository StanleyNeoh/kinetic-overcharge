extends RefCounted

const INK := Color("141322")
const PAPER := Color("fff5e7")
const GOLD := Color("ffc536")
const CYAN := Color("65e5ff")
const MUTED := Color("cccadb")
const SLATE := Color("2d2c40")
const CORAL := Color("ff8463")

# The player column holds callsigns. The adjacent pilot column identifies the character.
class PilotCell extends VBoxContainer:
	const Assets = preload("res://assets.gd")
	var given := Label.new()
	var subtitle := Label.new()

	func _init(width: int):
		custom_minimum_size = Vector2(width,32)
		alignment = BoxContainer.ALIGNMENT_CENTER
		add_theme_constant_override("separation",-2)
		given.add_theme_font_size_override("font_size",14)
		subtitle.add_theme_font_size_override("font_size",12)
		subtitle.add_theme_color_override("font_color",MUTED)
		add_child(given)
		add_child(subtitle)

	func display(role: String, tint: Color):
		if subtitle.text != role:
			subtitle.text = role
			given.text = Assets.first_name(role) if role else ""
			tooltip_text = Assets.PILOT_NAMES.get(role,"")
		if given.get_theme_color("font_color") != tint: given.add_theme_color_override("font_color",tint)

static func surface(tint: Color, margin: int, edge := Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.border_color = edge
	style.set_border_width_all(2)
	for side in 4: style.set_content_margin(side,margin)
	return style

static func display(width := .91) -> FontVariation:
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_transform = Transform2D(Vector2(width,.20),Vector2(0,1),Vector2.ZERO)
	font.variation_embolden = 1.32
	return font

static func theme() -> Theme:
	var skin := Theme.new()
	skin.default_font_size = 16
	var strong := FontVariation.new()
	strong.base_font = ThemeDB.fallback_font
	strong.variation_embolden = .58
	for type in ["Button","OptionButton","MenuButton","LineEdit"]:
		skin.set_font("font",type,strong)
		for state in ["normal","hover","pressed","hover_pressed","disabled","read_only"]:
			var color: Color = {"normal":Color("343347"),"hover":Color("484760"),
				"pressed":Color("54475a"),"hover_pressed":Color("54475a")}.get(state,Color("222132"))
			if type=="LineEdit": color = Color("211f31")
			skin.set_stylebox(state,type,surface(color,7))
		var outline := surface(Color.TRANSPARENT,7,CYAN)
		outline.set_expand_margin_all(2)
		skin.set_stylebox("focus",type,outline)
		skin.set_color("font_color",type,PAPER)
		skin.set_color("font_focus_color",type,PAPER)
		skin.set_color("font_hover_color",type,GOLD)
		skin.set_color("font_pressed_color",type,GOLD)
		skin.set_color("font_disabled_color",type,Color("a6a0b1"))
	skin.set_stylebox("panel","PopupMenu",surface(INK,9,SLATE))
	skin.set_stylebox("hover","PopupMenu",surface(SLATE,5))
	skin.set_color("font_hover_color","PopupMenu",GOLD)
	return skin

static func stripe(canvas: Control, x: float, y: float, width: float, height: float, skew: float, color: Color):
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(x+skew,y),Vector2(x+width+skew,y),
		Vector2(x+width,y+height),Vector2(x,y+height)]),color)

static func bars(canvas: Control, x: int, y: int, count: int, color := GOLD):
	for i in count: stripe(canvas,x+i*13,y,7,16,8,color)

static func header(canvas: Control):
	canvas.draw_rect(Rect2(0,0,1280,720),INK)
	stripe(canvas,-32,0,686,6,4,GOLD)
	bars(canvas,654,0,5,GOLD)
	canvas.draw_line(Vector2(42,91),Vector2(1238,91),Color("48445b"),2)
	canvas.draw_line(Vector2(42,91),Vector2(324,91),GOLD,3)

static func poster(canvas: Control, texture: Texture2D):
	var scale := maxf(canvas.size.x/texture.get_width(),canvas.size.y/texture.get_height())
	var size := texture.get_size()*scale
	canvas.draw_texture_rect(texture,Rect2((canvas.size-size)*.5,size),false)
	canvas.draw_rect(Rect2(Vector2.ZERO,canvas.size),Color("14132290"))
