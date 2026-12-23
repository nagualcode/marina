class_name Ch1Props
extends Node3D
## Procedural 3D props and animated landmarks for all 5 Chapter 1 locations.

var vila_props: VilaProps

# Bosque interactive refs
var trunk_whole: Node3D
var trunk_stump: Node3D

# Praia interactive refs
var castle_levels: Array[Node3D] = []
var shell_node: Node3D
var lighthouse_beacon: Node3D
var boats: Array[Node3D] = []
var gulls: Array[Node3D] = []

# Tunel interactive refs
var lever_arm: Node3D
var trolinho_node: Node3D
var trolinho_pump: Node3D
var trolinho_rider: Node3D

# Colina interactive refs
var colina_sails: Array[Node3D] = []
var rope_planks: Array[Node3D] = []
var chime_tubes: Array[Node3D] = []
var windsocks: Array[Node3D] = []
var bridge_sway_amp: float = 0.0

var _place: String = "vila"
var _time: float = 0.0
var _ambient: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build_place(key: String, terrain: DioramaTerrain, flags: Dictionary) -> void:
	for ch in get_children():
		ch.queue_free()
	vila_props = null
	trunk_whole = null
	trunk_stump = null
	shell_node = null
	lighthouse_beacon = null
	lever_arm = null
	trolinho_node = null
	trolinho_pump = null
	trolinho_rider = null
	bridge_sway_amp = 0.0
	castle_levels.clear()
	boats.clear()
	gulls.clear()
	colina_sails.clear()
	rope_planks.clear()
	chime_tubes.clear()
	windsocks.clear()
	_ambient.clear()
	_place = key
	_rng.seed = 900 + key.hash() % 500

	match key:
		"vila":
			vila_props = VilaProps.new()
			add_child(vila_props)
			vila_props.build_vila(terrain, bool(flags.get("ponte_ok", false)))
			if bool(flags.get("final", false)):
				# Cozy warm twilight festival plaza lamps (limit OmniLight3D to 2 for mobile GLES3!)
				for pos in [Vector3(12.3, 2.0, 8.1), Vector3(16.9, 2.0, 12.4)]:
					var ol: OmniLight3D = OmniLight3D.new()
					ol.light_color = Color("#ffc46b")
					ol.light_energy = 0.78
					ol.omni_range = 8.5
					ol.position = pos
					add_child(ol)
		"bosque":
			_build_bosque(terrain, flags)
		"praia":
			_build_praia(terrain, flags)
		"tunel":
			_build_tunel(terrain, flags)
		"colina":
			_build_colina(terrain, flags)


func set_bridge_repaired(repaired: bool) -> void:
	if vila_props != null:
		vila_props.set_bridge_repaired(repaired)


func shake_orange_tree() -> void:
	if vila_props != null:
		vila_props.shake_orange_tree()


func hide_collected_oranges() -> void:
	if vila_props != null:
		vila_props.hide_collected_oranges()


func set_trunk_cut(is_cut: bool) -> void:
	if trunk_whole != null:
		trunk_whole.visible = not is_cut
	if trunk_stump != null:
		trunk_stump.visible = is_cut


func set_castle_level(lvl: int) -> void:
	for i in castle_levels.size():
		castle_levels[i].visible = (i <= lvl)


func hide_shell() -> void:
	if shell_node != null:
		shell_node.visible = false


func set_lever_state(right_south: bool) -> void:
	if lever_arm != null:
		lever_arm.rotation.z = -0.52 if right_south else 0.52


func _add_mesh(parent: Node3D, mesh: Mesh, hex_col: Variant, gloss: float, pat: int, pos: Vector3, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, sway: float = 0.0, em: float = 0.0, cast_sh: bool = true) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = ToyMaterial.get_mat(hex_col, gloss, pat, sway, em)
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _box(parent: Node3D, size: Vector3, radius: float, hex_col: Variant, gloss: float, pat: int, pos: Vector3, rot: Vector3 = Vector3.ZERO, em: float = 0.0) -> MeshInstance3D:
	return _add_mesh(parent, ProcMesh.rounded_box(size, radius, 2), hex_col, gloss, pat, pos, rot, Vector3.ONE, 0.0, em)


func _add_ao(parent: Node3D, rx: float, rz: float, alpha: float = 0.32, pos: Vector3 = Vector3.ZERO) -> void:
	var sm: MeshInstance3D = MeshInstance3D.new()
	sm.mesh = ProcMesh.contact_quad()
	sm.scale = Vector3(rx, 1.0, rz)
	sm.position = Vector3(pos.x, 0.011, pos.z)
	sm.material_override = ToyMaterial.get_contact_ao_mat(alpha)
	sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sm)


