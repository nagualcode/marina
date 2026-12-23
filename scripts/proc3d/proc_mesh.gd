class_name ProcMesh
extends RefCounted
## Procedural 3D toy-mould mesh library with auto-oriented outward winding & caching.

static var _cache: Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()


static func _commit_indexed(st: SurfaceTool) -> ArrayMesh:
	st.index()
	return st.commit()


static func _add_tri(st: SurfaceTool, p0: Vector3, n0: Vector3, p1: Vector3, n1: Vector3, p2: Vector3, n2: Vector3) -> void:
	# Godot 4 front faces are clockwise from viewer => outward normal is (p2 - p0).cross(p1 - p0)
	var avg_n: Vector3 = n0 + n1 + n2
	var face_n: Vector3 = (p2 - p0).cross(p1 - p0)
	if face_n.length_squared() < 1e-12:
		return
	if face_n.dot(avg_n) >= 0.0:
		st.set_normal(n0.normalized())
		st.add_vertex(p0)
		st.set_normal(n1.normalized())
		st.add_vertex(p1)
		st.set_normal(n2.normalized())
		st.add_vertex(p2)
	else:
		st.set_normal(n0.normalized())
		st.add_vertex(p0)
		st.set_normal(n2.normalized())
		st.add_vertex(p2)
		st.set_normal(n1.normalized())
		st.add_vertex(p1)


static func _add_quad(st: SurfaceTool, p00: Vector3, n00: Vector3, p10: Vector3, n10: Vector3, p11: Vector3, n11: Vector3, p01: Vector3, n01: Vector3) -> void:
	_add_tri(st, p00, n00, p10, n10, p11, n11)
	_add_tri(st, p00, n00, p11, n11, p01, n01)


static func sphere(rx: float = 0.5, ry: float = 0.5, rz: float = 0.5, segs: int = 16) -> ArrayMesh:
	var key: String = "sph|%.3f|%.3f|%.3f|%d" % [rx, ry, rz, segs]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lat_s: int = maxi(6, segs)
	var lon_s: int = maxi(8, segs + segs / 2)
	var inv_r: Vector3 = Vector3(1.0 / maxf(0.001, rx), 1.0 / maxf(0.001, ry), 1.0 / maxf(0.001, rz))
	for j in lat_s:
		var t0: float = -PI * 0.5 + PI * float(j) / float(lat_s)
		var t1: float = -PI * 0.5 + PI * float(j + 1) / float(lat_s)
		var ct0: float = cos(t0)
		var st0: float = sin(t0)
		var ct1: float = cos(t1)
		var st1: float = sin(t1)
		for i in lon_s:
			var a0: float = TAU * float(i) / float(lon_s)
			var a1: float = TAU * float(i + 1) / float(lon_s)
			var d00: Vector3 = Vector3(cos(a0) * ct0, st0, sin(a0) * ct0)
			var d10: Vector3 = Vector3(cos(a1) * ct0, st0, sin(a1) * ct0)
			var d11: Vector3 = Vector3(cos(a1) * ct1, st1, sin(a1) * ct1)
			var d01: Vector3 = Vector3(cos(a0) * ct1, st1, sin(a0) * ct1)
			var p00: Vector3 = Vector3(d00.x * rx, d00.y * ry, d00.z * rz)
			var p10: Vector3 = Vector3(d10.x * rx, d10.y * ry, d10.z * rz)
			var p11: Vector3 = Vector3(d11.x * rx, d11.y * ry, d11.z * rz)
			var p01: Vector3 = Vector3(d01.x * rx, d01.y * ry, d01.z * rz)
			var n00: Vector3 = (d00 * inv_r).normalized()
			var n10: Vector3 = (d10 * inv_r).normalized()
			var n11: Vector3 = (d11 * inv_r).normalized()
			var n01: Vector3 = (d01 * inv_r).normalized()
			_add_quad(st, p00, n00, p10, n10, p11, n11, p01, n01)
	var mesh: ArrayMesh = _commit_indexed(st)
	_cache[key] = mesh
	return mesh


