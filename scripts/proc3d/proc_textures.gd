class_name ProcTextures
extends RefCounted
## Procedural tileable 256x256 textures (detail noise + Voronoi cells/bump) inspired by the WebGL2 R3 engine.
## Generated once at boot with mipmaps for fast mobile GLES3 terrain, water caustics, cloud shadows & vinyl materials.

const TEX_SIZE: int = 128

static var _detail_tex: ImageTexture = null
static var _cell_tex: ImageTexture = null


static func get_detail_texture() -> ImageTexture:
	if _detail_tex == null:
		_generate_all()
	return _detail_tex


static func get_cell_texture() -> ImageTexture:
	if _cell_tex == null:
		_generate_all()
	return _cell_tex


static func clear_cache() -> void:
	_detail_tex = null
	_cell_tex = null


static func _generate_all() -> void:
	var n: int = TEX_SIZE
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 772026

	var hash_tbl: PackedFloat32Array = PackedFloat32Array()
	hash_tbl.resize(4096)
	for i in 4096:
		hash_tbl[i] = rng.randf()

	# Voronoi cell seeds on an 8x8 periodic grid
	var nc: int = 8
	var cell_px: PackedFloat32Array = PackedFloat32Array()
	var cell_py: PackedFloat32Array = PackedFloat32Array()
	cell_px.resize(nc * nc)
	cell_py.resize(nc * nc)
	for i in (nc * nc):
		cell_px[i] = rng.randf()
		cell_py[i] = rng.randf()

	var det_bytes: PackedByteArray = PackedByteArray()
	det_bytes.resize(n * n * 4)
	var vor_vals: PackedFloat32Array = PackedFloat32Array()
	vor_vals.resize(n * n)

	var inv_n: float = 1.0 / float(n)
	for j in n:
		var v: float = float(j) * inv_n
		for i in n:
			var u: float = float(i) * inv_n
			var idx: int = j * n + i
			var k: int = idx * 4

			# R: soft multi-octave cloud / blotch noise
			var r_val: float = (
				_vn(hash_tbl, u * 4.0, v * 4.0, 4, 1) * 0.55
				+ _vn(hash_tbl, u * 8.0, v * 8.0, 8, 2) * 0.30
				+ _vn(hash_tbl, u * 16.0, v * 16.0, 16, 3) * 0.15
			)
			# G: crisp fine grass / sand / plaster grain
			var g_val: float = (
				_vn(hash_tbl, u * 16.0, v * 16.0, 16, 4) * 0.58
				+ _vn(hash_tbl, u * 32.0, v * 32.0, 32, 5) * 0.42
			)
			# B: elongated wood / bark / waterfall streaks
			var b_val: float = (
				_vn(hash_tbl, u * 8.0, v * 64.0, 64, 6) * 0.55
				+ _vn(hash_tbl, u * 32.0, v * 64.0, 64, 7) * 0.45
			)

			# A: Voronoi edge distance (bright away from edges, dark along caustic ridges)
			var cx: float = u * float(nc)
			var cy: float = v * float(nc)
			var ix: int = int(floorf(cx))
			var iy: int = int(floorf(cy))
			var d1: float = 9.0
			var d2: float = 9.0
			for dy in range(-1, 2):
				var wy: int = (iy + dy + nc) % nc
				for dx in range(-1, 2):
					var wx: int = (ix + dx + nc) % nc
					var ci: int = wy * nc + wx
					var px: float = float(ix + dx) + cell_px[ci] - cx
					var py: float = float(iy + dy) + cell_py[ci] - cy
					var d: float = sqrt(px * px + py * py)
					if d < d1:
						d2 = d1
						d1 = d
					elif d < d2:
						d2 = d
			var edge_d: float = clampf((d2 - d1) * 1.45, 0.0, 1.0)
			vor_vals[idx] = edge_d

			det_bytes[k] = clampi(int(r_val * 255.0), 0, 255)
			det_bytes[k + 1] = clampi(int(g_val * 255.0), 0, 255)
			det_bytes[k + 2] = clampi(int(b_val * 255.0), 0, 255)
			det_bytes[k + 3] = clampi(int(edge_d * 255.0), 0, 255)

	var det_img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, det_bytes)
	det_img.generate_mipmaps()
	_detail_tex = ImageTexture.create_from_image(det_img)

	# Build cell slope/bump texture (R = Voronoi edge, G = dX slope, B = dY slope)
	var cell_bytes: PackedByteArray = PackedByteArray()
	cell_bytes.resize(n * n * 4)
	for j in n:
		var jm: int = (j + n - 1) % n
		var jp: int = (j + 1) % n
		for i in n:
			var im: int = (i + n - 1) % n
			var ip: int = (i + 1) % n
			var idx: int = j * n + i
			var k: int = idx * 4
			var gx: float = vor_vals[j * n + ip] - vor_vals[j * n + im]
			var gy: float = vor_vals[jp * n + i] - vor_vals[jm * n + i]
			cell_bytes[k] = clampi(int(vor_vals[idx] * 255.0), 0, 255)
			cell_bytes[k + 1] = clampi(int(roundf((0.5 + gx * 2.4) * 255.0)), 0, 255)
			cell_bytes[k + 2] = clampi(int(roundf((0.5 + gy * 2.4) * 255.0)), 0, 255)
			cell_bytes[k + 3] = 255

	var cell_img: Image = Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, cell_bytes)
	cell_img.generate_mipmaps()
	_cell_tex = ImageTexture.create_from_image(cell_img)


static func _vn(hash_tbl: PackedFloat32Array, x: float, y: float, period: int, oct_id: int) -> float:
	var xi: int = int(floorf(x))
	var yi: int = int(floorf(y))
	var fx: float = x - float(xi)
	var fy: float = y - float(yi)
	var sx: float = fx * fx * (3.0 - 2.0 * fx)
	var sy: float = fy * fy * (3.0 - 2.0 * fy)
	var x0: int = ((xi % period) + period) % period
	var y0: int = ((yi % period) + period) % period
	var x1: int = (x0 + 1) % period
	var y1: int = (y0 + 1) % period
	var off: int = oct_id * 977
	var h00: float = hash_tbl[(x0 * 57 + y0 * 131 + off) & 4095]
	var h10: float = hash_tbl[(x1 * 57 + y0 * 131 + off) & 4095]
	var h01: float = hash_tbl[(x0 * 57 + y1 * 131 + off) & 4095]
	var h11: float = hash_tbl[(x1 * 57 + y1 * 131 + off) & 4095]
	return lerpf(lerpf(h00, h10, sx), lerpf(h01, h11, sx), sy)