func _tree(pos: Vector3, variant: int, lod: int, terrain: DioramaTerrain, block: bool = true) -> void:
	if block:
		terrain.register_obstacle_circle(Vector2(pos.x, pos.z), 0.36)
	var root: Node3D = Node3D.new()
	root.position = pos
	var sc: float = 0.86 + _rng.randf() * 0.26
	root.scale = Vector3(sc, sc, sc)
	root.rotation.y = _rng.randf() * TAU
	add_child(root)
	_add_ao(root, 0.96, 0.96, 0.32)
	var segs: int = 9 if lod == 0 else 11
	if variant == 3:
		_add_mesh(root, ProcMesh.cylinder(0.16, 0.11, 0.72, 0.03, 10), "#8a5a38", 0.32, 2, Vector3.ZERO)
		for k in 4:
			var a: float = float(k) * 1.57 + 0.3
			_add_mesh(root, ProcMesh.tapered_capsule(0.065, 0.03, 0.24, 6), "#8a5a38", 0.32, 2, Vector3(cos(a) * 0.08, 0.11, sin(a) * 0.08), Vector3(0.0, -a, 0.95))
		var tiers: Array = [
			[0.54, 0.82, 0.28, 0.74, "#3f945c"],
			[1.06, 0.68, 0.22, 0.68, "#54ae70"],
			[1.56, 0.53, 0.14, 0.62, "#3f945c"],
			[2.02, 0.36, 0.04, 0.58, "#66c07e"],
		]
		for ti in tiers:
			_add_mesh(root, ProcMesh.cylinder(float(ti[1]), float(ti[2]), float(ti[3]), 0.10, segs), str(ti[4]), 0.40, 1, Vector3(0.0, float(ti[0]), 0.0), Vector3.ZERO, Vector3.ONE, 0.06 * float(ti[0]))
	else:
		var pals: Array = [
			["#4da852", "#6ec662"],
			["#5cb656", "#80d668"],
			["#e6a648", "#f6c66a"],
		]
		var pal: Array = pals[variant % pals.size()] as Array
		_add_mesh(root, ProcMesh.cylinder(0.16, 0.11, 0.92, 0.03, 10), "#8e5c3a", 0.34, 2, Vector3.ZERO)
		for k in 4:
			var a: float = float(k) * 1.57 + 0.4
			_add_mesh(root, ProcMesh.tapered_capsule(0.065, 0.03, 0.24, 6), "#8e5c3a", 0.34, 2, Vector3(cos(a) * 0.08, 0.11, sin(a) * 0.08), Vector3(0.0, -a, 0.95))
		var cushions: Array = [
			[Vector3(0.0, 1.52, 0.0), 0.64, pal[0]],
			[Vector3(0.45, 1.28, 0.14), 0.42, pal[1]],
			[Vector3(-0.44, 1.26, 0.18), 0.42, pal[0]],
			[Vector3(0.06, 1.30, -0.45), 0.41, pal[1]],
			[Vector3(0.10, 1.24, 0.45), 0.39, pal[0]],
			[Vector3(-0.18, 1.92, -0.14), 0.43, pal[1]],
			[Vector3(0.22, 1.88, 0.12), 0.37, pal[1]],
		]
		for c in cushions:
			var cp: Vector3 = c[0] as Vector3
			var cr: float = float(c[1])
			_add_mesh(root, ProcMesh.sphere(cr, cr * 0.92, cr, segs), str(c[2]), 0.40, 1, cp, Vector3.ZERO, Vector3.ONE, 0.07)


func _house(top_left: Vector3, w: float, d: float, wall_col: String, roof_col: String, accent_col: String, terrain: DioramaTerrain) -> void:
	terrain.register_obstacle_rect(Rect2(top_left.x - 0.1, top_left.z - 0.1, w + 0.2, d + 0.2))
	var root: Node3D = Node3D.new()
	root.position = Vector3(top_left.x + w * 0.5, 0.0, top_left.z + d * 0.5)
	add_child(root)
	_add_ao(root, w * 0.72, d * 0.72, 0.32)
	var h: float = 1.62
	_box(root, Vector3(w + 0.22, 0.22, d + 0.22), 0.05, "#d8cfbe", 0.28, 3, Vector3(0, 0.11, 0))
	_box(root, Vector3(w, h, d), 0.09, wall_col, 0.28, 0, Vector3(0, 0.18 + h * 0.5, 0))
	_add_mesh(root, ProcMesh.gable_roof(w + 0.52, d + 0.56, 1.05), roof_col, 0.44, 5, Vector3(0, 0.18 + h - 0.04, 0))
	_add_mesh(root, ProcMesh.cylinder(0.09, 0.09, w + 0.62, 0.04, 12), ToyMaterial.shade(roof_col, 0.80), 0.45, 0, Vector3(-(w + 0.62) * 0.5, 0.18 + h + 0.99, 0), Vector3(0, 0, -PI * 0.5))
	_box(root, Vector3(0.64, 0.90, 0.08), 0.04, "#fff6e6", 0.32, 0, Vector3(-w * 0.15, 0.60, d * 0.5))
	_box(root, Vector3(0.54, 0.84, 0.12), 0.04, accent_col, 0.55, 2, Vector3(-w * 0.15, 0.58, d * 0.5 + 0.03))
	_box(root, Vector3(0.56, 0.50, 0.10), 0.03, "#ffeeb0", 0.85, 0, Vector3(w * 0.22, 1.04, d * 0.5 + 0.025), Vector3.ZERO, 0.36)
	for s in [-1.0, 1.0]:
		_box(root, Vector3(0.13, 0.50, 0.07), 0.02, accent_col, 0.42, 2, Vector3(w * 0.22 + s * 0.35, 1.04, d * 0.5 + 0.03))


func _sign(pos: Vector3, yaw: float, text_key: String = "") -> void:
	var root: Node3D = Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	_add_mesh(root, ProcMesh.cylinder(0.06, 0.05, 1.05, 0.015, 8), "#8a5a3a", 0.36, 2, Vector3.ZERO)
	_box(root, Vector3(0.96, 0.34, 0.08), 0.025, "#e6c38c", 0.38, 2, Vector3(0.12, 0.85, 0))
	if not text_key.is_empty():
		var txt: String = I18n.t(text_key)
		for side in [1.0, -1.0]:
			var lbl: Label3D = Label3D.new()
			lbl.text = txt
			lbl.font = UiTheme.get_font()
			lbl.font_size = 44
			lbl.pixel_size = 0.0046
			lbl.modulate = Color("#4a2d1c")
			lbl.outline_size = 0
			lbl.set_meta("i18n_key", text_key)
			lbl.position = Vector3(0.12, 0.85, side * 0.048)
			if side < 0.0:
				lbl.rotation.y = PI
			root.add_child(lbl)


func _rock(pos: Vector3, mossy: bool = false, sc: float = 1.0) -> void:
	var root: Node3D = Node3D.new()
	root.position = pos
	root.scale = Vector3(sc, sc, sc)
	add_child(root)
	_add_ao(root, 0.68, 0.58, 0.28)
	_add_mesh(root, ProcMesh.sphere(0.42, 0.27, 0.34, 10), "#bdb6aa", 0.28, 3, Vector3(0.0, 0.14, 0.0))
	_add_mesh(root, ProcMesh.sphere(0.24, 0.18, 0.22, 8), "#b0a99d", 0.28, 3, Vector3(0.26, 0.09, 0.11))
	_add_mesh(root, ProcMesh.sphere(0.19, 0.13, 0.17, 8), "#c8c2b6", 0.28, 3, Vector3(-0.24, 0.07, 0.13))
	if mossy:
		_add_mesh(root, ProcMesh.sphere(0.30, 0.12, 0.24, 8), "#68b856", 0.34, 1, Vector3(-0.04, 0.33, -0.02))


