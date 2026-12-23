class_name DioramaTerrain
extends Node3D
## Procedural layered-cake diorama ground, painted walkways, animated water, and A* navigation grid.

const GROUND_SHADER: Shader = preload("res://shaders/diorama_ground.gdshader")
const WATER_SHADER: Shader = preload("res://shaders/toy_water.gdshader")

const NAV_RES: int = 2 # Sub-tile resolution for crisp pathfinding around houses and trees
const CLIFF_DEPTH: float = 1.45
const WATER_Y: float = -0.34

# Vila Ventania palette ported faithfully from prototype index.html
const VILA_COLORS: Dictionary = {
	"g": Color("#9be06b"),
	"g2": Color("#8cd45d"),
	"m": Color("#82cc5e"),
	"m2": Color("#75c054"),
	"f": Color("#9ee470"),
	"s": Color("#f7e4b0"),
	"p": Color("#e5d7be"),
	"p2": Color("#e4d7bf"),
	"path": Color("#ebd098"),
	"path_edge": Color("#caa362"),
	"soil_top": Color("#e5ad70"),
	"soil_mid": Color("#cb8a4d"),
	"soil_bot": Color("#a6693b"),
	"sea_shallow": Color("#46c2e8"),
	"sea_deep": Color("#2489c9"),
}

var map_w: int = 29
var map_h: int = 23
var tile_map: PackedStringArray = PackedStringArray()
var paths: Array = []

var _nav_w: int = 0
var _nav_h: int = 0
var _astar: AStarGrid2D = AStarGrid2D.new()
var _blocked_static: Array[Rect2] = []
var _bridge_rect: Rect2 = Rect2(13.65, 16.05, 1.25, 3.25)
var _bridge_open: bool = false
var _height_field: PackedFloat32Array = PackedFloat32Array()
var _hf_w: int = 0
var _hf_h: int = 0


func build_vila(bridge_repaired: bool = false) -> void:
	map_w = 29
	map_h = 23
	_bridge_open = bridge_repaired

	# Exact Vila Ventania map ops from prototype index.html lines 1648-1651
	var ops: Array = [
		["blob", 14.5, 11.2, 14.6, 11.6, "g", 0.05],
		["blob", 3.5, 4.0, 4.2, 4.2, "g", 0.0],
		["blob", 25.5, 4.5, 4.0, 4.0, "g", 0.0],
		["blob", 24.0, 19.0, 5.0, 3.2, "g", 0.0],
		["blob", 5.0, 19.0, 5.5, 3.3, "g", 0.0],
		["blob", 22.4, 5.0, 4.4, 3.4, "m", 0.0],
		["blob", 2.2, 13.2, 2.6, 3.0, "m", 0.0],
		["line", [Vector2(-1, 17.7), Vector2(5, 17.3), Vector2(10, 18.0), Vector2(14, 17.5), Vector2(19, 17.1), Vector2(24, 17.7), Vector2(30, 17.4)], 1.65, "w"],
		["coast", "s", 1, "gm", 18.6],
		["blob", 14.6, 10.2, 3.3, 3.0, "p", 0.0],
		["spray", "f", "g", 0.07],
		["blob", 4.2, 8.2, 2.2, 0.9, "f", 0.0],
	]

	# Exact Vila Ventania path polylines from prototype index.html lines 1652-1653
	paths = [
		[Vector2(6.3, 5.2), Vector2(8.4, 7.2), Vector2(11.2, 8.4), Vector2(12.4, 9.1)],
		[Vector2(11.1, 7.9), Vector2(11.4, 8.5)],
		[Vector2(17.6, 8.1), Vector2(16.6, 9.0)],
		[Vector2(16.9, 10.2), Vector2(21.0, 9.9), Vector2(25.0, 9.4), Vector2(28.6, 9.6)],
		[Vector2(14.4, 12.6), Vector2(14.3, 15.4), Vector2(14.25, 16.2)],
		[Vector2(14.25, 18.9), Vector2(14.2, 20.6), Vector2(14.1, 22.6)],
		[Vector2(12.6, 11.4), Vector2(11.6, 12.1)],
		[Vector2(14.3, 14.0), Vector2(12.4, 14.9)],
		[Vector2(16.5, 12.1), Vector2(19.2, 13.6), Vector2(22.5, 14.5), Vector2(24.1, 13.9)],
		[Vector2(21.0, 9.9), Vector2(22.1, 7.3), Vector2(22.7, 5.9)],
		[Vector2(8.4, 7.2), Vector2(7.6, 9.9)],
	]

	tile_map = _paint_grid(map_w, map_h, ops, 1 * 31 + 5)
	_build_height_and_mesh()
	_build_water_mesh()
	_init_nav()


