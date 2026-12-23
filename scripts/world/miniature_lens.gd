class_name MiniatureLens
extends CanvasLayer
## The lens of a miniature laid over the picture of the place: soft far and near, a glow, tinted by the hour.

const LENS_SHADER: Shader = preload("res://shaders/miniature_lens.gdshader")

var _rect: ColorRect
var _mat: ShaderMaterial


func _ready() -> void:
	layer = 2
	_rect = ColorRect.new()
	_rect.name = "LensRect"
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = LENS_SHADER
	_rect.material = _mat
	add_child(_rect)
	PaceManager.quality_changed.connect(_on_quality_changed)
	PaceManager.layout_changed.connect(_on_layout_changed)
	_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())
	_on_layout_changed(PaceManager.layout_info)


func _exit_tree() -> void:
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)


## the mood comes with the light of the place (PlaceArt.lights)
func set_mood(light: Dictionary) -> void:
	if _mat == null or light.is_empty():
		return
	_mat.set_shader_parameter("bloom", float(light["bloom"]))
	_mat.set_shader_parameter("vignette", float(light["vig"]))
	var t: Array = light["tint"]
	_mat.set_shader_parameter("tint", Vector4(t[0], t[1], t[2], t[3]))


func _on_layout_changed(_info: Dictionary) -> void:
	var vp: Viewport = get_viewport()
	if vp == null or _mat == null:
		return
	var sz: Vector2 = vp.get_visible_rect().size * vp.get_final_transform().get_scale()
	_mat.set_shader_parameter("screen", sz)
	_mat.set_shader_parameter("soft", clampf(log(sz.y / 280.0) / log(2.0), 1.0, 4.5))


func _on_quality_changed(tier: int, _cfg: Dictionary) -> void:
	if _mat == null or _rect == null:
		return
	_rect.visible = PaceManager.is_postfx_enabled()
	_mat.set_shader_parameter("looks", 10 if tier <= 1 else (8 if tier == 2 else 6))
