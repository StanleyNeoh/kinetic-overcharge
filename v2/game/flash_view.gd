extends ColorRect

const Combat = preload("res://team_combat.gd")
const DURATION := Combat.FLASH_TICKS / 60.
const HOLD := Combat.FLASH_HOLD / 60.

var elapsed := -1.
var can_capture := false

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	material = ShaderMaterial.new()
	material.shader = preload("res://flash_view.gdshader")
	hide()

func clear():
	hide()
	if elapsed >= 0.: material.set_shader_parameter("still_frame",null)
	elapsed = -1.
	can_capture = false

func present(remaining: float, dt: float, dim: bool, paused: bool):
	if remaining <= 0.:
		if elapsed >= 0.: clear()
		can_capture = not paused
		return
	if elapsed < 0.:
		# Copy the last rendered frame once. Camera, controls and simulation stay live.
		var frame: ImageTexture
		if can_capture and not paused and DisplayServer.get_name() != "headless":
			var image := get_viewport().get_texture().get_image()
			if image and not image.is_empty(): frame = ImageTexture.create_from_image(image)
		material.set_shader_parameter("still_frame",frame)
		material.set_shader_parameter("captured",frame != null)
		elapsed = 0.
	elif not paused:
		elapsed += dt
	# Smooth between host snapshots without replaying a delayed flash.
	elapsed = maxf(elapsed,DURATION-remaining)
	visible = not paused and elapsed < DURATION
	material.set_shader_parameter("dim",dim)
	material.set_shader_parameter("wash",1.-smoothstep(0.,.34,elapsed))
	material.set_shader_parameter("opacity",1.-smoothstep(HOLD,DURATION,elapsed))
