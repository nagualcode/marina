class_name WorldScene
extends Node3D
## Unified multi-location Chapter 1 3D diorama scene (vila, bosque, praia, tunel, colina) with Region Map, per-biome lighting, gusts & transitions.

var terrain: DioramaTerrain
var props: Ch1Props
var props2: Ch2Props
var props3: Ch3Props
var camera_rig: DioramaCamera
var sun_light: DirectionalLight3D
var fill_light: DirectionalLight3D
var world_env: WorldEnvironment
var lantern_light: OmniLight3D
var hud: GameHUD
var minigames: MinigameOverlay
var region_map: RegionMap
var lens: MiniatureLens
var fx: FxManager
var story: Ch1Story
var story2: Ch2Story
var story3: Ch3Story

var marina: VinylCharacter
var npcs: Dictionary = {}
var _entity_root: Node3D
var hens: Array[VinylCharacter] = []
var frogs: Array[VinylCharacter] = []
var luminhos: Array[VinylCharacter] = []
var bats: Array[VinylCharacter] = []
var goats: Array[VinylCharacter] = []
var crabs: Array[VinylCharacter] = []

var current_place: String = "vila"
var _place_data: Dictionary = {}
var _hotspots: Array[Dictionary] = []
var _exits: Array[Dictionary] = []
var _walk_path: PackedVector3Array = PackedVector3Array()
var _pending_action: Callable = Callable()
var _tap_ring: MeshInstance3D
var _tap_ring_timer: float = 0.0
var _exit_cooldown: float = 0.0
var _transitioning: bool = false

# Touch / Pointer gesture tracking
var _touches: Dictionary = {}
var _drag_active: bool = false
var _drag_dist: float = 0.0
var _last_pinch_dist: float = 0.0
var _mouse_down: bool = false
var _step_snd_timer: float = 0.0
var _fx_timer: float = 0.0
var _time: float = 0.0
var _gust_t: float = 0.0
var _held_by_gust: bool = false
var _held_path: PackedVector3Array = PackedVector3Array()
var _held_action: Callable = Callable()

var preview_mode: bool = false


func _ready() -> void:
	_setup_lighting_nodes()
	terrain = DioramaTerrain.new()
	terrain.name = "Terrain"
	add_child(terrain)

	props = Ch1Props.new()
	props.name = "Props"
	add_child(props)

	props2 = Ch2Props.new()
	props2.name = "Props2"
	add_child(props2)

	props3 = Ch3Props.new()
	props3.name = "Props3"
	add_child(props3)

	_entity_root = Node3D.new()
	_entity_root.name = "Entities"
	add_child(_entity_root)

	marina = VinylCharacter.new()
	marina.name = "Marina"
	marina.setup("marina", 1.0)
	if not preview_mode:
		marina.enable_occluded_silhouette()
	add_child(marina)

	lens = MiniatureLens.new()
	lens.name = "MiniatureLens"
	add_child(lens)

	fx = FxManager.new()
	fx.name = "FxManager"
	add_child(fx)

	lantern_light = OmniLight3D.new()
	lantern_light.name = "LanternGlow"
	lantern_light.light_color = Color("#ffe48c")
	lantern_light.light_energy = 2.4
	lantern_light.omni_range = 9.2
	lantern_light.position = Vector3(0.28, 1.05, 0.34)
	lantern_light.visible = false
	marina.add_child(lantern_light)

	camera_rig = DioramaCamera.new()
	camera_rig.name = "CameraRig"
	add_child(camera_rig)
	camera_rig.follow_target = marina

	_setup_tap_ring()
	I18n.language_changed.connect(_on_language_changed)
	if not preview_mode:
		_setup_ui_and_story()
		PaceManager.quality_changed.connect(_on_quality_changed)
		_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())
		call_deferred("_begin_play")
	else:
		PaceManager.quality_changed.connect(_on_quality_changed)
		_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())
		_build_place_contents("vila", "start")
		marina.position = Vector3(13.8, 0.0, 12.6)
		camera_rig.target_pos = Vector3(14.0, 0.55, 10.8)
		camera_rig.set_zoom_distance(23.5, true)


func _setup_lighting_nodes() -> void:
	world_env = WorldEnvironment.new()
	var env: Environment = Environment.new()
	var sky: Sky = Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "KeyLight"
	sun_light.rotation_degrees = Vector3(-48.0, 32.0, 0.0)
	sun_light.shadow_enabled = true
	sun_light.shadow_blur = 1.6
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun_light.directional_shadow_max_distance = 52.0
	add_child(sun_light)

	fill_light = DirectionalLight3D.new()
	fill_light.name = "FillLight"
	fill_light.rotation_degrees = Vector3(-28.0, -142.0, 0.0)
	fill_light.shadow_enabled = false
	add_child(fill_light)


