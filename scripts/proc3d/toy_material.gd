class_name ToyMaterial
extends RefCounted
## Cached factory for soft-plastic vinyl ShaderMaterials so identical looks batch efficiently.

const VINYL_SHADER: Shader = preload("res://shaders/toy_vinyl.gdshader")
const CONTACT_AO_SHADER: Shader = preload("res://shaders/contact_ao.gdshader")
static var _cache: Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()


static func _parse_color(hex_or_color: Variant) -> Color:
	if hex_or_color is Color:
		return hex_or_color as Color
	var s: String = str(hex_or_color)
	return Color.html(s) if Color.html_is_valid(s) else Color.WHITE


static func get_mat(hex_or_color: Variant, gloss: float = 0.45, pattern_id: int = 0, sway: float = 0.0, emission: float = 0.0, ao_base_y: float = 0.0, ao_range: float = 0.45) -> ShaderMaterial:
	var c: Color = _parse_color(hex_or_color)
	var key: String = "%s|%.2f|%d|%.2f|%.2f|%.2f|%.2f" % [c.to_html(false), gloss, pattern_id, sway, emission, ao_base_y, ao_range]
	if _cache.has(key):
		return _cache[key] as ShaderMaterial
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = VINYL_SHADER
	mat.set_shader_parameter("albedo_color", c)
	mat.set_shader_parameter("gloss", gloss)
	mat.set_shader_parameter("pattern_id", pattern_id)
	mat.set_shader_parameter("sway_amount", sway)
	mat.set_shader_parameter("emission_strength", emission)
	mat.set_shader_parameter("ao_base_y", ao_base_y)
	mat.set_shader_parameter("ao_range", ao_range)
	mat.set_shader_parameter("detail_tex", ProcTextures.get_detail_texture())
	mat.set_shader_parameter("cell_tex", ProcTextures.get_cell_texture())
	_cache[key] = mat
	return mat


static func shade(hex_str: String, factor: float) -> Color:
	var c: Color = _parse_color(hex_str)
	return Color(clampf(c.r * factor, 0.0, 1.0), clampf(c.g * factor, 0.0, 1.0), clampf(c.b * factor, 0.0, 1.0), 1.0)


static func get_contact_ao_mat(alpha: float = 0.34, tint: Color = Color(0.14, 0.11, 0.18)) -> ShaderMaterial:
	var key: String = "cao|%s|%.2f" % [tint.to_html(false), alpha]
	if _cache.has(key):
		return _cache[key] as ShaderMaterial
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = CONTACT_AO_SHADER
	m.set_shader_parameter("shadow_color", Color(tint.r, tint.g, tint.b, alpha))
	_cache[key] = m
	return m


static func get_unshaded(col: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var key: String = "unsh|%s|%.2f" % [col.to_html(false), alpha]
	if _cache.has(key):
		return _cache[key] as StandardMaterial3D
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_cache[key] = m
	return m
