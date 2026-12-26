class_name WorldScene
extends Node3D
## The adventure: one place at a time, alive. The stage lights it, the cast lives in it, Marina walks where the finger
## says, the camera and the lens look on, and the stories of the five chapters are told over it.

const WALK: float = 2.5
const RUN: float = 4.4

var view: WorldView
var stage: ArtStage
var terrain: DioramaTerrain
var props: PlaceProps
var cast: PlaceCast
var camera_rig: DioramaCamera
var world_env: WorldEnvironment
var hud: GameHUD
var minigames: MinigameOverlay
var region_map: RegionMap
var fx: FxManager
var story: Ch1Story
var story2: Ch2Story
var story3: Ch3Story
var story4: Ch4Story
var story5: Ch5Story
var race: SwimRace                      ## the sea of chapter 4, when she swims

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
var _night: NightSky                          ## what is in it when the place floats in space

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
var _shut_at: float = -10.0                  ## when something last stood over the world: a talk, a menu, the map

var _step_t: float = 0.0
var _step_left: bool = false
var _air_t: float = 0.0
var _time: float = 0.0
var _still_t: float = 0.0                    ## how long nothing was touched
var _hint_t: float = 0.0
var _near_t: float = 0.0
var _sky_over: Vector3 = Vector3.INF         ## what part of the sky was last shown (2), and in what shape
var _gust_t: float = 0.0
var _held_by_gust: bool = false
var _near: Dictionary = {}                 ## what the main key would use now (only for those who play with keys)
var _keys_wait: int = -1                   ## only an arrow pressed after this one leads her again (-1: any)
var _keys_still: float = 0.0
var _push: float = 0.0
var _squeeze: float = 0.0
var _told: String = ""                        ## the last place the log said was ready to be played
var _exit_left: String = ""
var _voice: String = ""


func _ready() -> void:
	add_to_group(Pilot.GROUP)
	_setup_sky()
	view = WorldView.new()
	add_child(view)
	stage = ArtStage.new()
	stage.name = "Stage"
	view.world.add_child(stage)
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
	view.dwellers = [marina, cast, fx, props]

	camera_rig = DioramaCamera.new()
	camera_rig.name = "CameraRig"
	camera_rig.stage = stage
	view.world.add_child(camera_rig)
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
	view.set_mood(stage.light)
	if _night != null:
		_night.visible = art.space
	_sky_over = Vector3.INF
	var env: Environment = world_env.environment
	if art.space or art.sky or art.flat:
		env.background_mode = Environment.BG_SKY
		_sky.set_shader_parameter("kind", 2 if art.space else 1)
		for k in 3:
			var c: Color = art.sky_colors[k]
			_sky.set_shader_parameter("c%d" % k, Vector3(c.r, c.g, c.b))
		if art.space and _night == null:
			_night = NightSky.new()
			stage.add_child(_night)
			_sky.set_shader_parameter("night", _night.picture())
	else:
		env.background_mode = Environment.BG_COLOR
		if art.cave:
			env.background_color = Color("#08050c")
		else:
			var f: Array = stage.light["fogC"]
			env.background_color = Color(sqrt(f[0]), sqrt(f[1]), sqrt(f[2])) if art.city else Color("#6fc3e6")


func _on_quality_changed(_tier: int, cfg: Dictionary) -> void:
	if stage != null:
		# (the still shadows are taken once for each place, and taking them again would be felt: another size waits for the next one)
		stage.set_quality(int(cfg["still"]) if stage.place == null else stage.still_size, int(cfg["moving"]), int(cfg["every"]))
	if cast != null:
		cast.dark_feet = int(cfg["moving"]) == 0


