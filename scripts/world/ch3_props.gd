class_name Ch3Props
extends Node3D
## Procedural 3D props and animated landmarks for all 8 Chapter 3 locations (Sótão + Paris 1906).

var carousel_rot: Node3D
var moulin_sails: Node3D
var plane_prop: Node3D
var plane_node: Node3D
var steamer_node: Node3D
var bell_nodes: Array[Node3D] = []
var airship_node: Node3D

var _place: String = "sotao"
var _time: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build_place(key: String, terrain: DioramaTerrain, flags: Dictionary) -> void:
	for ch in get_children():
		ch.queue_free()
	carousel_rot = null
	moulin_sails = null
	plane_prop = null
	plane_node = null
	steamer_node = null
	airship_node = null
	bell_nodes.clear()
	_place = key
	_rng.seed = 3000 + key.hash() % 500

	match key:
		"sotao":
			_build_sotao(terrain, flags)
		"dauphine":
			_build_dauphine(terrain, flags)
		"cais":
			_build_cais(terrain, flags)
		"notredame":
			_build_notredame(terrain, flags)
		"torres":
			_build_torres(terrain, flags)
		"marte":
			_build_marte(terrain, flags)
		"montmartre":
			_build_montmartre(terrain, flags)
		"bagatelle":
			_build_bagatelle(terrain, flags)


func _process(delta: float) -> void:
	_time += delta
	if is_instance_valid(carousel_rot):
		carousel_rot.rotation.y += delta * 0.85
	if is_instance_valid(moulin_sails):
		moulin_sails.rotation.z -= delta * 0.72
	if is_instance_valid(plane_prop):
		plane_prop.rotation.x += delta * 7.5
	if is_instance_valid(steamer_node):
		steamer_node.position.y = -0.04 + sin(_time * 1.8) * 0.05
		steamer_node.rotation.z = sin(_time * 1.3) * 0.03
	if is_instance_valid(airship_node):
		airship_node.position.y = 4.2 + sin(_time * 0.9) * 0.25


func _m(mesh: Mesh, col: String, rough: float = 0.58, emit: float = 0.0, _metal: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = ToyMaterial.get_mat(col, clampf(1.0 - rough, 0.15, 0.9), 0, 0.0, emit)
	return mi


func _add_paris_house(pos: Vector3, w: float, d: float, h: float, wall_col: String, roof_col: String = "#5b667a", shop_col: String = "", terrain: DioramaTerrain = null) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	var body: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(w, h, d), 0.06), wall_col, 0.65)
	body.position.y = h * 0.5
	g.add_child(body)
	# Mansard roof
	var roof: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(w + 0.14, 0.82, d + 0.14), 0.08), roof_col, 0.55)
	roof.position.y = h + 0.36
	g.add_child(roof)
	# Windows
	var cols: int = maxi(2, int(w / 1.15))
	for r in 2:
		for c in cols:
			var wx: float = -w * 0.36 + float(c) * (w * 0.72 / float(maxi(1, cols - 1)))
			var win: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.42, 0.62, 0.08), 0.02), "#ffe6a8" if _place == "montmartre" else "#5c7894", 0.3, 0.45 if _place == "montmartre" else 0.0)
			win.position = Vector3(wx, 1.35 + float(r) * 1.05, d * 0.5 + 0.02)
			g.add_child(win)
	if not shop_col.is_empty():
		var awn: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(w * 0.85, 0.22, 0.65), 0.04), shop_col, 0.5)
		awn.position = Vector3(0.0, 1.05, d * 0.5 + 0.28)
		awn.rotation.x = 0.25
		g.add_child(awn)
	add_child(g)
	if terrain != null:
		terrain.block_rect(pos.x - w * 0.5, pos.z - d * 0.5, pos.x + w * 0.5, pos.z + d * 0.5)