func _apply_biome_lighting(place_key: String) -> void:
	var env: Environment = world_env.environment
	var sky_mat: ProceduralSkyMaterial = env.sky.sky_material as ProceduralSkyMaterial
	var dusk: bool = place_key == "vila" and GameState.has_flag("final")
	var shadows_ok: bool = bool(PaceManager.get_tier_settings().get("shadows", true))
	if lens != null:
		lens.set_biome_mood(place_key, dusk)
	if terrain != null:
		terrain.apply_quality_tier(PaceManager.get_scatter_ratio(), PaceManager.is_low_power())

	if place_key == "tunel":
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("#1d142c")
		env.ambient_light_color = Color("#6e5b92")
		env.ambient_light_energy = 0.44
		env.tonemap_exposure = 0.94
		env.fog_light_color = Color("#241936")
		env.fog_density = 0.010
		sun_light.light_color = Color("#9b86c2")
		sun_light.light_energy = 0.24
		sun_light.shadow_enabled = false
		fill_light.light_color = Color("#58729e")
		fill_light.light_energy = 0.14
		lantern_light.visible = true
		lantern_light.light_energy = 1.85
		lantern_light.omni_range = 9.5
	elif dusk:
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#202456")
		sky_mat.sky_horizon_color = Color("#df7c56")
		sky_mat.ground_bottom_color = Color("#2b294e")
		sky_mat.ground_horizon_color = Color("#9e5d56")
		env.ambient_light_color = Color("#6e6eae")
		env.ambient_light_energy = 0.32
		env.tonemap_exposure = 0.86
		env.fog_light_color = Color("#725a7c")
		env.fog_density = 0.0055
		sun_light.light_color = Color("#ffa462")
		sun_light.light_energy = 0.46
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#6074c4")
		fill_light.light_energy = 0.18
		lantern_light.visible = true
		lantern_light.light_energy = 0.72
		lantern_light.omni_range = 5.8
	elif place_key == "bosque":
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#4a98b6")
		sky_mat.sky_horizon_color = Color("#b8dfd2")
		sky_mat.ground_bottom_color = Color("#3e6e58")
		sky_mat.ground_horizon_color = Color("#9ac4b2")
		env.ambient_light_color = Color("#9ed2b6")
		env.ambient_light_energy = 0.25
		env.tonemap_exposure = 0.82
		env.fog_light_color = Color("#aed8c4")
		env.fog_density = 0.0065
		sun_light.light_color = Color("#f2e4b4")
		sun_light.light_energy = 0.60
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#7ac09e")
		fill_light.light_energy = 0.14
		lantern_light.visible = false
	elif place_key == "praia":
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#3496da")
		sky_mat.sky_horizon_color = Color("#bce8f6")
		sky_mat.ground_bottom_color = Color("#3ca8c8")
		sky_mat.ground_horizon_color = Color("#a8dcf0")
		env.ambient_light_color = Color("#9ccbe8")
		env.ambient_light_energy = 0.20
		env.tonemap_exposure = 0.76
		env.fog_light_color = Color("#b2e0f2")
		env.fog_density = 0.0045
		sun_light.light_color = Color("#ffe6ba")
		sun_light.light_energy = 0.54
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#78bee8")
		fill_light.light_energy = 0.13
		lantern_light.visible = false
	elif place_key == "colina":
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#46a2e6")
		sky_mat.sky_horizon_color = Color("#d0eaf8")
		sky_mat.ground_bottom_color = Color("#b0d8f4")
		sky_mat.ground_horizon_color = Color("#d2eaf8")
		env.ambient_light_color = Color("#b6daf4")
		env.ambient_light_energy = 0.22
		env.tonemap_exposure = 0.80
		env.fog_light_color = Color("#c6e4f8")
		env.fog_density = 0.0038
		sun_light.light_color = Color("#ffecd0")
		sun_light.light_energy = 0.58
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#a2d0f2")
		fill_light.light_energy = 0.14
		lantern_light.visible = false
	elif place_key in ["cratera", "feira", "jardim", "deserto", "piramide"]:
		var space_bg: Dictionary = {
			"cratera": [Color("#18103a"), Color("#3e2068"), Color("#a888e0"), Color("#ff9ae0")],
			"feira": [Color("#1d1038"), Color("#4c1e66"), Color("#c090d8"), Color("#7ff6ff")],
			"jardim": [Color("#12183a"), Color("#2a346e"), Color("#90b0f0"), Color("#ff9fd9")],
			"deserto": [Color("#281238"), Color("#6e2a5c"), Color("#e8a4c4"), Color("#ffd27a")],
			"piramide": [Color("#100826"), Color("#3a125c"), Color("#b888f0"), Color("#ff7ff0")],
		}
		var sc: Array = space_bg[place_key] as Array
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = sc[0]
		sky_mat.sky_horizon_color = sc[1]
		sky_mat.ground_bottom_color = sc[0]
		sky_mat.ground_horizon_color = sc[1]
		env.ambient_light_color = sc[2]
		env.ambient_light_energy = 0.42
		env.tonemap_exposure = 0.92
		env.fog_light_color = sc[1]
		env.fog_density = 0.0042
		sun_light.light_color = Color("#ffe8f8")
		sun_light.light_energy = 0.56
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = sc[3]
		fill_light.light_energy = 0.24
		lantern_light.visible = false
	elif place_key == "sotao":
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("#24171c")
		env.ambient_light_color = Color("#c8986c")
		env.ambient_light_energy = 0.45
		env.tonemap_exposure = 0.90
		env.fog_light_color = Color("#342228")
		env.fog_density = 0.008
		sun_light.light_color = Color("#ffd49c")
		sun_light.light_energy = 0.48
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#947888")
		fill_light.light_energy = 0.16
		lantern_light.visible = false
	elif place_key == "montmartre":
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#18244e")
		sky_mat.sky_horizon_color = Color("#4a5c94")
		sky_mat.ground_bottom_color = Color("#1e2644")
		sky_mat.ground_horizon_color = Color("#3e4c78")
		env.ambient_light_color = Color("#7e96d4")
		env.ambient_light_energy = 0.36
		env.tonemap_exposure = 0.88
		env.fog_light_color = Color("#384878")
		env.fog_density = 0.0055
		sun_light.light_color = Color("#ffd488")
		sun_light.light_energy = 0.44
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#6a84cc")
		fill_light.light_energy = 0.20
		lantern_light.visible = false
	elif place_key == "torres":
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#c47c64")
		sky_mat.sky_horizon_color = Color("#f6c89a")
		sky_mat.ground_bottom_color = Color("#b89e82")
		sky_mat.ground_horizon_color = Color("#e8c8a2")
		env.ambient_light_color = Color("#e8c09c")
		env.ambient_light_energy = 0.30
		env.tonemap_exposure = 0.84
		env.fog_light_color = Color("#ecc096")
		env.fog_density = 0.0045
		sun_light.light_color = Color("#ffcf8a")
		sun_light.light_energy = 0.62
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#c89888")
		fill_light.light_energy = 0.16
		lantern_light.visible = false
	elif place_key in ["dauphine", "cais", "notredame", "marte", "bagatelle"]:
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#6296c4")
		sky_mat.sky_horizon_color = Color("#ebd8be")
		sky_mat.ground_bottom_color = Color("#c8b69c")
		sky_mat.ground_horizon_color = Color("#e2ceb4")
		env.ambient_light_color = Color("#d8c8b4")
		env.ambient_light_energy = 0.26
		env.tonemap_exposure = 0.82
		env.fog_light_color = Color("#e4d4be")
		env.fog_density = 0.0045
		sun_light.light_color = Color("#ffe2b4")
		sun_light.light_energy = 0.60
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#a8c0d8")
		fill_light.light_energy = 0.14
		lantern_light.visible = false
	else: # vila day
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_top_color = Color("#44a0de")
		sky_mat.sky_horizon_color = Color("#c2e6f6")
		sky_mat.ground_bottom_color = Color("#64b2d4")
		sky_mat.ground_horizon_color = Color("#b0dcf0")
		env.ambient_light_color = Color("#b4d4ec")
		env.ambient_light_energy = 0.22
		env.tonemap_exposure = 0.80
		env.fog_light_color = Color("#b4dff4")
		env.fog_density = 0.0055
		sun_light.light_color = Color("#ffe6ba")
		sun_light.light_energy = 0.62
		sun_light.shadow_enabled = shadows_ok
		fill_light.light_color = Color("#94c4ec")
		fill_light.light_energy = 0.14
		lantern_light.visible = false