# ---------- the screens and the stories ----------
func _setup_ui_and_story() -> void:
	race = SwimRace.new()
	add_child(race)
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
	story3.cast = cast
	story4 = Ch4Story.new()
	story4.name = "Ch4Story"
	story4.cast = cast
	story4.race = race
	story5 = Ch5Story.new()
	story5.name = "Ch5Story"
	story5.cast = cast
	story5.world = self
	race.hud = hud
	race.marina = marina
	race.camera = camera_rig
	race.fx = fx
	race.terrain = terrain
	for s: Node in [story, story2, story3, story4, story5]:
		s.set("hud", hud)
		s.set("minigames", minigames)
		s.set("marina", marina)
		s.set("props", props)
		s.set("terrain", terrain)
		s.set("camera", camera_rig)
		s.set("travel_cb", Callable(self, "load_place"))
		add_child(s)

	hud.closed.connect(func() -> void: _shut_at = _time)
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
		if not _is_story_busy() and not _transitioning and (GameState.chapter != 5 or not story5.stay_here(pk)):
			load_place(pk, "mapa")
	)
	hud.restart_requested.connect(func() -> void:
		await Veil.over(get_tree()).cover(Veil.CREAM, Veil.HONEY, 0.25).finished
		GameState.reset_chapter(GameState.chapter)
		get_tree().reload_current_scene()
	)
	hud.title_requested.connect(func() -> void:
		await Veil.over(get_tree()).cover(Veil.SKY, Color.WHITE, 0.25).finished
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)


func _is_story_busy() -> bool:
	return story != null and (story.busy or story2.busy or story3.busy or story4.busy or story5.busy)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_reset_pointer_state()


func _begin_play() -> void:
	GameState.is_playing = not preview_mode
	PaceManager.rest(1.0)
	var default_place: String = GameState.start_place_for(GameState.chapter)
	var start_place: String = GameState.place if Ch1Places.has_place(GameState.place) else default_place
	var start_entry: String = GameState.entry_key
	var use_saved_pos: bool = GameState.has_flag("intro_seen") or GameState.has_flag("vovo1") or GameState.has_flag("intro2") or GameState.has_flag("intro3") or GameState.has_flag("intro4") or GameState.has_flag("intro5")
	var override_pos: Variant = GameState.player_pos if use_saved_pos else null
	_transitioning = true             # nobody walks before the story begins
	_build_place_contents(start_place, start_entry, override_pos)
	SynthAudio.play_song(GameState.get_music_for_place(start_place))
	await _unveil()
	if not is_inside_tree():
		return
	_transitioning = false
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
	elif GameState.chapter == 4:
		if not GameState.has_flag("intro4") and start_place == "barra":
			story4.play_opening()
		else:
			story4.on_arrive(start_place)
	elif GameState.chapter == 5:
		if not GameState.has_flag("intro5") and start_place == "casa":
			story5.play_opening()
		else:
			story5.on_arrive(start_place)
	else:
		if not GameState.has_flag("intro_seen") and not GameState.has_flag("vovo1") and start_place == "vila":
			story.run_opening_if_needed()
		else:
			story.on_arrive(start_place, false)


## the first pictures of a place take longer than the others: they stay behind the marks of the paws
func _unveil() -> void:
	if Veil.here == null or not Veil.here.visible:
		return
	for k in 14:
		await get_tree().process_frame
		if k > 1 and stage.settled():
			break
	await get_tree().process_frame
	Veil.here.lift(0.4)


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
	var fade_col: Color = Color("#160f22") if place_key in ["tunel", "cratera", "feira", "jardim", "deserto", "piramide"] else (Color("#2a1c22") if place_key in ["sotao", "montmartre"] or place_key == "escola" and not GameState.has_flag("surpresa5") else Color("#fff4dc"))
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
	PaceManager.rest(0.6)
	for k in 10:                      # the first pictures of a new place take longer than the others: they stay under the colour,
		await get_tree().process_frame
		if k > 0 and stage.settled():
			break
	await get_tree().process_frame    # and so does the first one where all is as it will be
	if not is_inside_tree():
		return
	if hud != null:
		await hud.fade_from_color(0.34)
	if not is_inside_tree():
		return
	_exit_cooldown = 1.0
	_exit_left = ""
	_keys_wait = -1                   # an arrow that is still down goes on leading her
	_transitioning = false
	if not preview_mode:
		if GameState.chapter == 2 and story2 != null:
			await story2.on_arrive(place_key)
		elif GameState.chapter == 3 and story3 != null:
			await story3.on_arrive(place_key)
		elif GameState.chapter == 4 and story4 != null:
			await story4.on_arrive(place_key)
		elif GameState.chapter == 5 and story5 != null:
			await story5.on_arrive(place_key)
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
	_walk_path = PackedVector3Array()          # what was left of the way out of the place before
	for ex in _exits:
		if str(ex["to"]) == entry and ex.has("road"):
			var r: Vector4 = ex["road"]
			var stand: Vector3 = _past_the_sign(ex, marina.position)
			marina.position = Vector3(r.z + r.x * 1.5 if r.x != 0.0 else r.w, 0.0, r.z + r.y * 1.5 if r.y != 0.0 else r.w)
			marina.face_toward(stand)
			marina.rotation.y = marina.target_yaw
			_walk_path = PackedVector3Array([stand])
			_running = false
			return