static func rounded_box(size: Vector3, radius: float = 0.04, segs: int = 3) -> ArrayMesh:
	var r: float = clampf(radius, 0.0, minf(size.x, minf(size.y, size.z)) * 0.48)
	var key: String = "rbox|%.3f|%.3f|%.3f|%.3f|%d" % [size.x, size.y, size.z, r, segs]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var ix: float = maxf(0.0, hx - r)
	var iy: float = maxf(0.0, hy - r)
	var iz: float = maxf(0.0, hz - r)
	# Use a smooth superellipsoid-clamped cube grid projected cleanly onto rounded-box surface
	var n: int = maxi(2, segs * 2 + 1)
	var faces: Array = [
		[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)],
		[Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)],
		[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)],
		[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
		[Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)],
	]
	for f_idx in faces.size():
		var f: Array = faces[f_idx] as Array
		var fn: Vector3 = f[0] as Vector3
		var fu: Vector3 = f[1] as Vector3
		var fv: Vector3 = f[2] as Vector3
		var grid_p: Array[Vector3] = []
		var grid_n: Array[Vector3] = []
		for j in (n + 1):
			var v: float = -1.0 + 2.0 * float(j) / float(n)
			for i in (n + 1):
				var u: float = -1.0 + 2.0 * float(i) / float(n)
				var raw: Vector3 = fn + fu * u + fv * v
				var inner: Vector3 = Vector3(
					clampf(raw.x * hx, -ix, ix),
					clampf(raw.y * hy, -iy, iy),
					clampf(raw.z * hz, -iz, iz)
				)
				var d: Vector3 = raw * Vector3(hx, hy, hz) - inner
				var norm: Vector3
				if r > 0.0005 and d.length_squared() > 1e-8:
					norm = d.normalized()
					# Blend corner directions smoothly onto the sphere bevel
					var sc: Vector3 = Vector3(signf(raw.x), signf(raw.y), signf(raw.z))
					var edge_u: float = maxf(0.0, absf(u) - 0.55) / 0.45
					var edge_v: float = maxf(0.0, absf(v) - 0.55) / 0.45
					var dir_corner: Vector3 = (fn + fu * (sc.dot(fu) * edge_u) + fv * (sc.dot(fv) * edge_v)).normalized()
					if edge_u > 0.0 or edge_v > 0.0:
						norm = dir_corner
					grid_p.append(inner + norm * r)
					grid_n.append(norm)
				else:
					grid_p.append(raw * Vector3(hx, hy, hz))
					grid_n.append(fn)
		var row: int = n + 1
		for j in n:
			for i in n:
				var a: int = j * row + i
				var b: int = a + 1
				var c: int = a + row + 1
				var dd: int = a + row
				_add_quad(st, grid_p[a], grid_n[a], grid_p[b], grid_n[b], grid_p[c], grid_n[c], grid_p[dd], grid_n[dd])
	var mesh: ArrayMesh = _commit_indexed(st)
	_cache[key] = mesh
	return mesh


static func lathe(profile: PackedVector2Array, segs: int = 20, close_caps: bool = true) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = profile.size()
	if n < 2:
		return ArrayMesh.new()
	# Ensure profile runs bottom -> top
	var prof: PackedVector2Array = profile.duplicate()
	if prof[0].y > prof[n - 1].y:
		prof.reverse()
	# Compute profile normals
	var pn: PackedVector2Array = PackedVector2Array()
	pn.resize(n)
	for i in n:
		var a: Vector2 = prof[maxi(0, i - 1)]
		var b: Vector2 = prof[mini(n - 1, i + 1)]
		var dr: float = b.x - a.x
		var dy: float = b.y - a.y
		var nv: Vector2 = Vector2(dy, -dr)
		if nv.length_squared() < 1e-10:
			nv = Vector2(1.0, 0.0)
		else:
			nv = nv.normalized()
		pn[i] = nv

	for j in (n - 1):
		var r0: float = maxf(0.0, prof[j].x)
		var y0: float = prof[j].y
		var r1: float = maxf(0.0, prof[j + 1].x)
		var y1: float = prof[j + 1].y
		var nr0: Vector2 = pn[j]
		var nr1: Vector2 = pn[j + 1]
		for i in segs:
			var a0: float = TAU * float(i) / float(segs)
			var a1: float = TAU * float(i + 1) / float(segs)
			var c0: float = cos(a0)
			var s0: float = sin(a0)
			var c1: float = cos(a1)
			var s1: float = sin(a1)
			var p00: Vector3 = Vector3(r0 * c0, y0, r0 * s0)
			var p10: Vector3 = Vector3(r0 * c1, y0, r0 * s1)
			var p11: Vector3 = Vector3(r1 * c1, y1, r1 * s1)
			var p01: Vector3 = Vector3(r1 * c0, y1, r1 * s0)
			var n00: Vector3 = Vector3(nr0.x * c0, nr0.y, nr0.x * s0)
			var n10: Vector3 = Vector3(nr0.x * c1, nr0.y, nr0.x * s1)
			var n11: Vector3 = Vector3(nr1.x * c1, nr1.y, nr1.x * s1)
			var n01: Vector3 = Vector3(nr1.x * c0, nr1.y, nr1.x * s0)
			_add_quad(st, p00, n00, p10, n10, p11, n11, p01, n01)

	if close_caps:
		if prof[0].x > 0.002:
			var c_bot: Vector3 = Vector3(0.0, prof[0].y, 0.0)
			var nb: Vector3 = Vector3(0.0, -1.0, 0.0)
			for i in segs:
				var a0: float = TAU * float(i) / float(segs)
				var a1: float = TAU * float(i + 1) / float(segs)
				var p0: Vector3 = Vector3(prof[0].x * cos(a0), prof[0].y, prof[0].x * sin(a0))
				var p1: Vector3 = Vector3(prof[0].x * cos(a1), prof[0].y, prof[0].x * sin(a1))
				_add_tri(st, c_bot, nb, p0, nb, p1, nb)
		if prof[n - 1].x > 0.002:
			var c_top: Vector3 = Vector3(0.0, prof[n - 1].y, 0.0)
			var nt: Vector3 = Vector3(0.0, 1.0, 0.0)
			for i in segs:
				var a0: float = TAU * float(i) / float(segs)
				var a1: float = TAU * float(i + 1) / float(segs)
				var p0: Vector3 = Vector3(prof[n - 1].x * cos(a0), prof[n - 1].y, prof[n - 1].x * sin(a0))
				var p1: Vector3 = Vector3(prof[n - 1].x * cos(a1), prof[n - 1].y, prof[n - 1].x * sin(a1))
				_add_tri(st, c_top, nt, p1, nt, p0, nt)
	return _commit_indexed(st)


