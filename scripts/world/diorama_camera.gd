class_name DioramaCamera
extends Node3D
## Elevated miniature-diorama camera with aspect-aware framing, pan, pinch-zoom & smooth follow.

@onready var camera: Camera3D = Camera3D.new()

var target_pos: Vector3 = Vector3(13.5, 0.4, 10.5)
var follow_target: Node3D = null
var follow_enabled: bool = true
var pan_offset: Vector3 = Vector3.ZERO
var focus_pos: Vector3 = Vector3.ZERO
var focus_active: bool = false

var distance: float = 20.5
var target_distance: float = 20.5
var min_distance: float = 11.5
var max_distance: float = 34.0
var pitch_deg: float = -38.0
var yaw_deg: float = 0.0
var base_fov: float = 28.0

var bounds_min: Vector2 = Vector2(2.0, 2.0)
var bounds_max: Vector2 = Vector2(27.0, 21.0)

var _shake_amp: float = 0.0
var _shake_dur: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	camera.fov = base_fov
	camera.near = 1.0
	camera.far = 180.0
	camera.current = true
	add_child(camera)
	PaceManager.layout_changed.connect(_on_layout_changed)
	_on_layout_changed(PaceManager.layout_info)
	_apply_transform(true)


func _on_layout_changed(info: Dictionary) -> void:
	var is_portrait: bool = bool(info.get("is_portrait", true))
	var sz: Vector2 = info.get("size", Vector2(720.0, 1280.0)) as Vector2
	var aspect: float = sz.x / maxf(1.0, sz.y)
	if is_portrait:
		# Pull back slightly on tall narrow screens so horizontal diorama stays generously framed
		var tall_k: float = clampf(0.75 / maxf(0.42, aspect), 1.0, 1.45)
		min_distance = 13.0 * tall_k
		max_distance = 36.0 * tall_k
		base_fov = 31.0
	else:
		min_distance = 11.0
		max_distance = 32.0
		base_fov = 28.0
	camera.fov = base_fov
	target_distance = clampf(target_distance, min_distance, max_distance)


func set_zoom_distance(dist: float, instant: bool = false) -> void:
	target_distance = clampf(dist, min_distance, max_distance)
	if instant:
		distance = target_distance
		_apply_transform(true)


func zoom_by(factor: float) -> void:
	target_distance = clampf(target_distance * factor, min_distance, max_distance)


func pan_screen_delta(screen_delta: Vector2) -> void:
	# Convert screen pixels to ground XZ offset aligned with camera yaw
	var k: float = distance * 0.00145
	var right: Vector3 = Vector3(cos(deg_to_rad(yaw_deg)), 0.0, -sin(deg_to_rad(yaw_deg)))
	var fwd: Vector3 = Vector3(-sin(deg_to_rad(yaw_deg)), 0.0, -cos(deg_to_rad(yaw_deg)))
	pan_offset -= right * screen_delta.x * k
	pan_offset += fwd * screen_delta.y * k * 1.35
	pan_offset.x = clampf(pan_offset.x, -11.0, 11.0)
	pan_offset.z = clampf(pan_offset.z, -9.0, 9.0)


func reset_pan() -> void:
	pan_offset = Vector3.ZERO


func focus_on(pos: Vector3, dist: float = 16.5) -> void:
	focus_active = true
	focus_pos = pos
	target_distance = clampf(dist, min_distance, max_distance)


func resume_follow(dist: float = -1.0) -> void:
	focus_active = false
	pan_offset = Vector3.ZERO
	if dist > 0.0:
		target_distance = clampf(dist, min_distance, max_distance)


func shake(amp: float = 0.22, dur: float = 0.25) -> void:
	_shake_amp = amp
	_shake_dur = dur


func project_ray_to_ground(screen_pos: Vector2, ground_y: float = 0.0) -> Variant:
	var orig: Vector3 = camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera.project_ray_normal(screen_pos)
	var plane: Plane = Plane(Vector3.UP, ground_y)
	return plane.intersects_ray(orig, dir)


func _process(delta: float) -> void:
	var desired: Vector3 = target_pos
	if focus_active:
		desired = focus_pos
	elif follow_enabled and is_instance_valid(follow_target):
		desired = follow_target.global_position + pan_offset
	desired.x = clampf(desired.x, bounds_min.x, bounds_max.x)
	desired.z = clampf(desired.z, bounds_min.y, bounds_max.y)
	desired.y = 0.55

	var smooth: float = minf(1.0, delta * 5.2)
	target_pos = target_pos.lerp(desired, smooth)
	distance = lerpf(distance, target_distance, minf(1.0, delta * 6.5))

	if _shake_dur > 0.0:
		_shake_dur = maxf(0.0, _shake_dur - delta)

	_apply_transform(false)


func _apply_transform(_instant: bool) -> void:
	var p_rad: float = deg_to_rad(pitch_deg)
	var y_rad: float = deg_to_rad(yaw_deg)
	var off: Vector3 = Vector3(
		sin(y_rad) * cos(p_rad) * distance,
		-sin(p_rad) * distance,
		cos(y_rad) * cos(p_rad) * distance
	)
	var sh_off: Vector3 = Vector3.ZERO
	if _shake_dur > 0.0:
		sh_off = Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0), 0.0) * _shake_amp
	camera.global_position = target_pos + off + sh_off
	camera.look_at(target_pos + sh_off, Vector3.UP)