func _is_story_busy() -> bool:
	if story != null and story.busy:
		return true
	if story2 != null and story2.busy:
		return true
	if story3 != null and story3.busy:
		return true
	return false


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

	region_map = RegionMap.new()
	region_map.name = "RegionMap"
	add_child(region_map)

	story = Ch1Story.new()
	story.name = "Ch1Story"
	story.hud = hud
	story.minigames = minigames
	story.marina = marina
	story.props = props
	story.terrain = terrain
	story.camera = camera_rig
	story.lantern_light = lantern_light
	story.travel_cb = Callable(self, "load_place")
	add_child(story)

	story2 = Ch2Story.new()
	story2.name = "Ch2Story"
	story2.hud = hud
	story2.minigames = minigames
	story2.marina = marina
	story2.props = props2
	story2.terrain = terrain
	story2.camera = camera_rig
	story2.travel_cb = Callable(self, "load_place")
	add_child(story2)

	story3 = Ch3Story.new()
	story3.name = "Ch3Story"
	story3.hud = hud
	story3.minigames = minigames
	story3.marina = marina
	story3.props = props3
	story3.terrain = terrain
	story3.camera = camera_rig
	story3.travel_cb = Callable(self, "load_place")
	add_child(story3)

	hud.item_tapped.connect(func(item_id: String) -> void:
		if GameState.chapter == 1:
			story.on_item_tapped(item_id)
		else:
			var info: Dictionary = GameState.get_item_info(item_id)
			hud.show_toast(I18n.t(str(info.get("name", item_id))))
	)
	hud.map_requested.connect(func() -> void:
		if not _is_story_busy() and not minigames.is_open() and not _transitioning:
			if current_place == "sotao":
				hud.show_toast(I18n.t("Abra o baú para começar a viagem a Paris!"))
				return
			region_map.open(current_place)
	)
	region_map.travel_requested.connect(func(pk: String) -> void:
		if not _is_story_busy() and not _transitioning:
			load_place(pk, "mapa")
	)
	hud.restart_requested.connect(func() -> void:
		GameState.reset_chapter(GameState.chapter)
		get_tree().reload_current_scene()
	)
	hud.title_requested.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)


