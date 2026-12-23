class_name VilaProps
extends Node3D
## Procedural Vila Ventania buildings, trees, windmill, fountain, bridge, orchard & ambient life.

var bridge_broken_node: Node3D
var bridge_repaired_node: Node3D
var windmill_sails: Node3D
var big_orange_tree: Node3D
var big_orange_fruits: Array[MeshInstance3D] = []
var kite_node: Node3D
var fountain_spray: Array[MeshInstance3D] = []
var laundry_items: Array[MeshInstance3D] = []
var ambient_particles: Array[Dictionary] = []

var _time: float = 0.0
var _shake_timer: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build_vila(terrain: DioramaTerrain, bridge_repaired: bool = false) -> void:
	_rng.seed = 4201
	var lod: int = PaceManager.get_lod_level()

	# ---- Houses & Landmarks (exact coordinates from prototype index.html L1654-L1669) ----
	_build_house(Vector3(3.0, 0.0, 3.6), 3.0, 2.6, "#f6e9d5", "#e45c42", "#6998c4", true, false, terrain, "CasaMarina")
	# Warm glowing window hotspot hint on Marina's house (right/south side facing player)
	var win_glow: MeshInstance3D = _box(self, Vector3(0.14, 0.62, 0.64), 0.03, "#ffe896", 0.9, 0, Vector3(4.53, 1.38, 4.9), Vector3.ZERO, 0.9)
	win_glow.name = "MusicBoxWindow"

	_build_bench(Vector3(6.6, 0.0, 6.0), PI * 0.5)
	_build_horta(Vector3(2.3, 0.0, 6.7), 2.6, 0.9)
	_build_varal(Vector3(1.9, 0.0, 8.9), Vector3(5.8, 0.0, 8.9))
	_build_fence(Vector3(2.0, 0.0, 6.5), Vector3(2.0, 0.0, 10.1))
	_build_fence(Vector3(2.0, 0.0, 10.1), Vector3(6.2, 0.0, 10.1))
	terrain.register_obstacle_rect(Rect2(1.8, 6.4, 0.45, 3.9))
	terrain.register_obstacle_rect(Rect2(1.8, 9.9, 4.5, 0.4))

	# Bakery (Padaria da Dona Broa)
	_build_house(Vector3(9.6, 0.0, 5.2), 3.0, 2.4, "#f5e5d2", "#d97854", "#e98aa0", true, true, terrain, "Padaria")
	_build_coop(Vector3(6.4, 0.0, 9.8), terrain)
	_build_crates(Vector3(12.9, 0.0, 6.6))
	_build_barrel(Vector3(9.3, 0.0, 7.3))

	# Tool shop (Ferramentas Prego)
	_build_house(Vector3(16.2, 0.0, 5.4), 2.8, 2.4, "#e2ecf0", "#5d7f99", "#4f9aa8", false, true, terrain, "LojaPrego")
	_build_barrel(Vector3(19.3, 0.0, 7.4))

	# Windmill (Moinho)
	_build_windmill(Vector3(22.8, 0.0, 4.6), terrain)

	# Central Plaza Fountain & Festive Pennants
	_build_fountain(Vector3(14.6, 0.0, 10.2), terrain)
	_build_festoon(Vector3(14.6, 0.0, 10.2))

	# Post Office & Mailbox
	_build_house(Vector3(9.0, 0.0, 11.2), 2.2, 1.9, "#f5ebd4", "#5e8ec2", "#ffcf4a", false, false, terrain, "Correio")
	_build_mailbox(Vector3(11.6, 0.0, 13.3))

	# Carpentry Workshop & Woodpile
	_build_house(Vector3(8.8, 0.0, 13.9), 2.8, 2.1, "#eddcc4", "#a6693b", "#7a9e66", true, false, terrain, "Marcenaria")
	_build_woodpile(Vector3(8.3, 0.0, 16.5))

	# River Bridge (Broken vs Repaired)
	_build_bridge(Vector3(14.25, 0.0, 17.55), bridge_repaired)

	# Dona Flor's Cottage & Stone Well
	_build_house(Vector3(23.0, 0.0, 11.8), 2.0, 1.8, "#f3e3cd", "#e0794a", "#78b86a", false, false, terrain, "CasaFlor")
	_build_well(Vector3(25.6, 0.0, 14.6), terrain)

	# Orange Orchard (Dona Laranjona is big interactive tree!)
	big_orange_tree = _build_orange_tree(Vector3(20.5, 0.0, 13.6), true, terrain)
	for pos in [Vector3(17.7, 0.0, 13.1), Vector3(19.3, 0.0, 15.6), Vector3(22.6, 0.0, 16.0), Vector3(24.7, 0.0, 16.9)]:
		_build_orange_tree(pos, false, terrain)

	# Street Lamp Posts & Plaza Bench
	for pos in [Vector3(12.3, 0.0, 8.1), Vector3(17.2, 0.0, 8.4), Vector3(12.5, 0.0, 12.4), Vector3(16.9, 0.0, 12.4)]:
		_build_lamp_post(pos)
	_build_bench(Vector3(15.9, 0.0, 7.6), 0.0)

	# Exit Signposts
	_build_sign(Vector3(26.9, 0.0, 8.7), 0.3, "Bosque")
	_build_sign(Vector3(15.2, 0.0, 21.2), PI * 0.5, "Praia")

	# Trees around perimeter (exact spots from prototype L1667)
	var trees: Array = [
		[1.4, 2.4, 0], [4.2, 1.2, 3], [7.4, 1.8, 0], [9.6, 2.2, 1], [13.2, 2.4, 0],
		[15.6, 3.1, 3], [19.4, 2.6, 0], [26.6, 6.6, 3], [27.2, 12.6, 0], [26.8, 16.6, 1],
		[1.2, 11.8, 3], [3.5, 15.2, 0], [6.2, 15.4, 1], [1.8, 17.6, 0], [8.6, 20.2, 3],
		[18.6, 20.4, 0], [22.8, 20.4, 3], [25.6, 19.6, 0], [11.4, 2.6, 3], [24.6, 2.4, 3],
	]
	for t in trees:
		var ta: Array = t as Array
		_build_tree(Vector3(float(ta[0]), 0.0, float(ta[1])), int(ta[2]), lod, terrain)

	# Bushes, Rocks, Flowers, Reeds
	for p in [Vector3(12.2, 0, 4.6), Vector3(20.2, 0, 8.6), Vector3(7.9, 0, 12.8), Vector3(18.6, 0, 11.4), Vector3(26.0, 0, 9.0), Vector3(4.6, 0, 16.6), Vector3(11.6, 0, 19.7), Vector3(20.8, 0, 19.2)]:
		_build_bush(p)
	for p in [Vector3(3.0, 0, 19.6), Vector3(24.2, 0, 8.1), Vector3(16.6, 0, 19.6)]:
		_build_rock(p)
	for p in [Vector3(13.0, 0, 13.4), Vector3(16.4, 0, 13.3), Vector3(21.5, 0, 7.5), Vector3(5.2, 0, 11.5), Vector3(11.2, 0, 9.2), Vector3(17.9, 0, 9.9), Vector3(6.8, 0, 7.6)]:
		_build_flowers(p)
	for p in [Vector3(4.2, 0, 16.9), Vector3(22.0, 0, 16.6), Vector3(10.6, 0, 16.8)]:
		_build_reeds(p)

	# Tito & Lia's soaring colorful diamond kite!
	_build_kite(Vector3(21.5, 4.2, 6.2))

	# Ambient floating petals, butterflies, & fluffy clouds around diorama edge
	_build_ambient_life()


