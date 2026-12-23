class_name Ch2Props
extends Node3D
## Procedural 3D props and animated landmarks for all 5 Chapter 2 space worlds.

var ship_node: Node3D
var ship_parts: Dictionary = {}
var tele_ring: Node3D
var gate_bar: Node3D
var dance_tiles: Array[MeshInstance3D] = []
var dune_nodes: Array[Node3D] = []
var statue_eyes: Array[MeshInstance3D] = []
var bubble_fruits: Array[Node3D] = []
var float_rocks: Array[Dictionary] = []
var neon_spinners: Array[Node3D] = []

var _place: String = "cratera"
var _time: float = 0.0
var _festa: bool = false
var _groove: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build_place(key: String, terrain: DioramaTerrain, flags: Dictionary) -> void:
	for ch in get_children():
		ch.queue_free()
	ship_node = null
	ship_parts.clear()
	tele_ring = null
	gate_bar = null
	dance_tiles.clear()
	dune_nodes.clear()
	statue_eyes.clear()
	bubble_fruits.clear()
	float_rocks.clear()
	neon_spinners.clear()
	_place = key
	_festa = bool(flags.get("festa", false))
	_groove = bool(flags.get("groove", false))
	_rng.seed = 2000 + key.hash() % 500

	match key:
		"cratera":
			_build_cratera(terrain, flags)
		"feira":
			_build_feira(terrain, flags)
		"jardim":
			_build_jardim(terrain, flags)
		"deserto":
			_build_deserto(terrain, flags)
		"piramide":
			_build_piramide(terrain, flags)


func _process(delta: float) -> void:
	_time += delta
	for sp in neon_spinners:
		if is_instance_valid(sp):
			sp.rotation.y += delta * 1.4
	if is_instance_valid(tele_ring):
		tele_ring.rotation.y += delta * 2.2
		tele_ring.position.y = 0.55 + sin(_time * 3.0) * 0.12
	for fr in float_rocks:
		var nd: Node3D = fr["node"]
		if is_instance_valid(nd):
			nd.position.y = float(fr["y0"]) + sin(_time * float(fr["spd"]) + float(fr["ph"])) * 0.28
			nd.rotation.y += delta * 0.25
	if not dance_tiles.is_empty():
		var spd: float = 4.2 if _festa else 1.2
		for i in dance_tiles.size():
			var m: MeshInstance3D = dance_tiles[i]
			if is_instance_valid(m) and m.material_override is ShaderMaterial:
				var smat: ShaderMaterial = m.material_override as ShaderMaterial
				var pulse: float = 0.5 + 0.5 * sin(_time * spd + float(i) * 0.65)
				smat.set_shader_parameter("emission_strength", (0.35 + pulse * 0.85) if _festa else (0.08 + pulse * 0.16))


