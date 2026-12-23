class_name WorldScene
extends Node3D
## The adventure: one place at a time, alive. The stage lights it, the cast lives in it, Marina walks where the finger
## says, the camera and the lens look on, and the stories of the three chapters are told over it.

const WALK: float = 2.5
const RUN: float = 4.4

var stage: ArtStage
var terrain: DioramaTerrain
var props: PlaceProps
var cast: PlaceCast
var camera_rig: DioramaCamera
var world_env: WorldEnvironment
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

var current_place: String = "vila"
var preview_mode: bool = false

var _place_data: Dictionary = {}
var _spots: Array[Dictionary] = []
var _exits: Array[Dictionary] = []
var _walk_path: PackedVector3Array = PackedVector3Array()
var _pending: Dictionary = {}                ## what she is on her way to use
var _speed: float = 0.0
var _running: bool = false
var _exit_cooldown: float = 0.0
var _transitioning: bool = false
var _sky: ShaderMaterial

# fingers
var _touches: Dictionary = {}
var _gesture: String = ""                    ## tap, pan, follow, pinch
var _touch_t: float = 0.0
var _touch_from: Vector2 = Vector2.ZERO
var _touch_hot: bool = false
var _pinch: float = 0.0
var _pinch_at: Vector2 = Vector2.ZERO
var _finger_v: Vector2 = Vector2.ZERO
var _follow_t: float = 0.0

var _step_t: float = 0.0
var _step_left: bool = false
var _air_t: float = 0.0
var _time: float = 0.0
var _still_t: float = 0.0                    ## how long nothing was touched
var _hint_t: float = 0.0
var _gust_t: float = 0.0
var _held_by_gust: bool = false
var _voice: String = ""


func _ready() -> void:
	_setup_sky()
	stage = ArtStage.new()
	stage.name = "Stage"
	add_child(stage)
	terrain = DioramaTerrain.new()
	terrain.name = "Terrain"
	add_child(terrain)
	fx = FxManager.new()
	fx.name = "FxManager"
	fx.ground = terrain.get_ground_y
	add_child(fx)
	props = PlaceProps.new()
	props.name = "Props"
	props.stage = stage
	props.fx = fx
	add_child(props)

	marina = VinylCharacter.new()
	marina.name = "Marina"
	marina.setup(VinylCharacter.marina_look(), 1.0)
	marina.enable_occluded_silhouette()
	add_child(marina)
	cast = PlaceCast.new()
	cast.name = "Cast"
	cast.marina = marina
	cast.terrain = terrain
	cast.fx = fx
	add_child(cast)
	npcs = cast.npcs

	lens = MiniatureLens.new()
	lens.name = "MiniatureLens"
	add_child(lens)
	camera_rig = DioramaCamera.new()
	camera_rig.name = "CameraRig"
	camera_rig.stage = stage
	add_child(camera_rig)
	camera_rig.follow_target = marina

	PaceManager.quality_changed.connect(_on_quality_changed)
	_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())
	if preview_mode:
		_build_place_contents("vila", "start")
	else:
		_setup_ui_and_story()
		call_deferred("_begin_play")


func _exit_tree() -> void:
	GameState.is_playing = false
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)


# ---------- light, sky, quality ----------
func _setup_sky() -> void:
	world_env = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#8fd0f6")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_sky = ShaderMaterial.new()
	_sky.shader = preload("res://shaders/toy/sky.gdshader")
	var sky: Sky = Sky.new()
	sky.sky_material = _sky
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky = sky
	world_env.environment = env
	add_child(world_env)


func _light_up() -> void:
	var art: PlaceArt = stage.place
	if art == null:
		return
	lens.set_mood(stage.light)
	var env: Environment = world_env.environment
	if art.space or art.sky or art.flat:
		env.background_mode = Environment.BG_SKY
		_sky.set_shader_parameter("kind", 2 if art.space else 1)
		for k in 3:
			var c: Color = art.sky_colors[k]
			_sky.set_shader_parameter("c%d" % k, Vector3(c.r, c.g, c.b))
	else:
		env.background_mode = Environment.BG_COLOR
		if art.cave:
			env.background_color = Color("#08050c")
		else:
			var f: Array = stage.light["fogC"]
			env.background_color = Color(sqrt(f[0]), sqrt(f[1]), sqrt(f[2])) if art.city else Color("#6fc3e6")