func set_bridge_repaired(repaired: bool) -> void:
	if bridge_broken_node != null:
		bridge_broken_node.visible = not repaired
	if bridge_repaired_node != null:
		bridge_repaired_node.visible = repaired


func shake_orange_tree() -> void:
	_shake_timer = 0.72


func hide_collected_oranges() -> void:
	for f in big_orange_fruits:
		if f != null:
			f.visible = false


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


func _add_ao(parent: Node3D, rx: float, rz: float, alpha: float = 0.34, pos: Vector3 = Vector3.ZERO) -> void:
	var sm: MeshInstance3D = MeshInstance3D.new()
	sm.mesh = ProcMesh.contact_quad()
	sm.scale = Vector3(rx, 1.0, rz)
	sm.position = Vector3(pos.x, 0.011, pos.z)
	sm.material_override = ToyMaterial.get_contact_ao_mat(alpha)
	sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sm)


func _build_house(top_left: Vector3, w: float, d: float, wall_col: String, roof_col: String, accent_col: String, chimney: bool, awning: bool, terrain: DioramaTerrain, hname: String) -> void:
	var cx: float = top_left.x + w * 0.5
	var cz: float = top_left.z + d * 0.5
	terrain.register_obstacle_rect(Rect2(top_left.x - 0.1, top_left.z - 0.1, w + 0.2, d + 0.2))

	var root: Node3D = Node3D.new()
	root.name = hname
	root.position = Vector3(cx, 0.0, cz)
	add_child(root)
	_add_ao(root, w * 0.72, d * 0.72, 0.32)

	var h: float = 1.65
	# Stone foundation plinth
	_box(root, Vector3(w + 0.24, 0.24, d + 0.24), 0.05, "#dfd5c3", 0.28, 3, Vector3(0, 0.12, 0))
	# Rounded plaster body + subtle timber corner beams
	_box(root, Vector3(w, h, d), 0.09, wall_col, 0.28, 0, Vector3(0, 0.18 + h * 0.5, 0))
	for sx in [-0.5, 0.5]:
		for sz in [-0.5, 0.5]:
			_box(root, Vector3(0.11, h - 0.06, 0.11), 0.02, "#b58962", 0.35, 2, Vector3(sx * (w - 0.04), 0.18 + h * 0.5, sz * (d - 0.04)))
	# Pitched scalloped terracotta/slate roof + contrasting ridge beam
	_add_mesh(root, ProcMesh.gable_roof(w + 0.54, d + 0.58, 1.08), roof_col, 0.44, 5, Vector3(0, 0.18 + h - 0.04, 0))
	_add_mesh(root, ProcMesh.cylinder(0.095, 0.095, w + 0.64, 0.04, 12), ToyMaterial.shade(roof_col, 0.80), 0.45, 0, Vector3(-(w + 0.64) * 0.5, 0.18 + h + 1.02, 0), Vector3(0, 0, -PI * 0.5))

	# Arched cozy wooden door facing +Z with cream trim frame & brass doorknob
	_box(root, Vector3(0.68, 0.94, 0.08), 0.04, "#fff6e6", 0.32, 0, Vector3(-w * 0.16, 0.62, d * 0.5))
	_box(root, Vector3(0.56, 0.86, 0.12), 0.04, accent_col, 0.55, 2, Vector3(-w * 0.16, 0.60, d * 0.5 + 0.03))
	_add_mesh(root, ProcMesh.sphere(0.045, 0.045, 0.045, 8), "#ffd23f", 0.92, 0, Vector3(-w * 0.16 + 0.17, 0.58, d * 0.5 + 0.11))
	# Warm mini porch lantern beside the door
	_add_mesh(root, ProcMesh.sphere(0.075, 0.09, 0.075, 8), "#ffe89e", 0.92, 0, Vector3(-w * 0.16 - 0.42, 1.08, d * 0.5 + 0.08), Vector3.ZERO, Vector3.ONE, 0.0, 0.65, false)
	# Stepping stone
	_box(root, Vector3(0.86, 0.08, 0.44), 0.03, "#cfc5b2", 0.25, 3, Vector3(-w * 0.16, 0.04, d * 0.5 + 0.28))

	# Glowing cozy window + cream mullions + shutters + planter box
	_box(root, Vector3(0.62, 0.56, 0.08), 0.03, "#fff6e6", 0.34, 0, Vector3(w * 0.22, 1.06, d * 0.5))
	_box(root, Vector3(0.54, 0.48, 0.10), 0.03, "#fff0b0", 0.88, 0, Vector3(w * 0.22, 1.06, d * 0.5 + 0.025), Vector3.ZERO, 0.42)
	_box(root, Vector3(0.54, 0.045, 0.12), 0.01, "#fff6e6", 0.32, 0, Vector3(w * 0.22, 1.06, d * 0.5 + 0.03))
	_box(root, Vector3(0.045, 0.48, 0.12), 0.01, "#fff6e6", 0.32, 0, Vector3(w * 0.22, 1.06, d * 0.5 + 0.03))
	_box(root, Vector3(0.70, 0.11, 0.19), 0.025, "#a67044", 0.35, 2, Vector3(w * 0.22, 0.76, d * 0.5 + 0.07))
	for s in [-1.0, 1.0]:
		_box(root, Vector3(0.15, 0.54, 0.08), 0.02, accent_col, 0.42, 2, Vector3(w * 0.22 + s * 0.38, 1.06, d * 0.5 + 0.03))
	# Tiny flower box greenery + blooms
	_add_mesh(root, ProcMesh.sphere(0.24, 0.08, 0.10, 8), "#5bb84e", 0.35, 1, Vector3(w * 0.22, 0.83, d * 0.5 + 0.10), Vector3.ZERO, Vector3.ONE, 0.0, 0.0, false)
	for fx in [-0.15, 0.0, 0.15]:
		_add_mesh(root, ProcMesh.sphere(0.068, 0.068, 0.068, 8), ["#ff7eb3", "#ffd23f", "#ffffff"][int(absf(fx * 10.0)) % 3], 0.42, 0, Vector3(w * 0.22 + fx, 0.88, d * 0.5 + 0.12), Vector3.ZERO, Vector3.ONE, 0.0, 0.0, false)

	if chimney:
		_box(root, Vector3(0.46, 0.88, 0.46), 0.05, "#d88a72", 0.28, 3, Vector3(w * 0.28, 0.18 + h + 0.72, -d * 0.18))
		_box(root, Vector3(0.56, 0.12, 0.56), 0.03, "#b86b56", 0.30, 3, Vector3(w * 0.28, 0.18 + h + 1.18, -d * 0.18))
		# Soft smoke puffs rising above chimney
		for k in 3:
			var p: MeshInstance3D = _add_mesh(root, ProcMesh.sphere(0.18, 0.16, 0.18, 10), "#fffaf2", 0.2, 0, Vector3(w * 0.28, 0.18 + h + 1.4 + float(k) * 0.35, -d * 0.18), Vector3.ZERO, Vector3.ONE, 0.0, 0.0, false)
			ambient_particles.append({"node": p, "kind": "smoke", "base": p.position, "phase": float(k) * 0.33, "speed": 0.42})

	if awning:
		_box(root, Vector3(w * 0.94, 0.12, 0.92), 0.04, accent_col, 0.45, 4, Vector3(0, 1.38, d * 0.5 + 0.42), Vector3(0.28, 0, 0))