static func cylinder(r_bot: float, r_top: float, height: float, bevel: float = 0.02, segs: int = 18) -> ArrayMesh:
	var key: String = "cyl|%.3f|%.3f|%.3f|%.3f|%d" % [r_bot, r_top, height, bevel, segs]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var b: float = minf(bevel, minf(height * 0.45, maxf(r_bot, r_top) * 0.45))
	var prof: PackedVector2Array = PackedVector2Array()
	if b > 0.002:
		prof.append(Vector2(maxf(0.0, r_bot - b), 0.0))
		prof.append(Vector2(maxf(0.001, r_bot - b * 0.35), b * 0.3))
		prof.append(Vector2(maxf(0.001, r_bot), b))
		prof.append(Vector2(maxf(0.001, r_top), height - b))
		prof.append(Vector2(maxf(0.001, r_top - b * 0.35), height - b * 0.3))
		prof.append(Vector2(maxf(0.0, r_top - b), height))
	else:
		prof.append(Vector2(maxf(0.001, r_bot), 0.0))
		prof.append(Vector2(maxf(0.001, r_top), height))
	var mesh: ArrayMesh = lathe(prof, segs, true)
	_cache[key] = mesh
	return mesh


static func tapered_capsule(r0: float, r1: float, length: float, segs: int = 12) -> ArrayMesh:
	var key: String = "cap|%.3f|%.3f|%.3f|%d" % [r0, r1, length, segs]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var prof: PackedVector2Array = PackedVector2Array()
	var cap_s: int = 4
	for i in (cap_s + 1):
		var a: float = -PI * 0.5 + (PI * 0.5) * float(i) / float(cap_s)
		prof.append(Vector2(maxf(0.0005, cos(a) * r0), sin(a) * r0))
	for i in (cap_s + 1):
		var a: float = (PI * 0.5) * float(i) / float(cap_s)
		prof.append(Vector2(maxf(0.0005, cos(a) * r1), length + sin(a) * r1))
	var mesh: ArrayMesh = lathe(prof, segs, false)
	_cache[key] = mesh
	return mesh