func _on_quality_changed(_tier: int, cfg: Dictionary) -> void:
	if stage == null:
		return
	var sh: int = int(cfg.get("shadow_size", 1024))
	if not bool(cfg.get("shadows", true)) or sh <= 0:
		stage.set_quality(0, 0)
	elif sh >= 2048:
		stage.set_quality(1536, 768)
	elif sh >= 1024:
		stage.set_quality(1024, 512)
	else:
		stage.set_quality(1024, 0)


# ---------- the screens and the stories ----------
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
	story2 = Ch2Story.new()
	story2.name = "Ch2Story"
	story3 = Ch3Story.new()
	story3.name = "Ch3Story"
	for s: Node in [story, story2, story3]:
		s.set("hud", hud)
		s.set("minigames", minigames)
		s.set("marina", marina)
		s.set("props", props)
		s.set("terrain", terrain)
		s.set("camera", camera_rig)
		s.set("travel_cb", Callable(self, "load_place"))
		add_child(s)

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


func _is_story_busy() -> bool:
	return story != null and (story.busy or story2.busy or story3.busy)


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


# ---------- going from one place to another ----------
func load_place(place_key: String, entry_key: String = "mapa") -> void:
	if _transitioning:
		return
	_transitioning = true
	_stop_walking()
	_held_by_gust = false
	_reset_pointer_state()
	var first_visit: bool = not bool(GameState.seen_places.get(place_key, false))
	_walk_out(place_key)
	var fade_col: Color = Color("#160f22") if place_key in ["tunel", "cratera", "feira", "jardim", "deserto", "piramide"] else (Color("#2a1c22") if place_key in ["sotao", "montmartre"] else Color("#fff4dc"))
	if hud != null:
		await hud.fade_to_color(fade_col, 0.3)
	if not is_inside_tree():
		return
	_build_place_contents(place_key, entry_key)
	GameState.entry_key = entry_key
	GameState.player_pos = marina.position
	GameState.mark_place_seen(place_key)
	GameState.flush_save()
	SynthAudio.play_song(GameState.get_music_for_place(place_key))
	_walk_in(entry_key)
	if hud != null:
		await hud.fade_from_color(0.34)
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


## she takes a few steps along the trail before the place changes
func _walk_out(to: String) -> void:
	for ex in _exits:
		if str(ex["to"]) == to and ex.has("road"):
			var r: Vector4 = ex["road"]
			var out: Vector3 = Vector3(r.z + r.x * 1.9 if r.x != 0.0 else r.w, 0.0, r.z + r.y * 1.9 if r.y != 0.0 else r.w)
			if marina.position.distance_to(ex["pos"]) < 2.6:
				_walk_path = PackedVector3Array([out])
				_running = false
			return


## and comes in walking from the edge of the picture
func _walk_in(entry: String) -> void:
	for ex in _exits:
		if str(ex["to"]) == entry and ex.has("road"):
			var r: Vector4 = ex["road"]
			var stand: Vector3 = marina.position
			marina.position = Vector3(r.z + r.x * 1.5 if r.x != 0.0 else r.w, 0.0, r.z + r.y * 1.5 if r.y != 0.0 else r.w)
			marina.face_toward(stand)
			marina.rotation.y = marina.target_yaw
			_walk_path = PackedVector3Array([stand])
			_running = false
			return