func _build_coop(pos: Vector3, terrain: DioramaTerrain) -> void:
	terrain.register_obstacle_rect(Rect2(pos.x - 0.1, pos.z - 0.1, 1.3, 1.1))
	var root: Node3D = Node3D.new()
	root.position = Vector3(pos.x + 0.55, 0.0, pos.z + 0.45)
	add_child(root)
	_box(root, Vector3(1.15, 0.85, 0.92), 0.06, "#f5e3be", 0.32, 2, Vector3(0, 0.42, 0))
	_add_mesh(root, ProcMesh.gable_roof(1.38, 1.18, 0.52), "#cf5a42", 0.42, 5, Vector3(0, 0.82, 0))
	_box(root, Vector3(0.34, 0.42, 0.12), 0.03, "#5a3c2a", 0.3, 0, Vector3(0, 0.21, 0.44))


func _build_windmill(pos: Vector3, terrain: DioramaTerrain) -> void:
	terrain.register_obstacle_circle(Vector2(pos.x, pos.z), 1.35)
	var root: Node3D = Node3D.new()
	root.name = "Moinho"
	root.position = pos
	add_child(root)
	_add_mesh(root, ProcMesh.cylinder(1.22, 0.86, 3.6, 0.06, 20), "#f8efe0", 0.30, 3, Vector3(0, 0.0, 0))
	_add_mesh(root, ProcMesh.mould("dome", 1), "#d95b43", 0.46, 5, Vector3(0, 3.52, 0), Vector3.ZERO, Vector3(0.98, 1.05, 0.98))
	_box(root, Vector3(0.56, 0.85, 0.16), 0.04, "#7a4e32", 0.45, 2, Vector3(0, 0.42, 1.14))
	# Rotating sails hub facing +Z
	windmill_sails = Node3D.new()
	windmill_sails.position = Vector3(0.0, 3.15, 1.05)
	root.add_child(windmill_sails)
	_add_mesh(windmill_sails, ProcMesh.cylinder(0.18, 0.18, 0.35, 0.04, 12), "#6b4228", 0.5, 2, Vector3(0, 0, -0.1), Vector3(PI * 0.5, 0, 0))
	for k in 4:
		var arm: Node3D = Node3D.new()
		arm.rotation.z = float(k) * PI * 0.5
		windmill_sails.add_child(arm)
		_box(arm, Vector3(0.11, 2.35, 0.08), 0.02, "#8a5a36", 0.4, 2, Vector3(0, 1.18, 0.12))
		_box(arm, Vector3(0.52, 1.68, 0.04), 0.015, "#fff8e8", 0.35, 0, Vector3(0.28, 1.42, 0.15))