func _m(mesh: Mesh, col: String, rough: float = 0.55, emit: float = 0.0, _metal: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = ToyMaterial.get_mat(col, clampf(1.0 - rough, 0.15, 0.9), 0, 0.0, emit)
	return mi


func _add_crystal(pos: Vector3, col: String, s: float = 1.0) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	for i in 3:
		var c: MeshInstance3D = _m(ProcMesh.cylinder(0.18 * s, 0.02, (0.95 - float(i) * 0.18) * s, 0.02, 6), col, 0.22, 0.45)
		c.position = Vector3((float(i) - 1.0) * 0.16 * s, 0.42 * s, float(i % 2) * 0.12 * s)
		c.rotation = Vector3(float(i - 1) * 0.22, float(i) * 0.9, float(1 - i) * 0.18)
		g.add_child(c)
	add_child(g)


func _add_mush2(pos: Vector3, variant: int) -> void:
	var cols: Array[String] = ["#ff7fe8", "#6ef3ff", "#ffe06e"]
	var cap_col: String = cols[variant % cols.size()]
	var g: Node3D = Node3D.new()
	g.position = pos
	var stem: MeshInstance3D = _m(ProcMesh.cylinder(0.20, 0.14, 0.72, 0.02, 10), "#f2e6ff", 0.5)
	stem.position.y = 0.36
	g.add_child(stem)
	var cap: MeshInstance3D = _m(ProcMesh.sphere(0.54, 0.54, 0.54, 12), cap_col, 0.38, 0.25)
	cap.scale = Vector3(1.1, 0.52, 1.1)
	cap.position.y = 0.74
	g.add_child(cap)
	for i in 4:
		var a: float = float(i) * TAU * 0.25 + 0.4
		var dot: MeshInstance3D = _m(ProcMesh.sphere(0.09, 0.09, 0.09, 12), "#ffffff", 0.3, 0.35)
		dot.position = Vector3(cos(a) * 0.32, 0.88, sin(a) * 0.32)
		g.add_child(dot)
	add_child(g)


func _add_sign2(pos: Vector3, arrow_dir: float) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	var pole: MeshInstance3D = _m(ProcMesh.cylinder(0.08, 0.06, 1.35, 0.02, 8), "#7264a8", 0.45, 0.0, 0.25)
	pole.position.y = 0.67
	g.add_child(pole)
	var board: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.95, 0.36, 0.1), 0.04), "#2b2256", 0.35)
	board.position = Vector3(0.0, 1.15, 0.0)
	g.add_child(board)
	var neon: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.76, 0.14, 0.12), 0.03), "#6ef3ff", 0.25, 0.8)
	neon.position = Vector3(arrow_dir * 0.06, 1.15, 0.0)
	g.add_child(neon)
	add_child(g)


func _add_tele(pos: Vector3, active: bool) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	var base: MeshInstance3D = _m(ProcMesh.cylinder(1.0, 0.85, 0.22, 0.02, 16), "#3c2f74", 0.4, 0.0, 0.3)
	base.position.y = 0.11
	g.add_child(base)
	var pad: MeshInstance3D = _m(ProcMesh.cylinder(0.68, 0.68, 0.06, 0.02, 16), "#6ff3ff" if active else "#5f5290", 0.25, 0.9 if active else 0.1)
	pad.position.y = 0.24
	g.add_child(pad)
	var ring: Node3D = Node3D.new()
	ring.position.y = 0.55
	for i in 8:
		var a: float = float(i) * TAU / 8.0
		var orb: MeshInstance3D = _m(ProcMesh.sphere(0.09, 0.09, 0.09, 12), "#ff8cf2" if active else "#8c7fc4", 0.25, 0.85 if active else 0.1)
		orb.position = Vector3(cos(a) * 0.66, 0.0, sin(a) * 0.66)
		ring.add_child(orb)
	g.add_child(ring)
	if active:
		tele_ring = ring
	add_child(g)


