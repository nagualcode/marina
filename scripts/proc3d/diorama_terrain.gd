class_name DioramaTerrain
extends Node3D
## Where one can walk. The half-tile grid comes baked with each place (PlaceArt); the story opens and closes parts of
## it, people stand in the way, and bridges, stairs and terraces say how high one stands. The ground itself is drawn
## by ArtStage: nothing here is seen.

const NAV_RES: int = 2

var place_key: String = ""
var map_w: int = 29
var map_h: int = 23

var _nav_w: int = 0
var _nav_h: int = 0
var _still: PackedByteArray = PackedByteArray()       ## as baked, before the story
var _more: Dictionary = {}
var _open: Dictionary = {}                             ## the flags the grid was last built with
var _crowd: Array[Vector3] = []                        ## x, z and how wide those who stand in the way are
var _hs: Vector3i = Vector3i.ZERO
var _hz: PackedFloat32Array = PackedFloat32Array()
var _high: float = 0.0
var _astar: AStarGrid2D = AStarGrid2D.new()


## the grid of a place on its own, without opening its art (the test suite walks on it)
func build_place(key: String, flags: Dictionary = {}) -> void:
	var ps: PackedScene = load("res://art/places/%s.scn" % key) as PackedScene
	if ps == null:
		push_error("No place called '%s'" % key)
		return
	var st: SceneState = ps.get_state()
	var v: Dictionary = {}
	for k in st.get_node_property_count(0):
		v[str(st.get_node_property_name(0, k))] = st.get_node_property_value(0, k)
	_take(key, v, flags)


func use_art(art: PlaceArt, flags: Dictionary) -> void:
	_take(art.key, {"size": art.size, "grid_size": art.grid_size, "grid_ok": art.grid_ok, "grid_more": art.grid_more, "heights_size": art.heights_size, "heights": art.heights}, flags)


func _take(key: String, v: Dictionary, flags: Dictionary) -> void:
	place_key = key
	var sz: Vector2 = v.get("size", Vector2(29, 23)) as Vector2
	map_w = int(sz.x)
	map_h = int(sz.y)
	var g: Vector2i = v["grid_size"] as Vector2i
	_nav_w = g.x
	_nav_h = g.y
	_still = v["grid_ok"] as PackedByteArray
	_more = v.get("grid_more", {}) as Dictionary
	_hs = v.get("heights_size", Vector3i.ZERO) as Vector3i
	_hz = v.get("heights", PackedFloat32Array()) as PackedFloat32Array
	_high = 0.0
	for h in _hz:
		_high = maxf(_high, h)
	_crowd.clear()
	_open = flags.duplicate()
	rebuild_nav()


## somebody, or something, stands here
func register_obstacle_circle(center: Vector2, radius: float) -> void:
	_crowd.append(Vector3(center.x, center.y, radius))


## whatever stood there was taken away (x, z, radius)
func forget_obstacle_circle(c: Vector3) -> void:
	_crowd.erase(c)
	rebuild_nav()


func clear_obstacles() -> void:
	_crowd.clear()


func set_flags(flags: Dictionary) -> void:
	_open = flags.duplicate()
	rebuild_nav()


func set_bridge_open(open: bool) -> void:
	_open["ponte_ok"] = open
	rebuild_nav()


func rebuild_nav() -> void:
	if _nav_w <= 0 or _nav_h <= 0:
		return
	var ok: PackedByteArray = _still.duplicate()
	for f: String in _more:
		if bool(_open.get(f, false)):
			for q: int in (_more[f] as PackedInt32Array):
				ok[q >> 1] = q & 1
	for c in _crowd:
		for j in range(maxi(0, floori((c.y - c.z) * NAV_RES)), mini(_nav_h, ceili((c.y + c.z) * NAV_RES))):
			for i in range(maxi(0, floori((c.x - c.z) * NAV_RES)), mini(_nav_w, ceili((c.x + c.z) * NAV_RES))):
				if Vector2((i + 0.5) / NAV_RES - c.x, (j + 0.5) / NAV_RES - c.y).length() < c.z:
					ok[j * _nav_w + i] = 0
	_astar.region = Rect2i(0, 0, _nav_w, _nav_h)
	_astar.cell_size = Vector2.ONE / float(NAV_RES)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.update()
	_astar.fill_solid_region(_astar.region, false)
	for k in ok.size():
		if ok[k] == 0:
			_astar.set_point_solid(Vector2i(k % _nav_w, k / _nav_w), true)


