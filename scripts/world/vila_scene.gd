class_name VilaScene
extends Node3D
## Complete playable 3D diorama scene for Chapter 1 — Vila Ventania.

var terrain: DioramaTerrain
var props: VilaProps
var camera_rig: DioramaCamera
var sun_light: DirectionalLight3D
var world_env: WorldEnvironment
var hud: GameHUD
var minigames: MinigameOverlay
var story: VilaStory

var marina: VinylCharacter
var npcs: Dictionary = {}
var hens: Array[VinylCharacter] = []

var _walk_path: PackedVector3Array = PackedVector3Array()
var _pending_action: Callable = Callable()
var _tap_ring: MeshInstance3D
var _tap_ring_timer: float = 0.0

# Touch / Pointer gesture tracking
var _touches: Dictionary = {}
var _drag_active: bool = false
var _drag_dist: float = 0.0
var _last_pinch_dist: float = 0.0
var _pointer_down_pos: Vector2 = Vector2.ZERO
var _mouse_down: bool = false
var _step_snd_timer: float = 0.0
var _time: float = 0.0

var preview_mode: bool = false # True when used as live background for TitleScreen

const HOTSPOTS: Array[Dictionary] = [
	{"id": "musicbox", "pos": Vector3(4.5, 0.8, 4.9), "rad": 1.45},
	{"id": "coop", "pos": Vector3(6.9, 0.4, 10.3), "rad": 1.45},
	{"id": "bridge", "pos": Vector3(14.25, 0.2, 16.0), "rad": 1.65},
	{"id": "orange_tree", "pos": Vector3(20.5, 0.5, 13.6), "rad": 1.55},
	{"id": "exit_bosque", "pos": Vector3(27.8, 0.2, 9.6), "rad": 1.6},
	{"id": "exit_praia", "pos": Vector3(14.1, 0.2, 21.8), "rad": 1.6},
]


func _ready() -> void:
	_setup_lighting_and_sky()
	_build_world()
	_setup_tap_ring()
	if not preview_mode:
		_setup_ui_and_story()
		PaceManager.quality_changed.connect(_on_quality_changed)
		_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())
		SynthAudio.play_song("vila")
		call_deferred("_begin_play")
	else:
		PaceManager.quality_changed.connect(_on_quality_changed)
		_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())


func _setup_lighting_and_sky() -> void:
	world_env = WorldEnvironment.new()
	var env: Environment = Environment.new()
	var sky: Sky = Sky.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#58b8f0")
	sky_mat.sky_horizon_color = Color("#d9f2fc")
	sky_mat.ground_bottom_color = Color("#7ec7e6")
	sky_mat.ground_horizon_color = Color("#c8ecfa")
	sky_mat.sun_angle_max = 18.0
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d8eaf8")
	env.ambient_light_energy = 0.36
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.92
	env.fog_enabled = true
	env.fog_light_color = Color("#cbeeff")
	env.fog_density = 0.006
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "MorningSun"
	sun_light.light_color = Color("#fff3d6")
	sun_light.light_energy = 1.08
	sun_light.rotation_degrees = Vector3(-48.0, 32.0, 0.0)
	sun_light.shadow_enabled = true
	sun_light.shadow_blur = 1.6
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun_light.directional_shadow_max_distance = 52.0
	add_child(sun_light)

	# Cool soft sky fill light from opposite side for miniature diorama dimensionality
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.light_color = Color("#b5dcff")
	fill.light_energy = 0.20
	fill.rotation_degrees = Vector3(-28.0, -142.0, 0.0)
	fill.shadow_enabled = false
	add_child(fill)


func _build_world() -> void:
	terrain = DioramaTerrain.new()
	terrain.name = "Terrain"
	add_child(terrain)
	terrain.build_vila(GameState.has_flag("ponte_ok"))

	props = VilaProps.new()
	props.name = "Props"
	add_child(props)
	props.build_vila(terrain, GameState.has_flag("ponte_ok"))
	terrain.rebuild_nav()

	# Spawn Marina
	marina = VinylCharacter.new()
	marina.name = "Marina"
	marina.setup("marina", 1.0)
	marina.position = GameState.player_pos if not preview_mode else Vector3(13.8, 0.0, 12.6)
	marina.target_yaw = 0.4
	add_child(marina)

	# Spawn NPCs at exact prototype positions (index.html L3186-L3188)
	var npc_defs: Array[Dictionary] = [
		{"id": "vovo", "pos": Vector3(6.95, 0.0, 6.05), "mode": "sit", "yaw": 1.35},
		{"id": "tito", "pos": Vector3(20.3, 0.0, 7.5), "mode": "kite", "yaw": -0.6},
		{"id": "lia", "pos": Vector3(21.3, 0.0, 8.2), "mode": "idle", "yaw": -1.1},
		{"id": "broa", "pos": Vector3(11.7, 0.0, 8.5), "mode": "work", "yaw": 0.4},
		{"id": "prego", "pos": Vector3(18.6, 0.0, 8.5), "mode": "idle", "yaw": -0.8},
		{"id": "cepilho", "pos": Vector3(12.6, 0.0, 15.1), "mode": "work", "yaw": 0.5},
		{"id": "flor", "pos": Vector3(22.9, 0.0, 14.0), "mode": "idle", "yaw": -1.2},
	]
	for d in npc_defs:
		var nid: String = str(d["id"])
		var ch: VinylCharacter = VinylCharacter.new()
		ch.name = nid.capitalize()
		ch.setup(nid, float(nid.hash() % 100) * 0.13)
		ch.position = d["pos"] as Vector3
		ch.mode = str(d["mode"])
		ch.target_yaw = float(d["yaw"])
		ch.rotation.y = float(d["yaw"])
		ch.set_indicator_visible(true)
		add_child(ch)
		npcs[nid] = ch

	# Spawn 3 wandering toy hens by the coop
	var hen_spots: Array[Vector3] = [Vector3(5.8, 0, 10.6), Vector3(7.4, 0, 10.8), Vector3(6.6, 0, 11.4)]
	for i in hen_spots.size():
		var h: VinylCharacter = VinylCharacter.new()
		h.setup("hen", float(i) * 2.1)
		h.position = hen_spots[i]
		h.target_yaw = float(i) * 1.4
		add_child(h)
		hens.append(h)

	camera_rig = DioramaCamera.new()
	camera_rig.name = "CameraRig"
	add_child(camera_rig)
	camera_rig.follow_target = marina
	camera_rig.target_pos = Vector3(14.0, 0.55, 10.8) if preview_mode else marina.global_position
	camera_rig.set_zoom_distance(23.5 if preview_mode else 19.5, true)