func _build_cratera(terrain: DioramaTerrain, flags: Dictionary) -> void:
	# Crashed music-box spaceship at (8.6, 8.7)
	var ship: Node3D = Node3D.new()
	ship.position = Vector3(8.6, 0.0, 8.7)
	ship.rotation.z = -0.14 if not bool(flags.get("cap2", false)) else 0.0
	var hull: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(2.3, 1.45, 1.75), 0.16), "#9c623c", 0.55)
	hull.position.y = 0.82
	ship.add_child(hull)
	var trim: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(2.42, 0.24, 1.86), 0.06), "#ffd24d", 0.3, 0.12, 0.35)
	trim.position.y = 1.42
	ship.add_child(trim)
	var dome: MeshInstance3D = _m(ProcMesh.sphere(0.74, 0.74, 0.74, 12), "#8cf2ff", 0.18, 0.32)
	dome.position = Vector3(0.0, 1.75, 0.0)
	ship.add_child(dome)
	# Fins
	for sx in [-1.0, 1.0]:
		var fin: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.65, 0.18, 1.15), 0.05), "#ff6b94", 0.4)
		fin.position = Vector3(sx * 1.38, 0.62, 0.0)
		fin.rotation.z = sx * -0.35
		ship.add_child(fin)
	# Installed parts visual indicators
	if bool(flags.get("inst_manivela", false)):
		var crank: MeshInstance3D = _m(ProcMesh.cylinder(0.07, 0.07, 0.72, 0.02, 10), "#ffd84d", 0.25, 0.2, 0.4)
		crank.position = Vector3(1.25, 0.95, 0.0)
		crank.rotation.z = PI * 0.5
		ship.add_child(crank)
	if bool(flags.get("inst_estrela", false)):
		var star: MeshInstance3D = _m(ProcMesh.sphere(0.32, 0.32, 0.32, 12), "#fff07a", 0.2, 1.1)
		star.position = Vector3(0.0, 2.65, 0.0)
		ship.add_child(star)
	add_child(ship)
	ship_node = ship
	terrain.block_rect(7.2, 7.5, 10.0, 9.9)

	_add_tele(Vector3(6.1, 0.0, 16.9), bool(flags.get("tele_ok", false)))
	_add_sign2(Vector3(21.6, 0.0, 10.0), 1.0)

	# Glowing mushrooms & crystals
	for mpos in [[3.6, 4.4, 0], [20.6, 16.6, 1], [3.4, 12.4, 2], [21.4, 4.6, 1], [13.2, 17.4, 0]]:
		_add_mush2(Vector3(mpos[0], 0.0, mpos[1]), int(mpos[2]))
	for cpos in [[15.0, 16.4, "#7fe8ff"], [2.6, 9.2, "#ff9ae0"], [20.4, 8.6, "#c9a6ff"], [10.8, 3.4, "#ffe27a"]]:
		_add_crystal(Vector3(cpos[0], 0.0, cpos[1]), str(cpos[2]), 1.1)

	# Bottle in cosmic puddle
	var btl: MeshInstance3D = _m(ProcMesh.cylinder(0.14, 0.09, 0.42, 0.02, 10), "#9ef8ff", 0.2, 0.45)
	btl.position = Vector3(16.9, 0.08, 5.1)
	btl.rotation = Vector3(0.35, 0.4, 0.9)
	add_child(btl)

	var ol: OmniLight3D = OmniLight3D.new()
	ol.light_color = Color("#b89aff")
	ol.light_energy = 0.85
	ol.omni_range = 10.0
	ol.position = Vector3(8.6, 3.2, 8.7)
	add_child(ol)


func _add_space_dome(pos: Vector3, r: float, col: String, neon_col: String, terrain: DioramaTerrain) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	var base: MeshInstance3D = _m(ProcMesh.cylinder(r * 1.08, r, 0.45, 0.02, 16), "#43346e", 0.45)
	base.position.y = 0.22
	g.add_child(base)
	var dome: MeshInstance3D = _m(ProcMesh.sphere(r * 0.96, r * 0.96, r * 0.96, 12), col, 0.35)
	dome.scale = Vector3(1.0, 0.88, 1.0)
	dome.position.y = 0.42 + r * 0.5
	g.add_child(dome)
	var ring: MeshInstance3D = _m(ProcMesh.cylinder(r * 1.02, r * 1.02, 0.12, 0.02, 16), neon_col, 0.25, 0.85)
	ring.position.y = 0.56
	g.add_child(ring)
	var door: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.62, 0.85, 0.22), 0.08), "#ffe8a6", 0.3, 0.45)
	door.position = Vector3(0.0, 0.5, r * 0.92)
	g.add_child(door)
	add_child(g)
	terrain.block_rect(pos.x - r, pos.z - r, pos.x + r, pos.z + r)