func _build_fountain(pos: Vector3, terrain: DioramaTerrain) -> void:
	terrain.register_obstacle_circle(Vector2(pos.x, pos.z), 1.38)
	var root: Node3D = Node3D.new()
	root.name = "Fonte"
	root.position = pos
	add_child(root)
	_add_ao(root, 1.72, 1.72, 0.34)
	# Outer stone basin
	_add_mesh(root, ProcMesh.cylinder(1.32, 1.38, 0.48, 0.06, 22), "#c9bfb0", 0.32, 3, Vector3(0, 0.0, 0))
	_add_mesh(root, ProcMesh.torus(1.30, 0.11, 24, 10), "#d6cdc0", 0.38, 3, Vector3(0, 0.46, 0))
	# Sparkling blue water disc
	_add_mesh(root, ProcMesh.cylinder(1.18, 1.18, 0.06, 0.02, 22), "#34b4e6", 0.85, 0, Vector3(0, 0.36, 0), Vector3.ZERO, Vector3.ONE, 0.0, 0.05)
	# Central pedestal + bowl
	_add_mesh(root, ProcMesh.cylinder(0.26, 0.18, 0.95, 0.04, 16), "#d6cdc0", 0.36, 3, Vector3(0, 0.36, 0))
	_add_mesh(root, ProcMesh.mould("bowl", 1), "#c9bfb0", 0.38, 3, Vector3(0, 1.12, 0), Vector3.ZERO, Vector3(0.58, 0.36, 0.58))
	_add_mesh(root, ProcMesh.sphere(0.18, 0.24, 0.18, 10), "#78ddff", 0.90, 0, Vector3(0, 1.48, 0), Vector3.ZERO, Vector3.ONE, 0.0, 0.08)
	# Animated sparkling water arcs
	for k in 6:
		var a: float = TAU * float(k) / 6.0
		var d: MeshInstance3D = _add_mesh(root, ProcMesh.sphere(0.08, 0.08, 0.08, 8), "#8ce6ff", 0.90, 0, Vector3(cos(a) * 0.42, 1.25, sin(a) * 0.42), Vector3.ZERO, Vector3.ONE, 0.0, 0.08, false)
		fountain_spray.append(d)


func _build_festoon(center: Vector3) -> void:
	# Cozy draped catenary rope garlands with triangular bunting pennants & warm glowing bulbs
	var colors: Array[String] = ["#ee584c", "#ffd23f", "#5ec2f0", "#ff8fb1", "#76cc56"]
	var posts: Array[Vector3] = [
		center + Vector3(-2.4, 0, -2.0), center + Vector3(2.4, 0, -2.0),
		center + Vector3(2.4, 0, 2.2), center + Vector3(-2.4, 0, 2.2),
	]
	for i in 4:
		var p: Vector3 = posts[i]
		_add_mesh(self, ProcMesh.cylinder(0.06, 0.05, 2.38, 0.015, 8), "#8a5a3a", 0.40, 2, p)
		_add_mesh(self, ProcMesh.sphere(0.09, 0.09, 0.09, 8), "#ffd23f", 0.78, 0, p + Vector3(0, 2.40, 0), Vector3.ZERO, Vector3.ONE, 0.0, 0.25, false)
		var q: Vector3 = posts[(i + 1) % 4]
		var yaw: float = atan2(q.x - p.x, q.z - p.z) + PI * 0.5
		var segs: int = 8
		for k in segs:
			var u0: float = float(k) / float(segs)
			var u1: float = float(k + 1) / float(segs)
			var pt0: Vector3 = p.lerp(q, u0) + Vector3(0, 2.32 - sin(u0 * PI) * 0.38, 0)
			var pt1: Vector3 = p.lerp(q, u1) + Vector3(0, 2.32 - sin(u1 * PI) * 0.38, 0)
			var mid: Vector3 = pt0.lerp(pt1, 0.5)
			var seg_len: float = pt0.distance_to(pt1)
			var rope_mi: MeshInstance3D = _add_mesh(self, ProcMesh.rounded_box(Vector3(0.024, 0.024, seg_len + 0.025), 0.005, 1), "#6b4730", 0.30, 0, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, 0.0, 0.0, false)
			rope_mi.look_at_from_position(mid, pt1, Vector3.UP)
			if k > 0:
				var col: String = colors[(i * 3 + k) % colors.size()]
				_add_mesh(self, ProcMesh.bunting_flag(), col, 0.45, 0, pt0, Vector3(0.0, yaw, 0.0), Vector3(0.95, 0.95, 0.95), 0.14, 0.0, false)
				if k % 2 == 1:
					_add_mesh(self, ProcMesh.sphere(0.048, 0.048, 0.048, 6), "#fff0a8", 0.90, 0, pt0 + Vector3(0, -0.04, 0), Vector3.ZERO, Vector3.ONE, 0.0, 0.75, false)