## where she stops when she comes in: the sign is behind her, and the way back too
func _past_the_sign(ex: Dictionary, stand: Vector3) -> Vector3:
	var out: Vector2 = ex["out"]
	var far: float = 2.3
	if ex.has("sign"):
		far = maxf(far, 0.4 - _out_of(ex, ex["sign"][0]).x)
	while -_out_of(ex, stand).x < far:
		var next: Vector3 = stand - Vector3(out.x, 0.0, out.y) * 0.1
		if not terrain.is_walkable(next):
			break
		stand = Vector3(next.x, terrain.get_ground_y(next.x, next.z), next.z)
	return stand


func _build_place_contents(place_key: String, entry_key: String, override_pos: Variant = null) -> void:
	current_place = place_key
	_place_data = Ch1Places.get_place(place_key)
	_exits.assign((_place_data.get("exits", []) as Array).duplicate(true))
	_exit_left = ""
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
	var cfg: Dictionary = PaceManager.get_tier_settings()
	stage.close_place()
	stage.set_quality(int(cfg["still"]), int(cfg["moving"]), int(cfg["every"]))
	Easel.hand.sharp(camera_rig.dots_to_tile() * (1.7 if PaceManager.finish > 0 else 1.0))        # (rounder than anybody could tell: until they come close)
	props.build_place(place_key, terrain, GameState.flags)
	_read_exits(entries, stage.place.words)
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
		story4.setup_scene_refs(place_key, npcs)
		story5.setup_scene_refs(place_key, npcs)

	var art: PlaceArt = stage.place
	camera_rig.bounds = art.bounds
	camera_rig.is_city = art.city
	camera_rig.follow_target = marina
	camera_rig.focus_active = false
	camera_rig.target_pos = marina.position
	camera_rig.set_zoom_distance(19.0, true)
	_pending = {}
	_still_t = 0.0


## the same place a moment later (chapter 5): whoever left is gone, whoever was away has come, and she is still where she was
func next_moment() -> void:
	await hud.fade_to_color(Color("#fff4dc"), 0.22)
	if not is_inside_tree():
		return
	_stop_walking()
	_pending = {}
	_spots.assign(_place_data.get("spots", []))
	terrain.clear_obstacles()
	props.build_place(current_place, terrain, GameState.flags)
	_light_up()
	marina.hide_lift_item()
	marina.wear(VinylCharacter.marina_look())
	marina.mode = "idle"
	cast.populate(current_place, GameState.flags)
	story5.setup_scene_refs(current_place, npcs)
	if not terrain.is_walkable(marina.position):
		var p: Vector3 = terrain.nearest_walkable(marina.position)
		marina.position = Vector3(p.x, terrain.get_ground_y(p.x, p.z), p.z)
	SynthAudio.play_song(GameState.get_music_for_place(current_place))
	GameState.flush_save()
	await get_tree().process_frame
	await hud.fade_from_color(0.3)


## one more thing to touch, that is not in the art of the place
func put_spot(id: String, at: Vector3, r: float) -> void:
	drop_spot(id)
	_spots.append({"id": id, "pos": at, "r": r})