func _add_autumn_tree(pos: Vector3, variant: int) -> void:
	var cols: Array[String] = ["#e89838", "#f4c44e", "#c96232", "#8bb84a", "#e47e42"]
	var g: Node3D = Node3D.new()
	g.position = pos
	var tr: MeshInstance3D = _m(ProcMesh.cylinder(0.20, 0.14, 1.45, 0.02, 8), "#6e4e38", 0.72)
	tr.position.y = 0.72
	g.add_child(tr)
	for off in [Vector3(0, 1.85, 0), Vector3(-0.42, 1.62, 0.25), Vector3(0.45, 1.68, -0.2), Vector3(0.1, 2.25, 0.1)]:
		var puff: MeshInstance3D = _m(ProcMesh.sphere(0.58, 0.58, 0.58, 12), cols[variant % cols.size()], 0.62)
		puff.position = off
		g.add_child(puff)
	add_child(g)


func _add_lampost(pos: Vector3) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	var pole: MeshInstance3D = _m(ProcMesh.cylinder(0.09, 0.05, 2.05, 0.02, 8), "#2c3d38", 0.45, 0.0, 0.3)
	pole.position.y = 1.02
	g.add_child(pole)
	var bulb: MeshInstance3D = _m(ProcMesh.sphere(0.18, 0.18, 0.18, 12), "#ffe8a0", 0.2, 0.95 if _place == "montmartre" else 0.4)
	bulb.position.y = 2.15
	g.add_child(bulb)
	add_child(g)


func _add_bench(pos: Vector3, rot_y: float = 0.0) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	g.rotation.y = rot_y
	var seat: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.25, 0.1, 0.42), 0.03), "#7c5234", 0.65)
	seat.position.y = 0.36
	g.add_child(seat)
	var back: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.25, 0.36, 0.08), 0.03), "#7c5234", 0.65)
	back.position = Vector3(0.0, 0.62, -0.18)
	g.add_child(back)
	add_child(g)


func _add_metro_entrance(pos: Vector3) -> void:
	var g: Node3D = Node3D.new()
	g.position = pos
	for sx in [-0.95, 0.95]:
		var p: MeshInstance3D = _m(ProcMesh.cylinder(0.1, 0.08, 2.0, 0.02, 8), "#2d6a4f", 0.4, 0.0, 0.3)
		p.position = Vector3(sx, 1.0, 0.0)
		g.add_child(p)
		var glob: MeshInstance3D = _m(ProcMesh.sphere(0.18, 0.18, 0.18, 12), "#ff8050", 0.25, 0.85)
		glob.position = Vector3(sx, 2.08, 0.0)
		g.add_child(glob)
	var sign: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(2.1, 0.45, 0.12), 0.05), "#f6e7c4", 0.35, 0.2)
	sign.position = Vector3(0.0, 1.85, 0.0)
	g.add_child(sign)
	var steps: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.75, 0.14, 1.1), 0.04), "#4a4648", 0.7)
	steps.position = Vector3(0.0, 0.07, -0.45)
	g.add_child(steps)
	add_child(g)