func _build_place_contents(place_key: String, entry_key: String, override_pos: Variant = null) -> void:
	current_place = place_key
	_place_data = Ch1Places.get_place(place_key)
	_exits.assign(_place_data.get("exits", []))
	_spots.assign(_place_data.get("spots", []))
	var entries: Dictionary = _place_data.get("entries", {}) as Dictionary
	var spawn: Vector3 = entries.get(entry_key, entries.get("mapa", Vector3(12, 0, 10))) as Vector3
	if override_pos is Vector3:
		spawn = override_pos as Vector3
	if GameState.has_flag("final_pico") and not GameState.has_flag("final"):
		GameState.flags.erase("final_pico")
		GameState.take_item("penaazul", 1)
	if place_key == "bosque":
		GameState.flags["tart_ilha"] = Vector2(spawn.x - 18.3, spawn.z - 12.2).length() < 2.6
	elif place_key == "tunel":
		GameState.flags["trol_fim"] = (spawn.x > 15.5 and spawn.z > 8.0)

	fx.clear_all()
	props.build_place(place_key, terrain, GameState.flags)
	_light_up()
	marina.wear(VinylCharacter.marina_look())
	marina.scale = Vector3.ONE
	marina.mode = "idle"
	marina.mood = "normal"
	marina.is_moving = false
	marina.position = spawn
	cast.populate(place_key, GameState.flags)
	if not terrain.is_walkable(spawn):
		spawn = terrain.nearest_walkable(spawn)
	marina.position = Vector3(spawn.x, terrain.get_ground_y(spawn.x, spawn.z), spawn.z)
	marina.target_yaw = PI * 0.25
	marina.rotation = Vector3(0.0, PI * 0.25, 0.0)
	marina.lantern = place_key == "tunel" and GameState.has_item("lanternaacesa")
	if place_key == "tunel" and props.trolinho_node != null:
		npcs["trolinho"] = props.trolinho_node

	if story != null:
		story.setup_scene_refs(place_key, npcs, cast.hens, cast.frogs, cast.luminhos, cast.bats, cast.goats)
		story2.setup_scene_refs(place_key, npcs)
		story3.setup_scene_refs(place_key, npcs)

	var art: PlaceArt = stage.place
	camera_rig.bounds = art.bounds
	camera_rig.is_city = art.city
	camera_rig.follow_target = marina
	camera_rig.focus_active = false
	camera_rig.target_pos = marina.position
	camera_rig.set_zoom_distance(19.0, true)
	_pending = {}
	_still_t = 0.0


# ---------- fingers ----------
func _reset_pointer_state() -> void:
	_touches.clear()
	_gesture = ""


func _shut() -> bool:
	return preview_mode or _transitioning or hud == null or hud.is_modal_open() or minigames.is_open() or region_map.is_open() or _is_story_busy()


func _unhandled_input(event: InputEvent) -> void:
	if _shut():
		_reset_pointer_state()
		return
	# the mouse arrives as a finger too (emulate_touch_from_mouse): only its wheel is read here
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		_still_t = 0.0
		if st.pressed:
			_touches[st.index] = st.position
			if _touches.size() == 1:
				_gesture = "tap"
				_touch_t = 0.0
				_touch_from = st.position
				_finger_v = Vector2.ZERO
				_touch_hot = not _find_target(st.position).is_empty()
			elif _touches.size() == 2:
				_gesture = "pinch"
				var p: Array = _touches.values()
				_pinch = maxf(1.0, (p[0] as Vector2).distance_to(p[1]))
				_pinch_at = ((p[0] as Vector2) + (p[1] as Vector2)) * 0.5
		else:
			_touches.erase(st.index)
			if _gesture == "pinch" and _touches.size() == 1:
				_gesture = "pan"
				_finger_v = Vector2.ZERO
			elif _touches.is_empty():
				if _gesture == "tap":
					_handle_tap(st.position)
				elif _gesture == "pan":
					camera_rig.fling(_finger_v)
				_gesture = ""
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		if not _touches.has(sd.index):
			return
		_touches[sd.index] = sd.position
		if _gesture == "tap" and _touch_from.distance_to(sd.position) > 16.0 * camera_rig._per:
			_gesture = "pan"
		if _gesture == "pan":
			camera_rig.pan_screen_delta(sd.relative)
			_finger_v = _finger_v.lerp(sd.velocity, 0.5)
		elif _gesture == "pinch" and _touches.size() >= 2:
			var p: Array = _touches.values()
			var d: float = maxf(1.0, (p[0] as Vector2).distance_to(p[1]))
			var m: Vector2 = ((p[0] as Vector2) + (p[1] as Vector2)) * 0.5
			camera_rig.zoom_at(m, d / _pinch, m - _pinch_at)
			_pinch = d
			_pinch_at = m
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			camera_rig.zoom_at(mb.position, 1.13 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 0.885)


