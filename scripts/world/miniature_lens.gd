class_name MiniatureLens
extends CanvasLayer
## Post-processing miniature diorama lens (Tilt-Shift DoF, Bloom, Vignette) controlled by PaceManager tiers.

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
	_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())


func _exit_tree() -> void:
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)


func set_biome_mood(place_key: String, is_dusk: bool = false) -> void:
	if _mat == null:
		return
	if place_key == "tunel":
		_mat.set_shader_parameter("bloom_strength", 0.28)
		_mat.set_shader_parameter("vignette_strength", 0.34)
		_mat.set_shader_parameter("color_tint", Color(0.95, 0.94, 1.0, 0.08))
	elif is_dusk:
		_mat.set_shader_parameter("bloom_strength", 0.24)
		_mat.set_shader_parameter("vignette_strength", 0.26)
		_mat.set_shader_parameter("color_tint", Color(1.0, 0.92, 0.84, 0.10))
	elif place_key == "colina":
		_mat.set_shader_parameter("bloom_strength", 0.18)
		_mat.set_shader_parameter("vignette_strength", 0.18)
		_mat.set_shader_parameter("color_tint", Color(0.98, 0.99, 1.0, 0.04))
	else:
		_mat.set_shader_parameter("bloom_strength", 0.15)
		_mat.set_shader_parameter("vignette_strength", 0.20)
		_mat.set_shader_parameter("color_tint", Color(1.0, 0.99, 0.96, 0.05))


func _on_quality_changed(tier: int, _cfg: Dictionary) -> void:
	if _mat == null or _rect == null:
		return
	# Gracefully disable heavy blur on low/battery tiers while preserving crisp visual on high/balanced
	if tier >= 5:
		_rect.visible = false
	else:
		_rect.visible = true
		var dof: float = 0.68 if tier <= 2 else (0.38 if tier == 3 else 0.0)
		_mat.set_shader_parameter("dof_strength", dof)