func _mush(pos: Vector3, col: String = "#e8544a") -> void:
	_add_mesh(self, ProcMesh.cylinder(0.07, 0.055, 0.20, 0.01, 8), "#f5e8d0", 0.35, 0, pos)
	_add_mesh(self, ProcMesh.mould("cap", 0), col, 0.60, 0, pos + Vector3(0, 0.18, 0), Vector3.ZERO, Vector3(0.18, 0.16, 0.18))
	for k in 5:
		var a: float = float(k) * 1.3
		_add_mesh(self, ProcMesh.sphere(0.026, 0.016, 0.026, 6), "#fffdf8", 0.55, 0, pos + Vector3(cos(a) * 0.10, 0.27 - float(k % 2) * 0.016, sin(a) * 0.10), Vector3.ZERO, Vector3.ONE, 0.0, 0.0, false)


func _fern(pos: Vector3) -> void:
	for k in 5:
		var a: float = TAU * float(k) / 5.0
		_add_mesh(self, ProcMesh.mould("leaf", 0), "#4ca34b", 0.36, 1, pos + Vector3(cos(a) * 0.18, 0.14, sin(a) * 0.18), Vector3(0.4, -a, 0.2), Vector3(0.26, 0.22, 0.26), 0.14, 0.0, false)


func _reeds(pos: Vector3) -> void:
	for k in 4:
		var off: Vector3 = Vector3(float(k - 1) * 0.14, 0.0, sin(float(k)) * 0.12)
		_add_mesh(self, ProcMesh.tapered_capsule(0.025, 0.012, 0.56 + float(k % 2) * 0.16, 6), "#5c9e44", 0.36, 0, pos + off, Vector3(0.06, 0, float(k - 1) * 0.08), Vector3.ONE, 0.22, 0.0, false)


