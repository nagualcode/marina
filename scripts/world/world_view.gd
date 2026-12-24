class_name WorldView
extends Node
## The window onto the diorama. The place is painted in a picture of its own, as sharp as the device can afford, while the
## interface over it always keeps every dot of the screen. Two tiny pictures made from it hold what the lens of a miniature
## needs (what is out of focus, what glows), so that the screen itself is painted in one go, with three looks for each dot.
##
## Who comes first: the shadows (ArtStage lives in here), the place, the tiny pictures, the screen. The engine paints
## pictures inside pictures from the innermost outwards, and that is why they are nested like this.

const LINES: int = 280              ## how high the tiny picture is, whatever the screen

static var here: WorldView = null   ## the one on the screen

var world: SubViewport              ## the camera and the stage go in here
var tint: Vector4 = Vector4(1.0, 1.0, 1.0, 0.0)

var _small: SubViewport
var _small_rect: ColorRect
var _melt: SubViewport
var _melt_rect: ColorRect
var _screen: ColorRect
var _lens: ShaderMaterial


func _init() -> void:
	name = "View"
	_melt = _tiny("Melt", preload("res://shaders/lens/melt.gdshader"))
	_melt_rect = _melt.get_child(0) as ColorRect
	_small = _tiny("Small", preload("res://shaders/lens/small.gdshader"))
	_small_rect = _small.get_child(0) as ColorRect
	_melt.add_child(_small)
	world = SubViewport.new()
	world.name = "World"
	world.gui_disable_input = true
	world.positional_shadow_atlas_size = 0
	world.size_2d_override_stretch = true
	world.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_small.add_child(world)
	add_child(_melt)
	(_small_rect.material as ShaderMaterial).set_shader_parameter("world", world.get_texture())
	(_melt_rect.material as ShaderMaterial).set_shader_parameter("small", _small.get_texture())
	_screen = ColorRect.new()
	_screen.name = "Screen"
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lens = ShaderMaterial.new()
	_lens.shader = preload("res://shaders/lens/lens.gdshader")
	_lens.set_shader_parameter("world", world.get_texture())
	_lens.set_shader_parameter("melted", _melt.get_texture())
	_screen.material = _lens
	add_child(_screen)


static func _tiny(n: String, sh: Shader) -> SubViewport:
	var v: SubViewport = SubViewport.new()
	v.name = n
	v.disable_3d = true
	v.gui_disable_input = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var r: ColorRect = ColorRect.new()
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	r.material = m
	v.add_child(r)
	return v


func _ready() -> void:
	here = self
	get_viewport().disable_3d = true
	RenderingServer.viewport_set_disable_2d(world.get_viewport_rid(), true)
	for v: Viewport in [get_viewport(), world, _small, _melt]:
		PaceManager.watch(v)
	PaceManager.quality_changed.connect(_on_quality_changed)
	PaceManager.layout_changed.connect(_on_layout_changed)
	_fit()


func _exit_tree() -> void:
	if here == self:
		here = null
		ArtStage.resting = false
	for v: Viewport in [get_viewport(), world, _small, _melt]:
		PaceManager.unwatch(v)
	get_viewport().disable_3d = false
	PaceManager.quality_changed.disconnect(_on_quality_changed)
	PaceManager.layout_changed.disconnect(_on_layout_changed)


func _on_layout_changed(_info: Dictionary) -> void:
	_fit()


func _on_quality_changed(_tier: int, _cfg: Dictionary) -> void:
	_fit()


## how many dots the place is painted with, and everything that follows from it
func _fit() -> void:
	var win: Vector2 = Vector2(get_window().size)
	if win.x < 2.0 or win.y < 2.0:
		return
	var k: float = PaceManager.world_scale(win)
	var dots: Vector2i = Vector2i(maxi(2, roundi(win.x * k)), maxi(2, roundi(win.y * k)))
	if world.size != dots:
		world.size = dots
	world.size_2d_override = Vector2i(get_viewport().get_visible_rect().size.round())
	world.msaa_3d = PaceManager.world_msaa()
	var tiny: Vector2i = Vector2i(maxi(2, roundi(LINES * win.x / win.y)), LINES)
	_small.size = tiny
	_small_rect.size = Vector2(tiny)
	_melt.size = Vector2i(tiny.x, LINES + LINES / 2)
	_melt_rect.size = Vector2(_melt.size)
	for r: ColorRect in [_small_rect, _melt_rect]:
		(r.material as ShaderMaterial).set_shader_parameter("dots", Vector2(tiny))
	_lens.set_shader_parameter("screen", win)
	_lens.set_shader_parameter("one", Vector2.ONE / Vector2(dots))
	_lens.set_shader_parameter("crisp", clampf((1.0 - k) * 0.5, 0.0, 0.16))


## the mood comes with the light of the place (PlaceArt.lights)
func set_mood(l: Dictionary) -> void:
	if l.is_empty():
		return
	_lens.set_shader_parameter("bloom", float(l["bloom"]))
	_lens.set_shader_parameter("vignette", float(l["vig"]))
	var t: Array = l["tint"]
	tint = Vector4(t[0], t[1], t[2], t[3])
	_lens.set_shader_parameter("tint", tint)


var _over: Array[Node] = []        ## what covers the whole screen now

## while something covers the whole screen (a page, the map, a challenge) the place keeps its last picture, and nobody
## paints anything of it
func rest(who: Node, on: bool) -> void:
	_over.erase(who)
	if on:
		_over.append(who)
	var still: bool = not _over.is_empty()
	ArtStage.resting = still
	for v: SubViewport in [world, _small, _melt]:
		v.render_target_update_mode = SubViewport.UPDATE_DISABLED if still else SubViewport.UPDATE_ALWAYS
	_screen.visible = not still


## the place out of focus (in the upper two thirds), for what is written over it
func soft_picture() -> Texture2D:
	return _melt.get_texture()