func drop_spot(id: String) -> void:
	for k in range(_spots.size() - 1, -1, -1):
		if str(_spots[k]["id"]) == id:
			_spots.remove_at(k)


## the green man waits until everybody is on the other side
var _road_t: float = 0.0

func _green_man(delta: float) -> void:
	if not GameState.has_flag("verde5"):
		_road_t = 0.0
		return
	var on_it: bool = false
	for v: VinylCharacter in [marina, npcs.get("dade", null)]:
		if is_instance_valid(v) and v.position.x > 11.5 and v.position.x < 15.1 and v.position.z > 6.3 and v.position.z < 12.1:
			on_it = true
	_road_t = 0.0 if on_it else _road_t + delta
	if _road_t > (6.0 if marina.position.z < 6.4 else 14.0):
		story5.crossing_over()


# ---------- fingers ----------
func _reset_pointer_state() -> void:
	_touches.clear()
	_gesture = ""


func _shut() -> bool:
	return preview_mode or _transitioning or hud == null or hud.is_modal_open() or minigames.is_open() or region_map.is_open() or _is_story_busy()


const SETTLE: float = 0.34           ## seconds

## One touches anywhere to close a talk or a menu, often once too many: that touch only closes, it never makes her walk
## nor use what happens to be under the finger.
func _just_shut() -> bool:
	return _time - _shut_at < SETTLE


# ---------- without a finger ----------
## the arrows lead her; the little star shows what the main key is for
func pilot_level() -> int:
	return 0 if _shut() else 1


func pilot_act() -> bool:
	if _held_by_gust or not _pending.is_empty() or _just_shut():
		return true
	_keys_wait = Pilot.presses
	if not _near.is_empty():
		_interact(_near)
		return true
	# nothing at hand: she thinks aloud, as when one touches her
	_stop_walking()
	_ask_her()
	return true


func pilot_back() -> void:
	_stop_walking()
	hud.open_menu()


func pilot_key(action: String) -> void:
	_stop_walking()
	if action == "open_map":
		SynthAudio.play_sfx("tap")
		hud.map_requested.emit()
	else:
		hud.open_bag()


const AT_HAND: float = 0.95          ## how much further than where she would stand it is still at hand

## what she could use from where she is. Only for those who walk with keys: a finger already knows what it wants
func _sense(delta: float) -> void:
	if not Pilot.by_keys or hud.pilot_level() > 0:
		_forget_near()
		return
	_keys_still = 0.0 if marina.is_moving else _keys_still + delta
	var m: Vector3 = marina.position
	var face: Vector3 = Vector3(sin(marina.target_yaw), 0.0, cos(marina.target_yaw))
	var best: Dictionary = {}
	var bs: float = INF
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if not is_instance_valid(v) or not v.visible or v == marina:
			continue
		var to: Vector3 = Vector3(v.position.x - m.x, 0.0, v.position.z - m.z)
		var d: float = to.length()
		if d > _reach(id) + AT_HAND:
			continue
		var s: float = d - _reach(id) - 0.6 * face.dot(to / maxf(0.01, d))
		if (id == "mingau" and GameState.chapter > 1) or (id == "dade" and Ch5Story.with_papai(GameState.flags)):
			# he is always at her heels: only when she turns to him and there is nothing else
			if _keys_still < 0.2 or face.dot(to / maxf(0.01, d)) < 0.55:
				continue
			s += 4.0
		elif v._indicator_node != null and v._indicator_node.visible:
			s -= 0.25
		if _near.get("npc", "") == id:
			s -= 0.3
		if s < bs:
			bs = s
			best = {"npc": id, "body": v}
	for q in _spots:
		if not _spot_on(str(q["id"])):
			continue
		var p: Vector3 = q["pos"]
		var to: Vector3 = Vector3(p.x - m.x, 0.0, p.z - m.z)
		var d: float = to.length() - 0.95
		if q.has("stand"):
			d = minf(d, Vector2(q["stand"].x - m.x, q["stand"].z - m.z).length())
		if d > AT_HAND:
			continue
		var s: float = d - 0.6 * face.dot(to / maxf(0.01, to.length()))
		if _near.has("spot") and _near["spot"]["id"] == q["id"]:
			s -= 0.3
		if s < bs:
			bs = s
			best = {"spot": q}
	if best.is_empty():
		_forget_near()
		return
	_near = best
	if best.has("npc"):
		var v: VinylCharacter = best["body"]
		var sign_up: float = 0.55 if v._indicator_node != null and v._indicator_node.visible else 0.3
		fx.beacon(_in_sight(v.global_position + Vector3(0, v.height + sign_up, 0)))
	else:
		var p: Vector3 = best["spot"]["pos"]
		fx.beacon(_in_sight(p + Vector3(0, 0.55 + terrain.get_ground_y(p.x, p.z), 0)))