func _build_bosque(terrain: DioramaTerrain, flags: Dictionary) -> void:
	var lod: int = PaceManager.get_lod_level()
	# Ancient 1000-year hollow oak (carvalho)
	terrain.register_obstacle_circle(Vector2(4.6, 6.2), 0.95)
	var oak: Node3D = Node3D.new()
	oak.position = Vector3(4.6, 0.0, 6.2)
	add_child(oak)
	_add_ao(oak, 1.95, 1.95, 0.36)
	_add_mesh(oak, ProcMesh.cylinder(0.86, 0.58, 2.5, 0.08, 16), "#6f4a2e", 0.32, 2, Vector3.ZERO)
	for k in 6:
		var a: float = float(k) * 1.047 + 0.2
		_add_mesh(oak, ProcMesh.tapered_capsule(0.28, 0.12, 0.95, 7), "#6f4a2e", 0.32, 2, Vector3(cos(a) * 0.42, 0.36, sin(a) * 0.42), Vector3(0.0, -a, 0.98))
	_add_mesh(oak, ProcMesh.sphere(0.32, 0.42, 0.12, 10), "#2c1e16", 0.2, 0, Vector3(0, 0.72, 0.68))
	for oc in [
		[Vector3(0.0, 2.95, 0.0), 1.48, "#469448"],
		[Vector3(1.12, 2.55, 0.35), 0.96, "#5cb254"],
		[Vector3(-1.05, 2.60, 0.40), 0.98, "#469448"],
		[Vector3(0.15, 2.58, -1.08), 0.95, "#5cb254"],
		[Vector3(0.25, 2.52, 1.06), 0.92, "#469448"],
		[Vector3(-0.48, 3.68, -0.30), 0.98, "#6ac05e"],
		[Vector3(0.62, 3.55, 0.35), 0.88, "#5cb254"],
	]:
		var r: float = float(oc[1])
		_add_mesh(oak, ProcMesh.sphere(r, r * 0.88, r, 12), str(oc[2]), 0.38, 1, oc[0] as Vector3, Vector3.ZERO, Vector3.ONE, 0.07)

	# Choppable fallen dry trunk (tronco)
	terrain.register_obstacle_rect(Rect2(5.1, 15.1, 2.8, 1.0))
	trunk_whole = Node3D.new()
	trunk_whole.position = Vector3(6.5, 0.34, 15.6)
	add_child(trunk_whole)
	_add_mesh(trunk_whole, ProcMesh.cylinder(0.38, 0.34, 2.5, 0.05, 14), "#8c5c34", 0.35, 2, Vector3(-1.25, 0, 0), Vector3(0, 0, -PI * 0.5))
	_add_mesh(trunk_whole, ProcMesh.sphere(0.45, 0.18, 0.36, 10), "#68ad4a", 0.32, 1, Vector3(-0.3, 0.32, 0))
	trunk_stump = Node3D.new()
	trunk_stump.position = Vector3(5.6, 0.0, 15.6)
	add_child(trunk_stump)
	_add_mesh(trunk_stump, ProcMesh.cylinder(0.42, 0.38, 0.48, 0.04, 14), "#8c5c34", 0.35, 2, Vector3.ZERO)
	_add_mesh(trunk_stump, ProcMesh.cylinder(0.34, 0.34, 0.06, 0.01, 14), "#e2be8a", 0.30, 0, Vector3(0, 0.46, 0))
	set_trunk_cut(bool(flags.get("tronco_cortado", false)))

	# Mossy stone shrine
	var sh: Node3D = Node3D.new()
	sh.position = Vector3(2.4, 0.0, 13.1)
	add_child(sh)
	_box(sh, Vector3(0.95, 0.32, 0.78), 0.05, "#a6a096", 0.28, 3, Vector3(0, 0.16, 0))
	_box(sh, Vector3(0.68, 0.78, 0.56), 0.05, "#bbb4a8", 0.30, 3, Vector3(0, 0.68, 0))
	_add_mesh(sh, ProcMesh.gable_roof(0.98, 0.88, 0.42), "#8c867d", 0.34, 3, Vector3(0, 1.06, 0))
	_add_mesh(sh, ProcMesh.sphere(0.14, 0.14, 0.14, 8), "#ffd980", 0.9, 0, Vector3(0, 0.72, 0.32), Vector3.ZERO, Vector3.ONE, 0.0, 0.6)

	# Sitting stone beside Raposo
	_rock(Vector3(10.3, 0.0, 6.3), true, 1.35)

	# Magical Ancient Willow (elder tree) on the lake island!
	terrain.register_obstacle_circle(Vector2(18.6, 11.9), 0.85)
	var el: Node3D = Node3D.new()
	el.position = Vector3(18.6, 0.0, 11.9)
	add_child(el)
	_add_mesh(el, ProcMesh.cylinder(0.62, 0.42, 2.3, 0.08, 16), "#c4b49a", 0.36, 2, Vector3.ZERO)
	_add_mesh(el, ProcMesh.sphere(1.65, 1.15, 1.55, 16), "#5eb86a", 0.44, 1, Vector3(0, 2.75, 0), Vector3.ZERO, Vector3.ONE, 0.12, 0.04)
	_add_mesh(el, ProcMesh.sphere(1.15, 0.85, 1.10, 12), "#9ce072", 0.48, 1, Vector3(0.45, 3.2, 0.35), Vector3.ZERO, Vector3.ONE, 0.15, 0.08)
	for k in 6:
		var a: float = TAU * float(k) / 6.0
		var orb: MeshInstance3D = _add_mesh(el, ProcMesh.sphere(0.11, 0.11, 0.11, 8), "#ffe87a", 0.85, 0, Vector3(cos(a) * 1.35, 1.8 + sin(a) * 0.4, sin(a) * 1.35), Vector3.ZERO, Vector3.ONE, 0.0, 0.55, false)
		_ambient.append({"node": orb, "kind": "mote", "base": orb.position, "phase": float(k) * 1.1, "speed": 1.1})

	_sign(Vector3(1.6, 0.0, 11.2), PI, "Vila")

	# 8-mushroom fairy ring at (9.0, 4.4)
	for k in 8:
		var a: float = float(k) * TAU / 8.0
		_mush(Vector3(9.0 + cos(a) * 0.85, 0.0, 4.4 + sin(a) * 0.85), "#ff7ea6" if k % 2 == 0 else "#e8544a")
	for mp in [Vector3(6.2, 0, 10.2), Vector3(8.4, 0, 16.0), Vector3(2.8, 0, 4.6), Vector3(12.6, 0, 15.8)]:
		_mush(mp)

	# Lily pads floating on the lake
	for lp in [Vector3(15.4, -0.30, 13.4), Vector3(20.4, -0.30, 14.6), Vector3(16.6, -0.30, 9.6), Vector3(14.0, -0.30, 11.2), Vector3(21.2, -0.30, 11.4)]:
		_add_mesh(self, ProcMesh.cylinder(0.46, 0.46, 0.05, 0.015, 14), "#56ab52", 0.48, 0, lp)
		if int(lp.x) % 2 == 0:
			_add_mesh(self, ProcMesh.sphere(0.14, 0.09, 0.14, 8), "#ffaac4", 0.5, 0, lp + Vector3(0.08, 0.07, -0.04))

	# Forest perimeter trees
	var trees: Array = [
		[1.2, 2.6, 3], [3.6, 1.4, 3], [6.4, 2.2, 0], [9.4, 1.6, 3], [12.4, 2.2, 3],
		[15.0, 2.4, 0], [18.0, 2.2, 3], [21.2, 3.2, 3], [23.6, 6.2, 3], [24.4, 10.4, 0],
		[24.6, 14.4, 3], [23.4, 18.4, 3], [20.4, 20.2, 0], [16.4, 20.8, 3], [12.4, 20.6, 3],
		[9.6, 19.4, 0], [5.4, 19.6, 3], [2.4, 17.2, 3], [1.2, 6.4, 0], [10.6, 3.6, 0],
		[13.6, 5.0, 3], [2.2, 15.4, 0], [8.6, 17.6, 3], [19.6, 6.2, 0], [11.6, 16.6, 0],
		[7.8, 3.4, 1], [16.6, 4.2, 1], [21.4, 7.4, 2], [19.4, 18.8, 1], [14.4, 2.6, 2],
	]
	for t in trees:
		var ta: Array = t as Array
		_tree(Vector3(float(ta[0]), 0.0, float(ta[1])), int(ta[2]), lod, terrain)

	for fp in [Vector3(11.0, 0, 8.0), Vector3(6.2, 0, 4.4), Vector3(15.2, 0, 3.8), Vector3(7.6, 0, 8.8), Vector3(9.0, 0, 14.2), Vector3(3.4, 0, 12.0), Vector3(10.6, 0, 18.4)]:
		_fern(fp)
	for rp in [Vector3(12.4, 0, 10.4), Vector3(13.4, 0, 15.2), Vector3(16.4, 0, 16.8), Vector3(21.8, 0, 9.2), Vector3(22.4, 0, 14.6)]:
		_reeds(rp)