func _exit_tree() -> void:
	GameState.is_playing = false
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)
	if I18n.language_changed.is_connected(_on_language_changed):
		I18n.language_changed.disconnect(_on_language_changed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_reset_pointer_state()


func _begin_play() -> void:
	GameState.is_playing = not preview_mode
	PaceManager.rest(1.0)
	var default_place: String = "vila" if GameState.chapter == 1 else ("cratera" if GameState.chapter == 2 else "sotao")
	var start_place: String = GameState.place if Ch1Places.has_place(GameState.place) else default_place
	var start_entry: String = GameState.entry_key
	var use_saved_pos: bool = GameState.has_flag("intro_seen") or GameState.has_flag("vovo1") or GameState.has_flag("intro2") or GameState.has_flag("intro3")
	var override_pos: Variant = GameState.player_pos if use_saved_pos else null
	_build_place_contents(start_place, start_entry, override_pos)
	if use_saved_pos and not terrain.is_walkable(marina.position):
		marina.position = terrain.nearest_walkable(marina.position)
		camera_rig.target_pos = marina.position
	SynthAudio.play_song(GameState.get_music_for_place(start_place))
	if GameState.chapter == 2:
		if not GameState.has_flag("intro2") and start_place == "cratera":
			story2.play_opening()
		else:
			story2.on_arrive(start_place)
	elif GameState.chapter == 3:
		if not GameState.has_flag("intro3") and start_place == "sotao":
			story3.play_opening()
		else:
			story3.on_arrive(start_place)
	else:
		if not GameState.has_flag("intro_seen") and not GameState.has_flag("vovo1") and start_place == "vila":
			story.run_opening_if_needed()
		else:
			story.on_arrive(start_place, false)


func load_place(place_key: String, entry_key: String = "mapa") -> void:
	if _transitioning:
		return
	_transitioning = true
	_walk_path = PackedVector3Array()
	_pending_action = Callable()
	_held_by_gust = false
	_held_path = PackedVector3Array()
	_held_action = Callable()
	_reset_pointer_state()
	var first_visit: bool = not bool(GameState.seen_places.get(place_key, false))
	var fade_col: Color = Color("#160f22") if place_key in ["tunel", "cratera", "feira", "jardim", "deserto", "piramide"] else (Color("#2a1c22") if place_key in ["sotao", "montmartre"] else Color("#fff4dc"))
	if hud != null:
		await hud.fade_to_color(fade_col, 0.25)
	if not is_inside_tree():
		return
	_build_place_contents(place_key, entry_key)
	GameState.entry_key = entry_key
	GameState.player_pos = marina.position
	GameState.mark_place_seen(place_key)
	GameState.flush_save()
	SynthAudio.play_song(GameState.get_music_for_place(place_key))
	if hud != null:
		await hud.fade_from_color(0.32)
	if not is_inside_tree():
		return
	_exit_cooldown = 1.0
	_transitioning = false
	if not preview_mode:
		if GameState.chapter == 2 and story2 != null:
			await story2.on_arrive(place_key)
		elif GameState.chapter == 3 and story3 != null:
			await story3.on_arrive(place_key)
		elif story != null:
			await story.on_arrive(place_key, first_visit)


func _build_place_contents(place_key: String, entry_key: String, override_pos: Variant = null) -> void:
	current_place = place_key
	_place_data = Ch1Places.get_place(place_key)
	var raw_exits: Array = _place_data.get("exits", []) as Array
	_exits = []
	for ex_v in raw_exits:
		_exits.append(ex_v as Dictionary)

	var entries: Dictionary = _place_data.get("entries", {}) as Dictionary
	var spawn: Vector3 = entries.get(entry_key, entries.values()[0] if not entries.is_empty() else Vector3(12, 0, 10)) as Vector3
	if override_pos is Vector3:
		spawn = override_pos as Vector3
	if GameState.has_flag("final_pico") and not GameState.has_flag("final"):
		GameState.flags.erase("final_pico")
		GameState.take_item("penaazul", 1)
	if place_key == "bosque":
		GameState.flags["tart_ilha"] = Vector2(spawn.x - 18.3, spawn.z - 12.2).length() < 2.6
	elif place_key == "tunel":
		GameState.flags["trol_fim"] = (spawn.x > 15.5 and spawn.z > 8.0)

	_apply_biome_lighting(place_key)
	terrain.build_place(place_key, GameState.flags)

	var is_ch2: bool = place_key in ["cratera", "feira", "jardim", "deserto", "piramide"]
	var is_ch3: bool = place_key in ["sotao", "dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle"]
	props.visible = not is_ch2 and not is_ch3
	props2.visible = is_ch2
	props3.visible = is_ch3
	if is_ch2:
		props2.build_place(place_key, terrain, GameState.flags)
	elif is_ch3:
		props3.build_place(place_key, terrain, GameState.flags)
	else:
		props.build_place(place_key, terrain, GameState.flags)
	terrain.rebuild_nav()

	for ch in _entity_root.get_children():
		ch.queue_free()
	npcs.clear()
	hens.clear()
	frogs.clear()
	luminhos.clear()
	bats.clear()
	goats.clear()
	crabs.clear()
	_hotspots.clear()

	marina.position = spawn
	marina.scale = Vector3.ONE
	marina.mode = "idle"
	marina.is_moving = false
	marina.rotation = Vector3.ZERO
	marina.target_yaw = 0.4

	_spawn_entities_for_place(place_key)
	_build_hotspots_for_place(place_key)

	if story != null:
		story.setup_scene_refs(place_key, npcs, hens, frogs, luminhos, bats, goats)
	if story2 != null:
		story2.setup_scene_refs(place_key, npcs)
	if story3 != null:
		story3.setup_scene_refs(place_key, npcs)

	var map_w: float = float(_place_data.get("W", 26))
	var map_h: float = float(_place_data.get("H", 20))
	camera_rig.bounds_min = Vector2(2.0, 2.0)
	camera_rig.bounds_max = Vector2(maxf(4.0, map_w - 2.0), maxf(4.0, map_h - 2.0))
	camera_rig.follow_target = marina
	camera_rig.reset_pan()
	camera_rig.target_pos = marina.position
	camera_rig.set_zoom_distance(14.5 if place_key == "sotao" else (21.0 if place_key in ["colina", "marte", "bagatelle"] else 19.0), true)


func _spawn_char(id_key: String, look_id: String, pos: Vector3, mode_str: String = "idle", yaw: float = 0.0, indicator: bool = false, col_override: String = "") -> VinylCharacter:
	var ch: VinylCharacter = VinylCharacter.new()
	ch.name = id_key.capitalize()
	ch.setup(look_id, float(id_key.hash() % 100) * 0.13, col_override)
	ch.position = pos
	ch.mode = mode_str
	ch.target_yaw = yaw
	ch.rotation.y = yaw
	ch.set_indicator_visible(indicator)
	_entity_root.add_child(ch)
	return ch


func _spawn_entities_for_place(place_key: String) -> void:
	var fest: bool = GameState.has_flag("final")
	match place_key:
		"vila":
			if fest:
				npcs["vovo"] = _spawn_char("vovo", "vovo", Vector3(13.2, 0.0, 12.1), "idle", 0.5, true)
				npcs["tito"] = _spawn_char("tito", "tito", Vector3(16.4, 0.0, 8.8), "wave", -0.8, true)
				npcs["lia"] = _spawn_char("lia", "lia", Vector3(17.1, 0.0, 9.5), "wave", -1.1, true)
				npcs["broa"] = _spawn_char("broa", "broa", Vector3(12.2, 0.0, 9.4), "idle", 0.9, true)
				npcs["prego"] = _spawn_char("prego", "prego", Vector3(15.6, 0.0, 11.8), "idle", -0.5, true)
				npcs["cepilho"] = _spawn_char("cepilho", "cepilho", Vector3(13.0, 0.0, 10.8), "idle", 0.8, true)
				npcs["flor"] = _spawn_char("flor", "flor", Vector3(16.2, 0.0, 12.6), "idle", -1.2, true)
				npcs["mochibu"] = _spawn_char("mochibu", "mochibu", Vector3(14.9, 0.0, 12.9), "idle", -0.3, true)
				npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(14.1, 0.0, 12.5), "idle", 0.3, false)
				npcs["sopro"] = _spawn_char("sopro", "sopro", Vector3(14.6, 1.5, 12.4), "idle", 0.0, false)
			else:
				npcs["vovo"] = _spawn_char("vovo", "vovo", Vector3(6.95, 0.0, 6.05), "sit", 1.35, true)
				npcs["tito"] = _spawn_char("tito", "tito", Vector3(20.3, 0.0, 7.5), "kite", -0.6, true)
				npcs["lia"] = _spawn_char("lia", "lia", Vector3(21.3, 0.0, 8.2), "idle", -1.1, true)
				npcs["broa"] = _spawn_char("broa", "broa", Vector3(11.7, 0.0, 8.5), "work", 0.4, true)
				npcs["prego"] = _spawn_char("prego", "prego", Vector3(18.6, 0.0, 8.5), "idle", -0.8, true)
				npcs["cepilho"] = _spawn_char("cepilho", "cepilho", Vector3(12.6, 0.0, 15.1), "work", 0.5, true)
				npcs["flor"] = _spawn_char("flor", "flor", Vector3(22.9, 0.0, 14.0), "idle", -1.2, true)
				npcs["mochibu"] = _spawn_char("mochibu", "mochibu", Vector3(12.1, 0.0, 12.7), "idle", 0.7, true)
			npcs["biscoito"] = _spawn_char("biscoito", "dog", Vector3(5.4, 0.0, 6.8), "idle", 1.0, false)
			var hen_spots: Array[Vector3] = [Vector3(5.8, 0, 10.6), Vector3(7.4, 0, 10.8), Vector3(6.6, 0, 11.4)]
			for i in hen_spots.size():
				var h: VinylCharacter = _spawn_char("hen%d" % i, "hen", hen_spots[i], "idle", float(i) * 1.4, false)
				hens.append(h)
				npcs["hen%d" % i] = h
		"bosque":
			npcs["raposo"] = _spawn_char("raposo", "fox", Vector3(11.0, 0.0, 7.0), "idle", -0.9, true)
			var t_on_island: bool = GameState.has_flag("tart_ilha")
			var t_pos: Vector3 = Vector3(15.3, -0.1, 13.4) if t_on_island else Vector3(11.1, 0.0, 13.3)
			var t_mode: String = "swim" if t_on_island else ("idle" if GameState.has_flag("tartaruga_acordada") else "sleep")
			npcs["tartaruga"] = _spawn_char("tartaruga", "tortoise", t_pos, t_mode, 1.5, true)
			for i in 6:
				var a: float = TAU * float(i) / 6.0
				var lp: Vector3 = Vector3(18.6 + cos(a) * 1.6, 1.4 + sin(a * 2.0) * 0.25, 11.9 + sin(a) * 1.35)
				luminhos.append(_spawn_char("lum%d" % i, "luminho", lp, "idle", 0.0, false))
			var frog_cols: Array[String] = ["#4fae74", "#7cc84a", "#b6d23e", "#f0b43a"]
			for i in 4:
				var fp: Vector3 = Vector3(13.6 + float(i) * 0.56, 0.0, 16.6 + sin(float(i)) * 0.3)
				var fr: VinylCharacter = _spawn_char("frog%d" % i, "frog", fp, "idle", -0.5, false, frog_cols[i])
				frogs.append(fr)
				npcs["frog%d" % i] = fr
		"praia":
			npcs["anzol"] = _spawn_char("anzol", "anzol", Vector3(17.5, 0.0, 17.9), "idle", 0.0, true)
			npcs["mare"] = _spawn_char("mare", "mare", Vector3(20.9, 0.0, 6.5), "idle", -0.9, true)
			for cp in [Vector3(9.4, 0, 13.6), Vector3(14.6, 0, 14.4), Vector3(6.0, 0, 11.6)]:
				crabs.append(_spawn_char("crab_%d" % crabs.size(), "crab", cp, "idle", 0.0, false))
		"tunel":
			for i in 5:
				var bp: Vector3 = Vector3(16.6 + float(i) * 0.22, 1.9 + sin(float(i)) * 0.3, 2.0 - float(i % 2) * 0.5)
				bats.append(_spawn_char("bat%d" % i, "bat", bp, "idle", -0.4, false))
		"colina":
			npcs["zeca"] = _spawn_char("zeca", "zeca", Vector3(9.6, 0.0, 9.3), "idle", 0.4, true)
			var g_spots: Array[Vector3] = [Vector3(8.4, 0, 11.2), Vector3(10.6, 0, 12.6), Vector3(11.6, 0, 10.2), Vector3(9.2, 0, 13.4)]
			for i in g_spots.size():
				var gt: VinylCharacter = _spawn_char("goat%d" % i, "goat", g_spots[i], "idle", float(i) * 1.1, false)
				goats.append(gt)
				npcs["goat%d" % i] = gt
			if not GameState.has_flag("final_pico"):
				npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(22.6, 3.32, 6.4), "scared", -1.2, false)
				npcs["sopro"] = _spawn_char("sopro", "sopro", Vector3(21.6, 3.2, 7.4), "idle", 0.0, false)
		# --- CHAPTER 2: O SONHO DAS ESTRELAS ---
		"cratera":
			npcs["bolinha"] = _spawn_char("bolinha", "bolinha", Vector3(13.8, 0.0, 9.6), "idle", -0.6, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(10.6, 0.0, 11.4), "idle", 0.5, false)
		"feira":
			npcs["parafuso"] = _spawn_char("parafuso", "parafuso", Vector3(5.6, 0.0, 5.4), "work", 0.5, true)
			npcs["quitute"] = _spawn_char("quitute", "quitute", Vector3(10.8, 0.0, 5.4), "idle", 0.2, true)
			npcs["tumtum"] = _spawn_char("tumtum", "tumtum", Vector3(16.6, 0.48, 3.6), "idle", 0.1, true)
			npcs["grave"] = _spawn_char("grave", "grave", Vector3(18.6, 0.48, 3.6), "idle", -0.1, true)
			npcs["vodisco"] = _spawn_char("vodisco", "vodisco", Vector3(13.8, 0.0, 12.2), "dance", 0.3, true)
			npcs["tuti"] = _spawn_char("tuti", "tuti", Vector3(9.4, 0.0, 15.8), "idle", 0.8, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(12.2, 0.0, 10.6), "idle", 0.4, false)
		"jardim":
			npcs["calmo"] = _spawn_char("calmo", "calmo", Vector3(8.2, 0.0, 8.2), "sit", 0.5, true)
			npcs["bebe"] = _spawn_char("bebe", "bebe", Vector3(12.8, 0.0, 12.6), "idle", -0.4, true)
			npcs["pernalta"] = _spawn_char("pernalta", "pernalta", Vector3(23.2, 0.0, 17.8), "idle", -0.9, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(10.2, 0.0, 12.8), "idle", 0.4, false)
		"deserto":
			npcs["duna"] = _spawn_char("duna", "duna", Vector3(6.8, 0.0, 6.8), "idle", 0.6, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(5.6, 0.0, 10.2), "idle", 0.4, false)
		"piramide":
			npcs["lux"] = _spawn_char("lux", "lux", Vector3(10.8, 0.0, 8.6), "dance" if GameState.has_flag("festa") else "idle", 0.2, true)
			npcs["volt"] = _spawn_char("volt", "volt", Vector3(13.2, 0.0, 8.6), "dance" if GameState.has_flag("festa") else "idle", -0.2, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(7.6, 0.0, 13.4), "idle", 0.4, false)
		# --- CHAPTER 3: O COLAR DO TEMPO (PARIS 1906) ---
		"sotao":
			npcs["celeste"] = _spawn_char("celeste", "celeste", Vector3(8.6, 0.0, 6.2), "idle", -0.7, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(5.4, 0.0, 6.6), "idle", 0.4, false)
		"dauphine":
			npcs["gaspard"] = _spawn_char("gaspard", "gaspard", Vector3(14.8, 0.0, 6.4), "wave", -0.4, true)
			npcs["margot"] = _spawn_char("margot", "margot", Vector3(8.4, 0.0, 4.4), "idle", 0.2, true)
			npcs["anatole"] = _spawn_char("anatole", "anatole", Vector3(8.0, 0.0, 11.4), "idle", 0.6, true)
			npcs["aristides"] = _spawn_char("aristides", "aristides", Vector3(9.6, 0.0, 11.8), "idle", -0.6, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(11.4, 0.0, 8.8), "idle", 0.3, false)
		"cais":
			npcs["maurice"] = _spawn_char("maurice", "maurice", Vector3(10.2, 0.0, 3.6), "work", 0.1, true)
			npcs["odette"] = _spawn_char("odette", "odette", Vector3(10.6, 0.0, 6.6), "idle", -0.2, true)
			npcs["loire"] = _spawn_char("loire", "loire", Vector3(5.2, 0.0, 6.8), "idle", 0.3, true)
			npcs["jeanne"] = _spawn_char("jeanne", "jeanne", Vector3(16.2, 0.0, 6.8), "wave", -0.4, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(8.2, 0.0, 5.2), "idle", 0.4, false)
		"notredame":
			npcs["anselmo"] = _spawn_char("anselmo", "anselmo", Vector3(10.4, 0.0, 9.2), "idle", 0.1, true)
			npcs["violeta"] = _spawn_char("violeta", "violeta", Vector3(6.8, 0.0, 15.2), "idle", 0.5, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(8.6, 0.0, 12.4), "idle", 0.4, false)
		"torres":
			npcs["filomena"] = _spawn_char("filomena", "filomena", Vector3(14.8, 0.0, 7.4), "idle", -0.8, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(6.2, 0.0, 6.8), "idle", 0.4, false)
		"marte":
			npcs["felix"] = _spawn_char("felix", "felix", Vector3(9.4, 0.0, 14.6), "idle", 0.5, true)
			npcs["hipolito"] = _spawn_char("hipolito", "hipolito", Vector3(22.4, 0.0, 13.8), "wave", -0.6, true)
			npcs["jeanne"] = _spawn_char("jeanne", "jeanne", Vector3(3.0, 0.0, 14.6), "idle", 0.8, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(11.4, 0.0, 16.0), "idle", 0.3, false)
		"montmartre":
			npcs["berta"] = _spawn_char("berta", "berta", Vector3(8.6, 0.0, 7.2), "work", -0.5, true)
			npcs["claude"] = _spawn_char("claude", "claude", Vector3(5.8, 0.0, 16.0), "idle", 0.4, true)
			npcs["mimi"] = _spawn_char("mimi", "mimi", Vector3(6.2, 0.0, 12.2), "dance", 0.6, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(12.2, 0.0, 15.6), "idle", 0.4, false)
		"bagatelle":
			npcs["santos"] = _spawn_char("santos", "santos", Vector3(12.8, 0.0, 14.2), "idle", 0.4, true)
			npcs["chapin"] = _spawn_char("chapin", "chapin", Vector3(9.4, 0.0, 9.8), "work", 0.5, true)
			npcs["cuigno"] = _spawn_char("cuigno", "cuigno", Vector3(18.6, 0.0, 11.4), "idle", -0.6, true)
			npcs["mingau"] = _spawn_char("mingau", "mingau", Vector3(10.8, 0.0, 13.2), "idle", 0.3, false)