func _build_feira(terrain: DioramaTerrain, flags: Dictionary) -> void:
	# Oficina (Parafuso), Padaria (Quitute), Quiosque
	_add_space_dome(Vector3(3.6, 0.0, 3.4), 1.65, "#ff8c66", "#7ff6ff", terrain)
	_add_space_dome(Vector3(10.2, 0.0, 3.0), 1.55, "#ffcf70", "#ff8ae0", terrain)
	_add_space_dome(Vector3(7.2, 0.0, 16.8), 1.35, "#78e0c8", "#ffe066", terrain)

	# Funk Stage (Palco) at (17.6, 3.2)
	var palco: Node3D = Node3D.new()
	palco.position = Vector3(17.6, 0.0, 3.2)
	var deck: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(4.6, 0.48, 2.8), 0.08), "#3a2564", 0.45)
	deck.position.y = 0.24
	palco.add_child(deck)
	var back: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(4.4, 2.1, 0.25), 0.08), "#522f88", 0.4)
	back.position = Vector3(0.0, 1.45, -1.2)
	palco.add_child(back)
	var arch_bar: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(4.5, 0.22, 0.32), 0.06), "#ff6ef0" if _groove else "#9e88c4", 0.25, 0.95 if _groove else 0.2)
	arch_bar.position = Vector3(0.0, 2.55, -1.1)
	palco.add_child(arch_bar)
	# Speakers
	for sx in [-1.85, 1.85]:
		var spk: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.72, 1.25, 0.65), 0.06), "#281c48", 0.45)
		spk.position = Vector3(sx, 1.08, -0.55)
		palco.add_child(spk)
		var cone: MeshInstance3D = _m(ProcMesh.cylinder(0.24, 0.24, 0.08, 0.02, 12), "#6ef3ff", 0.3, 0.55)
		cone.rotation.x = PI * 0.5
		cone.position = Vector3(sx, 1.22, -0.2)
		palco.add_child(cone)
	# Spinning disco star above stage
	var spin: Node3D = Node3D.new()
	spin.position = Vector3(0.0, 3.05, -0.6)
	var disc: MeshInstance3D = _m(ProcMesh.cylinder(0.45, 0.45, 0.08, 0.02, 16), "#ffd84d", 0.2, 0.75, 0.4)
	disc.rotation.x = PI * 0.5
	spin.add_child(disc)
	palco.add_child(spin)
	neon_spinners.append(spin)
	add_child(palco)
	terrain.block_rect(15.2, 1.8, 20.0, 4.6)

	# Bubble-bus stop at (24.4, 14.6)
	var bus: Node3D = Node3D.new()
	bus.position = Vector3(24.4, 0.0, 14.6)
	var bpole: MeshInstance3D = _m(ProcMesh.cylinder(0.11, 0.09, 2.2, 0.02, 10), "#7ff6ff", 0.3, 0.4)
	bpole.position.y = 1.1
	bus.add_child(bpole)
	var bbulb: MeshInstance3D = _m(ProcMesh.sphere(0.42, 0.42, 0.42, 12), "#ff9ae8", 0.2, 0.75)
	bbulb.position.y = 2.35
	bus.add_child(bbulb)
	add_child(bus)

	# Neon street lamps
	for lp in [Vector2(9.6, 8.6), Vector2(18.8, 8.6), Vector2(9.6, 13.2), Vector2(18.8, 13.4)]:
		var post: MeshInstance3D = _m(ProcMesh.cylinder(0.08, 0.06, 1.8, 0.02, 8), "#5a4a8a", 0.4)
		post.position = Vector3(lp.x, 0.9, lp.y)
		add_child(post)
		var orb: MeshInstance3D = _m(ProcMesh.sphere(0.22, 0.22, 0.22, 12), "#ffe88a", 0.2, 0.95)
		orb.position = Vector3(lp.x, 1.92, lp.y)
		add_child(orb)

	# Alien trees around edges
	for tp in [[2.6, 16.8, 0], [5.6, 19.0, 1], [24.6, 6.4, 2], [25.8, 10.6, 0], [12.4, 19.4, 1], [20.6, 19.4, 2]]:
		_add_mush2(Vector3(tp[0], 0.0, tp[1]), int(tp[2]))
	_add_sign2(Vector3(2.2, 0.0, 12.6), -1.0)

	var ol: OmniLight3D = OmniLight3D.new()
	ol.light_color = Color("#ff9cf0")
	ol.light_energy = 0.9
	ol.omni_range = 12.0
	ol.position = Vector3(17.6, 3.6, 4.8)
	add_child(ol)