func _build_sotao(terrain: DioramaTerrain, flags: Dictionary) -> void:
	# Cozy timber walls on back (z=1.0) and left (x=1.0)
	var back_wall: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(11.4, 3.2, 0.35), 0.04), "#6e4c36", 0.72)
	back_wall.position = Vector3(6.5, 1.6, 1.0)
	add_child(back_wall)
	var left_wall: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.35, 3.2, 9.4), 0.04), "#63432f", 0.72)
	left_wall.position = Vector3(1.0, 1.6, 5.5)
	add_child(left_wall)
	# Round attic window with rainy twilight glow
	var win: MeshInstance3D = _m(ProcMesh.cylinder(0.85, 0.85, 0.12, 0.02, 16), "#9ab8d8", 0.25, 0.65)
	win.rotation.x = PI * 0.5
	win.position = Vector3(6.6, 2.15, 1.18)
	add_child(win)

	# Grandma's memory trunk (baú) at (6.6, 4.4)
	var bau: Node3D = Node3D.new()
	bau.position = Vector3(6.6, 0.0, 4.4)
	var box: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.55, 0.78, 0.95), 0.08), "#8b5230", 0.6)
	box.position.y = 0.39
	bau.add_child(box)
	var lid: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.62, 0.22, 1.0), 0.08), "#a4643c", 0.55)
	lid.position = Vector3(0.0, 0.88 if not bool(flags.get("bau_aberto", false)) else 1.25, 0.0 if not bool(flags.get("bau_aberto", false)) else -0.35)
	lid.rotation.x = -0.85 if bool(flags.get("bau_aberto", false)) else 0.0
	bau.add_child(lid)
	var clasp: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.24, 0.2, 0.1), 0.03), "#ffd24d", 0.25, 0.2, 0.45)
	clasp.position = Vector3(0.0, 0.72, 0.49)
	bau.add_child(clasp)
	add_child(bau)
	terrain.block_rect(5.7, 3.8, 7.5, 5.0)

	# Cuckoo clock, gramophone, rocking horse, globe
	var clk: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.65, 1.85, 0.5), 0.06), "#5c3922", 0.62)
	clk.position = Vector3(4.2, 0.92, 1.75)
	add_child(clk)
	var gram: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.62, 0.45, 0.62), 0.05), "#7a4a2a", 0.55)
	gram.position = Vector3(10.6, 0.22, 3.6)
	add_child(gram)
	var horn: MeshInstance3D = _m(ProcMesh.cylinder(0.08, 0.32, 0.65, 0.02, 12), "#e8b84a", 0.25, 0.0, 0.5)
	horn.position = Vector3(10.6, 0.72, 3.6)
	horn.rotation.z = 0.45
	add_child(horn)
	var globe: MeshInstance3D = _m(ProcMesh.sphere(0.32, 0.32, 0.32, 12), "#68a8c4", 0.45)
	globe.position = Vector3(2.1, 0.65, 5.6)
	add_child(globe)

	var ol: OmniLight3D = OmniLight3D.new()
	ol.light_color = Color("#ffd494")
	ol.light_energy = 1.05
	ol.omni_range = 10.5
	ol.position = Vector3(6.6, 2.8, 5.2)
	add_child(ol)


func _build_dauphine(terrain: DioramaTerrain, _flags: Dictionary) -> void:
	# Haussmann / brick Parisian façades along north (z=0.6) and west (x=0.6)
	_add_paris_house(Vector3(4.5, 0.0, 0.8), 3.4, 2.2, 3.0, "#d8a888", "#5a667a", "#c84a3c", terrain)
	_add_paris_house(Vector3(8.5, 0.0, 0.8), 3.8, 2.2, 3.2, "#eadcc4", "#556072", "#d9503f", terrain)
	_add_paris_house(Vector3(12.8, 0.0, 0.8), 3.6, 2.2, 3.0, "#e2c4a8", "#5a667a", "#2f6b5a", terrain)
	_add_paris_house(Vector3(17.0, 0.0, 0.8), 3.8, 2.2, 3.2, "#ecdcc6", "#556072", "", terrain)
	_add_paris_house(Vector3(0.8, 0.0, 7.6), 2.2, 3.6, 3.1, "#e6d2b8", "#556072", "#3f5f8f", terrain)
	_add_paris_house(Vector3(0.8, 0.0, 12.2), 2.2, 3.8, 3.0, "#d8a888", "#5a667a", "", terrain)
	_add_paris_house(Vector3(0.8, 0.0, 16.8), 2.2, 3.6, 3.2, "#eadcc4", "#556072", "", terrain)

	# Wallace fountain at (13.4, 7.4)
	var wf: Node3D = Node3D.new()
	wf.position = Vector3(13.4, 0.0, 7.4)
	var wb: MeshInstance3D = _m(ProcMesh.cylinder(0.52, 0.42, 0.9, 0.02, 10), "#2d5c46", 0.4, 0.0, 0.3)
	wb.position.y = 0.45
	wf.add_child(wb)
	var wd: MeshInstance3D = _m(ProcMesh.sphere(0.44, 0.44, 0.44, 12), "#2d5c46", 0.38, 0.0, 0.3)
	wd.position.y = 1.42
	wf.add_child(wd)
	add_child(wf)

	# Autumn chestnut trees & lamps
	for tp in [[6.4, 5.7, 0], [9.6, 5.7, 1], [12.8, 5.7, 3], [5.7, 8.6, 2], [5.7, 11.7, 1], [5.7, 14.6, 4]]:
		_add_autumn_tree(Vector3(tp[0], 0.0, tp[1]), int(tp[2]))
	for lp in [Vector2(4.2, 4.2), Vector2(17.6, 4.1), Vector2(4.1, 17.6)]:
		_add_lampost(Vector3(lp.x, 0.0, lp.y))
	_add_bench(Vector3(11.2, 0.0, 5.3))