func _hash01(x: float, y: float, seed_v: int) -> float:
	var n: float = sin(x * 127.1 + y * 311.7 + float(seed_v) * 74.7) * 43758.5453123
	return n - floorf(n)


func _paint_grid(w: int, h: int, ops: Array, seed_v: int) -> PackedStringArray:
	var cells: PackedStringArray = PackedStringArray()
	cells.resize(w * h)
	for idx in (w * h):
		cells[idx] = "."

	for op in ops:
		var oa: Array = op as Array
		var kind: String = str(oa[0])
		if kind == "blob":
			var cx: float = float(oa[1])
			var cz: float = float(oa[2])
			var rx: float = float(oa[3])
			var rz: float = float(oa[4])
			var ch: String = str(oa[5])
			var wob: float = float(oa[6]) if oa.size() > 6 else 0.0
			for j in h:
				for i in w:
					var px: float = float(i) + 0.5
					var pz: float = float(j) + 0.5
					var d: float = Vector2((px - cx) / rx, (pz - cz) / rz).length()
					if wob > 0.0:
						d += (_hash01(float(i), float(j), seed_v) - 0.5) * wob * 2.0
					if d <= 1.0:
						cells[j * w + i] = ch
		elif kind == "line":
			var pts: Array = oa[1] as Array
			var rad: float = float(oa[2])
			var ch: String = str(oa[3])
			for j in h:
				for i in w:
					var p: Vector2 = Vector2(float(i) + 0.5, float(j) + 0.5)
					for k in (pts.size() - 1):
						var a: Vector2 = pts[k] as Vector2
						var b: Vector2 = pts[k + 1] as Vector2
						if _dist_to_seg(p, a, b) <= rad:
							cells[j * w + i] = ch
							break
		elif kind == "coast":
			var y_min: float = float(oa[4])
			var allow: String = str(oa[3])
			var ch: String = str(oa[1])
			for j in h:
				if float(j) + 0.5 > y_min:
					for i in w:
						var cur: String = cells[j * w + i]
						if allow.contains(cur):
							var prev_ch: String = cells[(j - 1) * w + i] if j > 0 else "."
							if prev_ch == "w" or j >= h - 2 or _hash01(float(i), float(j), seed_v + 9) > 0.58:
								cells[j * w + i] = ch
		elif kind == "spray":
			var ch: String = str(oa[1])
			var on_ch: String = str(oa[2])
			var prob: float = float(oa[3])
			for j in h:
				for i in w:
					if cells[j * w + i] == on_ch and _hash01(float(i), float(j), seed_v + 17) < prob:
						cells[j * w + i] = ch

	var out: PackedStringArray = PackedStringArray()
	out.resize(h)
	for j in h:
		var line: String = ""
		for i in w:
			line += cells[j * w + i]
		out[j] = line
	return out


func _dist_to_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var l2: float = ab.length_squared()
	if l2 < 1e-6:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _tile_at(i: int, j: int) -> String:
	if i < 0 or j < 0 or i >= map_w or j >= map_h:
		return "."
	return tile_map[j].substr(i, 1)


func is_land_tile(i: int, j: int) -> bool:
	var c: String = _tile_at(i, j)
	return c != "." and c != "w"


