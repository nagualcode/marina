class_name WorldView
extends Node
## The window onto the diorama. The place is painted in a picture of its own, as sharp as the device can afford, while the
## interface over it always keeps every dot of the screen. Two tiny pictures made from it hold what the lens of a miniature
## adds (what is out of focus, what glows), so that the screen itself is painted in one go, with two looks for each dot.
##
## Who comes first: the shadows (ArtStage lives in here), the place, the tiny pictures, the screen. The engine paints
## pictures inside pictures from the innermost outwards, and that is why they are nested like this.

const LINES: float = 280.0          ## the lens looks around in steps of so many to the height of the screen
const FEW: float = 200.0            ## and in wider ones where every dot counts: nobody can tell, for what comes of it is a blur
const MOST: float = 72000.0         ## and the tiny picture has no more dots than this: lying down, its lines are fewer

static var here: WorldView = null   ## the one on the screen

var world: SubViewport              ## the camera and the stage go in here
var tint: Vector4 = Vector4(1.0, 1.0, 1.0, 0.0)

var _small: SubViewport
var _small_rect: ColorRect
var _melt: SubViewport
var _melt_rect: ColorRect
var _blur: SubViewport             ## all of it out of focus: only made when something is written over the place
var _blur_rect: ColorRect
var _screen: Glass
var _lens: ShaderMaterial
var _contact: MeshInstance3D         ## the shade where two things touch: a sheet of glass before the camera, for those who can afford it
var _contact_tw: Tween = null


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
	_blur = _tiny("Blur", preload("res://shaders/lens/blur.gdshader"))
	_blur_rect = _blur.get_child(0) as ColorRect
	_blur.render_target_update_mode = SubViewport.UPDATE_DISABLED
	(_blur_rect.material as ShaderMaterial).set_shader_parameter("small", _small.get_texture())
	add_child(_blur)
	_screen = Glass.new()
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
	_go_straight(OS.has_feature("android"))


func _exit_tree() -> void:
	_go_straight(false)
	PaceManager.calm(self, false)
	if here == self:
		here = null
		Easel.resting = false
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
	_lens.shader = Easel.shader("lens/lens", "PLAIN" if PaceManager.tier > 2 else "")
	world.mesh_lod_threshold = 0.6 if PaceManager.finish > 0 else [1.0, 1.0, 1.0, 1.0, 1.4, 1.8][PaceManager.tier]        # where there are few dots, lighter cuts do
	var lines: float = minf(FEW if PaceManager.tier > 2 else LINES, sqrt(MOST * win.y / win.x))
	var tiny: Vector2i = Vector2i(maxi(2, roundi(lines * win.x / win.y)), roundi(lines))
	for v: SubViewport in [_small, _melt, _blur]:
		v.size = tiny
		var r: ColorRect = v.get_child(0) as ColorRect
		r.size = Vector2(tiny)
		(r.material as ShaderMaterial).set_shader_parameter("dots", Vector2(tiny))
	for m: ShaderMaterial in [_melt_rect.material, _blur_rect.material]:
		m.set_shader_parameter("wide", lines / LINES)
	_touch(PaceManager.finish > 0)
	(_small_rect.material as ShaderMaterial).set_shader_parameter("looks", clampi(ceili(float(dots.y) / lines * 0.5), 1, 4))
	for m: ShaderMaterial in [_melt_rect.material, _lens]:
		m.set_shader_parameter("screen", win)
	_screen.fit(win, tiny)


## the contact shade comes and goes little by little: nobody sees a level change
func _touch(on: bool) -> void:
	if on and _contact == null:
		var q: QuadMesh = QuadMesh.new()
		q.size = Vector2.ONE
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = Easel.shader("lens/contact")
		m.render_priority = -100               # before everything that lets see through it
		m.set_shader_parameter("much", 0.0)
		_contact = MeshInstance3D.new()
		_contact.name = "Contact"
		_contact.mesh = q
		_contact.material_override = m
		_contact.extra_cull_margin = 16384.0
		_contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_contact.visible = false
		world.add_child(_contact)
	if _contact == null or on == bool(_contact.get_meta("on", false)):
		return
	_contact.set_meta("on", on)
	if _contact_tw != null:
		_contact_tw.kill()
	_contact.visible = true
	_contact_tw = create_tween()
	_contact_tw.tween_property(_contact.material_override, "shader_parameter/much", 1.0 if on else 0.0, 0.5)
	_contact_tw.tween_callback(func() -> void: _contact.visible = on)


## the mood comes with the light of the place (PlaceArt.lights)
func set_mood(l: Dictionary) -> void:
	if l.is_empty():
		return
	var t: Array = l["tint"]
	tint = Vector4(t[0], t[1], t[2], t[3])
	(_melt_rect.material as ShaderMaterial).set_shader_parameter("bloom", float(l["bloom"]))
	for m: ShaderMaterial in [_melt_rect.material, _lens]:
		m.set_shader_parameter("vignette", float(l["vig"]))
		m.set_shader_parameter("tint", tint)


# ---------- straight to the screen ----------
## The engine paints a window in a picture of its own and then copies it to the screen, dot by dot. In a phone that copy is
## as much work as the lens, so here the window is painted on the screen itself. There the engine works from the bottom up:
## everything is handed to it upside down. (Nobody may read the window back in the meantime, as the book of the title does.)
var _straight: bool = false

