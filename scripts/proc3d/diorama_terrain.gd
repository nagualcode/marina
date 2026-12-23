class_name DioramaTerrain
extends Node3D
## Multi-biome procedural layered-cake diorama terrain, painted walkways, animated water/clouds, and A* navigation grid.

const GROUND_SHADER: Shader = preload("res://shaders/diorama_ground.gdshader")
const WATER_SHADER: Shader = preload("res://shaders/toy_water.gdshader")

const NAV_RES: int = 2
const CLIFF_DEPTH: float = 1.45
const WATER_Y: float = -0.34

var place_key: String = "vila"
var biome_key: String = "vila"
var is_cave: bool = false
var is_sky: bool = false
var map_w: int = 29
var map_h: int = 23
var tile_map: PackedStringArray = PackedStringArray()
var paths: Array = []
var rails: Array = []

var _palette: Dictionary = {}
var _nav_w: int = 0
var _nav_h: int = 0
var _astar: AStarGrid2D = AStarGrid2D.new()
var _blocked_static: Array[Rect2] = []
var _walkable_overrides: Array[Rect2] = []
var _bridge_rect: Rect2 = Rect2(13.65, 16.05, 1.25, 3.25)
var _bridge_open: bool = false
var _height_field: PackedFloat32Array = PackedFloat32Array()
var _hf_w: int = 0
var _hf_h: int = 0
var _ground_mat: ShaderMaterial = null
var _base_cloud_k: float = 0.0
var _grass_mmi: MultiMeshInstance3D = null
var _flower_mmi: MultiMeshInstance3D = null


func build_vila(bridge_repaired: bool = false) -> void:
	build_place("vila", {"ponte_ok": bridge_repaired})


func build_place(key: String, flags: Dictionary = {}) -> void:
	for ch in get_children():
		ch.queue_free()
	_blocked_static.clear()
	_walkable_overrides.clear()
	_ground_mat = null
	_grass_mmi = null
	_flower_mmi = null

	place_key = key
	var data: Dictionary = Ch1Places.get_place(key)
	biome_key = str(data.get("biome", "vila"))
	_palette = Ch1Places.BIOMES.get(biome_key, Ch1Places.BIOMES["vila"]) as Dictionary
	map_w = int(data.get("W", 26))
	map_h = int(data.get("H", 20))
	is_cave = bool(data.get("cave", false))
	is_sky = bool(data.get("sky", false))
	paths = data.get("paths", []) as Array
	rails = data.get("rails", []) as Array
	var ops: Array = data.get("ops", []) as Array
	var pid: int = int(data.get("id", 1))

	_bridge_open = bool(flags.get("ponte_ok", false))

	if place_key == "praia":
		_walkable_overrides.append(Rect2(16.95, 12.1, 1.15, 6.6)) # Long wooden pier out over the sea
	elif place_key == "colina":
		_walkable_overrides.append(Rect2(15.75, 6.65, 4.55, 1.30)) # Suspended rope bridge to Pico

	tile_map = _paint_grid(map_w, map_h, ops, pid * 31 + 5)
	_build_height_and_mesh()
	if is_cave:
		_build_cave_floor()
	elif is_sky:
		_build_cloud_bed()
	else:
		_build_water_mesh()
	_build_ground_scatter()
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
		elif kind == "rect":
			var x0: int = clampi(int(floorf(float(oa[1]))), 0, w)
			var z0: int = clampi(int(floorf(float(oa[2]))), 0, h)
			var x1: int = clampi(int(ceilf(float(oa[3]))), 0, w)
			var z1: int = clampi(int(ceilf(float(oa[4]))), 0, h)
			var ch: String = str(oa[5])
			for j in range(z0, z1):
				for i in range(x0, x1):
					cells[j * w + i] = ch
		elif kind == "spray":
			var ch: String = str(oa[1])
			var on_ch: String = str(oa[2])
			var prob: float = float(oa[3])
			for j in h:
				for i in w:
					if on_ch.contains(cells[j * w + i]) and _hash01(float(i), float(j), seed_v + 17) < prob:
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
	if i < 0 or j < 0 or i >= map_w or j >= map_h:
		return false
	var code: int = tile_map[j].unicode_at(i)
	return code != 46 and code != 119 # '.' and 'w'


func _sample_land_mask(x: float, z: float) -> float:
	var i: int = int(floorf(x))
	var j: int = int(floorf(z))
	if i < 0 or j < 0 or i >= map_w or j >= map_h:
		return 0.0
	var c: String = _tile_at(i, j)
	return 1.0 if (c != "." and c != "w") else 0.0