func _build_cais(terrain: DioramaTerrain, _flags: Dictionary) -> void:
	# Clock tower (Conciergerie) & Maurice's watch shop along north side
	_add_paris_house(Vector3(3.6, 0.0, 0.8), 3.6, 2.2, 3.1, "#e8dcc4", "#556072", "", terrain)
	_add_paris_house(Vector3(10.0, 0.0, 0.8), 3.8, 2.2, 3.2, "#eadbc2", "#556072", "#2f4f8f", terrain)
	# Tour de l'Horloge
	var tower: Node3D = Node3D.new()
	tower.position = Vector3(14.8, 0.0, 1.0)
	var tb: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(3.0, 4.6, 2.6), 0.08), "#dfd2ba", 0.65)
	tb.position.y = 2.3
	tower.add_child(tb)
	var face: MeshInstance3D = _m(ProcMesh.cylinder(0.62, 0.62, 0.1, 0.02, 16), "#2c4278", 0.3, 0.15)
	face.rotation.x = PI * 0.5
	face.position = Vector3(0.0, 2.8, 1.32)
	tower.add_child(face)
	var rim: MeshInstance3D = _m(ProcMesh.cylinder(0.7, 0.7, 0.08, 0.02, 16), "#f0c84a", 0.25, 0.15, 0.45)
	rim.rotation.x = PI * 0.5
	rim.position = Vector3(0.0, 2.8, 1.29)
	tower.add_child(rim)
	add_child(tower)
	terrain.block_rect(13.2, 0.0, 16.4, 2.4)
	_add_paris_house(Vector3(21.5, 0.0, 0.8), 4.2, 2.2, 3.2, "#e5d5bc", "#556072", "", terrain)

	# Green Bouquinistes bookstalls along quay
	for i in 4:
		var st: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.2, 0.75, 0.65), 0.04), "#2c6448", 0.55)
		st.position = Vector3(7.6 + float(i) * 1.65, 0.38, 7.6)
		add_child(st)

	# Equestrian King statue (Henri IV) on Pont Neuf
	var king: Node3D = Node3D.new()
	king.position = Vector3(3.4, 0.0, 9.2)
	var ped: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.2, 1.15, 1.6), 0.06), "#d6cbb6", 0.68)
	ped.position.y = 0.57
	king.add_child(ped)
	var stat: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.55, 1.1, 1.15), 0.12), "#3a5a4e", 0.4, 0.0, 0.4)
	stat.position.y = 1.65
	king.add_child(stat)
	add_child(king)

	# Steamer boat "Andorinha" on the Seine
	var boat: Node3D = Node3D.new()
	boat.position = Vector3(16.4, -0.04, 9.8)
	var hull: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(3.4, 0.65, 1.35), 0.14), "#f6f0e2", 0.45)
	hull.position.y = 0.32
	boat.add_child(hull)
	var stripe: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(3.46, 0.18, 1.4), 0.04), "#c8463a", 0.45)
	stripe.position.y = 0.48
	boat.add_child(stripe)
	var cabin: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.6, 0.65, 0.95), 0.06), "#e8d2a8", 0.5)
	cabin.position.y = 0.95
	boat.add_child(cabin)
	var funnel: MeshInstance3D = _m(ProcMesh.cylinder(0.18, 0.16, 0.95, 0.02, 10), "#2e3640", 0.45)
	funnel.position = Vector3(0.3, 1.55, 0.0)
	boat.add_child(funnel)
	add_child(boat)
	steamer_node = boat

	for tp in [[6.6, 5.9, 1], [10.4, 5.9, 3], [14.0, 5.9, 0], [19.4, 5.9, 2], [23.4, 5.9, 1]]:
		_add_autumn_tree(Vector3(tp[0], 0.0, tp[1]), int(tp[2]))
	for lp in [Vector2(1.4, 6.9), Vector2(12.2, 6.9), Vector2(21.4, 6.9)]:
		_add_lampost(Vector3(lp.x, 0.0, lp.y))