func _add_giant_flower(pos: Vector3, col: String, h: float) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	var stem: MeshInstance3D = _m(ProcMesh.cylinder(0.22, 0.14, h, 0.02, 10), "#4ad49a", 0.5)
	stem.position.y = h * 0.5
	g.add_child(stem)
	var center: MeshInstance3D = _m(ProcMesh.sphere(0.36, 0.36, 0.36, 12), "#ffe66e", 0.3, 0.45)
	center.position.y = h + 0.1
	g.add_child(center)
	for i in 6:
		var a: float = float(i) * TAU / 6.0
		var pet: MeshInstance3D = _m(ProcMesh.sphere(0.42, 0.42, 0.42, 12), col, 0.35, 0.2)
		pet.scale = Vector3(1.25, 0.38, 0.72)
		pet.position = Vector3(cos(a) * 0.62, h + 0.06, sin(a) * 0.62)
		pet.rotation.y = -a
		g.add_child(pet)
	add_child(g)


func _build_jardim(terrain: DioramaTerrain, _flags: Dictionary) -> void:
	# Bubble-fruit tree at (19.8, 6.6)
	var bt: Node3D = Node3D.new()
	bt.position = Vector3(19.8, 0.0, 6.6)
	var tr: MeshInstance3D = _m(ProcMesh.cylinder(0.46, 0.32, 2.2, 0.02, 12), "#9864c8", 0.55)
	tr.position.y = 1.1
	bt.add_child(tr)
	var crown: MeshInstance3D = _m(ProcMesh.sphere(1.35, 1.35, 1.35, 12), "#68d8ff", 0.35, 0.15)
	crown.position.y = 2.65
	bt.add_child(crown)
	for i in 4:
		var a: float = float(i) * TAU * 0.25 + 0.3
		var fr: MeshInstance3D = _m(ProcMesh.sphere(0.26, 0.26, 0.26, 12), "#ff8cf2", 0.2, 0.65)
		fr.position = Vector3(cos(a) * 0.95, 2.15 + float(i % 2) * 0.3, sin(a) * 0.95)
		bt.add_child(fr)
		bubble_fruits.append(fr)
	add_child(bt)
	terrain.block_rect(19.0, 5.8, 20.6, 7.4)

	# Giant glowing flowers
	var fls: Array = [
		[3.4, 5.0, "#ff8cf2", 2.8], [12.6, 4.4, "#7fe8ff", 3.1], [24.4, 9.0, "#ffe066", 2.6],
		[13.0, 17.8, "#ff9ac0", 2.9], [5.4, 21.0, "#9ef6a8", 2.7], [22.8, 4.2, "#c89eff", 3.0],
		[26.0, 14.6, "#7fe8ff", 2.6], [9.6, 20.8, "#ff8cf2", 2.8], [2.4, 11.0, "#ffe066", 2.9],
	]
	for f in fls:
		_add_giant_flower(Vector3(f[0], 0.0, f[1]), str(f[2]), float(f[3]))

	# Lily pads on pink lagoon
	for lp in [Vector2(16.4, 15.2), Vector2(19.2, 17.0), Vector2(17.6, 13.6)]:
		var pad: MeshInstance3D = _m(ProcMesh.cylinder(0.68, 0.68, 0.08, 0.02, 14), "#62d89a", 0.45)
		pad.position = Vector3(lp.x, 0.02, lp.y)
		add_child(pad)

	_add_sign2(Vector3(22.4, 0.0, 18.4), 1.0)
	_add_crystal(Vector3(25.6, 0.0, 17.8), "#ff9fd9", 1.1)