static func torus(major_r: float, minor_r: float, maj_segs: int = 24, min_segs: int = 10) -> ArrayMesh:
	var key: String = "tor|%.3f|%.3f|%d|%d" % [major_r, minor_r, maj_segs, min_segs]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in maj_segs:
		var a0: float = TAU * float(i) / float(maj_segs)
		var a1: float = TAU * float(i + 1) / float(maj_segs)
		var ca0: float = cos(a0)
		var sa0: float = sin(a0)
		var ca1: float = cos(a1)
		var sa1: float = sin(a1)
		for j in min_segs:
			var b0: float = TAU * float(j) / float(min_segs)
			var b1: float = TAU * float(j + 1) / float(min_segs)
			var cb0: float = cos(b0)
			var sb0: float = sin(b0)
			var cb1: float = cos(b1)
			var sb1: float = sin(b1)
			var n00: Vector3 = Vector3(ca0 * cb0, sb0, sa0 * cb0)
			var n10: Vector3 = Vector3(ca1 * cb0, sb0, sa1 * cb0)
			var n11: Vector3 = Vector3(ca1 * cb1, sb1, sa1 * cb1)
			var n01: Vector3 = Vector3(ca0 * cb1, sb1, sa0 * cb1)
			var p00: Vector3 = Vector3(ca0 * (major_r + minor_r * cb0), minor_r * sb0, sa0 * (major_r + minor_r * cb0))
			var p10: Vector3 = Vector3(ca1 * (major_r + minor_r * cb0), minor_r * sb0, sa1 * (major_r + minor_r * cb0))
			var p11: Vector3 = Vector3(ca1 * (major_r + minor_r * cb1), minor_r * sb1, sa1 * (major_r + minor_r * cb1))
			var p01: Vector3 = Vector3(ca0 * (major_r + minor_r * cb1), minor_r * sb1, sa0 * (major_r + minor_r * cb1))
			_add_quad(st, p00, n00, p10, n10, p11, n11, p01, n01)
	var mesh: ArrayMesh = _commit_indexed(st)
	_cache[key] = mesh
	return mesh


static func puff(outline: PackedVector2Array, height: float = 0.25, bevel: float = 0.06, bevel_segs: int = 3, dome: float = 0.0) -> ArrayMesh:
	var n: int = outline.size()
	if n < 3:
		return ArrayMesh.new()
	var pts: PackedVector2Array = outline.duplicate()
	var area: float = 0.0
	var cx: float = 0.0
	var cy: float = 0.0
	for i in n:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		area += a.x * b.y - b.x * a.y
		cx += a.x
		cy += a.y
	if area < 0.0:
		pts.reverse()
	cx /= float(n)
	cy /= float(n)

	var b: float = minf(bevel, height * 0.48)
	var rings_p: Array = []
	var rings_n: Array = []
	var nms: Array[Vector2] = []
	for i in n:
		var prev: Vector2 = pts[(i + n - 1) % n]
		var curr: Vector2 = pts[i]
		var next: Vector2 = pts[(i + 1) % n]
		var e0: Vector2 = (curr - prev).normalized()
		var e1: Vector2 = (next - curr).normalized()
		var out0: Vector2 = Vector2(e0.y, -e0.x)
		var out1: Vector2 = Vector2(e1.y, -e1.x)
		var avg: Vector2 = out0 + out1
		if avg.length_squared() < 1e-6:
			avg = out0
		nms.append(avg.normalized())

	var steps: int = maxi(1, bevel_segs)
	# Bottom bevel -> top bevel rings
	for k in (steps + 1):
		var lam: float = -PI * 0.5 * (1.0 - float(k) / float(steps))
		var cl: float = cos(lam)
		var sl: float = sin(lam)
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for i in n:
			var p2: Vector2 = pts[i]
			var nm: Vector2 = nms[i]
			var off: Vector2 = p2 - nm * (b * (1.0 - cl))
			rp.append(Vector3(off.x, b + b * sl, off.y))
			rn.append(Vector3(nm.x * cl, sl, nm.y * cl).normalized())
		rings_p.append(rp)
		rings_n.append(rn)
	for k in (steps + 1):
		var lam: float = (PI * 0.5) * float(k) / float(steps)
		var cl: float = cos(lam)
		var sl: float = sin(lam)
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for i in n:
			var p2: Vector2 = pts[i]
			var nm: Vector2 = nms[i]
			var off: Vector2 = p2 - nm * (b * (1.0 - cl))
			rp.append(Vector3(off.x, height - b + b * sl, off.y))
			rn.append(Vector3(nm.x * cl, sl, nm.y * cl).normalized())
		rings_p.append(rp)
		rings_n.append(rn)

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in (rings_p.size() - 1):
		var r0p: Array[Vector3] = rings_p[j]
		var r1p: Array[Vector3] = rings_p[j + 1]
		var r0n: Array[Vector3] = rings_n[j]
		var r1n: Array[Vector3] = rings_n[j + 1]
		for i in n:
			var ni: int = (i + 1) % n
			_add_quad(st, r0p[i], r0n[i], r0p[ni], r0n[ni], r1p[ni], r1n[ni], r1p[i], r1n[i])

	var bot_c: Vector3 = Vector3(cx, 0.0, cy)
	var top_c: Vector3 = Vector3(cx, height + dome, cy)
	var bot_r: Array[Vector3] = rings_p[0]
	var top_r: Array[Vector3] = rings_p[rings_p.size() - 1]
	var nb: Vector3 = Vector3(0.0, -1.0, 0.0)
	var nt: Vector3 = Vector3(0.0, 1.0, 0.0)
	for i in n:
		var ni: int = (i + 1) % n
		_add_tri(st, bot_c, nb, bot_r[ni], nb, bot_r[i], nb)
		_add_tri(st, top_c, nt, top_r[i], nt, top_r[ni], nt)
	return _commit_indexed(st)