func _build_notredame(terrain: DioramaTerrain, _flags: Dictionary) -> void:
	# Notre-Dame Cathedral Gothic twin-tower façade at (10.4, 5.4)
	var nd: Node3D = Node3D.new()
	nd.position = Vector3(10.4, 0.0, 5.4)
	var nave: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(7.6, 4.2, 3.2), 0.08), "#e4d8c0", 0.68)
	nave.position.y = 2.1
	nd.add_child(nave)
	for sx in [-2.6, 2.6]:
		var tw: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(2.2, 6.4, 2.8), 0.08), "#ddd0b8", 0.68)
		tw.position = Vector3(sx, 3.2, 0.1)
		nd.add_child(tw)
	# Rose window
	var rose: MeshInstance3D = _m(ProcMesh.cylinder(1.05, 1.05, 0.12, 0.02, 18), "#4c6ec8", 0.25, 0.35)
	rose.rotation.x = PI * 0.5
	rose.position = Vector3(0.0, 3.15, 1.65)
	nd.add_child(rose)
	# 3 arched portals
	for px in [-2.2, 0.0, 2.2]:
		var arch: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.15, 1.65, 0.25), 0.12), "#58483a", 0.72)
		arch.position = Vector3(px, 0.82, 1.6)
		nd.add_child(arch)
	add_child(nd)
	terrain.block_rect(6.4, 3.4, 14.4, 7.2)

	# Flower cart at (5.4, 15.2)
	var cart: Node3D = Node3D.new()
	cart.position = Vector3(5.4, 0.0, 15.2)
	var cb: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.5, 0.65, 0.9), 0.05), "#8c5c38", 0.65)
	cb.position.y = 0.45
	cart.add_child(cb)
	for i in 4:
		var fl: MeshInstance3D = _m(ProcMesh.sphere(0.24, 0.24, 0.24, 12), ["#ff6b8b", "#ffd23f", "#ffffff", "#b890f0"][i], 0.45)
		fl.position = Vector3(-0.48 + float(i) * 0.32, 0.92, 0.0)
		cart.add_child(fl)
	add_child(cart)

	for tp in [[18.8, 3.6, 0], [18.8, 6.4, 1], [20.2, 10.6, 3], [20.2, 14.4, 2], [20.2, 17.6, 1]]:
		_add_autumn_tree(Vector3(tp[0], 0.0, tp[1]), int(tp[2]))
	for lp in [Vector2(6.2, 9.4), Vector2(17.4, 9.4), Vector2(6.2, 18.6), Vector2(17.4, 18.6)]:
		_add_lampost(Vector3(lp.x, 0.0, lp.y))
	_add_bench(Vector3(10.0, 0.0, 18.6))
	_add_bench(Vector3(14.0, 0.0, 18.6))


func _build_torres(_terrain: DioramaTerrain, _flags: Dictionary) -> void:
	# Twin tower stone corners & central belfry with 5 bells
	for sx in [2.6, 15.4]:
		var tw: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(3.2, 4.2, 2.8), 0.08), "#dfd2b8", 0.68)
		tw.position = Vector3(sx, 2.1, 2.6)
		add_child(tw)
	# Belfry frame at (9.0, 4.0)
	var beam: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(6.2, 0.32, 0.32), 0.05), "#6e4c32", 0.68)
	beam.position = Vector3(9.0, 2.65, 4.0)
	add_child(beam)
	for i in 5:
		var bell: Node3D = Node3D.new()
		bell.position = Vector3(6.6 + float(i) * 1.2, 2.5, 4.0)
		var bmesh: MeshInstance3D = _m(ProcMesh.cylinder(0.34, 0.18, 0.52, 0.02, 12), "#d4a644", 0.32, 0.0, 0.55)
		bmesh.position.y = -0.35
		bell.add_child(bmesh)
		add_child(bell)
		bell_nodes.append(bell)
	# Stone parapet along south edge (z=8.6)
	var wall: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(15.6, 0.72, 0.35), 0.05), "#d8cbb0", 0.7)
	wall.position = Vector3(9.0, 0.36, 8.6)
	add_child(wall)