func _setup_tap_ring() -> void:
	_tap_ring = MeshInstance3D.new()
	_tap_ring.mesh = ProcMesh.torus(0.36, 0.045, 20, 6)
	_tap_ring.material_override = ToyMaterial.get_unshaded(Color("#ffd23f"), 0.85)
	_tap_ring.visible = false
	_tap_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_tap_ring)


func _setup_ui_and_story() -> void:
	hud = GameHUD.new()
	hud.name = "GameHUD"
	add_child(hud)

	minigames = MinigameOverlay.new()
	minigames.name = "Minigames"
	add_child(minigames)

	story = VilaStory.new()
	story.name = "VilaStory"
	story.hud = hud
	story.minigames = minigames
	story.marina = marina
	story.npcs = npcs
	story.props = props
	story.terrain = terrain
	story.camera = camera_rig
	add_child(story)

	hud.item_tapped.connect(story.on_item_tapped)
	hud.restart_requested.connect(func() -> void:
		GameState.reset_chapter()
		get_tree().reload_current_scene()
	)
	hud.title_requested.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)


func _begin_play() -> void:
	PaceManager.rest(1.0)
	if not GameState.has_flag("intro_seen"):
		story.run_intro_if_needed()
	else:
		hud.show_toast("Cap. 1 — Vila Ventania", 3.0)


func _on_quality_changed(_tier: int, cfg: Dictionary) -> void:
	if sun_light != null:
		sun_light.shadow_enabled = bool(cfg.get("shadows", true))


func _unhandled_input(event: InputEvent) -> void:
	if preview_mode or hud == null or hud.is_modal_open() or minigames.is_open() or story.busy:
		return

	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
			if _touches.size() == 1:
				_pointer_down_pos = st.position
				_drag_active = false
				_drag_dist = 0.0
			elif _touches.size() == 2:
				var pts: Array = _touches.values()
				_last_pinch_dist = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
		else:
			if _touches.size() == 1 and not _drag_active:
				_handle_tap(st.position)
			_touches.erase(st.index)
			if _touches.is_empty():
				_drag_active = false
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		_touches[sd.index] = sd.position
		if _touches.size() == 1:
			_drag_dist += sd.relative.length()
			if _drag_dist > 14.0:
				_drag_active = true
				camera_rig.pan_screen_delta(sd.relative)
		elif _touches.size() == 2:
			_drag_active = true
			var pts: Array = _touches.values()
			var d: float = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			if _last_pinch_dist > 10.0 and d > 10.0:
				camera_rig.zoom_by(_last_pinch_dist / d)
			_last_pinch_dist = d
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			camera_rig.zoom_by(0.88)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			camera_rig.zoom_by(1.12)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_mouse_down = true
				_pointer_down_pos = mb.position
				_drag_active = false
				_drag_dist = 0.0
			else:
				if _mouse_down and not _drag_active:
					_handle_tap(mb.position)
				_mouse_down = false
				_drag_active = false
	elif event is InputEventMouseMotion and _mouse_down:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_drag_dist += mm.relative.length()
		if _drag_dist > 14.0:
			_drag_active = true
			camera_rig.pan_screen_delta(mm.relative)