func _build_hotspots_for_place(place_key: String) -> void:
	match place_key:
		"vila":
			_hotspots = [
				{"id": "musicbox", "pos": Vector3(4.5, 0.8, 4.9), "rad": 1.45},
				{"id": "porta", "pos": Vector3(6.05, 0.5, 5.05), "rad": 1.15},
				{"id": "coop", "pos": Vector3(6.9, 0.4, 10.3), "rad": 1.45},
				{"id": "bridge", "pos": Vector3(14.25, 0.2, 16.2), "rad": 1.65},
				{"id": "orange_tree", "pos": Vector3(20.5, 0.5, 13.6), "rad": 1.65},
				{"id": "fonte", "pos": Vector3(14.6, 0.4, 10.2), "rad": 1.55},
				{"id": "poco", "pos": Vector3(25.6, 0.4, 14.6), "rad": 1.35},
				{"id": "moinho", "pos": Vector3(22.8, 1.0, 4.6), "rad": 1.9},
				{"id": "varal", "pos": Vector3(3.8, 0.6, 8.9), "rad": 1.3},
				{"id": "horta", "pos": Vector3(3.6, 0.2, 7.2), "rad": 1.15},
				{"id": "correio", "pos": Vector3(11.2, 0.6, 12.1), "rad": 1.15},
				{"id": "loja", "pos": Vector3(17.6, 0.6, 7.8), "rad": 1.3},
				{"id": "padaria", "pos": Vector3(11.1, 0.6, 7.6), "rad": 1.3},
				{"id": "orange", "pos": Vector3(17.7, 0.6, 13.1), "rad": 1.2},
			]
		"bosque":
			_hotspots = [
				{"id": "tronco", "pos": Vector3(6.7, 0.4, 15.6), "rad": 1.85},
				{"id": "carvalho", "pos": Vector3(4.6, 0.8, 6.2), "rad": 1.95},
				{"id": "altar", "pos": Vector3(2.4, 0.5, 13.1), "rad": 1.3},
				{"id": "ancia", "pos": Vector3(18.6, 0.9, 11.9), "rad": 2.4},
				{"id": "roda", "pos": Vector3(9.0, 0.2, 4.4), "rad": 1.55},
				{"id": "sapos", "pos": Vector3(14.4, 0.2, 16.8), "rad": 1.75},
			]
		"praia":
			_hotspots = [
				{"id": "castelo", "pos": Vector3(10.6, 0.3, 11.4), "rad": 1.4},
				{"id": "concha", "pos": Vector3(13.4, 0.2, 13.6), "rad": 1.15},
				{"id": "farol", "pos": Vector3(22.6, 1.0, 4.4), "rad": 2.0},
				{"id": "barcos", "pos": Vector3(19.2, 0.2, 15.6), "rad": 1.5},
				{"id": "redes", "pos": Vector3(14.4, 0.6, 10.6), "rad": 1.35},
				{"id": "mina", "pos": Vector3(3.6, 0.8, 9.2), "rad": 1.9},
			]
		"tunel":
			_hotspots = [
				{"id": "trolinho", "pos": props.trolinho_node.position if props.trolinho_node != null else Vector3(2.6, 0, 7.0), "rad": 1.65},
				{"id": "alavanca", "pos": Vector3(8.4, 0.5, 5.6), "rad": 1.4},
				{"id": "placa", "pos": Vector3(7.2, 0.6, 5.4), "rad": 1.2},
				{"id": "cristal", "pos": Vector3(3.4, 0.4, 4.6), "rad": 1.2},
				{"id": "cristal2", "pos": Vector3(6.6, 0.4, 9.6), "rad": 1.2},
				{"id": "cristal3", "pos": Vector3(11.2, 0.4, 6.2), "rad": 1.2},
				{"id": "entulho", "pos": Vector3(17.8, 0.5, 2.4), "rad": 1.6},
			]
		"colina":
			_hotspots = [
				{"id": "sinos", "pos": Vector3(21.2, 0.8, 8.6), "rad": 1.9},
				{"id": "cabana", "pos": Vector3(7.7, 0.8, 4.9), "rad": 1.5},
				{"id": "moinhoc", "pos": Vector3(15.4, 1.0, 13.8), "rad": 1.8},
			]
		# Chapter 2 hotspots
		"cratera":
			_hotspots = [
				{"id": "nave", "pos": Vector3(8.6, 0.8, 8.7), "rad": 2.2},
				{"id": "tele", "pos": Vector3(6.1, 0.4, 16.9), "rad": 1.5},
				{"id": "garrafa", "pos": Vector3(16.9, 0.2, 5.1), "rad": 1.4},
			]
		"feira":
			_hotspots = [
				{"id": "ponto", "pos": Vector3(24.4, 0.6, 14.6), "rad": 1.8},
			]
		"jardim":
			_hotspots = [
				{"id": "arvorebolha", "pos": Vector3(19.8, 0.8, 6.6), "rad": 2.0},
				{"id": "ponto2", "pos": Vector3(2.8, 0.6, 16.6), "rad": 1.6},
			]
		"deserto":
			_hotspots = [
				{"id": "rosto", "pos": Vector3(20.8, 1.0, 7.0), "rad": 2.2},
			]
		"piramide":
			_hotspots = [
				{"id": "portao", "pos": Vector3(4.4, 0.6, 13.0), "rad": 1.7},
				{"id": "pista", "pos": Vector3(12.0, 0.2, 12.0), "rad": 2.2},
				{"id": "tele", "pos": Vector3(19.8, 0.4, 18.2), "rad": 1.6},
			]
		# Chapter 3 hotspots
		"sotao":
			_hotspots = [
				{"id": "bau", "pos": Vector3(6.6, 0.5, 4.4), "rad": 1.7},
			]
		"cais":
			_hotspots = [
				{"id": "estatua", "pos": Vector3(3.4, 0.8, 9.2), "rad": 1.8},
				{"id": "barco", "pos": Vector3(16.4, 0.5, 9.2), "rad": 2.0},
			]
		"notredame":
			_hotspots = [
				{"id": "catedral", "pos": Vector3(10.4, 1.0, 7.4), "rad": 2.2},
			]
		"torres":
			_hotspots = [
				{"id": "sinos", "pos": Vector3(9.0, 1.0, 4.4), "rad": 2.4},
			]
		"marte":
			_hotspots = [
				{"id": "metro", "pos": Vector3(26.4, 0.8, 5.4), "rad": 1.9},
				{"id": "barco", "pos": Vector3(2.4, 0.5, 15.8), "rad": 1.8},
			]
		"montmartre":
			_hotspots = [
				{"id": "metro", "pos": Vector3(21.0, 0.8, 17.0), "rad": 1.9},
			]
		"bagatelle":
			_hotspots = [
				{"id": "aero", "pos": Vector3(15.0, 1.0, 16.4), "rad": 2.6},
			]