func _sample_path_dist(x: float, z: float) -> float:
	var p: Vector2 = Vector2(x, z)
	var best: float = 99.0
	for line in paths:
		var la: Array = line as Array
		for k in (la.size() - 1):
			best = minf(best, _dist_to_seg(p, la[k] as Vector2, la[k + 1] as Vector2))
	return best


func _sample_rail_dist(x: float, z: float) -> float:
	var p: Vector2 = Vector2(x, z)
	var best: float = 99.0
	for line in rails:
		var la: Array = line as Array
		for k in (la.size() - 1):
			best = minf(best, _dist_to_seg(p, la[k] as Vector2, la[k + 1] as Vector2))
	return best


func _build_height_and_mesh() -> void:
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
			mask[gz * _hf_w + gx] = _sample_land_mask(x, z)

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

	_height_field.resize(_hf_w * _hf_h)
	var colors: PackedColorArray = PackedColorArray()
	colors.resize(_hf_w * _hf_h)
	var uvs: PackedVector2Array = PackedVector2Array()
	uvs.resize(_hf_w * _hf_h)
	var verts: PackedVector3Array = PackedVector3Array()
	verts.resize(_hf_w * _hf_h)

	for gz in _hf_h:
		var z: float = float(gz) / float(sub) - float(pad)
		for gx in _hf_w:
			var x: float = float(gx) / float(sub) - float(pad)
			var idx: int = gz * _hf_w + gx
			var m: float = blurred[idx]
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
			uvs[idx] = _compute_zone_uv(x, z, h_val)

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
			if _height_field[a] < -1.42 and _height_field[b] < -1.42 and _height_field[c] < -1.42 and _height_field[d] < -1.42:
				continue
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
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = GROUND_SHADER
	mat.set_shader_parameter("gloss", 0.14 if not is_cave else 0.08)
	_base_cloud_k = 0.0 if is_cave else (0.14 if is_sky else 0.20)
	mat.set_shader_parameter("cloud_shadow_strength", _base_cloud_k)
	mat.set_shader_parameter("detail_tex", ProcTextures.get_detail_texture())
	mat.set_shader_parameter("cell_tex", ProcTextures.get_cell_texture())
	_ground_mat = mat

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "GroundMesh"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)


func _compute_ground_color(x: float, z: float, land_m: float, h_val: float) -> Color:
	var c_soil_top: Color = _palette.get("soil_top", Color("#d99e62")) as Color
	var c_soil_mid: Color = _palette.get("soil_mid", Color("#bd7f45")) as Color
	var c_soil_bot: Color = _palette.get("soil_bot", Color("#9a6034")) as Color

	if h_val < -0.14:
		var t: float = clampf(-h_val / CLIFF_DEPTH, 0.0, 1.0)
		if t < 0.38:
			return c_soil_top.lerp(c_soil_mid, t / 0.38)
		return c_soil_mid.lerp(c_soil_bot, (t - 0.38) / 0.62)

	var ti: int = clampi(int(floorf(x)), 0, map_w - 1)
	var tj: int = clampi(int(floorf(z)), 0, map_h - 1)
	var ch: String = _tile_at(ti, tj)
	var base: Color = _palette.get("g", Color("#8fda62")) as Color
	if _palette.has(ch):
		base = _palette[ch] as Color
	elif ch == "w":
		base = c_soil_top
	elif ch == ".":
		base = _palette.get("g2", base) as Color

	if place_key == "vila":
		var dp: float = Vector2(x - 14.6, z - 10.2).length()
		if dp < 3.4:
			base = base.lerp(_palette["p"] as Color, 1.0 - smoothstep(2.55, 3.35, dp))

	var d_path: float = _sample_path_dist(x, z)
	if d_path < 0.72:
		var edge_t: float = 1.0 - smoothstep(0.45, 0.72, d_path)
		var core_t: float = 1.0 - smoothstep(0.28, 0.48, d_path)
		base = base.lerp(_palette["path_edge"] as Color, edge_t * 0.9)
		base = base.lerp(_palette["path"] as Color, core_t)

	if not rails.is_empty():
		var d_rail: float = _sample_rail_dist(x, z)
		if d_rail < 0.56:
			base = base.lerp(Color("#6b5c50") if is_cave else Color("#c2a87d"), 1.0 - smoothstep(0.28, 0.56, d_rail))

	if land_m < 0.72:
		base = c_soil_top.lerp(base, smoothstep(0.45, 0.72, land_m))

	return base