func _build_marte(terrain: DioramaTerrain, _flags: Dictionary) -> void:
	# Iconic 1906 Yellow-Ochre Eiffel Tower at (12.1, 6.2)
	var ef: Node3D = Node3D.new()
	ef.position = Vector3(12.1, 0.0, 6.2)
	var col: String = "#d89c3c"
	# 4 curved legs
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var leg: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.65, 3.6, 0.65), 0.06), col, 0.45, 0.0, 0.35)
			leg.position = Vector3(sx * 1.65, 1.65, sz * 1.65)
			leg.rotation = Vector3(sz * -0.26, 0.0, sx * 0.26)
			ef.add_child(leg)
	# Decks & tapering spire
	var deck1: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(3.2, 0.38, 3.2), 0.06), "#c4882e", 0.42, 0.0, 0.35)
	deck1.position.y = 3.3
	ef.add_child(deck1)
	var mid: MeshInstance3D = _m(ProcMesh.cylinder(1.45, 0.75, 3.4, 0.02, 4), col, 0.42, 0.0, 0.35)
	mid.rotation.y = PI * 0.25
	mid.position.y = 5.15
	ef.add_child(mid)
	var deck2: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.8, 0.32, 1.8), 0.05), "#c4882e", 0.42, 0.0, 0.35)
	deck2.position.y = 6.9
	ef.add_child(deck2)
	var spire: MeshInstance3D = _m(ProcMesh.cylinder(0.68, 0.12, 4.4, 0.02, 4), col, 0.4, 0.0, 0.35)
	spire.rotation.y = PI * 0.25
	spire.position.y = 9.2
	ef.add_child(spire)
	add_child(ef)
	terrain.block_rect(10.0, 4.2, 14.2, 8.2)

	# Carousel at (25.4, 13.4)
	var car: Node3D = Node3D.new()
	car.position = Vector3(25.4, 0.0, 13.4)
	var cbase: MeshInstance3D = _m(ProcMesh.cylinder(2.25, 2.15, 0.32, 0.02, 16), "#e8d8b8", 0.5)
	cbase.position.y = 0.16
	car.add_child(cbase)
	var ctop: MeshInstance3D = _m(ProcMesh.cylinder(2.35, 0.2, 1.1, 0.02, 16), "#d94e46", 0.45)
	ctop.position.y = 2.65
	car.add_child(ctop)
	var rot: Node3D = Node3D.new()
	var pole_c: MeshInstance3D = _m(ProcMesh.cylinder(0.28, 0.24, 2.2, 0.02, 12), "#ffd24d", 0.3, 0.1, 0.4)
	pole_c.position.y = 1.25
	rot.add_child(pole_c)
	for i in 6:
		var a: float = float(i) * TAU / 6.0
		var horse: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.32, 0.48, 0.72), 0.1), ["#fff6e8", "#ff9ac0", "#8ec8ff"][i % 3], 0.45)
		horse.position = Vector3(cos(a) * 1.45, 0.95 + float(i % 2) * 0.2, sin(a) * 1.45)
		horse.rotation.y = -a
		rot.add_child(horse)
	car.add_child(rot)
	carousel_rot = rot
	add_child(car)
	terrain.block_rect(23.2, 11.2, 27.6, 15.6)

	# Metro entrance at (26.4, 5.0)
	_add_metro_entrance(Vector3(26.4, 0.0, 5.0))

	# Steamer dock & basin fountain
	var basin: MeshInstance3D = _m(ProcMesh.cylinder(1.6, 1.5, 0.35, 0.02, 16), "#d8ccb4", 0.6)
	basin.position = Vector3(12.1, 0.18, 20.9)
	add_child(basin)
	var water: MeshInstance3D = _m(ProcMesh.cylinder(1.32, 1.32, 0.38, 0.02, 16), "#68b8d0", 0.2)
	water.position = Vector3(12.1, 0.2, 20.9)
	add_child(water)

	for tp in [[4.6, 18.2, 1], [4.5, 21.4, 0], [4.4, 24.6, 3], [20.2, 18.8, 2], [20.2, 24.6, 1], [21.6, 9.4, 0], [29.4, 8.8, 4], [29.8, 18.2, 1]]:
		_add_autumn_tree(Vector3(tp[0], 0.0, tp[1]), int(tp[2]))
	for lp in [Vector2(4.4, 14.2), Vector2(20.0, 16.4), Vector2(24.0, 8.4), Vector2(12.1, 14.6)]:
		_add_lampost(Vector3(lp.x, 0.0, lp.y))