func _build_praia(terrain: DioramaTerrain, flags: Dictionary) -> void:
	var lod: int = PaceManager.get_lod_level()
	# Mine tunnel mouth on western rocks
	terrain.register_obstacle_rect(Rect2(1.0, 7.3, 3.4, 3.6))
	var mine: Node3D = Node3D.new()
	mine.position = Vector3(3.0, 0.0, 9.2)
	add_child(mine)
	_add_mesh(mine, ProcMesh.sphere(1.85, 1.95, 2.25, 14), "#9a948c", 0.25, 3, Vector3(-0.6, 1.15, 0))
	_box(mine, Vector3(0.45, 1.9, 1.8), 0.06, "#140e1c", 0.1, 0, Vector3(0.95, 0.95, 0))
	for sz in [-0.95, 0.95]:
		_box(mine, Vector3(0.28, 2.05, 0.28), 0.03, "#8a5a36", 0.35, 2, Vector3(1.15, 1.0, sz))
	_box(mine, Vector3(0.38, 0.32, 2.3), 0.04, "#7a4e2e", 0.35, 2, Vector3(1.15, 2.05, 0))

	# Striped red-and-white lighthouse!
	terrain.register_obstacle_circle(Vector2(22.6, 4.4), 1.35)
	var lh: Node3D = Node3D.new()
	lh.position = Vector3(22.6, 0.0, 4.4)
	add_child(lh)
	for k in 5:
		var col: String = "#e85444" if k % 2 == 0 else "#f6f2e8"
		var r0: float = lerpf(1.18, 0.72, float(k) / 5.0)
		var r1: float = lerpf(1.18, 0.72, float(k + 1) / 5.0)
		_add_mesh(lh, ProcMesh.cylinder(r0, r1, 0.92, 0.02, 18), col, 0.48, 0, Vector3(0, float(k) * 0.90, 0))
	_add_mesh(lh, ProcMesh.cylinder(0.90, 0.90, 0.18, 0.03, 18), "#3a4250", 0.6, 0, Vector3(0, 4.48, 0))
	lighthouse_beacon = Node3D.new()
	lighthouse_beacon.position = Vector3(0, 4.92, 0)
	lh.add_child(lighthouse_beacon)
	_add_mesh(lighthouse_beacon, ProcMesh.cylinder(0.55, 0.55, 0.72, 0.04, 16), "#fff3a0", 0.95, 0, Vector3(0, -0.35, 0), Vector3.ZERO, Vector3.ONE, 0.0, 1.1)
	_add_mesh(lh, ProcMesh.mould("cone", 1), "#e85444", 0.55, 0, Vector3(0, 5.24, 0), Vector3.ZERO, Vector3(0.76, 0.72, 0.76))

	# Dona Maré's blue-roofed cottage
	_house(Vector3(19.4, 0.0, 2.8), 2.2, 1.8, "#f5efe2", "#3f7fbf", "#ffcf4a", terrain)

	# Long wooden pier extending south over the turquoise sea
	var pier: Node3D = Node3D.new()
	pier.position = Vector3(17.5, 0.0, 15.5)
	add_child(pier)
	for k in 14:
		var z_off: float = lerpf(-3.2, 3.2, float(k) / 13.0)
		_box(pier, Vector3(1.65, 0.14, 0.36), 0.025, "#c6925c" if k % 2 == 0 else "#b4804c", 0.36, 2, Vector3(0, 0.16, z_off))
	for z_off in [-2.6, -0.8, 1.0, 2.8]:
		for sx in [-0.72, 0.72]:
			_add_mesh(pier, ProcMesh.cylinder(0.09, 0.08, 1.25, 0.02, 8), "#7a5234", 0.35, 2, Vector3(sx, -0.58, z_off))

	# Bobbing red & blue fishing boats
	for pair in [[Vector3(20.6, -0.24, 16.6), "#e8553e"], [Vector3(14.4, -0.24, 16.8), "#3f8fd9"]]:
		var pa: Array = pair as Array
		var b: Node3D = Node3D.new()
		b.position = pa[0] as Vector3
		add_child(b)
		_box(b, Vector3(1.05, 0.34, 2.15), 0.12, str(pa[1]), 0.58, 2, Vector3(0, 0.06, 0))
		_box(b, Vector3(0.76, 0.12, 1.55), 0.03, "#e8d2ae", 0.35, 2, Vector3(0, 0.22, 0))
		_box(b, Vector3(0.84, 0.08, 0.24), 0.02, "#a86e3e", 0.38, 2, Vector3(0, 0.28, -0.15))
		boats.append(b)

	# Detailed drying fishing net frame with wooden crossbar, woven turquoise net & cork floats
	for sx in [-0.72, 0.72]:
		_add_mesh(self, ProcMesh.cylinder(0.055, 0.048, 1.48, 0.012, 8), "#8c5c34", 0.36, 2, Vector3(14.4 + sx, 0.0, 10.6))
	_add_mesh(self, ProcMesh.cylinder(0.045, 0.045, 1.56, 0.01, 8), "#9e6b3f", 0.38, 2, Vector3(13.62, 1.38, 10.6), Vector3(0.0, 0.0, -PI * 0.5))
	for kx in 6:
		var nx: float = lerpf(13.82, 14.98, float(kx) / 5.0)
		_box(self, Vector3(0.06, 0.76, 0.04), 0.01, "#5ca8a0" if kx % 2 == 0 else "#4a928c", 0.32, 0, Vector3(nx, 0.96, 10.6))
	for ky in 3:
		var ny: float = lerpf(0.68, 1.22, float(ky) / 2.0)
		_box(self, Vector3(1.24, 0.055, 0.05), 0.01, "#62b2aa", 0.32, 0, Vector3(14.4, ny, 10.6))
	for kf in 5:
		var fx: float = lerpf(13.86, 14.94, float(kf) / 4.0)
		_add_mesh(self, ProcMesh.sphere(0.068, 0.068, 0.068, 8), "#ee5844" if kf % 2 == 0 else "#ffd23f", 0.65, 0, Vector3(fx, 1.38, 10.66))
	_add_ao(self, 0.95, 0.45, 0.25, Vector3(14.4, 0.0, 10.6))
	_add_ao(self, 1.15, 1.15, 0.28, Vector3(8.4, 0.0, 11.8))
	_add_mesh(self, ProcMesh.cylinder(0.05, 0.045, 1.85, 0.01, 8), "#d9c3a0", 0.4, 2, Vector3(8.4, 0, 11.8))
	_add_mesh(self, ProcMesh.mould("dome", 1), "#ee5844", 0.48, 4, Vector3(8.4, 1.42, 11.8), Vector3(0.18, 0, 0.14), Vector3(1.38, 0.55, 1.38))

	# 3-stage interactive sandcastle!
	var cs_root: Node3D = Node3D.new()
	cs_root.position = Vector3(10.6, 0.0, 11.4)
	add_child(cs_root)
	var l0: Node3D = Node3D.new()
	_box(l0, Vector3(0.85, 0.26, 0.85), 0.05, "#e6c684", 0.25, 0, Vector3(0, 0.13, 0))
	cs_root.add_child(l0)
	var l1: Node3D = Node3D.new()
	for sx in [-0.36, 0.36]:
		for sz in [-0.36, 0.36]:
			_add_mesh(l1, ProcMesh.cylinder(0.14, 0.12, 0.55, 0.02, 10), "#ecd092", 0.25, 0, Vector3(sx, 0.0, sz))
	cs_root.add_child(l1)
	var l2: Node3D = Node3D.new()
	_add_mesh(l2, ProcMesh.cylinder(0.22, 0.18, 0.78, 0.03, 12), "#ecd092", 0.25, 0, Vector3(0, 0.20, 0))
	_add_mesh(l2, ProcMesh.mould("cone", 0), "#ee5844", 0.55, 0, Vector3(0, 0.94, 0), Vector3.ZERO, Vector3(0.20, 0.32, 0.20))
	cs_root.add_child(l2)
	castle_levels = [l0, l1, l2]
	set_castle_level(int(flags.get("castelo_lvl", 0)))

	# Pink singing shell
	shell_node = Node3D.new()
	shell_node.position = Vector3(13.4, 0.12, 13.6)
	_add_mesh(shell_node, ProcMesh.sphere(0.22, 0.14, 0.18, 12), "#ff9ec2", 0.82, 0, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, 0.0, 0.25)
	add_child(shell_node)
	shell_node.visible = not bool(flags.get("has_concha", false))

	_sign(Vector3(14.2, 0.0, 1.4), 0.0, "Vila")
	_sign(Vector3(7.6, 0.0, 8.2), PI, "Mina")

	for t in [[9.2, 1.4, 3], [17.6, 1.2, 3], [6.6, 3.6, 3], [11.0, 0.8, 0]]:
		var ta: Array = t as Array
		_tree(Vector3(float(ta[0]), 0.0, float(ta[1])), int(ta[2]), lod, terrain)
	for rp in [Vector3(2.6, 0, 13.0), Vector3(20.6, 0, 9.2), Vector3(23.4, 0, 8.2), Vector3(12.0, 0, 15.8)]:
		_rock(rp, false, 1.25)

	# Circling white seagulls overhead
	for i in 3:
		var g: Node3D = Node3D.new()
		_box(g, Vector3(0.55, 0.06, 0.16), 0.02, "#ffffff", 0.4, 0, Vector3(0, 0, 0))
		add_child(g)
		gulls.append(g)