func _compute_zone_uv(x: float, z: float, h_val: float) -> Vector2:
	if h_val < -0.14:
		return Vector2.ZERO
	var ch: String = _tile_at(int(floorf(x)), int(floorf(z)))
	var cobble: float = 1.0 if (ch == "p" or is_cave) else 0.0
	if place_key == "vila":
		var dp: float = Vector2(x - 14.6, z - 10.2).length()
		if dp < 3.4:
			cobble = maxf(cobble, 1.0 - smoothstep(2.55, 3.35, dp))
	var sand: float = 1.0 if ch == "s" else 0.0
	return Vector2(cobble, sand)


func _build_cave_floor() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(180.0, 180.0)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "CaveAbyss"
	mi.mesh = plane
	mi.position = Vector3(float(map_w) * 0.5, -1.52, float(map_h) * 0.5)
	mi.material_override = ToyMaterial.get_mat("#160f22", 0.08, 3, 0.0, 0.0, -2.0, 0.1)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _build_cloud_bed() -> void:
	# Soft pastel sky cloud floor beneath floating Colina dos Ventos
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(200.0, 200.0)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "SkyFloor"
	mi.mesh = plane
	mi.position = Vector3(float(map_w) * 0.5, -1.65, float(map_h) * 0.5)
	mi.material_override = ToyMaterial.get_mat("#a2d6f5", 0.12, 0, 0.0, 0.05)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	# Billowing pastel cloud pillows framing the floating hilltop
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 777
	var cloud_mesh: ArrayMesh = ProcMesh.mould("nuvem", 0)
	var cmat_a: ShaderMaterial = ToyMaterial.get_mat("#e8f4fc", 0.15, 0, 0.0, 0.05)
	var cmat_b: ShaderMaterial = ToyMaterial.get_mat("#d4eaf8", 0.15, 0, 0.0, 0.03)
	for i in 22:
		var ang: float = TAU * float(i) / 22.0
		var rad: float = 14.5 + rng.randf_range(-1.5, 8.5)
		var cm: MeshInstance3D = MeshInstance3D.new()
		cm.mesh = cloud_mesh
		cm.material_override = cmat_a if i % 2 == 0 else cmat_b
		var sc: float = rng.randf_range(6.5, 11.5)
		cm.scale = Vector3(sc, sc * 0.48, sc * 0.88)
		cm.position = Vector3(float(map_w) * 0.5 + cos(ang) * rad * 1.15, -1.25 + rng.randf_range(-0.35, 0.25), float(map_h) * 0.5 + sin(ang) * rad * 0.9)
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cm)


func _build_water_mesh() -> void:
	var step: float = 0.75
	var ix0: float = -6.0
	var ix1: float = float(map_w) + 6.0
	var iz0: float = -6.0
	var iz1: float = float(map_h) + 6.0
	var inx: int = int(ceilf((ix1 - ix0) / step))
	var inz: int = int(ceilf((iz1 - iz0) / step))
	var rw: int = inx + 1
	var verts: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	var indices: PackedInt32Array = PackedInt32Array()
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
			colors[idx] = Color(1.0, 1.0, 1.0, _estimate_shore_alpha(x, z))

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
	mat.set_shader_parameter("shallow_color", _palette["sea_shallow"] as Color)
	mat.set_shader_parameter("deep_color", _palette["sea_deep"] as Color)
	mat.set_shader_parameter("foam_strength", 1.0)
	mat.set_shader_parameter("detail_tex", ProcTextures.get_detail_texture())

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "WaterMesh"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	var skirt_plane: PlaneMesh = PlaneMesh.new()
	skirt_plane.size = Vector2(220.0, 220.0)
	var skirt_mat: ShaderMaterial = ShaderMaterial.new()
	skirt_mat.shader = WATER_SHADER
	skirt_mat.set_shader_parameter("shallow_color", _palette["sea_deep"] as Color)
	skirt_mat.set_shader_parameter("deep_color", (_palette["sea_deep"] as Color).darkened(0.12))
	skirt_mat.set_shader_parameter("foam_strength", 0.0)
	skirt_mat.set_shader_parameter("detail_tex", ProcTextures.get_detail_texture())
	var skirt: MeshInstance3D = MeshInstance3D.new()
	skirt.name = "SeaHorizon"
	skirt.mesh = skirt_plane
	skirt.material_override = skirt_mat
	skirt.position = Vector3(float(map_w) * 0.5, WATER_Y - 0.08, float(map_h) * 0.5)
	skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(skirt)