func _on_quality_changed(tier: int, cfg: Dictionary) -> void:
	if sun_light != null and current_place != "tunel":
		sun_light.shadow_enabled = bool(cfg.get("shadows", true))
		sun_light.shadow_blur = 1.6 if tier <= 2 else (0.8 if tier == 3 else 0.0)
	if fill_light != null:
		fill_light.visible = tier < 5
	if world_env != null and world_env.environment != null:
		world_env.environment.fog_enabled = tier < 5
	if terrain != null:
		terrain.apply_quality_tier(PaceManager.get_scatter_ratio(), PaceManager.is_low_power())


func _on_language_changed(_lang: String) -> void:
	if props != null:
		_refresh_sign_labels_recursive(props)


func _refresh_sign_labels_recursive(node: Node) -> void:
	if node is Label3D and node.has_meta("i18n_key"):
		(node as Label3D).text = I18n.t(str(node.get_meta("i18n_key")))
	for ch in node.get_children():
		_refresh_sign_labels_recursive(ch)


func _reset_pointer_state() -> void:
	_touches.clear()
	_mouse_down = false
	_drag_active = false
	_drag_dist = 0.0
	_last_pinch_dist = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if preview_mode or _transitioning or hud == null or hud.is_modal_open() or minigames.is_open() or region_map.is_open() or _is_story_busy():
		_reset_pointer_state()
		return

	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
			if _touches.size() == 1:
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