static func _smin(a: float, b: float, k: float) -> float:
	if k <= 0.0001:
		return minf(a, b)
	var h: float = maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k * 0.25


static func _blob_sdf(p: Vector3, balls: Array, k: float) -> float:
	var d: float = 1e6
	for b in balls:
		var ba: Array = b as Array
		var c: Vector3 = Vector3(float(ba[0]), float(ba[1]), float(ba[2]))
		var rx: float = maxf(0.01, float(ba[3]))
		var ry: float = maxf(0.01, float(ba[4]))
		var rz: float = maxf(0.01, float(ba[5]))
		var q: Vector3 = Vector3((p.x - c.x) / rx, (p.y - c.y) / ry, (p.z - c.z) / rz)
		var ell: float = (q.length() - 1.0) * minf(rx, minf(ry, rz))
		d = _smin(d, ell, k)
	return d


static func blob(balls: Array, lat_segs: int = 16, lon_segs: int = 24, smooth: float = 0.25, key: String = "") -> ArrayMesh:
	if not key.is_empty() and _cache.has(key):
		return _cache[key] as ArrayMesh
	# Project spherical directions onto smooth-min ellipsoid SDF via fast bisection
	var center: Vector3 = Vector3.ZERO
	for b in balls:
		var ba: Array = b as Array
		center += Vector3(float(ba[0]), float(ba[1]), float(ba[2]))
	center /= float(maxi(1, balls.size()))
	var max_r: float = 0.2
	for b in balls:
		var ba: Array = b as Array
		var c: Vector3 = Vector3(float(ba[0]), float(ba[1]), float(ba[2]))
		var ext: float = c.distance_to(center) + maxf(float(ba[3]), maxf(float(ba[4]), float(ba[5])))
		if ext > max_r:
			max_r = ext
	var hi_bound: float = max_r * 1.45 + smooth + 0.5
	var center_d: float = _blob_sdf(center, balls, smooth)

	var pts: Array[Vector3] = []
	var nms: Array[Vector3] = []
	var eps: float = 0.008
	for j in (lat_segs + 1):
		var lat: float = -PI * 0.5 + PI * float(j) / float(lat_segs)
		var cl: float = cos(lat)
		var sl: float = sin(lat)
		for i in (lon_segs + 1):
			var lon: float = TAU * float(i) / float(lon_segs)
			var dir: Vector3 = Vector3(cos(lon) * cl, sl, sin(lon) * cl)
			var lo: float = 0.0
			var hi: float = hi_bound
			# Find outer crossing
			var steps: int = 10
			var t_hit: float = hi * 0.5
			var prev_d: float = center_d
			for s in range(1, steps + 1):
				var t: float = hi * float(s) / float(steps)
				var cur_d: float = _blob_sdf(center + dir * t, balls, smooth)
				if prev_d <= 0.0 and cur_d > 0.0:
					lo = hi * float(s - 1) / float(steps)
					hi = t
					break
				prev_d = cur_d
			for _it in 8:
				var mid: float = 0.5 * (lo + hi)
				if _blob_sdf(center + dir * mid, balls, smooth) <= 0.0:
					lo = mid
				else:
					hi = mid
			t_hit = 0.5 * (lo + hi)
			var p: Vector3 = center + dir * t_hit
			var gx: float = _blob_sdf(p + Vector3(eps, 0, 0), balls, smooth) - _blob_sdf(p - Vector3(eps, 0, 0), balls, smooth)
			var gy: float = _blob_sdf(p + Vector3(0, eps, 0), balls, smooth) - _blob_sdf(p - Vector3(0, eps, 0), balls, smooth)
			var gz: float = _blob_sdf(p + Vector3(0, 0, eps), balls, smooth) - _blob_sdf(p - Vector3(0, 0, eps), balls, smooth)
			var nrm: Vector3 = Vector3(gx, gy, gz)
			if nrm.length_squared() < 1e-10:
				nrm = dir
			pts.append(p)
			nms.append(nrm.normalized())

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var row: int = lon_segs + 1
	for j in lat_segs:
		for i in lon_segs:
			var a: int = j * row + i
			var b: int = a + 1
			var c: int = a + row + 1
			var dd: int = a + row
			_add_quad(st, pts[a], nms[a], pts[b], nms[b], pts[c], nms[c], pts[dd], nms[dd])
	var mesh: ArrayMesh = _commit_indexed(st)
	if not key.is_empty():
		_cache[key] = mesh
	return mesh