func _cell(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x * NAV_RES), floori(z * NAV_RES))


func _free(x: float, z: float) -> bool:
	var c: Vector2i = _cell(x, z)
	return _astar.is_in_boundsv(c) and not _astar.is_point_solid(c)


func is_walkable(pos: Vector3) -> bool:
	return _free(pos.x, pos.z)


## the middle of the nearest half tile one can stand on, or the place itself if it will do
func nearest_walkable(pos: Vector3, reach: float = 9.0) -> Vector3:
	if _free(pos.x, pos.z):
		return Vector3(pos.x, 0.0, pos.z)
	var c: Vector2i = _cell(pos.x, pos.z)
	var best: Vector3 = pos
	var bd: float = INF
	for r in range(1, ceili(reach * NAV_RES) + 1):
		if bd < INF and float(r - 1) / NAV_RES > bd:
			break
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				if maxi(absi(i), absi(j)) != r:
					continue
				var q: Vector2i = c + Vector2i(i, j)
				if not _astar.is_in_boundsv(q) or _astar.is_point_solid(q):
					continue
				var p: Vector3 = Vector3((q.x + 0.5) / NAV_RES, 0.0, (q.y + 0.5) / NAV_RES)
				var d: float = Vector2(p.x - pos.x, p.z - pos.z).length()
				if d < bd:
					bd = d
					best = p
	return best


## a way there, with only the corners that are needed
func find_path(from_pos: Vector3, to_pos: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	var a: Vector3 = nearest_walkable(from_pos)
	var b: Vector3 = nearest_walkable(to_pos)
	var ca: Vector2i = _cell(a.x, a.z)
	var cb: Vector2i = _cell(b.x, b.z)
	if not _astar.is_in_boundsv(ca) or not _astar.is_in_boundsv(cb):
		return out
	var ids: Array[Vector2i] = _astar.get_id_path(ca, cb, true)
	if ids.is_empty():
		return out
	var pts: PackedVector3Array = PackedVector3Array()
	for q in ids:
		pts.append(Vector3((q.x + 0.5) / NAV_RES, 0.0, (q.y + 0.5) / NAV_RES))
	if ids[ids.size() - 1] == cb:
		pts[pts.size() - 1] = Vector3(b.x, 0.0, b.z)
	var at: Vector3 = Vector3(from_pos.x, 0.0, from_pos.z)
	var k: int = 0
	if pts.size() == 1:
		out.append(pts[0])
	while k < pts.size() - 1:
		var m: int = pts.size() - 1
		while m > k + 1 and not _clear(at, pts[m]):
			m -= 1
		out.append(pts[m])
		at = pts[m]
		k = m
	return out


func _clear(a: Vector3, b: Vector3) -> bool:
	var n: int = ceili(Vector2(b.x - a.x, b.z - a.z).length() / 0.15)
	for k in range(1, n):
		var p: Vector3 = a.lerp(b, float(k) / float(n))
		if not (_free(p.x, p.z) and _free(p.x + 0.14, p.z) and _free(p.x - 0.14, p.z) and _free(p.x, p.z + 0.14) and _free(p.x, p.z - 0.14)):
			return false
	return true


## how high one stands there: on the bridge, on the stairs, on a terrace
func get_ground_y(x: float, z: float) -> float:
	if _hz.is_empty():
		return 0.0
	var u: float = clampf(x * _hs.z, 0.0, _hs.x - 1.001)
	var v: float = clampf(z * _hs.z, 0.0, _hs.y - 1.001)
	var i: int = int(u)
	var j: int = int(v)
	var fu: float = u - i
	var fv: float = v - j
	var k: int = j * _hs.x + i
	return lerpf(lerpf(_hz[k], _hz[k + 1], fu), lerpf(_hz[k + _hs.x], _hz[k + _hs.x + 1], fu), fv)


## what a finger touches, whatever level it sees first
func pick(cam: Camera3D, screen_pos: Vector2) -> Variant:
	var o: Vector3 = cam.project_ray_origin(screen_pos)
	var d: Vector3 = cam.project_ray_normal(screen_pos)
	if d.y > -0.01:
		return null
	var y: float = _high
	while y > 0.03:
		var p: Vector3 = o + d * ((y - o.y) / d.y)
		if get_ground_y(p.x, p.z) >= y - 0.05:
			return p
		y -= 0.07
	return o + d * (-o.y / d.y)