func _sample_land_mask(x: float, z: float) -> float:
	var i: int = int(floorf(x))
	var j: int = int(floorf(z))
	if i < 0 or j < 0 or i >= map_w or j >= map_h:
		return 0.0
	var c: String = _tile_at(i, j)
	return 1.0 if (c != "." and c != "w") else 0.0


func _sample_river_dist(x: float, z: float) -> float:
	var river_pts: Array[Vector2] = [
		Vector2(-1, 17.7), Vector2(5, 17.3), Vector2(10, 18.0),
		Vector2(14, 17.5), Vector2(19, 17.1), Vector2(24, 17.7), Vector2(30, 17.4),
	]
	var p: Vector2 = Vector2(x, z)
	var best: float = 99.0
	for k in (river_pts.size() - 1):
		best = minf(best, _dist_to_seg(p, river_pts[k], river_pts[k + 1]))
	return best


func _sample_path_dist(x: float, z: float) -> float:
	var p: Vector2 = Vector2(x, z)
	var best: float = 99.0
	for line in paths:
		var la: Array = line as Array
		for k in (la.size() - 1):
			best = minf(best, _dist_to_seg(p, la[k] as Vector2, la[k + 1] as Vector2))
	return best


func _build_height_and_mesh() -> void:
	# Smooth land heightfield at 2 samples/tile for clean rounded toy coasts & layered cake cliffs
	var sub: int = 2
	var pad: int = 2
	var gw: int = (map_w + pad * 2) * sub
	var gh: int = (map_h + pad * 2) * sub
	_hf_w = gw + 1
	_hf_h = gh + 1
	var mask: PackedFloat32Array = PackedFloat32Array()
	mask.resize(_hf_w * _hf_h)
	for gz in _hf_h:
		var z: float = float(gz) / float(sub) - float(pad)
		for gx in _hf_w:
			var x: float = float(gx) / float(sub) - float(pad)
			var m: float = _sample_land_mask(x, z)
			mask[gz * _hf_w + gx] = m

	# Box-blur twice for organically rounded coastlines like the prototype's smooth contours
	var blurred: PackedFloat32Array = mask.duplicate()
	var tmp: PackedFloat32Array = PackedFloat32Array()
	tmp.resize(_hf_w * _hf_h)
	for _pass in 2:
		for gz in _hf_h:
			for gx in _hf_w:
				var acc: float = 0.0
				var cnt: float = 0.0
				for dx in range(-2, 3):
					var xx: int = clampi(gx + dx, 0, _hf_w - 1)
					acc += blurred[gz * _hf_w + xx]
					cnt += 1.0
				tmp[gz * _hf_w + gx] = acc / cnt
		for gz in _hf_h:
			for gx in _hf_w:
				var acc: float = 0.0
				var cnt: float = 0.0
				for dz in range(-2, 3):
					var zz: int = clampi(gz + dz, 0, _hf_h - 1)
					acc += tmp[zz * _hf_w + gx]
					cnt += 1.0
				blurred[gz * _hf_w + gx] = acc / cnt

	# Build smooth vertical height profile (flat top at y=0, beveled layered cliff dropping to -CLIFF_DEPTH)
	_height_field.resize(_hf_w * _hf_h)
	var colors: PackedColorArray = PackedColorArray()
	colors.resize(_hf_w * _hf_h)
	var verts: PackedVector3Array = PackedVector3Array()
	verts.resize(_hf_w * _hf_h)

	for gz in _hf_h:
		var z: float = float(gz) / float(sub) - float(pad)
		for gx in _hf_w:
			var x: float = float(gx) / float(sub) - float(pad)
			var idx: int = gz * _hf_w + gx
			var m: float = blurred[idx]
			# Subtle hill contour for windmill/northwest corners (purely visual softness)
			var h_val: float
			if m >= 0.56:
				h_val = 0.0
			elif m >= 0.20:
				var t: float = (0.56 - m) / 0.36
				h_val = -CLIFF_DEPTH * (t * t * 0.72)
			else:
				h_val = -CLIFF_DEPTH
			_height_field[idx] = h_val
			verts[idx] = Vector3(x, h_val, z)
			colors[idx] = _compute_ground_color(x, z, m, h_val)

	# Compute smooth normals & indices (CW outward winding for Godot!)
	var normals: PackedVector3Array = PackedVector3Array()
	normals.resize(_hf_w * _hf_h)
	for gz in _hf_h:
		for gx in _hf_w:
			var xm: int = maxi(0, gx - 1)
			var xp: int = mini(_hf_w - 1, gx + 1)
			var zm: int = maxi(0, gz - 1)
			var zp: int = mini(_hf_h - 1, gz + 1)
			var dx_h: float = _height_field[gz * _hf_w + xp] - _height_field[gz * _hf_w + xm]
			var dz_h: float = _height_field[zp * _hf_w + gx] - _height_field[zm * _hf_w + gx]
			normals[gz * _hf_w + gx] = Vector3(-dx_h, 1.0, -dz_h).normalized()

	var indices: PackedInt32Array = PackedInt32Array()
	for gz in gh:
		for gx in gw:
			var a: int = gz * _hf_w + gx
			var b: int = a + 1
			var c: int = a + _hf_w + 1
			var d: int = a + _hf_w
			# Skip deep seabed quads far outside island to save triangles
			if _height_field[a] < -1.42 and _height_field[b] < -1.42 and _height_field[c] < -1.42 and _height_field[d] < -1.42:
				continue
			# Godot CW winding facing +Y: (c - a).cross(b - a) points +Y when a=(0,0), d=(0,1), c=(1,1), b=(1,0)
			# Wait: (d - a) x (b - a) = +Z x +X = +Y! So tri(a, b, d) -> (d-a)x(b-a) = +Y!
			indices.append(a)
			indices.append(b)
			indices.append(d)
			indices.append(b)
			indices.append(c)
			indices.append(d)

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = GROUND_SHADER
	mat.set_shader_parameter("gloss", 0.14)

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "GroundMesh"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)


