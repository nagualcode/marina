class_name PortraitStudio
extends RefCounted
## Lightweight 3D miniature studio for live dialogue portraits, cached 3D inventory icons (UPDATE_ONCE), and ART3 story cards.


static func create_studio_world(bg_col: Color, transparent: bool, sky_ambient: Color = Color("#fff4e4")) -> World3D:
	var w: World3D = World3D.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(bg_col.r, bg_col.g, bg_col.b, 0.0 if transparent else 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = sky_ambient
	env.ambient_light_energy = 0.72
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.96
	w.environment = env
	return w


static func add_studio_lights(parent: Node3D, key_col: Color = Color("#fff2dc"), key_energy: float = 1.05, fill_col: Color = Color("#bfe0ff")) -> void:
	var key: DirectionalLight3D = DirectionalLight3D.new()
	key.light_color = key_col
	key.light_energy = key_energy
	key.rotation_degrees = Vector3(-32.0, 28.0, 0.0)
	key.shadow_enabled = false
	parent.add_child(key)

	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.light_color = fill_col
	fill.light_energy = 0.36
	fill.rotation_degrees = Vector3(-18.0, -145.0, 0.0)
	fill.shadow_enabled = false
	parent.add_child(fill)


static func create_item_icon_widget(item_id: String, sz_px: int = 38, msaa: Viewport.MSAA = Viewport.MSAA_2X) -> SubViewportContainer:
	var svc: SubViewportContainer = SubViewportContainer.new()
	svc.custom_minimum_size = Vector2(sz_px, sz_px)
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sv: SubViewport = SubViewport.new()
	sv.size = Vector2i(sz_px * 2, sz_px * 2)
	sv.own_world_3d = true
	sv.world_3d = create_studio_world(Color(0, 0, 0, 0), true)
	sv.transparent_bg = true
	sv.msaa_3d = msaa
	# Render 1 frame only -> zero ongoing GPU cost!
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	svc.add_child(sv)

	var stage: Node3D = Node3D.new()
	sv.add_child(stage)
	add_studio_lights(stage)

	var cam: Camera3D = Camera3D.new()
	cam.fov = 34.0
	stage.add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 0.26, 1.25), Vector3(0.0, 0.02, 0.0), Vector3.UP)

	var item_node: Node3D = build_item_3d(item_id)
	item_node.rotation_degrees = Vector3(12.0, -26.0, 0.0)
	stage.add_child(item_node)
	return svc