func _build_bridge(center: Vector3, repaired: bool) -> void:
	var root: Node3D = Node3D.new()
	root.name = "Ponte"
	root.position = center
	add_child(root)

	# Broken bridge state
	bridge_broken_node = Node3D.new()
	root.add_child(bridge_broken_node)
	for z_off in [-1.18, -0.78, 0.78, 1.18]:
		_box(bridge_broken_node, Vector3(1.55, 0.16, 0.30), 0.03, "#b9844e", 0.38, 2, Vector3(0, 0.12, z_off))
	# One tilted fallen plank
	_box(bridge_broken_node, Vector3(1.38, 0.14, 0.28), 0.03, "#9c6c3d", 0.35, 2, Vector3(0.18, -0.05, -0.22), Vector3(0.32, 0.22, -0.18))
	for s in [-1.0, 1.0]:
		for z_off in [-1.25, 1.25]:
			_add_mesh(bridge_broken_node, ProcMesh.cylinder(0.08, 0.07, 0.85, 0.02, 8), "#8c5c34", 0.38, 2, Vector3(s * 0.72, 0.0, z_off))

	# Repaired bridge state
	bridge_repaired_node = Node3D.new()
	root.add_child(bridge_repaired_node)
	for k in 9:
		var z_off: float = lerpf(-1.35, 1.35, float(k) / 8.0)
		_box(bridge_repaired_node, Vector3(1.62, 0.16, 0.26), 0.03, "#c9945a" if k % 2 == 0 else "#ba854d", 0.40, 2, Vector3(0, 0.12, z_off))
	for s in [-1.0, 1.0]:
		_box(bridge_repaired_node, Vector3(0.10, 0.12, 3.0), 0.02, "#8c5c34", 0.40, 2, Vector3(s * 0.74, 0.72, 0))
		for z_off in [-1.3, 0.0, 1.3]:
			_add_mesh(bridge_repaired_node, ProcMesh.cylinder(0.08, 0.07, 0.85, 0.02, 8), "#8c5c34", 0.40, 2, Vector3(s * 0.74, 0.0, z_off))

	set_bridge_repaired(repaired)


func _add_trunk_with_roots(root: Node3D, h: float, r0: float, r1: float, col: String = "#9a6640") -> void:
	_add_mesh(root, ProcMesh.cylinder(r0, r1, h, 0.03, 10), col, 0.34, 2, Vector3(0, 0, 0))
	for k in 5:
		var a: float = float(k) * 1.257 + 0.4
		_add_mesh(root, ProcMesh.tapered_capsule(r0 * 0.42, r0 * 0.20, r0 * 1.4, 6), col, 0.34, 2, Vector3(cos(a) * r0 * 0.45, r0 * 0.7, sin(a) * r0 * 0.45), Vector3(0.0, -a, 0.92))


func _build_orange_tree(pos: Vector3, is_big: bool, terrain: DioramaTerrain) -> Node3D:
	terrain.register_obstacle_circle(pos_to_v2(pos), 0.52 if is_big else 0.42)
	var sc: float = 1.22 if is_big else 0.90
	var root: Node3D = Node3D.new()
	root.position = pos
	root.scale = Vector3(sc, sc, sc)
	add_child(root)
	_add_ao(root, 1.08, 1.08, 0.34)
	_add_trunk_with_roots(root, 0.88, 0.17, 0.12, "#94623d")
	# Multi-cushion plush orange tree canopy (matching HTML PROP.orange)
	var cushions: Array = [
		[Vector3(0.0, 1.45, 0.0), 0.64, "#3f9f48"],
		[Vector3(0.46, 1.24, 0.12), 0.43, "#5cb856"],
		[Vector3(-0.44, 1.22, 0.18), 0.43, "#3f9f48"],
		[Vector3(0.08, 1.26, -0.46), 0.42, "#5cb856"],
		[Vector3(0.05, 1.20, 0.48), 0.42, "#3f9f48"],
		[Vector3(-0.15, 1.88, -0.10), 0.44, "#5cb856"],
		[Vector3(0.24, 1.82, 0.08), 0.40, "#6ecb62"],
	]
	for c in cushions:
		var cp: Vector3 = c[0] as Vector3
		var cr: float = float(c[1])
		_add_mesh(root, ProcMesh.sphere(cr, cr * 0.92, cr, 11), str(c[2]), 0.40, 1, cp, Vector3.ZERO, Vector3.ONE, 0.07)
	# Tiny white orange blossoms
	for k in 6:
		var a: float = float(k) * 1.08
		_add_mesh(root, ProcMesh.sphere(0.042, 0.042, 0.042, 6), "#fffdf6", 0.55, 0, Vector3(cos(a) * 0.74, 1.46 + (0.24 if k % 2 == 0 else -0.08), sin(a) * 0.74), Vector3.ZERO, Vector3.ONE, 0.07, 0.0, false)
	# Bright glossy oranges nestled cleanly on the outer crown
	var spots: Array[Vector3] = [
		Vector3(0.56, 1.38, 0.52), Vector3(-0.54, 1.48, 0.48), Vector3(0.20, 1.96, 0.46),
		Vector3(-0.26, 1.24, 0.76), Vector3(0.68, 1.56, -0.20), Vector3(-0.64, 1.36, -0.32),
	]
	for sp in spots:
		var orb: MeshInstance3D = _add_mesh(root, ProcMesh.sphere(0.11, 0.105, 0.11, 9), "#ff9422", 0.74, 0, sp, Vector3.ZERO, Vector3.ONE, 0.07)
		if is_big:
			big_orange_fruits.append(orb)
	return root


