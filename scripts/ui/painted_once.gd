class_name PaintedOnce
extends TextureRect
## Something flat made of a great many strokes that then stays as it is, like a map: it is painted once, in a picture of
## its own with every dot of the screen, and from then on the graphics card is asked for a single picture instead of for
## each stroke again and again.

var paper: Control                ## where to paint, and where words and signs go

var _view: SubViewport


func _init() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view = SubViewport.new()
	_view.name = "Easel"
	_view.disable_3d = true
	_view.transparent_bg = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	paper = Control.new()
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.visible = false
	_view.add_child(paper)
	texture = _view.get_texture()
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/ui/picture.gdshader")
	m.set_shader_parameter("corners", Vector4.ZERO)
	material = m


## where it goes and how big it is, in points; one dot of the picture is one dot of the screen
func lay(at: Vector2, points: Vector2) -> void:
	var k: float = maxf(0.1, get_viewport().get_final_transform().get_scale().x)
	_view.size = Vector2i((points * k).ceil())
	_view.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO)
	_view.oversampling_override = k          # letters as sharp as those of the screen
	paper.size = points
	position = (at * k).round() / k
	size = Vector2(_view.size) / k
	(material as ShaderMaterial).set_shader_parameter("dots", size)
	again()


## something on it has changed
func again() -> void:
	paper.visible = true
	paper.queue_redraw()
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE


## nobody is looking: the picture gives its memory back
func put_away() -> void:
	paper.visible = false
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.size = Vector2i(2, 2)