func _build_ground_scatter() -> void:
	if is_cave:
		return
	# Scatter 3D sculpted grass tufts and wildflowers/pebbles via MultiMeshInstance3D (2 draw calls total!)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4100 + place_key.hash() % 900

	var tuft_xforms: Array[Transform3D] = []
	var flower_xforms: Array[Transform3D] = []
	var flower_cols: Array[Color] = []

	var grass_col: Color = _palette.get("grass_a", Color("#64bd4f")) as Color
	var accent_palette: Array[Color] = [
		Color("#fff3a0"), Color("#ff8fb1"), Color("#ffffff"), Color("#9cd8ff"), Color("#ffb86c")
	]
	if place_key == "praia":
		accent_palette = [Color("#fff5e6"), Color("#ffd4de"), Color("#ffe6a8"), Color("#e0d6c8")]

	for j in range(1, map_h - 1):
		for i in range(1, map_w - 1):
			var ch: String = _tile_at(i, j)
			if ch == "." or ch == "w" or ch == "p" or ch == "d":
				continue
			# Keep away from cliff edges so tufts sit squarely on solid ground
			if not (is_land_tile(i - 1, j) and is_land_tile(i + 1, j) and is_land_tile(i, j - 1) and is_land_tile(i, j + 1)):
				continue
			var count: int = 4 if (ch == "g" or ch == "m") else (2 if ch == "s" else 1)
			for _k in count:
				var px: float = float(i) + rng.randf_range(0.14, 0.86)
				var pz: float = float(j) + rng.randf_range(0.14, 0.86)
				var near_path: bool = false
				for path_arr in paths:
					var pts: Array = path_arr as Array
					for s_idx in (pts.size() - 1):
						if _dist_to_seg(Vector2(px, pz), pts[s_idx] as Vector2, pts[s_idx + 1] as Vector2) < 0.85:
							near_path = true
							break
					if near_path:
						break
				if near_path or (place_key == "vila" and Vector2(px - 14.6, pz - 10.2).length() < 3.65):
					continue
				var yaw: float = rng.randf_range(0.0, TAU)
				var sc: float = rng.randf_range(0.78, 1.24)
				if ch == "s":
					# Beach pebbles / tiny shells on sand
					if rng.randf() < 0.34:
						var b_s: Basis = Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(sc * 0.75, sc * 0.40, sc * 0.65))
						flower_xforms.append(Transform3D(b_s, Vector3(px, 0.02, pz)))
						flower_cols.append(accent_palette[rng.randi() % accent_palette.size()])
				else:
					var b_t: Basis = Basis.from_euler(Vector3(rng.randf_range(-0.10, 0.10), yaw, rng.randf_range(-0.10, 0.10))).scaled(Vector3(sc, sc * rng.randf_range(0.82, 1.18), sc))
					tuft_xforms.append(Transform3D(b_t, Vector3(px, 0.0, pz)))
					if rng.randf() < (0.26 if place_key == "vila" or place_key == "colina" else 0.15):
						var fsc: float = rng.randf_range(0.85, 1.28)
						var b_f: Basis = Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(fsc, fsc, fsc))
						flower_xforms.append(Transform3D(b_f, Vector3(px + rng.randf_range(-0.10, 0.10), 0.08, pz + rng.randf_range(-0.10, 0.10))))
						flower_cols.append(accent_palette[rng.randi() % accent_palette.size()])

	if not tuft_xforms.is_empty():
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ProcMesh.grass_tuft()
		mm.instance_count = tuft_xforms.size()
		for idx in tuft_xforms.size():
			mm.set_instance_transform(idx, tuft_xforms[idx])
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.name = "GrassTufts"
		mmi.multimesh = mm
		mmi.material_override = ToyMaterial.get_mat(grass_col.lightened(0.10), 0.28, 0, 0.20)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		_grass_mmi = mmi

	if not flower_xforms.is_empty():
		var mmf: MultiMesh = MultiMesh.new()
		mmf.transform_format = MultiMesh.TRANSFORM_3D
		mmf.use_colors = true
		mmf.mesh = ProcMesh.sphere(0.062, 0.036, 0.062, 6) if place_key == "praia" else ProcMesh.mini_flower()
		mmf.instance_count = flower_xforms.size()
		for idx in flower_xforms.size():
			mmf.set_instance_transform(idx, flower_xforms[idx])
			mmf.set_instance_color(idx, flower_cols[idx])
		var mmif: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmif.name = "Wildflowers"
		mmif.multimesh = mmf
		var fmat: StandardMaterial3D = StandardMaterial3D.new()
		fmat.vertex_color_use_as_albedo = true
		fmat.roughness = 0.42
		mmif.material_override = fmat
		mmif.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmif)
		_flower_mmi = mmif

	apply_quality_tier()