func _compute_ground_color(x: float, z: float, land_m: float, h_val: float) -> Color:
	var c_soil_top: Color = VILA_COLORS["soil_top"] as Color
	var c_soil_mid: Color = VILA_COLORS["soil_mid"] as Color
	var c_soil_bot: Color = VILA_COLORS["soil_bot"] as Color

	if h_val < -0.14:
		var t: float = clampf(-h_val / CLIFF_DEPTH, 0.0, 1.0)
		if t < 0.38:
			return c_soil_top.lerp(c_soil_mid, t / 0.38)
		return c_soil_mid.lerp(c_soil_bot, (t - 0.38) / 0.62)

	# Base tile ground color
	var ti: int = clampi(int(floorf(x)), 0, map_w - 1)
	var tj: int = clampi(int(floorf(z)), 0, map_h - 1)
	var ch: String = _tile_at(ti, tj)
	var base: Color = VILA_COLORS["g"] as Color
	match ch:
		"m":
			base = VILA_COLORS["m"] as Color
		"f":
			base = VILA_COLORS["f"] as Color
		"s":
			base = VILA_COLORS["s"] as Color
		"p":
			base = VILA_COLORS["p"] as Color
		"w":
			base = c_soil_top
		".":
			base = VILA_COLORS["g2"] as Color

	# Smooth cobblestone plaza circle around the fountain (14.6, 10.2)
	var dp: float = Vector2(x - 14.6, z - 10.2).length()
	if dp < 3.4:
		var p_mix: float = 1.0 - smoothstep(2.55, 3.35, dp)
		base = base.lerp(VILA_COLORS["p"] as Color, p_mix)

	# Gentle sandy bank along the river edges
	var dr: float = _sample_river_dist(x, z)
	if dr < 2.25 and z > 15.0:
		var s_mix: float = 1.0 - smoothstep(1.55, 2.25, dr)
		base = base.lerp(VILA_COLORS["s"] as Color, s_mix * 0.52)

	# Warm dirt walkways with crisp light-ochre edge
	var d_path: float = _sample_path_dist(x, z)
	if d_path < 0.72:
		var edge_t: float = 1.0 - smoothstep(0.45, 0.72, d_path)
		var core_t: float = 1.0 - smoothstep(0.28, 0.48, d_path)
		base = base.lerp(VILA_COLORS["path_edge"] as Color, edge_t * 0.9)
		base = base.lerp(VILA_COLORS["path"] as Color, core_t)

	# Soft meadow lip right along top of cliffs
	if land_m < 0.72:
		var lip: float = smoothstep(0.45, 0.72, land_m)
		base = (c_soil_top as Color).lerp(base, lip)

	return base