## a star over something tall may be under the title or out of the picture: then it comes closer to her
func _in_sight(p: Vector3) -> Vector3:
	var per: float = camera_rig._per
	var room: Rect2 = get_viewport().get_visible_rect().grow_individual(-24.0 * per, -78.0 * per, -24.0 * per, -30.0 * per)
	var her: Vector3 = marina.global_position + Vector3(0, marina.height + 0.35, 0)
	for k in 6:
		var q: Vector3 = p.lerp(her, float(k) * 0.2)
		if room.has_point(camera_rig.camera.unproject_position(q)):
			return q
	return her


func _forget_near() -> void:
	if not _near.is_empty():
		_near = {}
	fx.beacon(Vector3.INF)


func _unhandled_input(event: InputEvent) -> void:
	if _shut():
		_shut_at = _time
		_reset_pointer_state()
		return
	# the mouse arrives as a finger too (emulate_touch_from_mouse): only its wheel is read here
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		_still_t = 0.0
		if st.pressed:
			if _just_shut():
				return                # until this finger is lifted it is nobody's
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
		elif _touches.has(st.index):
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
	elif event is InputEventMagnifyGesture:           # two fingers on the pad of a laptop
		camera_rig.zoom_at((event as InputEventMagnifyGesture).position, (event as InputEventMagnifyGesture).factor)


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
	if not best.is_empty():
		best["d"] = bd
		return best
	# the way out: its sign, or any part of the road beyond it. On this side of the sign she only walks
	var w: Variant = terrain.pick(cam, at)
	for ex in _exits:
		if _on_sign(ex, at) or w is Vector3 and _beyond(ex, w as Vector3, at):
			return {"exit": ex, "d": 0.9}
	return {}


## the name of each place as it is written on the signs along the roads
const ON_SIGNS: Dictionary = {
	"vila": "Vila", "bosque": "Bosque", "praia": "Praia", "tunel": "Mina", "feira": "Feira", "cratera": "Cratera",
	"piramide": "Pirâmide", "deserto": "Deserto", "bagatelle": "Bagatelle", "marte": "Champ de Mars",
	"cais": "Cais do Relógio", "notredame": "Notre-Dame",
	"barra": "Barra|Farol da Barra", "mercado": "Mercado|Elevador", "porto": "Porto da Barra", "pelourinho": "Pelourinho",
	"praca": "Praça", "rua": "Rua", "escola": "Escola",
}

## which way each exit leaves, and where its sign stands
func _read_exits(entries: Dictionary, words: Array) -> void:
	for ex in _exits:
		var p: Vector3 = ex["pos"]
		var out: Vector2
		if ex.has("road"):
			out = Vector2((ex["road"] as Vector4).x, (ex["road"] as Vector4).y)
		else:
			var from: Vector3 = entries.get(ex["to"], entries["mapa"])
			var d: Vector2 = Vector2(p.x - from.x, p.z - from.z)
			out = Vector2(signf(d.x), 0.0) if absf(d.x) > absf(d.y) else Vector2(0.0, signf(d.y))
		ex["out"] = out
		ex["gate"] = -0.6 if ex.has("road") else -0.4        # from here on, a touch is on the way out
		for q: Dictionary in words:
			var m: PackedFloat32Array = q["m"]
			var c: Vector3 = Vector3(m[3], m[11], m[7])
			if str(q["t"]) in str(ON_SIGNS.get(ex["to"], "?")).split("|") and Vector2(c.x - p.x, c.z - p.z).length() < 3.6:
				var h: float = absf(float(q["h"]))
				if ex.has("road"):
					ex["gate"] = minf(-0.3, _out_of(ex, c).x + 0.25)
				ex["sign"] = [c, Vector3(m[0], m[8], m[4]).normalized() * (0.17 + 0.24 * h * str(I18n.t(str(q["t"]))).length()), Vector3(0.0, 0.7 * h + 0.09, 0.0)]