func _build_tunel(terrain: DioramaTerrain, flags: Dictionary) -> void:
	# Steel rails & wooden sleepers along all 3 minecart tracks
	for rline in terrain.rails:
		var pts: Array = rline as Array
		for k in (pts.size() - 1):
			var a: Vector2 = pts[k] as Vector2
			var b: Vector2 = pts[k + 1] as Vector2
			var seg_len: float = a.distance_to(b)
			var dir: Vector2 = (b - a).normalized()
			var yaw: float = atan2(dir.x, dir.y)
			var mid: Vector2 = (a + b) * 0.5
			var n_ties: int = maxi(2, int(seg_len * 2.2))
			for ti in n_ties:
				var p: Vector2 = a.lerp(b, (float(ti) + 0.5) / float(n_ties))
				_box(self, Vector3(0.95, 0.07, 0.16), 0.015, "#6b4a30", 0.3, 2, Vector3(p.x, 0.04, p.y), Vector3(0, yaw, 0))
			for side in [-0.30, 0.30]:
				var perp: Vector2 = Vector2(-dir.y, dir.x) * side
				_box(self, Vector3(0.08, 0.09, seg_len + 0.1), 0.01, "#aeb8c4", 0.80, 0, Vector3(mid.x + perp.x, 0.11, mid.y + perp.y), Vector3(0, yaw, 0))

	# Wooden trestle bridge over chasm (12.2, 8.9 -> 16.2, 9.9)
	for k in 5:
		var p: Vector2 = Vector2(12.2, 8.9).lerp(Vector2(16.2, 9.9), float(k) / 4.0)
		_box(self, Vector3(0.18, 1.5, 0.18), 0.02, "#6a472c", 0.3, 2, Vector3(p.x, -0.75, p.y - 0.35))
		_box(self, Vector3(0.18, 1.5, 0.18), 0.02, "#6a472c", 0.3, 2, Vector3(p.x, -0.75, p.y + 0.35))

	# North dead-end rubble
	for k in 5:
		_rock(Vector3(17.5 + _rng.randf_range(-0.9, 0.9), 0.0, 2.4 + _rng.randf_range(-0.7, 0.7)), false, 1.15)

	# Switch lever at fork (8.4, 5.6)
	var lv: Node3D = Node3D.new()
	lv.position = Vector3(8.4, 0.0, 5.6)
	add_child(lv)
	_box(lv, Vector3(0.56, 0.22, 0.42), 0.04, "#545a68", 0.65, 0, Vector3(0, 0.11, 0))
	lever_arm = Node3D.new()
	lever_arm.position = Vector3(0, 0.20, 0)
	lv.add_child(lever_arm)
	_add_mesh(lever_arm, ProcMesh.cylinder(0.045, 0.04, 0.92, 0.01, 8), "#aeb8c4", 0.85, 0, Vector3.ZERO)
	_add_mesh(lever_arm, ProcMesh.sphere(0.12, 0.12, 0.12, 10), "#ee4f3f", 0.85, 0, Vector3(0, 0.96, 0))
	set_lever_state(bool(flags.get("desvio", false)))

	_sign(Vector3(7.2, 0.0, 5.4), 0.35, "Desvio")

	# 6 glowing crystal clusters + 3 soft OmniLight3D accents (mobile GLES3 safe!)
	var crystals: Array = [
		[Vector3(3.4, 0, 4.6), "#4cc4ff", true],
		[Vector3(6.6, 0, 9.6), "#ff6eb8", false],
		[Vector3(13.4, 0, 3.4), "#5ee89c", true],
		[Vector3(18.6, 0, 1.6), "#4cc4ff", false],
		[Vector3(21.2, 0, 9.2), "#ffcf4a", true],
		[Vector3(11.2, 0, 6.2), "#a87cff", false],
	]
	for c in crystals:
		var ca: Array = c as Array
		var cp: Vector3 = ca[0] as Vector3
		var cc: String = str(ca[1])
		for s in [-0.18, 0.0, 0.20]:
			_add_mesh(self, ProcMesh.mould("cone", 0), cc, 0.92, 0, cp + Vector3(s, 0.0, s * 0.4), Vector3(s * 0.6, 0, -s * 0.8), Vector3(0.24, 0.85 + absf(s) * 0.8, 0.24), 0.0, 0.48)
		if bool(ca[2]):
			var ol: OmniLight3D = OmniLight3D.new()
			ol.light_color = Color.html(cc)
			ol.light_energy = 0.95
			ol.omni_range = 7.2
			ol.position = cp + Vector3(0, 0.9, 0)
			add_child(ol)

	# Stalagmites & timber beams
	for sp in [Vector3(2.4, 0, 5.4), Vector3(7.6, 0, 8.8), Vector3(15.6, 0, 2.2), Vector3(19.4, 0, 11.6)]:
		_add_mesh(self, ProcMesh.mould("cone", 0), "#5e5464", 0.22, 3, sp, Vector3.ZERO, Vector3(0.45, 1.2, 0.45))
	for bp in [Vector3(4.4, 0, 7.0), Vector3(18.4, 0, 10.2)]:
		for sz in [-1.45, 1.45]:
			_box(self, Vector3(0.24, 2.2, 0.24), 0.03, "#7a5234", 0.3, 2, bp + Vector3(0, 1.1, sz))
		_box(self, Vector3(0.32, 0.28, 3.2), 0.03, "#6b462c", 0.3, 2, bp + Vector3(0, 2.25, 0))

	# Rideable Trolinho minecart!
	trolinho_node = Node3D.new()
	trolinho_node.name = "Trolinho"
	trolinho_node.position = Vector3(20.0, 0.0, 10.3) if bool(flags.get("trol_fim", false)) else Vector3(2.6, 0.0, 7.0)
	add_child(trolinho_node)
	_box(trolinho_node, Vector3(1.18, 0.20, 0.92), 0.04, "#a86e3e", 0.45, 2, Vector3(0, 0.36, 0))
	for sx in [-0.42, 0.42]:
		for sz in [-0.44, 0.44]:
			_add_mesh(trolinho_node, ProcMesh.cylinder(0.18, 0.18, 0.09, 0.02, 12), "#545c68", 0.80, 0, Vector3(sx, 0.20, sz - 0.04), Vector3(PI * 0.5, 0, 0))
	_add_mesh(trolinho_node, ProcMesh.cylinder(0.05, 0.04, 0.55, 0.01, 8), "#5a606c", 0.72, 0, Vector3(0.18, 0.44, 0))
	trolinho_pump = Node3D.new()
	trolinho_pump.position = Vector3(0.18, 0.96, 0)
	trolinho_node.add_child(trolinho_pump)
	_box(trolinho_pump, Vector3(0.75, 0.08, 0.10), 0.02, "#aeb8c4", 0.85, 0, Vector3.ZERO)
	_box(trolinho_pump, Vector3(0.10, 0.10, 0.44), 0.02, "#e8453c", 0.65, 0, Vector3(-0.36, 0, 0))
	_box(trolinho_pump, Vector3(0.10, 0.10, 0.44), 0.02, "#e8453c", 0.65, 0, Vector3(0.36, 0, 0))
	trolinho_rider = Node3D.new()
	trolinho_rider.position = Vector3(-0.22, 0.46, 0)
	trolinho_node.add_child(trolinho_rider)


