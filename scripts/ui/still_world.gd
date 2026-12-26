class_name StillWorld
extends TextureRect
## What one sees behind a page of the story, the map or a challenge: the world as it was, out of focus and darker.
## While it shows, the real one rests: nobody paints it, nor its shadows. The picture is the one the lens had already
## made for itself, so there is nothing to copy and nothing to wait for.

static var _nothing: Texture2D = null

var _over: WorldView = null


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/ui/still_world.gdshader")
	material = m


## deep: nobody in the place even breathes meanwhile (the pause card, the map), and the screen is painted again only when
## something on it changes. Behind a page of the story or a challenge they go on: the story may be moving them.
func take(veil: Color, deep: bool = false) -> void:
	if not is_inside_tree():
		return
	var m: ShaderMaterial = material as ShaderMaterial
	m.set_shader_parameter("veil", veil)
	if _over != null:
		_over.rest(self, false)
	_over = WorldView.here
	if _over != null:
		texture = _over.soft_picture()
		m.set_shader_parameter("tint", _over.tint)
		_over.rest(self, true, deep)
	else:
		if _nothing == null:
			var im: Image = Image.create_empty(4, 6, false, Image.FORMAT_RGB8)
			im.fill(Color("#3b3452"))
			_nothing = ImageTexture.create_from_image(im)
		texture = _nothing
	visible = true
	modulate.a = 1.0


func wake() -> void:
	visible = false
	texture = null
	if is_instance_valid(_over):
		_over.rest(self, false)
	_over = null


func _exit_tree() -> void:
	wake()