## how far out of the place a point of the ground is (0: where the exit is), and how far from the middle of the way
func _out_of(ex: Dictionary, w: Vector3) -> Vector2:
	var out: Vector2 = ex["out"]
	var d: Vector2 = Vector2(w.x - (ex["pos"] as Vector3).x, w.z - (ex["pos"] as Vector3).z)
	return Vector2(d.dot(out), absf(d.cross(out)))


func _beyond(ex: Dictionary, w: Vector3, at: Vector2) -> bool:
	var q: Vector2 = _out_of(ex, w)
	if ex.has("road"):
		return q.x > ex["gate"] and q.y < clampf(1.35 + q.x * 0.5, 1.15, 2.3)
	# a door, the mouth of a cave: what is drawn over it counts too
	var p: Vector3 = ex["pos"]
	var r: float = clampf(27.0 * camera_rig._s, 30.0, 56.0) * camera_rig._per
	return q.x > ex["gate"] and minf(camera_rig.camera.unproject_position(p).distance_to(at), camera_rig.camera.unproject_position(p + Vector3(0, 0.8, 0)).distance_to(at)) < r


func _on_sign(ex: Dictionary, at: Vector2) -> bool:
	if not ex.has("sign"):
		return false
	var c: Vector3 = ex["sign"][0]
	var wide: Vector3 = ex["sign"][1]
	var high: Vector3 = ex["sign"][2]
	var cam: Camera3D = camera_rig.camera
	var a: Vector2 = cam.unproject_position(c - wide)
	var b: Vector2 = cam.unproject_position(c + wide)
	var up: float = absf(cam.unproject_position(c + high).y - cam.unproject_position(c).y)
	return Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < up + 7.0 * camera_rig._per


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
		_ask_her()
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


## an idea of what to do next
func _ask_her() -> void:
	SynthAudio.play_sfx("pop")
	if GameState.chapter == 1:
		story.interact_marina()
	else:
		hud.show_toast(GameState.get_hint())


# ---------- walking up to things ----------
func _target_pos(t: Dictionary) -> Vector3:
	if t.has("npc"):
		return (t["body"] as VinylCharacter).global_position
	return (t["spot"] as Dictionary)["pos"] if t.has("spot") else (t["exit"] as Dictionary)["pos"]


## how far from somebody one stands to talk
static func _reach(id: String) -> float:
	match id:
		"tartaruga":
			return 1.6
		"calmo":
			return 2.1
		"bebe", "pernalta", "cuigno":
			return 1.25
	return 0.95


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
		reach = _reach(str(t["npc"]))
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
	4: ["otto", "dani", "nono", "mico", "zefa", "bento", "valdir", "juca", "jacira", "andorinha", "grilo", "pitanga", "tiao", "nina", "dudu", "caco", "nara", "iara", "kaue", "rosa4", "caramelo", "pingo", "mingau"],
	5: ["dade", "lise", "tereza", "vovo", "celeste", "otto", "dani", "basilio", "cida", "nestor", "mochibu", "lola", "dodo", "nico", "milton", "pombo5", "bel", "alice", "cecilia", "yumi", "dora", "luisa", "mingau"],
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
	elif GameState.chapter == 3:
		story3.interact("npc", nid)
	elif GameState.chapter == 5:
		story5.interact("npc", nid)
	else:
		story4.interact("npc", nid)