func _build_montmartre(terrain: DioramaTerrain, _flags: Dictionary) -> void:
	# Cabaret "O Gato de Fraque" & Montmartre houses on west/north
	_add_paris_house(Vector3(1.0, 0.0, 12.0), 2.4, 4.4, 3.3, "#8f4a52", "#4f4a6a", "#7a3f8f", terrain)
	_add_paris_house(Vector3(1.0, 0.0, 17.6), 2.4, 3.8, 3.2, "#d8c4b0", "#4f4a6a", "#8a3a4a", terrain)
	_add_paris_house(Vector3(5.6, 0.0, 1.2), 3.6, 2.2, 3.6, "#e6d2bc", "#4f4a6a", "", terrain)
	_add_paris_house(Vector3(10.0, 0.0, 1.2), 3.8, 2.2, 3.8, "#d8c0a8", "#4f4a6a", "", terrain)

	# Moulin de Montmartre windmill at (18.6, 4.6)
	var mill: Node3D = Node3D.new()
	mill.position = Vector3(18.6, 0.0, 4.6)
	var body: MeshInstance3D = _m(ProcMesh.cylinder(1.45, 1.15, 3.2, 0.02, 12), "#c84644", 0.52)
	body.position.y = 1.6
	mill.add_child(body)
	var cap: MeshInstance3D = _m(ProcMesh.cylinder(1.35, 0.1, 1.0, 0.02, 12), "#4c3c58", 0.5)
	cap.position.y = 3.65
	mill.add_child(cap)
	var sails: Node3D = Node3D.new()
	sails.position = Vector3(0.0, 2.45, 1.32)
	for i in 4:
		var blade: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.32, 2.05, 0.06), 0.03), "#ff6b6b", 0.4, 0.25)
		blade.rotation.z = float(i) * PI * 0.5
		blade.position = Vector3(-sin(blade.rotation.z) * 0.95, cos(blade.rotation.z) * 0.95, 0.0)
		sails.add_child(blade)
	mill.add_child(sails)
	moulin_sails = sails
	add_child(mill)
	terrain.block_rect(17.0, 3.0, 20.2, 6.2)

	# Berta's easel at (7.4, 7.0)
	var easel: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.95, 1.1, 0.12), 0.03), "#f6efe0", 0.5)
	easel.position = Vector3(7.4, 1.05, 7.0)
	easel.rotation.x = -0.18
	add_child(easel)

	# Claude's piano at (4.6, 16.0)
	var piano: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.5, 1.05, 0.78), 0.06), "#2c2432", 0.35)
	piano.position = Vector3(4.6, 0.52, 16.0)
	add_child(piano)

	_add_metro_entrance(Vector3(21.0, 0.0, 17.0))

	for lp in [Vector2(9.6, 13.2), Vector2(14.4, 17.8), Vector2(21.4, 12.8), Vector2(4.4, 20.4), Vector2(9.4, 8.8)]:
		_add_lampost(Vector3(lp.x, 0.0, lp.y))
	for tp in [[4.4, 4.4, 2], [13.4, 3.6, 0], [22.0, 3.2, 3], [17.4, 12.6, 4]]:
		_add_autumn_tree(Vector3(tp[0], 0.0, tp[1]), int(tp[2]))

	var ol: OmniLight3D = OmniLight3D.new()
	ol.light_color = Color("#ffd27c")
	ol.light_energy = 0.95
	ol.omni_range = 12.0
	ol.position = Vector3(9.6, 3.4, 13.2)
	add_child(ol)