static func gable_roof(width: float, depth: float, height: float) -> ArrayMesh:
	var key: String = "gable|%.3f|%.3f|%.3f" % [width, depth, height]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = width * 0.5
	var hd: float = depth * 0.5
	var fl: Vector3 = Vector3(-hw, 0.0, hd)
	var fr: Vector3 = Vector3(hw, 0.0, hd)
	var bl: Vector3 = Vector3(-hw, 0.0, -hd)
	var br: Vector3 = Vector3(hw, 0.0, -hd)
	var rl: Vector3 = Vector3(-hw, height, 0.0)
	var rr: Vector3 = Vector3(hw, height, 0.0)
	var nf: Vector3 = Vector3(0.0, hd, height).normalized()
	var nb: Vector3 = Vector3(0.0, hd, -height).normalized()
	_add_quad(st, fl, nf, fr, nf, rr, nf, rl, nf)
	_add_quad(st, br, nb, bl, nb, rl, nb, rr, nb)
	_add_tri(st, bl, Vector3(-1, 0, 0), fl, Vector3(-1, 0, 0), rl, Vector3(-1, 0, 0))
	_add_tri(st, fr, Vector3(1, 0, 0), br, Vector3(1, 0, 0), rr, Vector3(1, 0, 0))
	_add_quad(st, bl, Vector3(0, -1, 0), br, Vector3(0, -1, 0), fr, Vector3(0, -1, 0), fl, Vector3(0, -1, 0))
	var mesh: ArrayMesh = _commit_indexed(st)
	_cache[key] = mesh
	return mesh