## a finger that stays down leads the way: she keeps walking towards it
func _follow_finger(delta: float) -> void:
	if _touches.size() != 1:
		return
	_touch_t += delta
	if _gesture == "tap" and _touch_t > 0.24 and not _touch_hot:
		_gesture = "follow"
	if _gesture != "follow":
		return
	_follow_t -= delta
	if _follow_t > 0.0:
		return
	_follow_t = 0.16
	var w: Variant = terrain.pick(camera_rig.camera, _touches.values()[0])
	if not (w is Vector3):
		return
	var p: Vector3 = terrain.nearest_walkable(w as Vector3, 2.2)
	var d: float = Vector2(p.x - marina.position.x, p.z - marina.position.z).length()
	if d < 0.3 or not terrain.is_walkable(p):
		return
	_pending = {}
	camera_rig.reset_pan()
	_walk_to(p)
	if d > 4.2:
		_running = true


## what a finger lands on: people and things, by how near it is on the screen
func _find_target(at: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd: float = 1.0
	var per: float = camera_rig._per
	var big: float = camera_rig._s
	var cam: Camera3D = camera_rig.camera
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if not is_instance_valid(v) or not v.visible:
			continue
		var foot: Vector2 = cam.unproject_position(v.global_position + Vector3(0, 0.05, 0))
		var head: Vector2 = cam.unproject_position(v.global_position + Vector3(0, v.height, 0))
		var r: float = clampf(26.0 * big * 0.95, 30.0, 74.0) * per
		var y: float = clampf(at.y, minf(head.y, foot.y), maxf(head.y, foot.y))
		var d: float = Vector2((at.x - foot.x) * 1.05, at.y - y).length() * 1.12 / r - 0.12
		if d < bd:
			bd = d
			best = {"npc": id, "body": v}
	for s in _spots:
		if not _spot_on(str(s["id"])):
			continue
		var p: Vector3 = s["pos"]
		var q: Vector2 = cam.unproject_position(p + Vector3(0, terrain.get_ground_y(p.x, p.z), 0))
		var d: float = q.distance_to(at) / (clampf(float(s["r"]) * big * 0.95, 30.0, 74.0) * per)
		if d < bd:
			bd = d
			best = {"spot": s}
	for ex in _exits:
		var p: Vector3 = ex["pos"]
		var d: float = cam.unproject_position(p + Vector3(0, 0.19, 0)).distance_to(at) / (clampf(34.0 * big * 0.95, 30.0, 74.0) * per)
		if d < bd:
			bd = d
			best = {"exit": ex}
	if not best.is_empty():
		best["d"] = bd
		return best
	# any part of the road that leaves the place is the way out
	var w: Variant = terrain.pick(cam, at)
	if w is Vector3:
		for ex in _exits:
			if ex.has("road") and _on_road(ex, w as Vector3):
				return {"exit": ex, "d": 0.9}
	return {}


func _on_road(ex: Dictionary, w: Vector3) -> bool:
	var r: Vector4 = ex["road"]
	var p: Vector3 = ex["pos"]
	var u: float = (w.x - r.z) * r.x if r.x != 0.0 else (w.z - r.z) * r.y
	var v: float = absf(w.z - r.w) if r.x != 0.0 else absf(w.x - r.w)
	var e: float = (p.x - r.z) * r.x if r.x != 0.0 else (p.z - r.z) * r.y
	return u > -0.35 and v < 2.1 or u > e - 2.3 and u <= -0.35 and v < 1.1


## some things can only be used at certain moments
func _spot_on(id: String) -> bool:
	match id:
		"bridge":
			return not GameState.has_flag("ponte_ok")
		"ancia":
			return marina.position.x > 15.6
		"concha":
			return not GameState.has_flag("has_concha")
	return true


func _handle_tap(at: Vector2) -> void:
	camera_rig.reset_pan()
	var t: Dictionary = _find_target(at)
	var cam: Camera3D = camera_rig.camera
	var foot: Vector2 = cam.unproject_position(marina.global_position + Vector3(0, 0.1, 0))
	var head: Vector2 = cam.unproject_position(marina.global_position + Vector3(0, marina.height, 0))
	var on_her: bool = absf(at.x - foot.x) < 17.0 * camera_rig._per * maxf(1.0, camera_rig._s * 0.7) and at.y < foot.y + 10.0 and at.y > head.y - 8.0
	if not t.is_empty() and (not on_her or float(t["d"]) < 0.35):
		_interact(t)
		return
	if on_her and not marina.is_moving:
		SynthAudio.play_sfx("pop")
		if GameState.chapter == 1:
			story.interact_marina()
		else:
			hud.show_toast(GameState.get_hint())
		return
	var hit: Variant = terrain.pick(cam, at)
	if not (hit is Vector3):
		return
	var w: Vector3 = hit as Vector3
	var p: Vector3 = terrain.nearest_walkable(w, 3.5)
	if not terrain.is_walkable(p) or Vector2(p.x - w.x, p.z - w.z).length() > 3.4:
		fx.ring(w, false)
		SynthAudio.play_sfx("tick")
		return
	fx.ring(Vector3(p.x, terrain.get_ground_y(p.x, p.z), p.z), true)
	SynthAudio.play_sfx("tick")
	_pending = {}
	_walk_to(p)


# ---------- walking up to things ----------
func _target_pos(t: Dictionary) -> Vector3:
	if t.has("npc"):
		return (t["body"] as VinylCharacter).global_position
	return (t["spot"] as Dictionary)["pos"] if t.has("spot") else (t["exit"] as Dictionary)["pos"]


## where to stand to use it: side by side with people, so that nobody hides behind a tall hat
func _stand_for(t: Dictionary) -> Vector3:
	var m: Vector3 = marina.position
	if t.has("exit"):
		return (t["exit"] as Dictionary)["pos"]
	if t.has("spot") and (t["spot"] as Dictionary).has("stand"):
		return (t["spot"] as Dictionary)["stand"]
	var a: Vector3 = _target_pos(t)
	var reach: float = 0.95 if t.has("npc") else 1.0
	if t.has("npc"):
		match str(t["npc"]):
			"tartaruga":
				reach = 1.6
			"calmo":
				reach = 2.1
			"bebe", "pernalta", "cuigno":
				reach = 1.25
	var base: float = atan2(m.z - a.z, m.x - a.x)
	var best: Vector3 = Vector3.INF
	var bs: float = INF
	for i in range(-7, 8):
		var k: float = i * 0.4
		var g: float = base + k
		var side: float = (cos(g) + sin(g)) * 0.707
		var p: Vector3 = Vector3(a.x + cos(g) * reach, 0.0, a.z + sin(g) * reach)
		if not terrain.is_walkable(p):
			continue
		var s: float = absf(k) * 0.5 + ((1.7 if side < 0.0 else 1.2) * maxf(0.0, absf(side) - 0.4) if t.has("npc") else 0.0)
		if s < bs and (Vector2(p.x - m.x, p.z - m.z).length() < 0.3 or not terrain.find_path(m, p).is_empty()):
			bs = s
			best = p
	return best if best != Vector3.INF else terrain.nearest_walkable(a, 3.0)


func _interact(t: Dictionary) -> void:
	var a: Vector3 = _target_pos(t)
	SynthAudio.play_sfx("tap")
	if t.has("npc"):
		fx.spark(a + Vector3(0, (t["body"] as VinylCharacter).height * 0.8, 0))
	else:
		fx.spark(a + Vector3(0, 0.25, 0))
	_pending = t
	var p: Vector3 = _stand_for(t)
	if Vector2(p.x - marina.position.x, p.z - marina.position.z).length() < 0.25:
		_stop_walking()
		_arrive()
		return
	_walk_to(p)


## she is there: she looks at it and uses it
func _arrive() -> void:
	var t: Dictionary = _pending
	_pending = {}
	if t.is_empty() or (t.has("npc") and not is_instance_valid(t["body"])):
		return
	var a: Vector3 = _target_pos(t)
	if Vector2(a.x - marina.position.x, a.z - marina.position.z).length() > 4.6 and not t.has("spot"):
		return
	marina.face_toward(a)
	if t.has("npc"):
		_dispatch_npc(str(t["npc"]))
	elif t.has("spot"):
		_dispatch_hotspot(str((t["spot"] as Dictionary)["id"]))
	else:
		_dispatch_exit(t["exit"])


const KNOWN: Dictionary = {
	2: ["bolinha", "tumtum", "grave", "parafuso", "quitute", "vodisco", "tuti", "calmo", "bebe", "pernalta", "duna", "lux", "volt", "mingau"],
	3: ["celeste", "gaspard", "margot", "anatole", "aristides", "odette", "maurice", "loire", "jeanne", "anselmo", "violeta", "filomena", "felix", "hipolito", "berta", "claude", "mimi", "santos", "chapin", "cuigno", "mingau"],
}


func _dispatch_npc(nid: String) -> void:
	if nid == "trolinho":
		story.interact_hotspot("trolinho")
		return
	if GameState.chapter == 1:
		if nid == "coruja":
			cast.greet(nid)
		else:
			story.interact_npc(nid)
		return
	# the sand giant's friend and other passers-by only wave back
	if not (KNOWN[GameState.chapter] as Array).has(nid) or nid == "pernalta" and current_place == "deserto":
		cast.greet(nid)
		return
	var s: PlaceCast.Soul = cast.soul_of(nid)
	if s != null and s.turns:
		s.body.face_toward(marina.global_position)
	if GameState.chapter == 2:
		story2.interact("npc", nid)
	else:
		story3.interact("npc", nid)


func _dispatch_hotspot(hid: String) -> void:
	match GameState.chapter:
		1:
			if hid == "coruja":
				cast.greet(hid)
			else:
				story.interact_hotspot(hid)
		2:
			story2.interact("prop", hid)
		_:
			story3.interact("prop", hid)


func _dispatch_exit(ex: Dictionary) -> void:
	if GameState.chapter == 1:
		story.interact_exit(ex)
	else:
		load_place(str(ex["to"]), str(ex.get("entry", "mapa")))


func _walk_to(p: Vector3) -> void:
	_walk_path = terrain.find_path(marina.position, p)
	var l: float = _way_left()
	_running = l > 7.0
	if _walk_path.is_empty() and not _pending.is_empty():
		_arrive()


func _way_left() -> float:
	var l: float = 0.0
	var a: Vector3 = marina.position
	for q in _walk_path:
		l += Vector2(q.x - a.x, q.z - a.z).length()
		a = q
	return l


func _stop_walking() -> void:
	_walk_path = PackedVector3Array()
	_speed = 0.0
	if marina != null:
		marina.is_moving = false


# ---------- every frame ----------
func _process(delta: float) -> void:
	_time += delta
	_exit_cooldown = maxf(0.0, _exit_cooldown - delta)
	_air(delta)
	_lamps()
	_sky.set_shader_parameter("aspect", camera_rig._screen.x / maxf(1.0, camera_rig._screen.y))
	_sky.set_shader_parameter("pan", Vector2((camera_rig.target_pos.x - camera_rig.target_pos.z) * 0.035, -(camera_rig.target_pos.x + camera_rig.target_pos.z) * 0.03))
	if preview_mode or hud == null or story == null:
		return
	cast.story_on = _is_story_busy() or minigames.is_open() or _transitioning
	_faces()
	if current_place == "colina":
		_gusts(delta)
	var walking_out: bool = _transitioning and not _walk_path.is_empty()
	if not walking_out and (_transitioning or _held_by_gust or hud.is_modal_open() or minigames.is_open() or region_map.is_open() or _is_story_busy()):
		if marina.is_moving and not _is_story_busy():
			marina.is_moving = false
		_speed = 0.0
		if _is_story_busy():
			_walk_path = PackedVector3Array()
		camera_rig.walking = false
		camera_rig.way_left = 0.0
		_still_t = 0.0
		return
	_follow_finger(delta)
	_walk(delta)
	_hints(delta)


func _walk(delta: float) -> void:
	var kb: Vector2 = Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var m: Vector3 = marina.position
	var go: Vector3 = Vector3.ZERO
	var left: float = 0.0
	if kb != Vector2.ZERO and not _transitioning:
		# up on the screen is across the tiles
		_walk_path = PackedVector3Array()
		_pending = {}
		camera_rig.reset_pan()
		go = Vector3(kb.x + kb.y, 0.0, kb.y - kb.x).normalized()
		_running = true
		left = 2.0
	elif not _walk_path.is_empty():
		var p: Vector3 = _walk_path[0]
		go = Vector3(p.x - m.x, 0.0, p.z - m.z)
		left = go.length()
	if go == Vector3.ZERO and _walk_path.is_empty():
		marina.is_moving = false
		_speed = 0.0
		camera_rig.walking = false
		camera_rig.way_left = 0.0
		return
	var most: float = RUN if _running else WALK
	_speed = minf(most, _speed + delta * most * 5.0)
	var step: float = _speed * delta
	if kb != Vector2.ZERO:
		for d: Vector3 in [go, Vector3(go.x, 0, 0), Vector3(0, 0, go.z)]:
			if d != Vector3.ZERO and terrain.is_walkable(m + d * (step + 0.12)):
				m += d * step
				break
		marina.target_yaw = atan2(go.x, go.z)
	elif left <= step + 0.0001:
		m.x = _walk_path[0].x
		m.z = _walk_path[0].z
		_walk_path.remove_at(0)
	else:
		go /= left
		m += go * step
		marina.target_yaw = atan2(go.x, go.z)
	m.y = terrain.get_ground_y(m.x, m.z)
	marina.position = m
	marina.is_moving = kb != Vector2.ZERO or not _walk_path.is_empty()
	camera_rig.walking = marina.is_moving
	camera_rig.heading = Vector3(sin(marina.target_yaw), 0.0, cos(marina.target_yaw))
	camera_rig.way_left = _way_left()
	if _transitioning:
		return
	GameState.player_pos = m
	_steps(delta)
	if _walk_path.is_empty() and kb == Vector2.ZERO:
		_speed = 0.0
		if not _pending.is_empty():
			_arrive()
	elif _pending.is_empty():
		_check_auto_exits()


func _check_auto_exits() -> void:
	if _exit_cooldown > 0.0 or _is_story_busy():
		return
	for ex in _exits:
		var p: Vector3 = ex["pos"]
		if Vector2(marina.position.x - p.x, marina.position.z - p.z).length() < 0.55:
			_stop_walking()
			_dispatch_exit(ex)
			return


func _steps(delta: float) -> void:
	_step_t -= delta * (1.6 if _running else 1.0)
	if _step_t > 0.0:
		return
	_step_t = 0.27
	_step_left = not _step_left
	SynthAudio.play_sfx("step")
	var h: Vector3 = camera_rig.heading
	var side: Vector3 = Vector3(h.z, 0.0, -h.x) * (0.08 if _step_left else -0.08)
	if current_place in ["praia", "deserto"]:
		fx.footprint(marina.position + side)
	if _running or current_place in ["praia", "deserto", "tunel"]:
		fx.spawn_dust(marina.position - h * 0.2)


# ---------- the air of the place ----------
func _air(delta: float) -> void:
	_air_t -= delta
	if _air_t > 0.0 or fx == null:
		return
	_air_t = 0.62
	match current_place:
		"vila":
			fx.spawn_smoke(Vector3(5.62, 3.0, 4.1))
		"colina", "torres":
			var c: Vector3 = camera_rig.target_pos
			fx.wind(c, 1, 8.0)


## the lantern in her hand, and the light the ride carries
func _lamps() -> void:
	stage.extra_lamps.clear()
	if stage.place == null or not stage.place.cave or marina == null:
		return
	var p: Vector3 = marina.global_position
	var on: bool = GameState.has_item("lanternaacesa") or GameState.has_flag("final")
	if marina.is_visible_in_tree():
		if on:
			stage.extra_lamps.append([p.x + 0.25, p.z + 0.25, p.y + 0.75, 4.6 + sin(_time * 9.0) * 0.12, 1.5, 1.307, 0.528])
		else:
			stage.extra_lamps.append([p.x + 0.25, p.z + 0.25, p.y + 0.75, 1.8, 0.165, 0.194, 0.378])
	var t: Node3D = camera_rig.follow_target
	if is_instance_valid(t) and t != marina:
		stage.extra_lamps.append([t.global_position.x, t.global_position.z, 1.0, 5.2, 1.5, 1.307, 0.528])


## those who speak move their mouths and show how they feel
func _faces() -> void:
	var who: String = hud.voice()
	var talk: bool = hud.is_talking()
	camera_rig.talking = talk
	camera_rig.talk_height = hud.dialogue_height()
	if who == _voice and (who != "" or not talk):
		return
	if _voice != "":
		var b: VinylCharacter = _body_of(_voice)
		if b != null:
			b.is_talking = false
			if who != "":
				b.mood = "normal"
	_voice = who
	if who != "":
		var v: VinylCharacter = _body_of(who)
		if v != null:
			v.is_talking = true
			v.mood = hud.line_mood
		if v != marina:
			camera_rig.talk_with = v
		elif not is_instance_valid(camera_rig.talk_with):
			camera_rig.talk_with = null          # who she talked to has left the place
	elif not talk:
		camera_rig.talk_with = null
		marina.mood = "normal"


func _body_of(who: String) -> VinylCharacter:
	if who == "marina":
		return marina
	var n: VinylCharacter = npcs.get("mare" if who == "capitao" else who, null) as VinylCharacter
	return n if is_instance_valid(n) else null


# ---------- gusts on the rope bridge ----------
func _gusts(delta: float) -> void:
	_gust_t += delta
	var c: float = fmod(_gust_t, 5.4)
	var gu: float = 0.0 if GameState.has_flag("final_pico") else (sin((c - 3.6) / 1.8 * PI) if c > 3.6 else 0.0)
	stage.gust = 0.4 if GameState.has_flag("final_pico") else 1.0 + gu * 2.4
	if _is_story_busy():
		return
	var m: Vector3 = marina.position
	var on_bridge: bool = m.x > 16.1 and m.x < 19.9 and absf(m.z - 7.3) < 0.9
	if on_bridge and gu > 0.45 and not _held_by_gust and marina.is_moving:
		_held_by_gust = true
		marina.is_moving = false
		marina.mode = "hold"
		SynthAudio.play_sfx("wind")
		if not GameState.has_flag("ponte_rajada"):
			GameState.set_flag("ponte_rajada", true)
			hud.show_toast("Segura firme!", 1.8)
	elif _held_by_gust and (gu < 0.25 or not on_bridge):
		_held_by_gust = false
		marina.mode = "idle"
	if m.x > 19.9 and not GameState.has_flag("pico"):
		_stop_walking()
		_pending = {}
		story.trigger_arrive_pico()


# ---------- when nothing is touched for a while, what can be used gives a small, quiet glint ----------
func _hints(delta: float) -> void:
	_nearby()
	if marina.is_moving or not _touches.is_empty():
		_still_t = 0.0
		return
	_still_t += delta
	if _still_t < 7.0:
		return
	_hint_t -= delta
	if _hint_t > 0.0:
		return
	_hint_t = 5.2
	var L: Array = []
	var cam: Camera3D = camera_rig.camera
	var view: Rect2 = get_viewport().get_visible_rect().grow(-20.0)
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if is_instance_valid(v) and v.visible and v._indicator_node != null:
			L.append(v.global_position + Vector3(0, v.height + 0.55, 0))
	for s in _spots:
		if _spot_on(str(s["id"])):
			L.append((s["pos"] as Vector3) + Vector3(0, 0.3 + terrain.get_ground_y(s["pos"].x, s["pos"].z), 0))
	for ex in _exits:
		L.append((ex["pos"] as Vector3) + Vector3(0, 0.3, 0))
	L = L.filter(func(p: Vector3) -> bool: return view.has_point(cam.unproject_position(p)))
	L.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(marina.position) < b.distance_squared_to(marina.position))
	for k in mini(9, L.size()):
		fx.glint(L[k], Color("#fff2b8"), false, k * 0.16)


## the two or three nearest things to do pull the picture gently towards them
func _nearby() -> void:
	var L: Array = []
	var m: Vector3 = marina.position
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if is_instance_valid(v) and v._indicator_node != null:
			L.append(v.position)
	for s in _spots:
		if _spot_on(str(s["id"])):
			L.append(s["pos"])
	for ex in _exits:
		L.append(ex["pos"])
	var near: PackedVector3Array = PackedVector3Array()
	L = L.filter(func(p: Vector3) -> bool:
		var d: float = Vector2(p.x - m.x, p.z - m.z).length()
		return d < 5.2 and d > 0.4)
	L.sort_custom(func(a: Vector3, b: Vector3) -> bool: return Vector2(a.x - m.x, a.z - m.z).length_squared() < Vector2(b.x - m.x, b.z - m.z).length_squared())
	for k in mini(3, L.size()):
		near.append(L[k])
	camera_rig.interest = near