func _handle_tap(screen_pos: Vector2) -> void:
	var hit: Variant = camera_rig.project_ray_to_ground(screen_pos, 0.0)
	if not (hit is Vector3):
		return
	var wp: Vector3 = hit as Vector3

	# 1. Tap on Marina -> contextual hint!
	if Vector2(wp.x - marina.global_position.x, wp.z - marina.global_position.z).length() < 0.72:
		SynthAudio.play_sfx("pop")
		story.interact_marina()
		return

	# 2. Tap on NPC -> walk near & talk!
	for nid_v in npcs.keys():
		var nid: String = str(nid_v)
		var npc: VinylCharacter = npcs[nid] as VinylCharacter
		if Vector2(wp.x - npc.global_position.x, wp.z - npc.global_position.z).length() < 0.92:
			_show_tap_ring(npc.global_position)
			SynthAudio.play_sfx("tap")
			_walk_to_and_do(npc.global_position, func() -> void: story.interact_npc(nid), 1.45)
			return

	# 3. Tap on interactive landmark hotspot
	for hs in HOTSPOTS:
		var hp: Vector3 = hs["pos"] as Vector3
		var hr: float = float(hs["rad"])
		if Vector2(wp.x - hp.x, wp.z - hp.z).length() < hr:
			var hid: String = str(hs["id"])
			_show_tap_ring(hp)
			SynthAudio.play_sfx("tap")
			_walk_to_and_do(hp, func() -> void: story.interact_hotspot(hid), 1.85)
			return

	# 4. Walk to ground point
	camera_rig.reset_pan()
	var dest: Vector3 = terrain.nearest_walkable(wp)
	_show_tap_ring(dest)
	SynthAudio.play_sfx("tick")
	_pending_action = Callable()
	_walk_path = terrain.find_path(marina.global_position, dest)


func _walk_to_and_do(target: Vector3, action: Callable, stop_dist: float) -> void:
	camera_rig.reset_pan()
	var cur_d: float = Vector2(marina.global_position.x - target.x, marina.global_position.z - target.z).length()
	if cur_d <= stop_dist:
		_walk_path = PackedVector3Array()
		action.call()
		return
	var dir: Vector3 = (marina.global_position - target).normalized()
	var stand: Vector3 = terrain.nearest_walkable(target + dir * (stop_dist * 0.85))
	_walk_path = terrain.find_path(marina.global_position, stand)
	_pending_action = action


func _show_tap_ring(pos: Vector3) -> void:
	_tap_ring.position = Vector3(pos.x, 0.04, pos.z)
	_tap_ring.visible = true
	_tap_ring_timer = 0.55


func _process(delta: float) -> void:
	_time += delta
	if _tap_ring_timer > 0.0:
		_tap_ring_timer -= delta
		var u: float = 1.0 - clampf(_tap_ring_timer / 0.55, 0.0, 1.0)
		var sc: float = lerpf(0.6, 1.45, u)
		_tap_ring.scale = Vector3(sc, 1.0, sc)
		if _tap_ring_timer <= 0.0:
			_tap_ring.visible = false

	# Gentle chicken bobbing around the coop
	for i in hens.size():
		var h: VinylCharacter = hens[i]
		var a: float = _time * 0.55 + float(i) * 2.1
		var hx: float = 6.5 + cos(a) * 0.9
		var hz: float = 11.0 + sin(a * 1.2) * 0.55
		h.target_yaw = atan2(hx - h.position.x, hz - h.position.z)
		h.position = Vector3(hx, 0.0, hz)
		h.is_moving = true

	if preview_mode or hud == null or story == null:
		return

	# Keyboard WASD / Arrow movement support alongside touch
	var kb_dir: Vector2 = Vector2.ZERO
	if not hud.is_modal_open() and not minigames.is_open() and not story.busy:
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			kb_dir.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			kb_dir.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			kb_dir.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			kb_dir.y += 1.0

	var move_speed: float = 3.85
	if kb_dir.length_squared() > 0.01:
		_walk_path = PackedVector3Array()
		_pending_action = Callable()
		camera_rig.reset_pan()
		kb_dir = kb_dir.normalized()
		var nxt: Vector3 = marina.global_position + Vector3(kb_dir.x, 0.0, kb_dir.y) * move_speed * delta
		if terrain.is_walkable(nxt):
			marina.global_position = nxt
		marina.target_yaw = atan2(kb_dir.x, kb_dir.y)
		marina.is_moving = true
		GameState.player_pos = marina.global_position
		_step_snd(delta)
	elif not _walk_path.is_empty():
		var wp: Vector3 = _walk_path[0]
		var diff: Vector3 = Vector3(wp.x - marina.global_position.x, 0.0, wp.z - marina.global_position.z)
		var dist: float = diff.length()
		if dist < 0.16:
			_walk_path.remove_at(0)
			if _walk_path.is_empty():
				marina.is_moving = false
				GameState.player_pos = marina.global_position
				if _pending_action.is_valid():
					var act: Callable = _pending_action
					_pending_action = Callable()
					act.call()
		else:
			var step_v: Vector3 = diff.normalized() * minf(dist, move_speed * delta)
			marina.global_position += step_v
			marina.target_yaw = atan2(diff.x, diff.z)
			marina.is_moving = true
			GameState.player_pos = marina.global_position
			_step_snd(delta)
	else:
		marina.is_moving = false


func _step_snd(delta: float) -> void:
	_step_snd_timer -= delta
	if _step_snd_timer <= 0.0:
		_step_snd_timer = 0.28
		SynthAudio.play_sfx("step")
