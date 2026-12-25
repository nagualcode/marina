class_name DioramaCamera
extends Node3D
## The camera of the diorama: slanted across the tiles, gentle perspective at any distance. It follows Marina, comes
## closer when she stops or talks, stands back when she goes far, and leans towards what can be done nearby.

const HW: float = 32.0            ## flat measures of the web version: a tile is 64 dots wide and 40 high
const HH: float = 20.0
const LIFT: float = 35.327        ## dots of a tile of height

@onready var camera: Camera3D = Camera3D.new()

var target_pos: Vector3 = Vector3(13.5, 0.4, 10.5)
var follow_target: Node3D = null
var follow_enabled: bool = true
var focus_pos: Vector3 = Vector3.ZERO
var focus_active: bool = false
var walking: bool = false          ## told by the world: she is on her way
var heading: Vector3 = Vector3.ZERO
var way_left: float = 0.0          ## how far she still has to go
var talking: bool = false
var talk_with: Node3D = null
var talk_height: float = 0.0       ## how much of the screen the words take (canvas dots)
var interest: PackedVector3Array = PackedVector3Array()    ## what can be done nearby
var bounds: Dictionary = {}        ## x0, x1, y0, y1 in flat measures
var is_city: bool = false
var zoom_user: float = 1.0
var stage: ArtStage = null
var bounds_min: Vector2 = Vector2(2.0, 2.0)
var bounds_max: Vector2 = Vector2(27.0, 21.0)

var _c: Vector2 = Vector2.ZERO     ## the middle of the picture, flat
var _s: float = 1.86               ## dots to a dot
var _k_focus: float = 1.0
var _k_rest: float = 1.0
var _lean: Vector2 = Vector2.ZERO
var _posed: bool = false
var _held: bool = false            ## a finger moved the picture: it stays there until she walks again
var _slide: Vector2 = Vector2.ZERO
var _dlg: float = 0.0
var _shake_amp: float = 0.0
var _shake_t: float = 0.0
var _shake_dur: float = 0.0
var _screen: Vector2 = Vector2(375, 667)    ## the screen in points
var _per: float = 1.92                       ## canvas dots to a point


func _ready() -> void:
	process_priority = 80          # once everybody has moved, and just before the stage is lit
	camera.current = true
	camera.cull_mask &= ~(ArtStage.STILL | ArtStage.MOVES)      # what only throws a shadow is there for the sun
	add_child(camera)
	PaceManager.layout_changed.connect(_on_layout_changed)
	_on_layout_changed(PaceManager.layout_info)
	_c = flat(target_pos)
	_apply()


static func flat(p: Vector3) -> Vector2:
	return Vector2((p.x - p.z) * HW, (p.x + p.z) * HH - p.y * LIFT)


static func unflat(c: Vector2) -> Vector3:
	var a: float = c.x / HW
	var b: float = c.y / HH
	return Vector3((a + b) * 0.5, 0.0, (b - a) * 0.5)


func _on_layout_changed(_info: Dictionary) -> void:
	var canvas: Vector2 = get_viewport().get_visible_rect().size
	var win: Vector2 = Vector2(DisplayServer.window_get_size())
	var k: float = PaceManager.dots_to_point(win)
	_screen = win / k if win.x > 0.0 and win.y > 0.0 else canvas / 1.92
	_per = canvas.x / maxf(1.0, _screen.x)
	_limit()


## how big things are by default: on an upright phone the width decides, on a lying one the height does
func base_scale() -> float:
	if _screen.y > _screen.x * 1.05:
		return clampf(_screen.x / 375.0 * 1.86, 1.6, 3.6)
	return clampf(_screen.y / 375.0 * 1.56, 1.34, 3.6)


## how many real dots a tile takes at the usual distance, as sharp as this device can paint the place
func dots_to_tile() -> float:
	var win: Vector2 = Vector2(DisplayServer.window_get_size())
	return base_scale() * ArtStage.S3 * PaceManager.dots_to_point(win) * PaceManager.world_scale(win)