func _build_colina(terrain: DioramaTerrain, _flags: Dictionary) -> void:
	var lod: int = PaceManager.get_lod_level()
	# Tunnel exit mouth & wooden platform
	terrain.register_obstacle_rect(Rect2(0.2, 9.4, 2.2, 2.8))
	var m_root: Node3D = Node3D.new()
	m_root.position = Vector3(1.2, 0.0, 10.8)
	add_child(m_root)
	_add_mesh(m_root, ProcMesh.sphere(1.5, 1.75, 1.85, 12), "#9c948c", 0.25, 3, Vector3(-0.4, 0.95, 0))
	_box(m_root, Vector3(0.42, 1.65, 1.45), 0.05, "#160e20", 0.1, 0, Vector3(0.72, 0.82, 0))
	_box(self, Vector3(2.4, 0.16, 1.4), 0.03, "#c48d56", 0.36, 2, Vector3(2.8, 0.08, 11.2))

	# Zeca's cozy cabana
	_house(Vector3(6.6, 0.0, 4.0), 2.2, 1.8, "#e6d6bc", "#cf6e48", "#6b8a4e", terrain)

	# 2 spinning hillside windmills
	for mp in [Vector3(4.4, 0, 16.2), Vector3(15.4, 0, 13.8)]:
		terrain.register_obstacle_circle(Vector2(mp.x, mp.z), 1.05)
		var wm: Node3D = Node3D.new()
		wm.position = mp
		add_child(wm)
		_add_mesh(wm, ProcMesh.cylinder(0.95, 0.68, 2.9, 0.05, 16), "#e2d6c0", 0.30, 3, Vector3.ZERO)
		_add_mesh(wm, ProcMesh.mould("dome", 1), "#d95b43", 0.45, 5, Vector3(0, 2.86, 0), Vector3.ZERO, Vector3(0.78, 0.85, 0.78))
		var sails: Node3D = Node3D.new()
		sails.position = Vector3(0, 2.55, 0.86)
		wm.add_child(sails)
		for k in 4:
			var arm: Node3D = Node3D.new()
			arm.rotation.z = float(k) * PI * 0.5
			sails.add_child(arm)
			_box(arm, Vector3(0.09, 1.95, 0.07), 0.02, "#8a5a36", 0.4, 2, Vector3(0, 0.98, 0.1))
			_box(arm, Vector3(0.42, 1.38, 0.04), 0.015, "#f5ead4", 0.35, 0, Vector3(0.22, 1.15, 0.12))
		colina_sails.append(sails)

	# Fluttering striped windsocks
	for wp in [Vector3(15.6, 0, 6.2), Vector3(20.4, 0, 5.6)]:
		_add_mesh(self, ProcMesh.cylinder(0.055, 0.045, 2.4, 0.01, 8), "#8f623e", 0.38, 2, wp)
		var sock: Node3D = Node3D.new()
		sock.position = wp + Vector3(0, 2.30, 0)
		add_child(sock)
		_add_mesh(sock, ProcMesh.cylinder(0.20, 0.08, 0.95, 0.02, 10), "#ee5844", 0.48, 4, Vector3(0, 0, 0), Vector3(0, 0, -PI * 0.5))
		windsocks.append(sock)

	# Suspended swaying Rope Bridge across sky chasm (16.2, 7.3 -> 19.8, 7.3)
	for k in 10:
		var u: float = float(k) / 9.0
		var pl: Node3D = Node3D.new()
		pl.position = Vector3(lerpf(16.1, 19.9, u), 0.14 - sin(u * PI) * 0.08, 7.3)
		add_child(pl)
		_box(pl, Vector3(0.32, 0.10, 1.12), 0.02, "#c6925c" if k % 2 == 0 else "#b4804c", 0.38, 2, Vector3.ZERO)
		rope_planks.append(pl)
	for sx in [16.1, 19.9]:
		for sz in [-0.60, 0.60]:
			_add_mesh(self, ProcMesh.cylinder(0.075, 0.065, 1.05, 0.02, 8), "#7a5234", 0.38, 2, Vector3(sx, 0, 7.3 + sz))

	# Colorful 5-tube Wind Chimes (sinos de vento)
	var ch_root: Node3D = Node3D.new()
	ch_root.position = Vector3(21.2, 0.0, 8.6)
	add_child(ch_root)
	_box(ch_root, Vector3(1.68, 0.16, 0.30), 0.03, "#e8574a", 0.55, 0, Vector3(0, 1.85, 0))
	for sx in [-0.72, 0.72]:
		_add_mesh(ch_root, ProcMesh.cylinder(0.06, 0.05, 1.85, 0.015, 8), "#9e6e42", 0.4, 2, Vector3(sx, 0, 0))
	var ch_cols: Array[String] = ["#f0584c", "#ff9a3a", "#ffd23f", "#5cc552", "#4f8ff0"]
	for i in 5:
		var tube: Node3D = Node3D.new()
		tube.position = Vector3((float(i) - 2.0) * 0.28, 1.78, 0.0)
		ch_root.add_child(tube)
		var l_t: float = 0.92 - float(i) * 0.10
		_add_mesh(tube, ProcMesh.cylinder(0.075, 0.075, l_t, 0.02, 12), ch_cols[i], 0.88, 0, Vector3(0, -l_t, 0), Vector3.ZERO, Vector3.ONE, 0.0, 0.15)
		chime_tubes.append(tube)

	# Tall layered rocky Spire (pico) where scared Mingau waits!
	terrain.register_obstacle_circle(Vector2(22.6, 6.4), 1.05)
	_add_mesh(self, ProcMesh.cylinder(1.18, 0.85, 1.45, 0.08, 14), "#948c82", 0.26, 3, Vector3(22.6, 0.0, 6.4))
	_add_mesh(self, ProcMesh.cylinder(0.86, 0.65, 1.85, 0.08, 14), "#a8a094", 0.26, 3, Vector3(22.6, 1.38, 6.4))
	_add_mesh(self, ProcMesh.cylinder(0.66, 0.62, 0.16, 0.04, 14), "#78bf52", 0.32, 1, Vector3(22.6, 3.16, 6.4))

	_sign(Vector3(14.6, 0.0, 6.6), 0.2, "Pico")
	for t in [[3.6, 5.4, 3], [11.6, 3.0, 3], [15.6, 4.2, 0], [2.0, 14.2, 3], [8.6, 17.2, 0], [15.4, 11.6, 3]]:
		var ta: Array = t as Array
		_tree(Vector3(float(ta[0]), 0.0, float(ta[1])), int(ta[2]), lod, terrain)