func apply_quality_tier(scatter_ratio: float = 1.0, low_power: bool = false) -> void:
	if is_instance_valid(_grass_mmi) and _grass_mmi.multimesh != null:
		var total_g: int = _grass_mmi.multimesh.instance_count
		var vis_g: int = int(round(float(total_g) * clampf(scatter_ratio, 0.0, 1.0)))
		_grass_mmi.multimesh.visible_instance_count = vis_g
		_grass_mmi.visible = vis_g > 0
	if is_instance_valid(_flower_mmi) and _flower_mmi.multimesh != null:
		var total_f: int = _flower_mmi.multimesh.instance_count
		var vis_f: int = int(round(float(total_f) * clampf(scatter_ratio, 0.0, 1.0)))
		_flower_mmi.multimesh.visible_instance_count = vis_f
		_flower_mmi.visible = vis_f > 0
	if _ground_mat != null:
		_ground_mat.set_shader_parameter("cloud_shadow_strength", 0.0 if low_power else _base_cloud_k)


func _estimate_shore_alpha(x: float, z: float) -> float:
	var best: float = 0.0
	for dz in [-0.55, -0.28, 0.0, 0.28, 0.55]:
		for dx in [-0.55, -0.28, 0.0, 0.28, 0.55]:
			if _sample_land_mask(x + dx, z + dz) > 0.5:
				var d: float = Vector2(dx, dz).length()
				var s: float = clampf(1.0 - d / 0.62, 0.0, 1.0)
				if s > best:
					best = s
	return best


func get_ground_y(x: float, z: float) -> float:
	if place_key == "vila" and _bridge_open and _bridge_rect.has_point(Vector2(x, z)):
		return 0.14
	if place_key == "praia" and Rect2(16.95, 12.1, 1.15, 6.6).has_point(Vector2(x, z)):
		return 0.18
	if place_key == "colina" and Rect2(15.75, 6.65, 4.55, 1.30).has_point(Vector2(x, z)):
		return 0.16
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


func block_rect(x0: float, z0: float, x1: float, z1: float) -> void:
	register_obstacle_rect(Rect2(x0, z0, maxf(0.1, x1 - x0), maxf(0.1, z1 - z0)))


func register_obstacle_circle(center: Vector2, radius: float) -> void:
	_blocked_static.append(Rect2(center.x - radius, center.y - radius, radius * 2.0, radius * 2.0))


func set_bridge_open(open: bool) -> void:
	_bridge_open = open
	rebuild_nav()


func rebuild_nav() -> void:
	if _nav_w <= 0 or _nav_h <= 0:
		return
	for j in _nav_h:
		var z: float = (float(j) + 0.5) / float(NAV_RES)
		for i in _nav_w:
			var x: float = (float(i) + 0.5) / float(NAV_RES)
			var solid: bool = _sample_land_mask(x, z) < 0.5
			if place_key == "vila" and _bridge_open and _bridge_rect.has_point(Vector2(x, z)):
				solid = false
			for wr in _walkable_overrides:
				if wr.has_point(Vector2(x, z)):
					solid = false
					break
			if not solid:
				for r in _blocked_static:
					if r.has_point(Vector2(x, z)):
						solid = true
						break
			_astar.set_point_solid(Vector2i(i, j), solid)


func _world_to_cell(pos: Vector3) -> Vector2i:
	if _nav_w <= 0 or _nav_h <= 0:
		return Vector2i.ZERO
	var cx: int = clampi(int(floorf(pos.x * float(NAV_RES))), 0, _nav_w - 1)
	var cz: int = clampi(int(floorf(pos.z * float(NAV_RES))), 0, _nav_h - 1)
	return Vector2i(cx, cz)


func _cell_to_world(cell: Vector2i) -> Vector3:
	var x: float = (float(cell.x) + 0.5) / float(NAV_RES)
	var z: float = (float(cell.y) + 0.5) / float(NAV_RES)
	return Vector3(x, get_ground_y(x, z), z)


func is_walkable(pos: Vector3) -> bool:
	if _nav_w <= 0 or _nav_h <= 0:
		return false
	var c: Vector2i = _world_to_cell(pos)
	return not _astar.is_point_solid(c)


func nearest_walkable(pos: Vector3) -> Vector3:
	if _nav_w <= 0 or _nav_h <= 0:
		return pos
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
	return Vector3(float(map_w) * 0.5, 0.0, float(map_h) * 0.5)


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