func _dispatch_npc(nid: String) -> void:
	if GameState.chapter == 2:
		story2.interact("npc", nid)
	elif GameState.chapter == 3:
		story3.interact("npc", nid)
	else:
		story.interact_npc(nid)


func _dispatch_hotspot(hid: String) -> void:
	if GameState.chapter == 2:
		story2.interact("prop", hid)
	elif GameState.chapter == 3:
		story3.interact("prop", hid)
	else:
		story.interact_hotspot(hid)


func _dispatch_exit(ex: Dictionary) -> void:
	if GameState.chapter == 1:
		story.interact_exit(ex)
	else:
		load_place(str(ex["to"]), str(ex.get("entry", "mapa")))


func _handle_tap(screen_pos: Vector2) -> void:
	var hit: Variant = camera_rig.project_ray_to_ground(screen_pos, 0.0)
	if not (hit is Vector3):
		return
	var wp: Vector3 = hit as Vector3

	if current_place == "tunel" and is_instance_valid(props.trolinho_node):
		for hs in _hotspots:
			if str(hs["id"]) == "trolinho":
				hs["pos"] = props.trolinho_node.position

	if Vector2(wp.x - marina.global_position.x, wp.z - marina.global_position.z).length() < 0.72:
		SynthAudio.play_sfx("pop")
		if GameState.chapter == 1:
			story.interact_marina()
		else:
			hud.show_toast(GameState.get_hint())
		return

	var cam: Camera3D = camera_rig.camera
	for nid_v in npcs.keys():
		var nid: String = str(nid_v)
		var npc: VinylCharacter = npcs[nid] as VinylCharacter
		if not is_instance_valid(npc):
			continue
		var ground_hit: bool = Vector2(wp.x - npc.global_position.x, wp.z - npc.global_position.z).length() < 0.98
		var screen_hit: bool = false
		if not ground_hit and cam != null and npc.global_position.y > 0.5:
			var np_center: Vector3 = npc.global_position + Vector3(0.0, 0.45, 0.0)
			if not cam.is_position_behind(np_center):
				screen_hit = cam.unproject_position(np_center).distance_to(screen_pos) < 52.0
		if ground_hit or screen_hit:
			_show_tap_ring(npc.global_position)
			SynthAudio.play_sfx("tap")
			_walk_to_and_do(npc.global_position, func() -> void: _dispatch_npc(nid), 1.65)
			return

	for ex in _exits:
		var ep: Vector3 = ex["pos"] as Vector3
		var er: float = float(ex.get("rad", 1.6))
		if Vector2(wp.x - ep.x, wp.z - ep.z).length() < er:
			_show_tap_ring(ep)
			SynthAudio.play_sfx("tap")
			_walk_to_and_do(ep, func() -> void: _dispatch_exit(ex), 1.75)
			return

	for hs in _hotspots:
		var hp: Vector3 = hs["pos"] as Vector3
		var hr: float = float(hs["rad"])
		if Vector2(wp.x - hp.x, wp.z - hp.z).length() < hr:
			var hid: String = str(hs["id"])
			if hid == "bridge" and GameState.has_flag("ponte_ok"):
				continue
			if hid == "ancia" and marina.position.x < 15.6:
				continue
			_show_tap_ring(hp)
			SynthAudio.play_sfx("tap")
			_walk_to_and_do(hp, func() -> void: _dispatch_hotspot(hid), 2.1)
			return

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
	if _exit_cooldown > 0.0:
		_exit_cooldown -= delta

	# Ambient chimney smoke in Vila & wind wisps on Colina
	if fx != null:
		_fx_timer -= delta
		if _fx_timer <= 0.0:
			_fx_timer = 0.72 if current_place == "vila" else 0.55
			if current_place == "vila":
				fx.spawn_smoke(Vector3(6.6, 3.05, 4.1))
				fx.spawn_smoke(Vector3(11.1, 3.05, 6.2))
			elif current_place == "colina":
				fx.spawn_wind_wisp(Vector3(12.0, 1.4 + fmod(_time * 0.7, 1.8), 6.2 + sin(_time) * 2.2))

	if _tap_ring_timer > 0.0:
		_tap_ring_timer -= delta
		var u: float = 1.0 - clampf(_tap_ring_timer / 0.55, 0.0, 1.0)
		var sc: float = lerpf(0.6, 1.45, u)
		_tap_ring.scale = Vector3(sc, 1.0, sc)
		if _tap_ring_timer <= 0.0:
			_tap_ring.visible = false

	# Ambient creatures
	for i in hens.size():
		var h: VinylCharacter = hens[i]
		var a: float = _time * 0.55 + float(i) * 2.1
		var hx: float = 6.5 + cos(a) * 0.9
		var hz: float = 11.0 + sin(a * 1.2) * 0.55
		h.target_yaw = atan2(hx - h.position.x, hz - h.position.z)
		h.position = Vector3(hx, 0.0, hz)
		h.is_moving = true
	for i in luminhos.size():
		var lm: VinylCharacter = luminhos[i]
		var a: float = _time * 0.8 + float(i) * 1.05
		lm.position = Vector3(18.6 + cos(a) * 1.65, 1.55 + sin(_time * 2.1 + float(i)) * 0.35, 11.9 + sin(a) * 1.35)
	for i in crabs.size():
		var cr: VinylCharacter = crabs[i]
		cr.position.x += sin(_time * 1.1 + float(i) * 2.0) * delta * 0.35
	for i in bats.size():
		if story != null and not story.is_bats_scattering():
			bats[i].position.y = 1.9 + sin(_time * 3.0 + float(i)) * 0.16

	# Colina rope bridge wind gusts!
	if current_place == "colina":
		_gust_t += delta
		var cyc: float = fmod(_gust_t, 5.4)
		var gu: float = 0.0 if GameState.has_flag("final_pico") else (sin((cyc - 3.6) / 1.8 * PI) if cyc > 3.6 else 0.0)
		props.bridge_sway_amp = 0.04 + gu * 0.24
		if not preview_mode and story != null and not story.busy:
			var on_bridge: bool = marina.position.x > 16.1 and marina.position.x < 19.9 and absf(marina.position.z - 7.3) < 0.72
			if on_bridge and gu > 0.45 and not _held_by_gust:
				_held_by_gust = true
				_held_path = _walk_path
				_held_action = _pending_action
				_walk_path = PackedVector3Array()
				_pending_action = Callable()
				marina.mode = "hold"
				SynthAudio.play_sfx("wind")
				if not GameState.has_flag("ponte_rajada"):
					GameState.set_flag("ponte_rajada", true)
					hud.show_toast("Segura firme!", 1.8)
			elif _held_by_gust and (gu < 0.25 or not on_bridge):
				_held_by_gust = false
				marina.mode = "idle"
				_walk_path = _held_path
				_pending_action = _held_action
				_held_path = PackedVector3Array()
				_held_action = Callable()
			if marina.position.x > 19.9 and not GameState.has_flag("pico"):
				_walk_path = PackedVector3Array()
				_pending_action = Callable()
				marina.is_moving = false
				story.trigger_arrive_pico()

	if preview_mode or hud == null or story == null or _transitioning or _held_by_gust:
		return

	if hud.is_modal_open() or minigames.is_open() or region_map.is_open() or _is_story_busy():
		marina.is_moving = false
		return

	# Keyboard WASD / Arrow movement alongside touch
	var kb_dir: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kb_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kb_dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		kb_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		kb_dir.y += 1.0

	var move_speed: float = 3.9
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
		_check_auto_exits()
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
			if not _pending_action.is_valid():
				_check_auto_exits()
	else:
		marina.is_moving = false


func _check_auto_exits() -> void:
	if _exit_cooldown > 0.0 or _is_story_busy():
		return
	for ex in _exits:
		var ep: Vector3 = ex["pos"] as Vector3
		var er: float = float(ex.get("rad", 1.5)) * 0.72
		if Vector2(marina.global_position.x - ep.x, marina.global_position.z - ep.z).length() < er:
			_dispatch_exit(ex)
			return


func _step_snd(delta: float) -> void:
	_step_snd_timer -= delta
	if _step_snd_timer <= 0.0:
		_step_snd_timer = 0.28
		SynthAudio.play_sfx("step")
		if fx != null:
			fx.spawn_dust(marina.global_position)