func _build_tree(pos: Vector3, variant: int, lod: int, terrain: DioramaTerrain) -> void:
	terrain.register_obstacle_circle(pos_to_v2(pos), 0.38)
	var root: Node3D = Node3D.new()
	root.position = pos
	var sc: float = 0.88 + _rng.randf() * 0.24
	root.scale = Vector3(sc, sc, sc)
	root.rotation.y = _rng.randf() * TAU
	add_child(root)
	_add_ao(root, 0.96, 0.96, 0.32)
	var segs: int = 9 if lod == 0 else 11
	if variant == 3:
		# Cozy 4-tier plush toy spruce pine (matching HTML PROP.tree pine)
		_add_trunk_with_roots(root, 0.72, 0.16, 0.11, "#8e5c38")
		var tiers: Array = [
			[0.54, 0.82, 0.28, 0.74, "#429662"],
			[1.06, 0.68, 0.22, 0.68, "#58b074"],
			[1.56, 0.53, 0.14, 0.62, "#429662"],
			[2.02, 0.36, 0.04, 0.58, "#68c282"],
		]
		for ti in tiers:
			_add_mesh(root, ProcMesh.cylinder(float(ti[1]), float(ti[2]), float(ti[3]), 0.10, segs), str(ti[4]), 0.40, 1, Vector3(0.0, float(ti[0]), 0.0), Vector3.ZERO, Vector3.ONE, 0.06 * float(ti[0]))
	else:
		# HTML-style 7-cushion lush broadleaf crown (sunny green, spring lime, or cherry blossom pink!)
		var pals: Array = [
			["#5cc24c", "#7ed95e", "#46a640"],
			["#72cc52", "#98e46a", "#52ab44"],
			["#ff9fb8", "#ffc4d4", "#eb7a96"],
		]
		var pal: Array = pals[variant % pals.size()] as Array
		_add_trunk_with_roots(root, 0.92, 0.16, 0.11, "#9a6640")
		var cushions: Array = [
			[Vector3(0.0, 1.52, 0.0), 0.64, pal[0]],
			[Vector3(0.46, 1.28, 0.14), 0.42, pal[1]],
			[Vector3(-0.44, 1.26, 0.20), 0.43, pal[0]],
			[Vector3(0.06, 1.30, -0.46), 0.42, pal[1]],
			[Vector3(0.10, 1.24, 0.46), 0.40, pal[0]],
			[Vector3(-0.20, 1.94, -0.16), 0.44, pal[1]],
			[Vector3(0.24, 1.90, 0.12), 0.38, pal[1]],
			[Vector3(0.02, 2.18, 0.02), 0.28, pal[1]],
		]
		for c in cushions:
			var cp: Vector3 = c[0] as Vector3
			var cr: float = float(c[1])
			_add_mesh(root, ProcMesh.sphere(cr, cr * 0.92, cr, segs), str(c[2]), 0.40, 1, cp, Vector3.ZERO, Vector3.ONE, 0.07)
		if variant % pals.size() == 2:
			for k in 8:
				var a: float = float(k) * 0.82
				_add_mesh(root, ProcMesh.sphere(0.052, 0.052, 0.052, 6), "#ffffff", 0.55, 0, Vector3(cos(a) * 0.72, 1.56 + (0.28 if k % 2 == 0 else -0.05), sin(a) * 0.72), Vector3.ZERO, Vector3.ONE, 0.08, 0.0, false)


func _build_bench(pos: Vector3, yaw: float) -> void:
	var root: Node3D = Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	_box(root, Vector3(1.15, 0.09, 0.38), 0.025, "#c68952", 0.42, 2, Vector3(0, 0.30, 0))
	_box(root, Vector3(1.15, 0.30, 0.08), 0.025, "#b67a44", 0.42, 2, Vector3(0, 0.52, -0.15))
	for s in [-1.0, 1.0]:
		_box(root, Vector3(0.08, 0.30, 0.34), 0.02, "#6b4730", 0.38, 2, Vector3(s * 0.44, 0.15, 0))


func _build_horta(top_left: Vector3, w: float, d: float) -> void:
	var root: Node3D = Node3D.new()
	root.position = Vector3(top_left.x + w * 0.5, 0.0, top_left.z + d * 0.5)
	add_child(root)
	_box(root, Vector3(w, 0.16, d), 0.04, "#91623d", 0.25, 2, Vector3(0, 0.08, 0))
	for k in 5:
		var x: float = lerpf(-w * 0.38, w * 0.38, float(k) / 4.0)
		_add_mesh(root, ProcMesh.sphere(0.16, 0.14, 0.16, 8), "#6ec95a" if k % 2 == 0 else "#ff8c3a", 0.4, 1, Vector3(x, 0.22, 0.0), Vector3.ZERO, Vector3.ONE, 0.08)


func _build_varal(a: Vector3, b: Vector3) -> void:
	_add_mesh(self, ProcMesh.cylinder(0.05, 0.045, 1.45, 0.01, 8), "#8f623e", 0.38, 2, a)
	_add_mesh(self, ProcMesh.cylinder(0.05, 0.045, 1.45, 0.01, 8), "#8f623e", 0.38, 2, b)
	_box(self, Vector3(a.distance_to(b), 0.02, 0.02), 0.0, "#f8f4ec", 0.3, 0, a.lerp(b, 0.5) + Vector3(0, 1.32, 0))
	var cols: Array[String] = ["#ff7f8f", "#fffaf0", "#7fc4f5", "#ffd23f"]
	for k in 4:
		var p: Vector3 = a.lerp(b, (float(k) + 0.5) / 4.0) + Vector3(0, 1.06, 0)
		var item: MeshInstance3D = _box(self, Vector3(0.42, 0.46, 0.04), 0.015, cols[k], 0.35, 0, p)
		laundry_items.append(item)


func _build_fence(a: Vector3, b: Vector3) -> void:
	var n: int = maxi(2, int(round(a.distance_to(b) * 1.3)))
	for k in (n + 1):
		var p: Vector3 = a.lerp(b, float(k) / float(n))
		_box(self, Vector3(0.09, 0.56, 0.09), 0.02, "#fff5e2", 0.36, 2, p + Vector3(0, 0.28, 0))
	var mid: Vector3 = a.lerp(b, 0.5)
	var is_x: bool = absf(b.x - a.x) > absf(b.z - a.z)
	var sz: Vector3 = Vector3(a.distance_to(b), 0.07, 0.05) if is_x else Vector3(0.05, 0.07, a.distance_to(b))
	_box(self, sz, 0.015, "#f2e4c9", 0.36, 2, mid + Vector3(0, 0.42, 0))
	_box(self, sz, 0.015, "#f2e4c9", 0.36, 2, mid + Vector3(0, 0.22, 0))


func _build_crates(pos: Vector3) -> void:
	_box(self, Vector3(0.55, 0.45, 0.55), 0.04, "#c98f54", 0.35, 2, pos + Vector3(0, 0.22, 0))
	_box(self, Vector3(0.42, 0.36, 0.42), 0.04, "#d8a066", 0.35, 2, pos + Vector3(0.32, 0.18, 0.28), Vector3(0, 0.3, 0))