func _range() -> Vector2:
	var lo: float = base_scale() * 0.34
	if not bounds.is_empty():
		var w: float = float(bounds["x1"]) - float(bounds["x0"])
		var h: float = float(bounds["y1"]) - float(bounds["y0"])
		lo = maxf(lo, minf(_screen.x / (w + 60.0), _screen.y / (h + 60.0)))
		if is_city:
			lo = maxf(lo, maxf(_screen.x / (w * 1.5), _screen.y / (h * 1.3)))
	return Vector2(lo, maxf(lo, base_scale() * 2.1))


func _limit() -> void:
	var r: Vector2 = _range()
	_s = clampf(_s, r.x, r.y)
	if bounds.is_empty():
		return
	var hw: float = _screen.x * 0.5 / _s * 0.42
	var hh: float = _screen.y * 0.5 / _s * 0.42
	var x0: float = bounds["x0"]
	var x1: float = bounds["x1"]
	var y0: float = bounds["y0"]
	var y1: float = bounds["y1"]
	_c.x = (x0 + x1) * 0.5 if x0 + hw > x1 - hw else clampf(_c.x, x0 + hw, x1 - hw)
	_c.y = (y0 + y1) * 0.5 if y0 + hh > y1 - hh else clampf(_c.y, y0 + hh, y1 - hh)


## the old measure of the project: 19 is the usual distance, less is closer
func set_zoom_distance(dist: float, instant: bool = false) -> void:
	_k_rest = 19.0 / maxf(4.0, dist)
	if instant:
		zoom_user = 1.0
		_held = false
		_slide = Vector2.ZERO
		_lean = Vector2.ZERO
		_dlg = 0.0
		_s = base_scale() * _k_rest
		_c = flat(target_pos + Vector3(0, 0.6, 0))
		_limit()
		_apply()


## two fingers, or the wheel: what is under them stays under them
func zoom_at(screen_pos: Vector2, factor: float, moved: Vector2 = Vector2.ZERO) -> void:
	var r: Vector2 = _range()
	var p: Vector2 = (screen_pos - get_viewport().get_visible_rect().size * 0.5) / _per
	var s1: float = clampf(_s * factor, r.x, r.y)
	_c += (p - moved / _per) / _s - p / s1
	_s = s1
	zoom_user = clampf(_s / base_scale(), 0.4, 2.0)
	_held = true
	_limit()


## keys: closer or further, and she stays in the middle
func zoom_step(factor: float) -> void:
	var r: Vector2 = _range()
	var s1: float = clampf(_s * factor, r.x, r.y)
	zoom_user = clampf(zoom_user * s1 / _s, 0.34, 2.1)
	_s = s1
	_limit()


func zoom_by(factor: float) -> void:
	zoom_at(get_viewport().get_visible_rect().size * 0.5, 1.0 / maxf(0.01, factor))


func pan_screen_delta(screen_delta: Vector2) -> void:
	_c -= screen_delta / _per / _s
	_held = true
	_slide = Vector2.ZERO
	_limit()


## the finger let go while it was moving (canvas dots a second): the picture glides on for a moment
func fling(v: Vector2) -> void:
	if v.length() / _per > 120.0:
		_slide = v / _per


func reset_pan() -> void:
	_held = false
	_slide = Vector2.ZERO


func focus_on(pos: Vector3, dist: float = 16.5) -> void:
	focus_active = true
	focus_pos = pos
	_k_focus = 19.0 / maxf(4.0, dist)
	reset_pan()


func resume_follow(dist: float = -1.0) -> void:
	focus_active = false
	reset_pan()
	if dist > 0.0:
		_k_rest = 19.0 / dist


## puts a point of the world at a point of the screen (canvas dots), at this scale: for pages where nobody walks
func pose(p: Vector3, scale: float, at: Vector2, delta: float = 0.0) -> void:
	_posed = true
	_s = scale
	var off: Vector2 = (at - get_viewport().get_visible_rect().size * 0.5) / _per / _s
	var c: Vector2 = flat(p) - off
	_c = c if delta <= 0.0 or _c.distance_to(c) > 60.0 else _c.lerp(c, 1.0 - exp(-delta * 4.0))