func _build_deserto(terrain: DioramaTerrain, flags: Dictionary) -> void:
	# Giant sleeping stone face (rosto) at (20.8, 7.0)
	var rosto: Node3D = Node3D.new()
	rosto.position = Vector3(20.8, 0.0, 7.0)
	var head: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(2.4, 2.7, 1.8), 0.35), "#c98ea8", 0.65)
	head.position.y = 1.35
	rosto.add_child(head)
	var nose: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.45, 0.95, 0.55), 0.12), "#b87a96", 0.65)
	nose.position = Vector3(0.0, 1.35, 0.95)
	rosto.add_child(nose)
	var awake: bool = bool(flags.get("rosto_ok", false))
	for sx in [-0.55, 0.55]:
		var eye: MeshInstance3D = _m(ProcMesh.sphere(0.22, 0.22, 0.22, 12), "#7ff6ff" if awake else "#6c4860", 0.25, 0.95 if awake else 0.0)
		eye.scale = Vector3(1.15, 0.95 if awake else 0.25, 0.5)
		eye.position = Vector3(sx, 1.78, 0.92)
		rosto.add_child(eye)
		statue_eyes.append(eye)
	add_child(rosto)
	terrain.block_rect(19.4, 5.8, 22.2, 8.2)

	# Nomad tent at (5.0, 4.4)
	var tent: Node3D = Node3D.new()
	tent.position = Vector3(5.0, 0.0, 4.4)
	var cone: MeshInstance3D = _m(ProcMesh.cylinder(1.55, 0.1, 2.0, 0.02, 8), "#ff9878", 0.55)
	cone.position.y = 1.0
	tent.add_child(cone)
	var stripe: MeshInstance3D = _m(ProcMesh.cylinder(1.12, 0.65, 0.45, 0.02, 8), "#ffe078", 0.5)
	stripe.position.y = 1.05
	tent.add_child(stripe)
	add_child(tent)
	terrain.block_rect(3.8, 3.2, 6.2, 5.6)

	# 5 Singing Dunes ring around (14.4, 11.6)
	var dune_cols: Array[String] = ["#ff7eb6", "#ffd25a", "#7ef2ff", "#b88cff", "#7ef2a6"]
	for k in 5:
		var ang: float = float(k) * 1.2566 - 1.2
		var dp: Vector3 = Vector3(14.4 + cos(ang) * 2.5, 0.0, 11.6 + sin(ang) * 2.2)
		var dnode: Node3D = Node3D.new()
		dnode.position = dp
		var mound: MeshInstance3D = _m(ProcMesh.sphere(0.75, 0.75, 0.75, 12), "#f0a4b8", 0.65)
		mound.scale = Vector3(1.1, 0.52, 1.1)
		mound.position.y = 0.22
		dnode.add_child(mound)
		var gem: MeshInstance3D = _m(ProcMesh.sphere(0.24, 0.24, 0.24, 12), dune_cols[k], 0.2, 0.7)
		gem.position.y = 0.68
		dnode.add_child(gem)
		add_child(dnode)
		dune_nodes.append(dnode)

	# Floating desert rocks
	for fr in [[9.4, 4.4, 1.0], [24.6, 4.6, 1.3], [11.6, 18.4, 0.9], [26.6, 18.4, 0.85]]:
		var rk: MeshInstance3D = _m(ProcMesh.sphere(0.65 * float(fr[2]), 0.65 * float(fr[2]), 0.65 * float(fr[2]), 12), "#b27098", 0.65)
		rk.scale = Vector3(1.15, 0.72, 0.95)
		var y0: float = 1.7 + float(fr[2]) * 0.45
		rk.position = Vector3(fr[0], y0, fr[1])
		add_child(rk)
		float_rocks.append({"node": rk, "y0": y0, "spd": 1.3 + float(fr[2]) * 0.4, "ph": float(fr[0])})

	_add_sign2(Vector3(27.4, 0.0, 12.2), 1.0)
	_add_crystal(Vector3(6.4, 0.0, 18.6), "#ffd27a", 1.15)