func _process(delta: float) -> void:
	_time += delta
	if is_instance_valid(lighthouse_beacon):
		lighthouse_beacon.rotation.y += delta * 1.4
	for i in boats.size():
		boats[i].position.y = -0.24 + sin(_time * 1.8 + float(i) * 1.9) * 0.06
		boats[i].rotation.z = sin(_time * 1.4 + float(i) * 1.4) * 0.06
	for i in gulls.size():
		var a: float = _time * 0.55 + float(i) * 2.1
		gulls[i].position = Vector3(13.0 + cos(a) * 6.5, 4.4 + float(i) * 0.65 + sin(a * 2.0) * 0.3, 10.5 + sin(a) * 4.5)
		gulls[i].rotation.y = -a
	for s in colina_sails:
		s.rotation.z -= delta * 1.15
	for i in windsocks.size():
		windsocks[i].rotation.y = sin(_time * 2.8 + float(i)) * 0.22
	for i in rope_planks.size():
		rope_planks[i].position.z = 7.3 + sin(_time * 3.1 + float(i) * 0.4) * bridge_sway_amp
	for i in chime_tubes.size():
		chime_tubes[i].rotation.z = sin(_time * 2.6 + float(i) * 0.7) * 0.14
	for ap in _ambient:
		var n: MeshInstance3D = ap["node"] as MeshInstance3D
		var base: Vector3 = ap["base"] as Vector3
		var ph: float = float(ap["phase"])
		var sp: float = float(ap["speed"])
		n.position = base + Vector3(sin(_time * sp + ph) * 0.25, cos(_time * sp * 0.9 + ph) * 0.22, cos(_time * sp * 0.7 + ph) * 0.25)