static func mould(name: String, lod: int = 1) -> ArrayMesh:
	var seg: int = 12 if lod == 0 else (20 if lod == 1 else 28)
	var key: String = "mould|%s|%d" % [name, lod]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var mesh: ArrayMesh
	match name:
		"skull":
			# Prototype mapping: proto (x=fwd, y=side, z=up) -> Godot (+X=fwd, +Y=up, +Z=side)
			mesh = blob([
				[0.0, 0.0, 0.0, 1.0, 0.96, 0.99],
				[0.10, -0.24, 0.0, 0.86, 0.70, 0.90],
			], 12 if lod == 0 else 16, 18 if lod == 0 else 24, 0.28, key)
			return mesh
		"nuvem":
			mesh = blob([
				[0.0, 0.0, 0.0, 0.34, 0.25, 0.28],
				[-0.26, -0.04, 0.14, 0.24, 0.18, 0.22],
				[0.26, -0.04, -0.10, 0.24, 0.18, 0.22],
				[0.0, -0.03, -0.24, 0.21, 0.17, 0.20],
				[0.05, 0.14, 0.08, 0.20, 0.16, 0.19],
			], 12, 16, 0.18, key)
			return mesh
		"cap":
			mesh = lathe(PackedVector2Array([
				Vector2(0.0, 0.04), Vector2(0.6, -0.02), Vector2(0.88, -0.06),
				Vector2(1.0, 0.02), Vector2(0.99, 0.16), Vector2(0.90, 0.36),
				Vector2(0.72, 0.55), Vector2(0.46, 0.69), Vector2(0.20, 0.76), Vector2(0.0, 0.78),
			]), seg, true)
		"dome":
			var dp: PackedVector2Array = PackedVector2Array()
			for i in 11:
				var a: float = PI * 0.5 * float(i) / 10.0
				dp.append(Vector2(cos(a), sin(a)))
			mesh = lathe(dp, seg, true)
		"skirt":
			mesh = lathe(PackedVector2Array([
				Vector2(0.96, 0.0), Vector2(1.0, 0.08), Vector2(0.92, 0.25),
				Vector2(0.80, 0.55), Vector2(0.66, 0.88), Vector2(0.58, 1.0),
			]), seg, true)
		"pot":
			mesh = lathe(PackedVector2Array([
				Vector2(0.0, 0.0), Vector2(0.62, 0.0), Vector2(0.72, 0.06),
				Vector2(0.86, 0.5), Vector2(0.92, 0.78), Vector2(1.0, 0.8),
				Vector2(1.02, 0.9), Vector2(0.96, 0.96), Vector2(0.86, 0.94),
				Vector2(0.80, 0.72), Vector2(0.0, 0.7),
			]), seg, true)
		"cone":
			mesh = lathe(PackedVector2Array([
				Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.98, 0.03),
				Vector2(0.05, 0.97), Vector2(0.0, 1.0),
			]), seg, true)
		"bowl":
			mesh = lathe(PackedVector2Array([
				Vector2(0.0, 0.0), Vector2(0.42, 0.0), Vector2(0.5, 0.05),
				Vector2(0.82, 0.34), Vector2(1.0, 0.72), Vector2(1.0, 0.8),
				Vector2(0.94, 0.8), Vector2(0.78, 0.42), Vector2(0.0, 0.2),
			]), seg, true)
		"egg":
			var ep: PackedVector2Array = PackedVector2Array()
			for i in 13:
				var a: float = -PI * 0.5 + PI * float(i) / 12.0
				ep.append(Vector2(maxf(0.0, cos(a) * (1.0 - 0.16 * sin(a))), sin(a) * 1.22))
			mesh = lathe(ep, seg, false)
		"star5":
			var sp: PackedVector2Array = PackedVector2Array()
			for i in 10:
				var a: float = TAU * float(i) / 10.0 - PI * 0.5
				var rr: float = 0.52 if i % 2 == 1 else 1.0
				sp.append(Vector2(cos(a) * rr, sin(a) * rr))
			mesh = puff(sp, 0.42, 0.12, 2, 0.08)
		"heart":
			var hp: PackedVector2Array = PackedVector2Array()
			for i in 24:
				var t: float = TAU * float(i) / 24.0
				var hx: float = 0.062 * 16.0 * pow(sin(t), 3.0)
				var hz: float = -0.062 * (13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
				hp.append(Vector2(hx, hz))
			mesh = puff(hp, 0.45, 0.15, 2, 0.08)
		"leaf":
			var lp: PackedVector2Array = PackedVector2Array()
			for i in 16:
				var t: float = TAU * float(i) / 16.0
				lp.append(Vector2(cos(t), sin(t) * 0.42 * (1.0 - 0.35 * cos(t)) * (0.55 + 0.45 * absf(sin(t)))))
			mesh = puff(lp, 0.22, 0.07, 2, 0.02)
		_:
			mesh = sphere(0.5, 0.5, 0.5, seg)
	_cache[key] = mesh
	return mesh


static func contact_quad() -> ArrayMesh:
	const KEY: String = "contact_quad"
	if _cache.has(KEY):
		return _cache[KEY] as ArrayMesh
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var up: Vector3 = Vector3.UP
	var pts: Array[Vector3] = [
		Vector3(-1.0, 0.0, -1.0), Vector3(1.0, 0.0, -1.0),
		Vector3(1.0, 0.0, 1.0), Vector3(-1.0, 0.0, 1.0),
	]
	var uvs: Array[Vector2] = [
		Vector2(0.0, 0.0), Vector2(1.0, 0.0),
		Vector2(1.0, 1.0), Vector2(0.0, 1.0),
	]
	for idx in [0, 1, 2, 0, 2, 3]:
		st.set_normal(up)
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])
	var mesh: ArrayMesh = st.commit()
	_cache[KEY] = mesh
	return mesh