func _build_barrel(pos: Vector3) -> void:
	_add_mesh(self, ProcMesh.cylinder(0.24, 0.24, 0.58, 0.04, 14), "#a86b3f", 0.42, 2, pos)
	_add_mesh(self, ProcMesh.torus(0.24, 0.022, 14, 6), "#4f5560", 0.72, 0, pos + Vector3(0, 0.16, 0))
	_add_mesh(self, ProcMesh.torus(0.24, 0.022, 14, 6), "#4f5560", 0.72, 0, pos + Vector3(0, 0.44, 0))


func _build_mailbox(pos: Vector3) -> void:
	_add_mesh(self, ProcMesh.cylinder(0.055, 0.055, 0.65, 0.01, 8), "#7a5234", 0.4, 2, pos)
	_box(self, Vector3(0.36, 0.28, 0.42), 0.06, "#e8453c", 0.72, 0, pos + Vector3(0, 0.74, 0))
	_add_mesh(self, ProcMesh.sphere(0.05, 0.05, 0.05, 8), "#ffd23f", 0.9, 0, pos + Vector3(0.20, 0.78, 0.08))


func _build_woodpile(pos: Vector3) -> void:
	for row in 3:
		for col in (3 - row):
			var off_x: float = (float(col) - float(2 - row) * 0.5) * 0.26
			_add_mesh(self, ProcMesh.cylinder(0.12, 0.12, 0.85, 0.025, 10), "#9c6638", 0.35, 2, pos + Vector3(off_x, 0.12 + float(row) * 0.21, -0.42), Vector3(PI * 0.5, 0, 0))


func _build_well(pos: Vector3, terrain: DioramaTerrain) -> void:
	terrain.register_obstacle_circle(pos_to_v2(pos), 0.72)
	_add_mesh(self, ProcMesh.cylinder(0.62, 0.62, 0.68, 0.06, 16), "#cfc7ba", 0.30, 3, pos)
	_add_mesh(self, ProcMesh.cylinder(0.46, 0.46, 0.12, 0.02, 14), "#46a6d6", 0.9, 0, pos + Vector3(0, 0.58, 0))
	for s in [-1.0, 1.0]:
		_add_mesh(self, ProcMesh.cylinder(0.055, 0.05, 1.35, 0.015, 8), "#8f5e36", 0.4, 2, pos + Vector3(s * 0.52, 0.56, 0))
	_add_mesh(self, ProcMesh.gable_roof(1.42, 1.06, 0.52), "#cf5a42", 0.42, 5, pos + Vector3(0, 1.84, 0))


func _build_lamp_post(pos: Vector3) -> void:
	_add_mesh(self, ProcMesh.cylinder(0.065, 0.045, 1.95, 0.015, 8), "#3a404c", 0.68, 0, pos)
	_add_mesh(self, ProcMesh.sphere(0.16, 0.18, 0.16, 10), "#fff2b0", 0.95, 0, pos + Vector3(0, 2.02, 0), Vector3.ZERO, Vector3.ONE, 0.0, 0.55)


func _build_sign(pos: Vector3, yaw: float, text_key: String = "") -> void:
	var root: Node3D = Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	_add_mesh(root, ProcMesh.cylinder(0.06, 0.05, 1.05, 0.015, 8), "#8a5a3a", 0.36, 2, Vector3(0, 0, 0))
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


func _build_bush(pos: Vector3) -> void:
	var root: Node3D = Node3D.new()
	root.position = pos
	root.rotation.y = _rng.randf() * TAU
	add_child(root)
	_add_ao(root, 0.56, 0.56, 0.28)
	for b in [[Vector3(-0.18, 0.20, 0.0), 0.25, "#5cbf4c"], [Vector3(0.19, 0.21, 0.05), 0.26, "#7ad660"], [Vector3(0.0, 0.34, -0.10), 0.24, "#5cbf4c"], [Vector3(0.02, 0.18, 0.18), 0.21, "#7ad660"]]:
		var r: float = float(b[1])
		_add_mesh(root, ProcMesh.sphere(r, r * 0.88, r, 9), str(b[2]), 0.40, 1, b[0] as Vector3, Vector3.ZERO, Vector3.ONE, 0.05)
	for k in 6:
		var a: float = float(k) * 2.4
		_add_mesh(root, ProcMesh.sphere(0.042, 0.042, 0.042, 6), "#ff6b8b" if k % 3 != 0 else "#ffffff", 0.58, 0, Vector3(cos(a) * 0.27, 0.24 + float(k % 3) * 0.09, sin(a) * 0.25), Vector3.ZERO, Vector3.ONE, 0.05, 0.0, false)


func _build_rock(pos: Vector3) -> void:
	var root: Node3D = Node3D.new()
	root.position = pos
	add_child(root)
	_add_ao(root, 0.62, 0.54, 0.28)
	_add_mesh(root, ProcMesh.sphere(0.36, 0.24, 0.30, 10), "#c7c0b4", 0.28, 3, Vector3(0.0, 0.13, 0.0))
	_add_mesh(root, ProcMesh.sphere(0.22, 0.17, 0.20, 8), "#bab2a4", 0.28, 3, Vector3(0.22, 0.08, 0.10))
	_add_mesh(root, ProcMesh.sphere(0.18, 0.12, 0.16, 8), "#d2cbc0", 0.28, 3, Vector3(-0.22, 0.06, 0.12))


func _build_flowers(pos: Vector3) -> void:
	var cols: Array[String] = ["#ff7ea6", "#ffd23f", "#ffffff", "#ff8c5a"]
	for k in 4:
		var a: float = float(k) * 1.65
		var off: Vector3 = Vector3(cos(a) * 0.26, 0.10, sin(a) * 0.24)
		_add_mesh(self, ProcMesh.sphere(0.08, 0.06, 0.08, 7), cols[k], 0.45, 0, pos + off, Vector3.ZERO, Vector3.ONE, 0.14, 0.0, false)