func _build_water_mesh() -> void:
	# Wide sparkling turquoise sea plane surrounding the diorama + river channel with shoreline foam alpha
	var x0: float = -34.0
	var x1: float = float(map_w) + 34.0
	var z0: float = -34.0
	var z1: float = float(map_h) + 34.0
	var step: float = 0.75
	var nx: int = int(ceilf((x1 - x0) / step))
	var nz: int = int(ceilf((z1 - z0) / step))
	# Use denser mesh over the island & coarser far out? Keep compact uniform grid near island + outer skirt
	var verts: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	var indices: PackedInt32Array = PackedInt32Array()

	# Inner detailed water rectangle covering island + margins
	var ix0: float = -6.0
	var ix1: float = float(map_w) + 6.0
	var iz0: float = -6.0
	var iz1: float = float(map_h) + 6.0
	var inx: int = int(ceilf((ix1 - ix0) / step))
	var inz: int = int(ceilf((iz1 - iz0) / step))
	var rw: int = inx + 1
	verts.resize(rw * (inz + 1))
	normals.resize(rw * (inz + 1))
	colors.resize(rw * (inz + 1))

	for j in (inz + 1):
		var z: float = lerpf(iz0, iz1, float(j) / float(inz))
		for i in (inx + 1):
			var x: float = lerpf(ix0, ix1, float(i) / float(inx))
			var idx: int = j * rw + i
			verts[idx] = Vector3(x, WATER_Y, z)
			normals[idx] = Vector3.UP
			var shore: float = _estimate_shore_alpha(x, z)
			colors[idx] = Color(1.0, 1.0, 1.0, shore)

	for j in inz:
		for i in inx:
			var a: int = j * rw + i
			var b: int = a + 1
			var c: int = a + rw + 1
			var d: int = a + rw
			indices.append(a)
			indices.append(b)
			indices.append(d)
			indices.append(b)
			indices.append(c)
			indices.append(d)

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = WATER_SHADER
	mat.set_shader_parameter("shallow_color", VILA_COLORS["sea_shallow"] as Color)
	mat.set_shader_parameter("deep_color", VILA_COLORS["sea_deep"] as Color)

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "WaterMesh"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	# Large horizon sea skirt so camera never shows empty background edges
	var skirt_plane: PlaneMesh = PlaneMesh.new()
	skirt_plane.size = Vector2(220.0, 220.0)
	var skirt_mat: ShaderMaterial = ShaderMaterial.new()
	skirt_mat.shader = WATER_SHADER
	skirt_mat.set_shader_parameter("shallow_color", VILA_COLORS["sea_deep"] as Color)
	skirt_mat.set_shader_parameter("deep_color", Color("#2a9ad1"))
	var skirt: MeshInstance3D = MeshInstance3D.new()
	skirt.name = "SeaHorizon"
	skirt.mesh = skirt_plane
	skirt.material_override = skirt_mat
	skirt.position = Vector3(float(map_w) * 0.5, WATER_Y - 0.08, float(map_h) * 0.5)
	skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(skirt)
	# Suppress unused var warning
	if nx < 0 or nz < 0:
		pass


func _estimate_shore_alpha(x: float, z: float) -> float:
	# 1.0 near land shoreline, 0.0 in deep open sea
	var best: float = 0.0
	for dz in [-0.55, -0.28, 0.0, 0.28, 0.55]:
		for dx in [-0.55, -0.28, 0.0, 0.28, 0.55]:
			var m: float = _sample_land_mask(x + dx, z + dz)
			if m > 0.5:
				var d: float = Vector2(dx, dz).length()
				var s: float = clampf(1.0 - d / 0.62, 0.0, 1.0)
				if s > best:
					best = s
	return best