func _dispatch_hotspot(hid: String) -> void:
	match GameState.chapter:
		1:
			if hid == "coruja":
				cast.greet(hid)
			else:
				story.interact_hotspot(hid)
		2:
			story2.interact("prop", hid)
		3:
			story3.interact("prop", hid)
		5:
			story5.interact("prop", hid)
		_:
			story4.interact("prop", hid)


func _dispatch_exit(ex: Dictionary) -> void:
	if GameState.chapter == 1:
		story.interact_exit(ex)
	elif (GameState.chapter != 4 or not story4.leave_by(ex)) and (GameState.chapter != 5 or not story5.leave_by(ex)):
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
	if not view.asleep:
		_air(delta)
		_lamps()
	var over: Vector3 = Vector3((camera_rig.target_pos.x - camera_rig.target_pos.z) * 0.035, -(camera_rig.target_pos.x + camera_rig.target_pos.z) * 0.03, camera_rig._screen.x / maxf(1.0, camera_rig._screen.y))
	if over != _sky_over:
		_sky_over = over
		if _night != null and _night.visible:
			_night.hang(stage.place.sky_colors, over.z, float(view.world.size.y))
			_night.drift(Vector2(over.x, over.y), over.z)
	if preview_mode or hud == null or story == null:
		return
	cast.story_on = _is_story_busy() or minigames.is_open() or _transitioning
	if not view.asleep:               # (the pause card or the map is open)
		_faces()
		if current_place == "colina":
			_gusts(delta)
		elif current_place == "rua":
			_green_man(delta)
	var walking_out: bool = _transitioning and not _walk_path.is_empty()
	if not walking_out and (_transitioning or _held_by_gust or hud.is_modal_open() or minigames.is_open() or region_map.is_open() or _is_story_busy()):
		if marina.is_moving and not _is_story_busy():
			marina.is_moving = false
		_forget_near()
		_speed = 0.0
		if _is_story_busy():
			_walk_path = PackedVector3Array()
		camera_rig.walking = false
		camera_rig.way_left = 0.0
		_still_t = 0.0
		_shut_at = _time
		return
	if _told != current_place:
		_told = current_place
		print("Marina: %s, pode andar" % current_place)       # one line for each place, for whoever reads the logcat
	_follow_finger(delta)
	_walk(delta)
	_hints(delta)
	_sense(delta)
	var closer: float = Input.get_axis("zoom_out", "zoom_in")
	if absf(closer) > 0.05:
		camera_rig.zoom_step(exp(closer * delta * 1.5))


func _walk(delta: float) -> void:
	var kb: Vector2 = Pilot.heading(self)
	if _keys_wait >= 0:               # she is on her way to use something: the arrow that is still down has to be let go first
		if kb == Vector2.ZERO or Pilot.presses > _keys_wait:
			_keys_wait = -1
		else:
			kb = Vector2.ZERO
	if kb != Vector2.ZERO and not terrain.is_walkable(marina.position):
		# still coming in from the edge of the picture (or put somewhere odd by the story): first to firm ground
		if _walk_path.is_empty():
			_walk_path = PackedVector3Array([terrain.nearest_walkable(marina.position)])
		kb = Vector2.ZERO
	var m: Vector3 = marina.position
	var go: Vector3 = Vector3.ZERO
	var left: float = 0.0
	if kb != Vector2.ZERO and not _transitioning:
		# up on the screen is across the tiles
		_walk_path = PackedVector3Array()
		_pending = {}
		camera_rig.reset_pan()
		go = Vector3(kb.x + kb.y, 0.0, kb.y - kb.x).normalized()
		_running = kb.length() > 0.7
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
		step = minf(step, 0.34)            # after a picture that took too long she does not jump over things, nor stop short of them
		# round trees and along walls: she takes the way that turns the least from where the arrow points
		for turn: float in SLIDES:
			var d: Vector3 = go.rotated(Vector3.UP, turn)
			if terrain.is_walkable(m + d * (step + 0.12)):
				var to: Vector3 = m + d * step * cos(turn)
				if _squeeze > 0.0:
					_squeeze -= delta
				else:
					to = _around_people(m, to)
					# somebody is in a narrow passage: after a moment of pushing they let her by
					_push = _push + delta if m.distance_to(to) < step * 0.35 else 0.0
					if _push > 0.3:
						_push = 0.0
						_squeeze = 0.7
				m = to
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


