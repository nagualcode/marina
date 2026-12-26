class_name BookPicture
extends TextureRect
## A picture of the book: a piece of its photograph, with round corners; and over it, when the page comes alive, what the studio sees.

const FRAME: Shader = preload("res://shaders/ui/picture.gdshader")

var what: String = ""
var dressed: bool = false                ## the photograph is there
var _tall: float = 1.47
var _foot: float = 0.8
var _live: TextureRect = null


func _init() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## tall: how high the photograph is for how wide; foot: how far down the ground falls, whatever the shape (StageArt.foot)
func frame(tall: float, foot: float, corner: float) -> void:
	_tall = tall
	_foot = foot
	material = _paint(corner)
	var a: float = size.y / maxf(1.0, size.x)
	var u: float = minf(1.0, _tall / a)           # taller than the photograph: a little less of its sides
	var v: float = a * u / _tall
	(material as ShaderMaterial).set_shader_parameter("part", Vector4((1.0 - u) * 0.5, _foot * (1.0 - v), u, v))


func _paint(corner: float) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = FRAME
	m.set_shader_parameter("dots", size)
	m.set_shader_parameter("corners", Vector4(corner, corner, corner, corner))
	return m


func show_photo(t: Texture2D, at_once: bool = false) -> void:
	texture = t
	dressed = true
	if not at_once and is_inside_tree():
		self_modulate.a = 0.0
		create_tween().tween_property(self, "self_modulate:a", 1.0, 0.18)


func living() -> bool:
	return _live != null


func come_alive(t: Texture2D) -> void:
	if _live != null:
		_live.queue_free()
	_live = TextureRect.new()
	_live.texture = t
	_live.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_live.stretch_mode = TextureRect.STRETCH_SCALE
	_live.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_live.size = size
	_live.material = _paint(float(((material as ShaderMaterial).get_shader_parameter("corners") as Vector4).x))
	_live.modulate.a = 0.0
	add_child(_live)
	var tw: Tween = _live.create_tween()
	tw.tween_interval(0.15)                    # the studio has to take its first picture
	tw.tween_property(_live, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE)
