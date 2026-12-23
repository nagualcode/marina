class_name StillWorld
extends TextureRect
## What one sees behind a page of the story, the map or a challenge: the world, photographed once, soft and darker.
## While it shows, the real one rests, and the graphics card has only the new picture to draw.

var _asleep: bool = false


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/ui/still_world.gdshader")
	material = m


## hide: what must not be in the photograph
func take(veil: Color, hide_these: Array[CanvasLayer] = []) -> void:
	if not is_inside_tree():
		return
	(material as ShaderMaterial).set_shader_parameter("veil", veil)
	var was: Array[bool] = []
	for l in hide_these:
		was.append(l.visible)
		l.visible = false
	var im: Image = null
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame          # nothing is ever drawn there
	else:
		await RenderingServer.frame_post_draw
		im = get_viewport().get_texture().get_image()
	for k in hide_these.size():
		hide_these[k].visible = was[k]
	if im == null or im.is_empty():
		im = Image.create_empty(4, 4, false, Image.FORMAT_RGB8)
		im.fill(Color("#3b3452"))
	else:
		var k: float = 420.0 / float(maxi(im.get_width(), im.get_height()))
		im.resize(maxi(8, int(im.get_width() * k)), maxi(8, int(im.get_height() * k)), Image.INTERPOLATE_BILINEAR)
	texture = ImageTexture.create_from_image(im)
	visible = true
	modulate.a = 1.0
	_asleep = true
	get_viewport().disable_3d = true
	ArtStage.resting = true


func wake() -> void:
	visible = false
	texture = null
	if _asleep:
		_asleep = false
		get_viewport().disable_3d = false
		ArtStage.resting = false


func _exit_tree() -> void:
	wake()