static func _m(parent: Node3D, mesh: Mesh, col: Variant, gloss: float, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, pat: int = 0, em: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = ToyMaterial.get_mat(col, gloss, pat, 0.0, em)
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func build_item_3d(item_id: String) -> Node3D:
	var root: Node3D = Node3D.new()
	match item_id:
		"laranja":
			_m(root, ProcMesh.sphere(0.28, 0.27, 0.28, 12), "#ff9422", 0.65, Vector3(0, 0.02, 0))
			_m(root, ProcMesh.cylinder(0.03, 0.025, 0.09, 0.008, 6), "#7a4e2c", 0.35, Vector3(0, 0.27, 0))
			_m(root, ProcMesh.mould("leaf", 0), "#5cb84e", 0.45, Vector3(0.11, 0.30, 0.02), Vector3(0.2, 0.3, -0.5), Vector3(0.16, 0.16, 0.16))
		"machadinha":
			_m(root, ProcMesh.cylinder(0.042, 0.036, 0.62, 0.012, 8), "#a66c3e", 0.42, Vector3(-0.04, -0.24, 0), Vector3(0, 0, -0.28), Vector3.ONE, 2)
			_m(root, ProcMesh.rounded_box(Vector3(0.28, 0.18, 0.07), 0.025, 2), "#8c9eb0", 0.80, Vector3(0.14, 0.22, 0), Vector3(0, 0, -0.28))
			_m(root, ProcMesh.rounded_box(Vector3(0.08, 0.20, 0.04), 0.015, 1), "#dce6f0", 0.92, Vector3(0.26, 0.20, 0), Vector3(0, 0, -0.28))
		"toras":
			for pos in [Vector3(-0.12, -0.06, 0.04), Vector3(0.12, -0.06, -0.02), Vector3(0.0, 0.12, 0.0)]:
				_m(root, ProcMesh.cylinder(0.11, 0.11, 0.56, 0.015, 10), "#9e683a", 0.36, pos, Vector3(0, 0, PI * 0.5), Vector3.ONE, 2)
			_m(root, ProcMesh.torus(0.22, 0.024, 12, 6), "#e8c47a", 0.35, Vector3(0, 0.03, 0), Vector3(0, PI * 0.5, 0))
		"bolinho", "broinha":
			_m(root, ProcMesh.cylinder(0.32, 0.28, 0.06, 0.02, 12), "#fff5e4", 0.65, Vector3(0, -0.14, 0))
			for pos in [Vector3(-0.11, -0.02, 0.06), Vector3(0.11, -0.02, 0.04), Vector3(0.0, 0.11, -0.02)]:
				_m(root, ProcMesh.sphere(0.13, 0.11, 0.13, 10), "#e8a44a", 0.42, pos)
				_m(root, ProcMesh.sphere(0.08, 0.04, 0.08, 8), "#fffaf0", 0.25, pos + Vector3(0, 0.09, 0))
		"pena":
			_m(root, ProcMesh.cylinder(0.016, 0.008, 0.60, 0.005, 6), "#f0e2c8", 0.55, Vector3(0, -0.26, 0), Vector3(0, 0, -0.35))
			_m(root, ProcMesh.sphere(0.13, 0.26, 0.04, 10), "#fffaf2", 0.45, Vector3(0.06, 0.10, 0), Vector3(0, 0, -0.35))
		"penaazul":
			_m(root, ProcMesh.cylinder(0.016, 0.008, 0.62, 0.005, 6), "#d6f2ff", 0.75, Vector3(0, -0.26, 0), Vector3(0, 0, -0.35), Vector3.ONE, 0, 0.35)
			_m(root, ProcMesh.sphere(0.14, 0.28, 0.045, 10), "#68caff", 0.85, Vector3(0.06, 0.10, 0), Vector3(0, 0, -0.35), Vector3.ONE, 0, 0.45)
		"lanterna", "lanternaacesa":
			var lit: bool = item_id == "lanternaacesa"
			_m(root, ProcMesh.cylinder(0.18, 0.18, 0.08, 0.02, 10), "#c48c38", 0.75, Vector3(0, -0.24, 0))
			_m(root, ProcMesh.cylinder(0.14, 0.14, 0.30, 0.02, 10), "#ffe880" if lit else "#88a0b0", 0.90, Vector3(0, -0.16, 0), Vector3.ZERO, Vector3.ONE, 0, 0.95 if lit else 0.0)
			_m(root, ProcMesh.mould("dome", 0), "#c48c38", 0.75, Vector3(0, 0.14, 0), Vector3.ZERO, Vector3(0.20, 0.12, 0.20))
			_m(root, ProcMesh.torus(0.10, 0.02, 10, 6), "#d9a448", 0.80, Vector3(0, 0.28, 0))
		"concha":
			_m(root, ProcMesh.sphere(0.24, 0.18, 0.22, 12), "#ff9ec2", 0.78, Vector3(-0.04, 0.0, 0))
			_m(root, ProcMesh.mould("cone", 0), "#ffd0e0", 0.78, Vector3(0.16, 0.0, 0), Vector3(0, 0, -PI * 0.5), Vector3(0.16, 0.24, 0.16))
		"carta":
			_m(root, ProcMesh.rounded_box(Vector3(0.48, 0.32, 0.06), 0.02, 2), "#fff8ea", 0.38, Vector3(0, 0.02, 0))
			_m(root, ProcMesh.sphere(0.075, 0.075, 0.035, 10), "#ee4f3f", 0.75, Vector3(0, 0.02, 0.04))
		_:
			_m(root, ProcMesh.sphere(0.22, 0.22, 0.22, 10), "#ffd23f", 0.70)
	return root


static func build_story_art_scene(stage: Node3D, art_key: String) -> Dictionary:
	for ch in stage.get_children():
		stage.remove_child(ch)
		ch.queue_free()

	var anim_refs: Dictionary = {"art_key": art_key, "sails": null, "marina": null, "mingau": null, "sopro": null, "petals": []}
	var is_night: bool = (art_key == "end")
	add_studio_lights(
		stage,
		Color("#ffd8b0") if is_night else Color("#fff4dc"),
		0.72 if is_night else 1.12,
		Color("#8fa2e8") if is_night else Color("#bfe2ff")
	)

	var cam: Camera3D = Camera3D.new()
	cam.fov = 34.0
	stage.add_child(cam)

	if art_key == "hill":
		cam.look_at_from_position(Vector3(0.0, 1.05, 3.6), Vector3(0.0, 0.62, 0.0), Vector3.UP)
		# Rolling sunny green hills
		_m(stage, ProcMesh.sphere(3.6, 1.8, 2.4, 16), "#76cc56", 0.30, Vector3(0.0, -1.72, -0.3), Vector3.ZERO, Vector3.ONE, 1)
		_m(stage, ProcMesh.sphere(2.2, 1.4, 1.6, 12), "#62b84a", 0.30, Vector3(2.2, -1.25, -2.0), Vector3.ZERO, Vector3.ONE, 1)
		_m(stage, ProcMesh.sphere(2.0, 1.3, 1.5, 12), "#84d664", 0.30, Vector3(-2.1, -1.28, -2.0), Vector3.ZERO, Vector3.ONE, 1)
		# Spinning windmill in the distance
		var wm: Node3D = Node3D.new()
		wm.position = Vector3(1.55, -0.05, -1.55)
		wm.scale = Vector3(0.62, 0.62, 0.62)
		stage.add_child(wm)
		_m(wm, ProcMesh.cylinder(0.45, 0.30, 1.25, 0.04, 12), "#fff3e0", 0.38, Vector3.ZERO)
		_m(wm, ProcMesh.mould("cone", 0), "#e8574a", 0.50, Vector3(0, 1.22, 0), Vector3.ZERO, Vector3(0.44, 0.52, 0.44))
		var sails: Node3D = Node3D.new()
		sails.position = Vector3(0, 1.05, 0.38)
		wm.add_child(sails)
		for k in 4:
			var arm: Node3D = Node3D.new()
			arm.rotation.z = float(k) * PI * 0.5
			sails.add_child(arm)
			_m(arm, ProcMesh.rounded_box(Vector3(0.18, 0.72, 0.03), 0.01, 1), "#fffaf0", 0.42, Vector3(0.06, 0.42, 0))
		_m(sails, ProcMesh.sphere(0.08, 0.08, 0.08, 8), "#c98f5c", 0.50)
		anim_refs["sails"] = sails
		# Fluffy background clouds
		for cp in [Vector3(-1.8, 1.65, -2.4), Vector3(0.4, 1.85, -2.8), Vector3(2.0, 1.55, -2.3)]:
			_m(stage, ProcMesh.mould("nuvem", 0), "#ffffff", 0.20, cp, Vector3.ZERO, Vector3(1.1, 0.8, 0.8), 0, 0.18)
		# Marina & Mingau smiling together!
		var mar: VinylCharacter = VinylCharacter.new()
		mar.setup("marina", 1.0)
		mar.mood = "happy"
		mar.mode = "wave"
		mar.position = Vector3(-0.42, 0.02, 0.25)
		mar.target_yaw = 0.25
		mar.rotation.y = 0.25
		stage.add_child(mar)
		var cat: VinylCharacter = VinylCharacter.new()
		cat.setup("mingau", 2.0)
		cat.position = Vector3(0.42, 0.02, 0.35)
		cat.target_yaw = -0.35
		cat.rotation.y = -0.35
		stage.add_child(cat)
		anim_refs["marina"] = mar
		anim_refs["mingau"] = cat
	elif art_key == "window":
		cam.look_at_from_position(Vector3(0.0, 1.08, 3.45), Vector3(0.0, 0.68, 0.0), Vector3.UP)
		# Cozy sunlit bedroom wall & wooden floor
		_m(stage, ProcMesh.rounded_box(Vector3(5.6, 3.2, 0.24), 0.04, 1), "#ffe6c8", 0.25, Vector3(0, 1.2, -1.1))
		_m(stage, ProcMesh.rounded_box(Vector3(5.6, 0.24, 3.4), 0.04, 1), "#d9a066", 0.40, Vector3(0, -0.12, 0.2), Vector3.ZERO, Vector3.ONE, 2)
		# Open blue sky window with fluttering pink curtains
		_m(stage, ProcMesh.rounded_box(Vector3(1.35, 1.15, 0.10), 0.02, 1), "#8fd4f8", 0.20, Vector3(0.0, 1.28, -0.96), Vector3.ZERO, Vector3.ONE, 0, 0.45)
		_m(stage, ProcMesh.rounded_box(Vector3(1.52, 0.10, 0.14), 0.02, 1), "#b07a4c", 0.48, Vector3(0.0, 0.68, -0.92), Vector3.ZERO, Vector3.ONE, 2)
		_m(stage, ProcMesh.rounded_box(Vector3(1.52, 0.10, 0.14), 0.02, 1), "#b07a4c", 0.48, Vector3(0.0, 1.88, -0.92), Vector3.ZERO, Vector3.ONE, 2)
		for sx in [-0.72, 0.72]:
			_m(stage, ProcMesh.cylinder(0.12, 0.16, 1.32, 0.02, 8), "#ff9db4", 0.30, Vector3(sx, 0.62, -0.84))
		# Mingau's empty pink cushion & paw prints on the wood floor!
		_m(stage, ProcMesh.torus(0.38, 0.08, 12, 6), "#c98f5c", 0.38, Vector3(-0.92, 0.08, 0.28), Vector3(PI * 0.5, 0, 0))
		_m(stage, ProcMesh.sphere(0.35, 0.10, 0.35, 10), "#ff9fb8", 0.25, Vector3(-0.92, 0.06, 0.28))
		for k in 5:
			_m(stage, ProcMesh.sphere(0.06, 0.015, 0.05, 6), "#8f6242", 0.30, Vector3(-0.42 + float(k) * 0.24, 0.015, 0.36 + (0.08 if k % 2 == 0 else -0.06)))
		# Marina looking surprised
		var mar: VinylCharacter = VinylCharacter.new()
		mar.setup("marina", 1.0)
		mar.mood = "surprised"
		mar.position = Vector3(0.86, 0.0, 0.22)
		mar.target_yaw = -0.55
		mar.rotation.y = -0.55
		stage.add_child(mar)
		# Playful Sopro peeking at the window
		var sop: VinylCharacter = VinylCharacter.new()
		sop.setup("sopro", 3.0)
		sop.position = Vector3(0.08, 1.25, -0.68)
		sop.set_cloud_scale(0.85)
		stage.add_child(sop)
		anim_refs["marina"] = mar
		anim_refs["sopro"] = sop
	else:
		# "end": Starry twilight cozy room with Marina, Mingau, Sopro & glowing Music Box
		cam.look_at_from_position(Vector3(0.0, 1.08, 3.45), Vector3(0.0, 0.66, 0.0), Vector3.UP)
		_m(stage, ProcMesh.rounded_box(Vector3(5.6, 3.2, 0.24), 0.04, 1), "#54568a", 0.25, Vector3(0, 1.2, -1.1))
		_m(stage, ProcMesh.rounded_box(Vector3(5.6, 0.24, 3.4), 0.04, 1), "#8a6248", 0.40, Vector3(0, -0.12, 0.2), Vector3.ZERO, Vector3.ONE, 2)
		_m(stage, ProcMesh.rounded_box(Vector3(1.35, 1.15, 0.10), 0.02, 1), "#1f265a", 0.20, Vector3(0.0, 1.28, -0.96), Vector3.ZERO, Vector3.ONE, 0, 0.35)
		_m(stage, ProcMesh.sphere(0.14, 0.14, 0.04, 10), "#fff2b0", 0.50, Vector3(0.32, 1.54, -0.88), Vector3.ZERO, Vector3.ONE, 0, 0.90)
		for k in 6:
			_m(stage, ProcMesh.sphere(0.025, 0.025, 0.02, 6), "#fff6c8", 0.8, Vector3(-0.45 + float(k) * 0.18, 1.05 + fmod(float(k) * 0.23, 0.55), -0.89), Vector3.ZERO, Vector3.ONE, 0, 1.0)
		# Cushion + Marina + Mingau + Music Box
		_m(stage, ProcMesh.sphere(0.62, 0.14, 0.50, 12), "#e8574a", 0.30, Vector3(-0.22, 0.06, 0.24))
		var mar: VinylCharacter = VinylCharacter.new()
		mar.setup("marina", 1.0)
		mar.mode = "sit"
		mar.mood = "happy"
		mar.position = Vector3(-0.34, 0.12, 0.24)
		mar.target_yaw = 0.22
		mar.rotation.y = 0.22
		stage.add_child(mar)
		var cat: VinylCharacter = VinylCharacter.new()
		cat.setup("mingau", 2.0)
		cat.position = Vector3(0.28, 0.12, 0.34)
		cat.target_yaw = -0.32
		cat.rotation.y = -0.32
		stage.add_child(cat)
		# Golden glowing music box
		_m(stage, ProcMesh.rounded_box(Vector3(0.46, 0.24, 0.34), 0.04, 2), "#c98548", 0.55, Vector3(0.92, 0.12, 0.25), Vector3(0, -0.35, 0), Vector3.ONE, 2)
		_m(stage, ProcMesh.sphere(0.08, 0.08, 0.08, 8), "#ffd23f", 0.90, Vector3(0.92, 0.28, 0.25), Vector3.ZERO, Vector3.ONE, 0, 0.85)
		var sop: VinylCharacter = VinylCharacter.new()
		sop.setup("sopro", 3.0)
		sop.position = Vector3(-0.72, 1.25, -0.35)
		sop.set_cloud_scale(0.85)
		stage.add_child(sop)
		anim_refs["marina"] = mar
		anim_refs["mingau"] = cat
		anim_refs["sopro"] = sop

	return anim_refs