static func grass_tuft() -> ArrayMesh:
	const KEY: String = "grass_tuft_4blade"
	if _cache.has(KEY):
		return _cache[KEY] as ArrayMesh
	# 4 gracefully splayed curved grass blades matching HTML R3.weld('tuft')
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var specs: Array = [
		[Vector3(0.0, 0.0, 0.0), 0.0, 0.24, 0.046, 0.05],
		[Vector3(0.042, 0.0, 0.015), 1.45, 0.19, 0.042, 0.09],
		[Vector3(-0.040, 0.0, 0.024), 3.35, 0.21, 0.044, 0.09],
		[Vector3(0.010, 0.0, -0.042), 5.05, 0.17, 0.040, 0.08],
	]
	for sp in specs:
		var orig: Vector3 = sp[0] as Vector3
		var yaw: float = float(sp[1])
		var h: float = float(sp[2])
		var bw: float = float(sp[3])
		var bend: float = float(sp[4])
		var fwd: Vector3 = Vector3(cos(yaw), 0.0, sin(yaw))
		var side: Vector3 = Vector3(-sin(yaw), 0.0, cos(yaw))
		var p0l: Vector3 = orig - side * bw
		var p0r: Vector3 = orig + side * bw
		var p1l: Vector3 = orig + fwd * (bend * 0.45) + Vector3(0.0, h * 0.56, 0.0) - side * (bw * 0.62)
		var p1r: Vector3 = orig + fwd * (bend * 0.45) + Vector3(0.0, h * 0.56, 0.0) + side * (bw * 0.62)
		var tip: Vector3 = orig + fwd * bend + Vector3(0.0, h, 0.0)
		var n_up: Vector3 = (Vector3.UP * 0.85 + fwd * 0.35).normalized()
		# Double-sided soft curved blade
		_add_tri(st, p0l, n_up, p0r, n_up, p1r, n_up)
		_add_tri(st, p0l, n_up, p1r, n_up, p1l, n_up)
		_add_tri(st, p1l, n_up, p1r, n_up, tip, n_up)
		_add_tri(st, p0r, n_up, p0l, n_up, p1l, n_up)
		_add_tri(st, p0r, n_up, p1l, n_up, p1r, n_up)
		_add_tri(st, p1r, n_up, p1l, n_up, tip, n_up)
	var mesh: ArrayMesh = _commit_indexed(st)
	_cache[KEY] = mesh
	return mesh


static func mini_flower() -> ArrayMesh:
	const KEY: String = "mini_flower_5p"
	if _cache.has(KEY):
		return _cache[KEY] as ArrayMesh
	# Cute 5-petal sculpted toy flower with raised golden center
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center: Vector3 = Vector3(0.0, 0.032, 0.0)
	var up: Vector3 = Vector3.UP
	for k in 5:
		var a: float = TAU * float(k) / 5.0
		var a_l: float = a - 0.42
		var a_r: float = a + 0.42
		var p_l: Vector3 = Vector3(cos(a_l) * 0.068, 0.015, sin(a_l) * 0.068)
		var p_t: Vector3 = Vector3(cos(a) * 0.105, 0.022, sin(a) * 0.105)
		var p_r: Vector3 = Vector3(cos(a_r) * 0.068, 0.015, sin(a_r) * 0.068)
		var p_b: Vector3 = Vector3(cos(a) * 0.025, 0.0, sin(a) * 0.025)
		var n_p: Vector3 = Vector3(cos(a) * 0.25, 0.96, sin(a) * 0.25).normalized()
		_add_tri(st, center, up, p_l, n_p, p_t, n_p)
		_add_tri(st, center, up, p_t, n_p, p_r, n_p)
		_add_tri(st, p_b, -up, p_t, -up, p_l, -up)
		_add_tri(st, p_b, -up, p_r, -up, p_t, -up)
	var mesh: ArrayMesh = _commit_indexed(st)
	_cache[KEY] = mesh
	return mesh


static func bunting_flag() -> ArrayMesh:
	const KEY: String = "bunting_flag"
	if _cache.has(KEY):
		return _cache[KEY] as ArrayMesh
	# Cute slightly puffed double-sided triangular festival pennant hanging down from Y=0
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tl: Vector3 = Vector3(-0.14, 0.0, 0.0)
	var tr: Vector3 = Vector3(0.14, 0.0, 0.0)
	var tip: Vector3 = Vector3(0.0, -0.27, 0.02)
	var mid_f: Vector3 = Vector3(0.0, -0.09, 0.025)
	var mid_b: Vector3 = Vector3(0.0, -0.09, -0.025)
	var nf: Vector3 = Vector3(0.0, 0.15, 1.0).normalized()
	var nb: Vector3 = Vector3(0.0, 0.15, -1.0).normalized()
	_add_tri(st, tl, nf, tr, nf, mid_f, nf)
	_add_tri(st, tl, nf, mid_f, nf, tip, nf)
	_add_tri(st, mid_f, nf, tr, nf, tip, nf)
	_add_tri(st, tr, nb, tl, nb, mid_b, nb)
	_add_tri(st, mid_b, nb, tl, nb, tip, nb)
	_add_tri(st, tr, nb, mid_b, nb, tip, nb)
	var mesh: ArrayMesh = _commit_indexed(st)
	_cache[KEY] = mesh
	return mesh