func _build_bagatelle(terrain: DioramaTerrain, flags: Dictionary) -> void:
	# Santos Dumont's Hangar at (5.0, 4.0)
	var hg: Node3D = Node3D.new()
	hg.position = Vector3(5.0, 0.0, 4.0)
	var hb: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(5.2, 2.6, 3.6), 0.08), "#c8b498", 0.65)
	hb.position.y = 1.3
	hg.add_child(hb)
	var hr: MeshInstance3D = _m(ProcMesh.cylinder(1.9, 1.9, 5.4, 0.02, 12), "#6e7a84", 0.5)
	hr.rotation.z = PI * 0.5
	hr.scale = Vector3(1.0, 0.55, 1.0)
	hr.position.y = 2.6
	hg.add_child(hr)
	add_child(hg)
	terrain.block_rect(2.2, 2.0, 7.8, 6.0)

	# 14-bis Biplane at (15.0, 16.4)!
	var aero: Node3D = Node3D.new()
	aero.position = Vector3(15.0, 0.0, 16.4)
	var silk_col: String = "#fff8e4" if bool(flags.get("envernizado", false)) else "#ede2c8"
	# Box-kite wings (2 stacked planes)
	for wy in [0.95, 1.85]:
		var wing: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.35, 0.08, 4.6), 0.02), silk_col, 0.45 if bool(flags.get("envernizado", false)) else 0.65)
		wing.position.y = wy
		aero.add_child(wing)
	# Wing cell dividers
	for wz in [-2.1, -0.7, 0.7, 2.1]:
		var div: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(1.3, 0.9, 0.06), 0.02), silk_col, 0.55)
		div.position = Vector3(0.0, 1.4, wz)
		aero.add_child(div)
	# Forward fuselage boom & nose box-kite rudder
	var boom: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(3.4, 0.35, 0.35), 0.04), "#9e7242", 0.6)
	boom.position = Vector3(1.75, 1.25, 0.0)
	aero.add_child(boom)
	var nose: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.85, 0.68, 0.72), 0.04), silk_col, 0.5)
	nose.position = Vector3(3.35, 1.32, 0.0)
	aero.add_child(nose)
	# Wheels
	for wz in [-0.75, 0.75]:
		var wh: MeshInstance3D = _m(ProcMesh.cylinder(0.32, 0.32, 0.08, 0.02, 14), "#383438", 0.55)
		wh.rotation.x = PI * 0.5
		wh.position = Vector3(0.2, 0.32, wz)
		aero.add_child(wh)
	# Rear pusher propeller
	var prop: Node3D = Node3D.new()
	prop.position = Vector3(-0.82, 1.35, 0.0)
	var bl: MeshInstance3D = _m(ProcMesh.rounded_box(Vector3(0.06, 1.35, 0.14), 0.02), "#c8863c", 0.4)
	prop.add_child(bl)
	aero.add_child(prop)
	if bool(flags.get("envernizado", false)):
		plane_prop = prop
	add_child(aero)
	plane_node = aero
	terrain.block_rect(13.8, 14.0, 18.6, 18.8)

	# Floating Airship (Baladeuse) above hangar
	var ship: Node3D = Node3D.new()
	ship.position = Vector3(11.8, 4.2, 5.4)
	var env: MeshInstance3D = _m(ProcMesh.sphere(1.2, 1.2, 1.2, 12), "#f4e6c4", 0.5)
	env.scale = Vector3(2.2, 0.85, 0.85)
	ship.add_child(env)
	add_child(ship)
	airship_node = ship

	# Rose bushes & autumn park trees
	for rp in [Vector2(20.8, 6.2), Vector2(21.6, 8.6), Vector2(25.2, 8.6), Vector2(26.0, 6.2), Vector2(23.4, 9.4)]:
		var bush: MeshInstance3D = _m(ProcMesh.sphere(0.45, 0.45, 0.45, 12), "#4c8844", 0.62)
		bush.position = Vector3(rp.x, 0.38, rp.y)
		add_child(bush)
		var rose: MeshInstance3D = _m(ProcMesh.sphere(0.14, 0.14, 0.14, 12), "#ff6b8b", 0.4)
		rose.position = Vector3(rp.x, 0.72, rp.y)
		add_child(rose)
	for tp in [[3.6, 16.2, 1], [4.4, 21.6, 0], [9.4, 22.6, 3], [27.2, 11.6, 2], [26.6, 21.6, 4], [17.2, 3.4, 1]]:
		_add_autumn_tree(Vector3(tp[0], 0.0, tp[1]), int(tp[2]))
	_add_bench(Vector3(20.4, 0.0, 11.0))
	_add_bench(Vector3(26.0, 0.0, 10.8))