const BODY: float = 0.55               ## how wide people are
const SLIDES: PackedFloat32Array = [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2]

## with keys nobody walks through people: they are round, and as solid as they look
func _around_people(m: Vector3, to: Vector3) -> Vector3:
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if not is_instance_valid(v) or not v.visible or v == marina or id == "mingau" or id == "dade" and Ch5Story.with_papai(GameState.flags) or v.position.y > 1.2:
			continue
		var a: Vector2 = Vector2(to.x - v.position.x, to.z - v.position.z)
		var l: float = a.length()
		if l > BODY or l < 0.01:
			continue
		# straight at somebody: a little to the side, or she would push for ever
		if absf(a.angle_to(Vector2(to.x - m.x, to.z - m.z))) > 2.9:
			a = a.rotated(0.12)
		var out: Vector3 = Vector3(v.position.x + a.x / l * BODY, to.y, v.position.z + a.y / l * BODY)
		if terrain.is_walkable(out):
			to = out
		elif Vector2(m.x - v.position.x, m.z - v.position.z).length() > l:
			return m
	return to


## walking out of the place: with keys it is enough to go along the road until it ends
func _check_auto_exits() -> void:
	var keys: bool = Pilot.heading(self) != Vector2.ZERO
	if _exit_left != "":              # she has just been told why she cannot go that way: away from there first
		for ex in _exits:
			if str(ex["id"]) == _exit_left and Vector2(marina.position.x - ex["pos"].x, marina.position.z - ex["pos"].z).length() < 1.9:
				return
		_exit_left = ""
	if _exit_cooldown > 0.0 or _is_story_busy():
		return
	var h: Vector2 = Vector2(camera_rig.heading.x, camera_rig.heading.z)
	for ex in _exits:
		var q: Vector2 = _out_of(ex, marina.position)
		# only on her way out: who has just come in and turns to the place is not leaving it
		if q.x > (-0.95 if keys else -0.2) and q.y < 1.15 and h.dot(ex["out"]) > 0.35:
			if keys:
				_exit_left = str(ex["id"])
				_keys_wait = Pilot.presses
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
	_near_t -= delta
	if _near_t <= 0.0:
		_near_t = 0.1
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
	var seen: Rect2 = get_viewport().get_visible_rect().grow(-20.0)
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if is_instance_valid(v) and v.visible and v._indicator_node != null:
			L.append(v.global_position + Vector3(0, v.height + 0.55, 0))
	for s in _spots:
		if _spot_on(str(s["id"])):
			L.append((s["pos"] as Vector3) + Vector3(0, 0.3 + terrain.get_ground_y(s["pos"].x, s["pos"].z), 0))
	for ex in _exits:
		L.append((ex["pos"] as Vector3) + Vector3(0, 0.3, 0))
	L = L.filter(func(p: Vector3) -> bool: return seen.has_point(cam.unproject_position(p)))
	L.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(marina.position) < b.distance_squared_to(marina.position))
	for k in mini(9, L.size()):
		fx.glint(L[k], Color("#fff2b8"), false, k * 0.16)


## the two or three nearest things to do pull the picture gently towards them
func _nearby() -> void:
	var L: PackedVector3Array = PackedVector3Array()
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
	var least: float = 0.16                          # (squares of how far: from 0.4 to 5.2)
	while near.size() < 3:
		var best: float = 27.04
		var at: Vector3 = Vector3.INF
		for p in L:
			var d: float = Vector2(p.x - m.x, p.z - m.z).length_squared()
			if d < best and d > least:
				best = d
				at = p
		if at == Vector3.INF:
			break
		near.append(at)
		least = best
	camera_rig.interest = near