func _build_reeds(pos: Vector3) -> void:
	for k in 4:
		var off: Vector3 = Vector3(float(k - 1) * 0.14, 0.0, sin(float(k)) * 0.12)
		_add_mesh(self, ProcMesh.tapered_capsule(0.025, 0.012, 0.56 + float(k % 2) * 0.16, 6), "#64a644", 0.36, 0, pos + off, Vector3(0.06, 0, float(k - 1) * 0.08), Vector3.ONE, 0.22, 0.0, false)


func _build_kite(pos: Vector3) -> void:
	kite_node = Node3D.new()
	kite_node.position = pos
	add_child(kite_node)
	_box(kite_node, Vector3(0.56, 0.56, 0.05), 0.02, "#ff5c6c", 0.72, 0, Vector3.ZERO, Vector3(0.25, 0.0, PI * 0.25))
	_box(kite_node, Vector3(0.32, 0.32, 0.07), 0.02, "#ffd23f", 0.72, 0, Vector3.ZERO, Vector3(0.25, 0.0, PI * 0.25))
	for k in 3:
		_add_mesh(kite_node, ProcMesh.sphere(0.06, 0.04, 0.04, 6), ["#64c8ff", "#fffaf0", "#ff9ec2"][k], 0.6, 0, Vector3(-0.22 - float(k) * 0.18, -0.45 - float(k) * 0.26, 0), Vector3.ZERO, Vector3.ONE, 0.0, 0.0, false)


func _build_ambient_life() -> void:
	var p_scale: float = PaceManager.get_particle_scale()
	var n_petals: int = maxi(4, int(round(12.0 * p_scale)))
	var cols: Array[String] = ["#fff0f4", "#ffe896", "#c4ecff", "#ffcfde"]
	for i in n_petals:
		var base: Vector3 = Vector3(_rng.randf_range(3.0, 26.0), _rng.randf_range(1.2, 3.8), _rng.randf_range(3.0, 19.0))
		var p: MeshInstance3D = _add_mesh(self, ProcMesh.sphere(0.08, 0.03, 0.05, 6), cols[i % cols.size()], 0.65, 0, base, Vector3.ZERO, Vector3.ONE, 0.0, 0.2, false)
		ambient_particles.append({"node": p, "kind": "petal", "base": base, "phase": _rng.randf() * TAU, "speed": 0.6 + _rng.randf() * 0.6})

	# Soft fluffy clouds drifting gently around the diorama border
	var cloud_spots: Array[Vector3] = [
		Vector3(-2.5, 1.4, 3.5), Vector3(31.5, 1.8, 7.0),
		Vector3(6.0, 2.2, -3.0), Vector3(24.0, 1.5, 25.0),
	]
	for i in cloud_spots.size():
		var c_pos: Vector3 = cloud_spots[i]
		var cl: MeshInstance3D = _add_mesh(self, ProcMesh.mould("nuvem", 0), "#fffdf9", 0.22, 0, c_pos, Vector3.ZERO, Vector3(3.6, 2.8, 3.2), 0.0, 0.12, false)
		ambient_particles.append({"node": cl, "kind": "cloud", "base": c_pos, "phase": float(i) * 1.7, "speed": 0.18})


func pos_to_v2(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


func _process(delta: float) -> void:
	_time += delta
	if windmill_sails != null:
		windmill_sails.rotation.z -= delta * 0.72
	if kite_node != null:
		kite_node.position.y = 4.2 + sin(_time * 1.7) * 0.35
		kite_node.position.x = 21.5 + sin(_time * 0.9) * 0.42
		kite_node.rotation.z = sin(_time * 2.1) * 0.18
	for i in fountain_spray.size():
		var d: MeshInstance3D = fountain_spray[i]
		var u: float = fmod(_time * 1.15 + float(i) / float(fountain_spray.size()), 1.0)
		var a: float = TAU * float(i) / float(fountain_spray.size())
		var rad: float = lerpf(0.08, 0.78, u)
		d.position = Vector3(cos(a) * rad, 1.42 + sin(u * PI) * 0.46 - u * 0.92, sin(a) * rad)
		var s: float = lerpf(0.7, 1.15, sin(u * PI))
		d.scale = Vector3(s, s, s)
	for i in laundry_items.size():
		laundry_items[i].rotation.x = sin(_time * 2.2 + float(i) * 0.8) * 0.18
	if _shake_timer > 0.0 and big_orange_tree != null:
		_shake_timer -= delta
		big_orange_tree.rotation.z = sin(_time * 38.0) * 0.09 * (_shake_timer / 0.72)
		if _shake_timer <= 0.0:
			big_orange_tree.rotation.z = 0.0

	for ap in ambient_particles:
		var n: MeshInstance3D = ap["node"] as MeshInstance3D
		var kind: String = str(ap["kind"])
		var base: Vector3 = ap["base"] as Vector3
		var ph: float = float(ap["phase"])
		var sp: float = float(ap["speed"])
		if kind == "smoke":
			var u: float = fmod(_time * sp + ph, 1.0)
			n.position = base + Vector3(u * 0.42, u * 1.15, -u * 0.18)
			var sc: float = lerpf(0.55, 1.35, u) * (1.0 - maxf(0.0, u - 0.68) * 3.0)
			n.scale = Vector3(sc, sc, sc)
		elif kind == "petal":
			n.position = base + Vector3(sin(_time * sp + ph) * 1.4, cos(_time * sp * 0.8 + ph) * 0.35, cos(_time * sp * 0.7 + ph) * 0.9)
			n.rotation.y = _time * 2.0 + ph
		elif kind == "cloud":
			n.position = base + Vector3(sin(_time * sp + ph) * 1.6, sin(_time * 0.5 + ph) * 0.18, 0.0)