func _go_straight(on: bool) -> void:
	if on == _straight:
		return
	_straight = on
	var w: RID = get_window().get_viewport_rid()
	RenderingServer.viewport_set_render_direct_to_screen(w, on)
	if on:
		RenderingServer.frame_pre_draw.connect(_upside_down)
	else:
		RenderingServer.frame_pre_draw.disconnect(_upside_down)
		RenderingServer.viewport_set_global_canvas_transform(w, get_window().get_final_transform())


## said again before every picture: the window forgets it whenever its size changes
func _upside_down() -> void:
	var w: Window = get_window()
	RenderingServer.viewport_set_global_canvas_transform(w.get_viewport_rid(), Transform2D(0.0, Vector2(1.0, -1.0), 0.0, Vector2(0.0, w.size.y)) * w.get_final_transform())


var _over: Array[Node] = []        ## what covers the whole screen now
var _deep: Array[Node] = []        ## and which of them let nobody move
var dwellers: Array[Node] = []     ## who lives here besides what is in the picture itself: Marina, the others, the little stars
var asleep: bool = false

## while something covers the whole screen (a page, the map, a challenge) the place keeps its last picture, and nobody
## paints anything of it
func rest(who: Node, on: bool, deep: bool = false) -> void:
	_over.erase(who)
	_deep.erase(who)
	if on and deep:
		_deep.append(who)
	if on:
		_over.append(who)
		_blur.render_target_update_mode = SubViewport.UPDATE_ONCE
	var still: bool = not _over.is_empty()
	Easel.resting = still
	for v: SubViewport in [world, _small, _melt]:
		v.render_target_update_mode = SubViewport.UPDATE_DISABLED if still else SubViewport.UPDATE_ALWAYS
	_screen.visible = not still
	if asleep == _deep.is_empty():
		asleep = not asleep
		for n: Node in [world as Node] + dwellers:
			n.process_mode = Node.PROCESS_MODE_DISABLED if asleep else Node.PROCESS_MODE_INHERIT
		PaceManager.calm(self, asleep)


## the place out of focus, for what is written over it
func soft_picture() -> Texture2D:
	return _blur.get_texture()


## The whole screen, as a net: what the lens takes away changes slowly, and is worked out only at its knots. Where things
## melt the knots are on the dots of the tiny picture, so that what one takes away is just what the other gives.
class Glass:
	extends Control

	var _net: ArrayMesh = null
	var _for: Vector4 = Vector4.ZERO

	func _draw() -> void:
		if _net != null:
			draw_mesh(_net, null, Transform2D(0.0, size, 0.0, Vector2.ZERO))

	## win: the screen; tiny: the dots of the tiny picture
	func fit(win: Vector2, tiny: Vector2i) -> void:
		var q: Vector4 = Vector4(win.x, win.y, tiny.x, tiny.y)
		if q == _for:
			return
		_for = q
		var edge: float = 0.1 if win.x > win.y else 0.06
		# the ground begins to melt so far above the middle, and so far below (melts, in shaders/lens/lens)
		var tall: float = win.y / maxf(win.x, win.y) * 2.0
		_net = _weave(_steps(tiny.x, edge, edge, 12, 8), _steps(tiny.y, maxf(0.13, 0.5 - 0.4468 / tall), maxf(0.13, 0.5 - 0.5580 / tall), 28, 8))
		queue_redraw()

	## from one side to the other: `fine` steps on the dots until where it is sharp, `few` wide ones, and the same on the other side
	static func _steps(dots: int, first: float, last: float, fine: int, few: int) -> PackedFloat32Array:
		var a: PackedFloat32Array = PackedFloat32Array([0.0])
		var by: int = maxi(1, roundi(first * dots / fine))
		for k in range(0, dots, by):
			if (k + 0.5) / dots < first - 0.2 / dots:
				a.append((k + 0.5) / dots)
		for k in few + 1:
			a.append(lerpf(first, 1.0 - last, float(k) / few))
		by = maxi(1, roundi(last * dots / fine))
		var end: PackedFloat32Array = PackedFloat32Array()
		for k in range(0, dots, by):
			if (k + 0.5) / dots < last - 0.2 / dots:
				end.append(1.0 - (k + 0.5) / dots)
		end.reverse()
		a.append_array(end)
		a.append(1.0)
		return a

	static func _weave(x: PackedFloat32Array, y: PackedFloat32Array) -> ArrayMesh:
		var v: PackedVector2Array = PackedVector2Array()
		var idx: PackedInt32Array = PackedInt32Array()
		for j in y.size():
			for i in x.size():
				v.append(Vector2(x[i], y[j]))
				if i > 0 and j > 0:
					var k: int = j * x.size() + i
					var up: int = k - x.size()
					# each square is cut so that both of its halves look towards the middle
					idx.append_array(PackedInt32Array([up - 1, up, k - 1, up, k, k - 1]) if (x[i] <= 0.5) == (y[j] <= 0.5) else PackedInt32Array([up - 1, up, k, up - 1, k, k - 1]))
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_TEX_UV] = v
		a[Mesh.ARRAY_INDEX] = idx
		var m: ArrayMesh = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m