func _build_piramide(terrain: DioramaTerrain, flags: Dictionary) -> void:
	# Stepped Disco Pyramid at (12.0, 4.4)
	var pyr: Node3D = Node3D.new()
	pyr.position = Vector3(12.0, 0.0, 4.4)
	var tiers: Array = [[5.4, 0.65, "#462f8c"], [4.0, 0.65, "#5c3ca8"], [2.6, 0.65, "#7c4ec8"], [1.3, 0.75, "#ff7ff0"]]
	var y_acc: float = 0.0
	for t in tiers:
		var w: float = float(t[0])
		var h: float = float(t[1])
		var blk: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(w, h, w * 0.65), 0.06), str(t[2]), 0.35, 0.25 if _festa else 0.08)
		blk.position.y = y_acc + h * 0.5
		pyr.add_child(blk)
		y_acc += h
	# Spinning disco ball on top
	var top_spin: Node3D = Node3D.new()
	top_spin.position.y = y_acc + 0.55
	var ball: MeshInstance3D = _m(ProcMesh.sphere(0.48, 0.48, 0.48, 12), "#fff09e" if _festa else "#c8b8f0", 0.15, 0.95 if _festa else 0.25, 0.55)
	top_spin.add_child(ball)
	pyr.add_child(top_spin)
	neon_spinners.append(top_spin)
	add_child(pyr)
	terrain.block_rect(9.0, 2.2, 15.0, 6.4)

	# Illuminated 4x4 Dance Floor at (12.0, 12.0)
	var cols: Array[String] = ["#ff6ef0", "#6ef3ff", "#ffe066", "#8aff8a"]
	for gx in 4:
		for gz in 4:
			var tile: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.15, 0.1, 1.15), 0.03), cols[(gx + gz) % cols.size()], 0.25, 0.7 if _festa else 0.15)
			tile.position = Vector3(10.1 + float(gx) * 1.25, 0.05, 10.2 + float(gz) * 1.25)
			add_child(tile)
			dance_tiles.append(tile)

	# Gate at (4.4, 13.0)
	var gate_open: bool = bool(flags.get("portao_ok", false))
	var gate: Node3D = Node3D.new()
	gate.position = Vector3(4.4, 0.0, 13.0)
	for sz in [-1.15, 1.15]:
		var pil: MeshInstance3D = _m(ProcMesh.cylinder(0.22, 0.18, 1.9, 0.02, 10), "#5e4ca0", 0.35)
		pil.position = Vector3(0.0, 0.95, sz)
		gate.add_child(pil)
	var bar: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.18, 0.22, 2.3), 0.04), "#ff6ef0", 0.25, 0.9)
	bar.position = Vector3(0.0, 1.75 if gate_open else 0.92, 0.0)
	gate.add_child(bar)
	gate_bar = bar
	add_child(gate)

	# Teleporter & Neon palms
	_add_tele(Vector3(19.8, 0.0, 18.2), bool(flags.get("tele_ok", false)))
	for np in [Vector2(3.4, 17.8), Vector2(20.8, 7.2), Vector2(5.4, 19.4), Vector2(21.4, 13.2)]:
		_add_giant_flower(Vector3(np.x, 0.0, np.y), "#ff7ff0", 2.2)
	_add_sign2(Vector3(2.4, 0.0, 14.6), -1.0)
	_add_crystal(Vector3(2.8, 0.0, 8.6), "#ff7ff0", 1.1)
	_add_crystal(Vector3(21.0, 0.0, 16.4), "#7ff6ff", 1.1)

	var ol: OmniLight3D = OmniLight3D.new()
	ol.light_color = Color("#ff88f4" if _festa else "#8872d8")
	ol.light_energy = 1.05 if _festa else 0.65
	ol.omni_range = 14.0
	ol.position = Vector3(12.0, 4.5, 11.5)
	add_child(ol)