func get_ground_y(x: float, z: float) -> float:
	if _bridge_open and _bridge_rect.has_point(Vector2(x, z)):
		return 0.14
	return 0.0


func _init_nav() -> void:
	_nav_w = map_w * NAV_RES
	_nav_h = map_h * NAV_RES
	_astar.region = Rect2i(0, 0, _nav_w, _nav_h)
	_astar.cell_size = Vector2(1.0 / float(NAV_RES), 1.0 / float(NAV_RES))
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	rebuild_nav()


func register_obstacle_rect(rect: Rect2) -> void:
	_blocked_static.append(rect)


func register_obstacle_circle(center: Vector2, radius: float) -> void:
	_blocked_static.append(Rect2(center.x - radius, center.y - radius, radius * 2.0, radius * 2.0))


func set_bridge_open(open: bool) -> void:
	_bridge_open = open
	rebuild_nav()


func rebuild_nav() -> void:
	for j in _nav_h:
		var z: float = (float(j) + 0.5) / float(NAV_RES)
		for i in _nav_w:
			var x: float = (float(i) + 0.5) / float(NAV_RES)
			var solid: bool = _sample_land_mask(x, z) < 0.5
			if _bridge_open and _bridge_rect.has_point(Vector2(x, z)):
				solid = false
			if not solid:
				for r in _blocked_static:
					if r.has_point(Vector2(x, z)):
						solid = true
						break
			_astar.set_point_solid(Vector2i(i, j), solid)


func _world_to_cell(pos: Vector3) -> Vector2i:
	var cx: int = clampi(int(floorf(pos.x * float(NAV_RES))), 0, _nav_w - 1)
	var cz: int = clampi(int(floorf(pos.z * float(NAV_RES))), 0, _nav_h - 1)
	return Vector2i(cx, cz)


func _cell_to_world(cell: Vector2i) -> Vector3:
	var x: float = (float(cell.x) + 0.5) / float(NAV_RES)
	var z: float = (float(cell.y) + 0.5) / float(NAV_RES)
	return Vector3(x, get_ground_y(x, z), z)


func is_walkable(pos: Vector3) -> bool:
	var c: Vector2i = _world_to_cell(pos)
	return not _astar.is_point_solid(c)


func nearest_walkable(pos: Vector3) -> Vector3:
	var c: Vector2i = _world_to_cell(pos)
	if not _astar.is_point_solid(c):
		return Vector3(pos.x, get_ground_y(pos.x, pos.z), pos.z)
	for rad in range(1, 10):
		var best: Vector2i = c
		var best_d: float = 1e9
		for dj in range(-rad, rad + 1):
			for di in range(-rad, rad + 1):
				if absi(di) != rad and absi(dj) != rad:
					continue
				var nc: Vector2i = Vector2i(c.x + di, c.y + dj)
				if nc.x < 0 or nc.y < 0 or nc.x >= _nav_w or nc.y >= _nav_h:
					continue
				if not _astar.is_point_solid(nc):
					var d: float = Vector2(float(di), float(dj)).length_squared()
					if d < best_d:
						best_d = d
						best = nc
		if best_d < 1e8:
			return _cell_to_world(best)
	return Vector3(7.6, 0.0, 5.3)


func find_path(from_pos: Vector3, to_pos: Vector3) -> PackedVector3Array:
	var start_c: Vector2i = _world_to_cell(nearest_walkable(from_pos))
	var goal_c: Vector2i = _world_to_cell(nearest_walkable(to_pos))
	if start_c == goal_c:
		return PackedVector3Array([_cell_to_world(goal_c)])
	var id_path: Array[Vector2i] = _astar.get_id_path(start_c, goal_c)
	var out: PackedVector3Array = PackedVector3Array()
	for i in range(1, id_path.size()):
		out.append(_cell_to_world(id_path[i]))
	return out