func shake(amp: float = 0.22, dur: float = 0.25) -> void:
	_shake_amp = amp
	_shake_dur = dur
	_shake_t = 0.0


func project_ray_to_ground(screen_pos: Vector2, ground_y: float = 0.0) -> Variant:
	return Plane(Vector3.UP, ground_y).intersects_ray(camera.project_ray_origin(screen_pos), camera.project_ray_normal(screen_pos))


func to_screen(p: Vector3) -> Vector2:
	return camera.unproject_position(p)


## where the picture wants to be, and how close
func _wish(delta: float) -> Vector3:
	var t: Vector3 = target_pos
	var k: float = 1.03
	if is_instance_valid(follow_target) and follow_enabled:
		t = follow_target.global_position
	var her: bool = follow_target is VinylCharacter
	var lean: Vector2 = Vector2.ZERO
	if focus_active:
		var f: Vector2 = flat(focus_pos)
		return Vector3(f.x, f.y, base_scale() * _k_focus)
	if not her:
		k = 0.92
	elif talking:
		k = 1.16
	else:
		if way_left > 5.0:
			k = 0.9
		elif walking:
			k = 1.0
		var w: float = 0.0
		var near: float = INF
		var far: Vector2 = Vector2.ZERO
		for q in interest:
			var d: Vector2 = Vector2(q.x - t.x, q.z - t.z)
			var l: float = d.length()
			lean += d * (1.0 - l / 5.2)
			w += 1.0
			if l < near:
				near = l
				far = d
		if w > 0.0:
			lean = lean / w * 0.34
			var need: float = minf(_screen.x * 0.4 / maxf(1.0, absf(far.x - far.y) * HW), _screen.y * 0.36 / maxf(1.0, absf(far.x + far.y) * HH))
			if need < base_scale() * k:
				k = maxf(0.84, need / base_scale())
	_lean = _lean.lerp(lean, 1.0 - exp(-delta * 1.6))
	var p: Vector3 = t + Vector3(_lean.x, 0.592, _lean.y)
	if walking:
		p += heading * 0.95
	if talking and is_instance_valid(talk_with) and talk_with != follow_target:
		var m: Vector3 = talk_with.global_position
		if Vector2(m.x - t.x, m.z - t.z).length() < 5.0:
			p = Vector3((t.x + m.x) * 0.5, t.y + 0.592, (t.z + m.z) * 0.5)
	var c: Vector2 = flat(p)
	return Vector3(c.x, c.y, base_scale() * k * _k_rest * zoom_user)


func _process(delta: float) -> void:
	if _shake_t < _shake_dur:
		_shake_t += delta
	if _posed:
		pass
	elif _slide != Vector2.ZERO:
		_c -= _slide * delta / _s
		_slide *= exp(-delta * 4.4)
		if _slide.length() < 12.0:
			_slide = Vector2.ZERO
		_limit()
	elif not _held:
		var w: Vector3 = _wish(delta)
		var k: float = 1.0 - exp(-delta * (3.4 if walking else 2.4))
		var up: float = (talk_height + 20.0) * 0.5 / _per / _s if talking and talk_height > 0.0 else 0.0
		_dlg += (up - _dlg) * minf(1.0, delta * 4.0)
		# (the last tenth of a dot is not worth the way: a camera that really stands still asks for nothing)
		var way: Vector2 = Vector2(w.x, w.y + _dlg) - _c
		if way.length_squared() * _s * _s > 0.015:
			_c += way * k
		if absf(w.z / _s - 1.0) > 0.0004:
			_s *= exp(log(w.z / _s) * (1.0 - exp(-delta * (2.6 if focus_active else 1.15))))
		_limit()
	_apply()


func _apply() -> void:
	if camera == null or not camera.is_inside_tree():
		return
	var c: Vector2 = _c
	if _shake_t < _shake_dur:
		c.x += sin(_shake_t * 47.0) * _shake_amp * 22.0 * (1.0 - _shake_t / _shake_dur) / _s
	target_pos = unflat(c)
	if stage != null:
		stage.aim(camera, target_pos, ArtStage.S3 * _s, _screen)
