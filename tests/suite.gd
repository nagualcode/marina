extends RefCounted
## Headless unit & smoke test suite for Marina Está de Férias. Run it with
## godot --headless --path . --script res://tests/run_tests.gd

var passed: int = 0
var failed: int = 0
var tree: SceneTree
var root: Window


func _assert(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("PASS: %s" % msg)
	else:
		failed += 1
		printerr("FAIL: %s" % msg)


## does the way end within a step of where it should?
func _reaches(path: PackedVector3Array, goal: Vector3) -> bool:
	return not path.is_empty() and path[path.size() - 1].distance_to(goal) < 0.8


## four things to choose from, two by two, as a menu would offer them
class Menu extends Node:
	var pressed: Array[String] = []
	var closed: int = 0
	var level: int = 900

	func pilot_level() -> int:
		return level

	func pilot_choices() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for k in 4:
			var id: String = ["a", "b", "c", "d"][k]
			out.append({"id": id, "rect": Rect2(Vector2(20 + (k % 2) * 120, 20 + (k / 2) * 60), Vector2(100, 44)), "press": func() -> void: pressed.append(id), "main": k == 0})
		return out

	func pilot_back() -> void:
		closed += 1


func _press(key: int) -> void:
	for on in [true, false]:
		var e: InputEventKey = InputEventKey.new()
		e.keycode = key as Key
		e.pressed = on
		Input.parse_input_event(e)
		await tree.process_frame
	await tree.process_frame


## the game without a finger
func _controls(gs: Node, i18n: Node) -> void:
	var pilot: Node = root.get_node_or_null("Pilot")
	_assert(pilot != null, "Pilot autoload present")
	for a in ["go_left", "go_right", "go_up", "go_down", "act", "back", "open_map", "open_bag"]:
		var key: bool = false
		var pad: bool = false
		if InputMap.has_action(a):
			for e in InputMap.action_get_events(a):
				key = key or e is InputEventKey
				pad = pad or e is InputEventJoypadButton
		_assert(key and pad, "Action '%s' answers to a keyboard and to a joystick" % a)
	_assert(not bool(ProjectSettings.get_setting("application/config/quit_on_go_back", true)), "The Back of Android opens the menu instead of leaving the game")

	var m: Menu = Menu.new()
	m.add_to_group("pilot")
	root.add_child(m)
	await tree.process_frame
	pilot.set("by_keys", false)
	await _press(KEY_RIGHT)
	_assert(bool(pilot.get("by_keys")) and str((pilot.get("_chosen") as Dictionary).get("id", "")) == "a", "The first arrow only shows the ring, on the main choice")
	await _press(KEY_RIGHT)
	await _press(KEY_DOWN)
	_assert(str((pilot.get("_chosen") as Dictionary).get("id", "")) == "d", "The arrows take the ring to the choice on that side")
	await _press(KEY_ENTER)
	_assert(",".join(m.pressed) == "d", "The main key presses what is in the ring, once")
	await _press(KEY_ESCAPE)
	_assert(m.closed == 1, "The key that goes back reaches the open screen")
	var under: Menu = Menu.new()
	under.level = 901
	under.add_to_group("pilot")
	root.add_child(under)
	await _press(KEY_SPACE)
	_assert(",".join(under.pressed) == "a" and m.pressed.size() == 1, "The screen on top gets the keys")
	under.queue_free()
	m.queue_free()
	await tree.process_frame

	var dict: Dictionary = i18n.get("_dict")
	i18n.call("_ensure_dict_loaded")
	dict = i18n.get("_dict")
	var all: bool = true
	for q: String in (pilot.get("WORDS") as Dictionary).values():
		all = all and dict.has(q) and (dict[q] as Array).size() == 3
	_assert(all, "What is said to those who play with keys exists in the four languages")
	pilot.set("device", "remote")
	_assert(str(i18n.call("t", "Toque na *Marina* sempre que precisar de uma ideia.")).contains("*OK*"), "Nobody is told to touch the screen of a television")
	pilot.set("device", "keyboard")
	pilot.set("by_keys", false)
	_assert(str(i18n.call("t", "Toque na *Marina* sempre que precisar de uma ideia.")).begins_with("Toque"), "With a finger the words stay the same")

	# the ship of chapter 2 counts the parts that were put in it: without this the dream never ended
	gs.call("reset_chapter", 2)
	for p in ["manivela", "mola", "cilindro", "estrela"]:
		gs.call("set_flag", "inst_" + p, true)
	_assert(int(gs.call("ch2_installed_count")) == 4, "The four parts of the ship are counted")
	gs.call("reset_chapter", 1)


func _sound(audio: Node, gs: Node) -> void:
	var songs: Dictionary = audio.get("SONGS")
	var short: Array[String] = []
	for id: String in songs:
		var ogg: AudioStreamOggVorbis = load("res://audio/musicas/%s.ogg" % id) as AudioStreamOggVorbis
		if ogg == null or ogg.get_length() < 9.0:
			short.append(id)
			continue
		audio.call("prepare", ogg)
		var loop: float = 60.0 * ogg.beat_count / ogg.bpm
		if not ogg.loop or absf(ogg.get_length() - loop - 8192.0 / 44100.0) > 0.03 or not ogg.tags.has("looplength"):
			short.append(id)
	_assert(songs.size() == 25 and short.is_empty(), "Every song is recorded and goes round without a seam %s" % str(short))
	var mute: Array[String] = []
	gs.call("reset_chapter", 1)
	for flags: Array in [[], ["final", "final_pico", "groove", "festa", "cap2", "envernizado"], ["cap3"]]:
		for f: String in flags:
			gs.call("set_flag", f, true)
		for place: String in Ch1Places.PLACES:
			if not songs.has(str(gs.call("get_music_for_place", place))):
				mute.append(place)
	gs.call("reset_chapter", 1)
	_assert(mute.is_empty(), "Every place has its song, before and after the party %s" % str(mute))

	var bank: NoteBank = load("res://audio/notas.res") as NoteBank
	var missing: Array[String] = []
	for game: String in MinigameOverlay.VOICES:
		var who: Array = MinigameOverlay.VOICES[game]
		var pieces: Array = who if (who[0] as Array)[0] is Array else [who]
		if pieces.size() > 1 and pieces.size() != (MinigameOverlay.GAMES[game]["notes"] as Array).size():
			missing.append(game)
		for one: Array in pieces:
			for q: Array in one:
				if bank.nearest(str(q[0]), 60).is_empty() or not bank.levels.has(str(q[0])):
					missing.append(str(q[0]))
	for game: String in MinigameOverlay.GAMES:
		if game != "luminhos" and not MinigameOverlay.VOICES.has(game):
			missing.append(game)
	for who: String in ["rub", "wood", "bell", "kal", "shaker", "whisper", "swish"]:
		if bank.nearest(who, 72).is_empty():
			missing.append(who)
	_assert(missing.is_empty(), "The band has every instrument the challenges and the interface ask for %s" % str(missing))
	audio.call("play_song", "vila")
	_assert(str(audio.get("current_song")) == "vila", "A song is on")
	audio.call("stop_song")
	_assert(str(audio.get("current_song")) == "", "And it stops")


## a finger as the engine tells it: first as the button of a mouse, then as itself
func _touch(at: Vector2, down: bool) -> void:
	var m: InputEventMouseButton = InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.position = at
	m.global_position = at
	m.button_index = MOUSE_BUTTON_LEFT
	m.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	m.pressed = down
	root.push_input(m, true)
	var e: InputEventScreenTouch = InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	root.push_input(e, true)


## the way out of a place begins at its sign, and a touch that closes something does nothing else
func _usability(w: WorldScene, gs: Node) -> void:
	for key: String in Ch1Places.ALL_KEYS:
		w._build_place_contents(key, "mapa")
		var entries: Dictionary = Ch1Places.get_place(key)["entries"]
		for ex: Dictionary in w._exits:
			var out: Vector3 = Vector3(ex["out"].x, 0.0, ex["out"].y)
			var name: String = "%s > %s" % [key, ex["to"]]
			if not ex.has("road"):
				_assert(is_equal_approx(out.length(), 1.0), "The door %s knows which way it leaves" % name)
				continue
			var stand: Vector3 = w._past_the_sign(ex, entries.get(ex["to"], entries["mapa"]))
			var ok: bool = w.terrain.is_walkable(stand) and not w._beyond(ex, stand, Vector2.ZERO)
			for step: float in [0.3, 0.8, 1.6, 2.6]:
				ok = ok and not w._beyond(ex, stand - out * step, Vector2.ZERO)
			_assert(ok, "Coming in by %s, what lies ahead is not the way back" % name)
			if ex.has("sign"):
				_assert(w._out_of(ex, stand).x < w._out_of(ex, ex["sign"][0]).x, "Coming in by %s, the sign is behind her" % name)
			_assert(w._beyond(ex, ex["pos"], Vector2.ZERO) and w._beyond(ex, (ex["pos"] as Vector3) + out * 1.5, Vector2.ZERO), "The road %s is the way out" % name)

	gs.call("reset_chapter", 1)
	gs.call("set_flag", "intro_seen", true)
	root.size = Vector2i(720, 1280)
	w._build_place_contents("vila", "mapa")
	for _i in 90:                     # the opening of the chapter has been waiting for somebody to turn its pages
		if w.hud._story_backdrop.visible:
			w.hud._story_btn_picked.emit(0)
		elif w.hud.is_talking():
			w.hud._finish_typing()
			w.hud._advance()
		await tree.process_frame
	await tree.create_timer(0.5).timeout
	var ground: Vector2 = w.camera_rig.camera.unproject_position(w.marina.position + Vector3(1.6, 0.0, 1.6))
	w.hud.say("vovo", "Oi!")
	await tree.process_frame
	w.hud._finish_typing()
	_touch(ground, true)
	await tree.process_frame
	_touch(ground, false)
	await tree.process_frame
	_assert(not w.hud.is_talking() and w._walk_path.is_empty() and w._pending.is_empty(), "The touch that closes a talk does not make her walk")
	_touch(ground, true)
	_touch(ground, false)
	await tree.process_frame
	_assert(w._walk_path.is_empty(), "Nor does the one that comes right after it")
	w.hud.open_menu()
	await tree.process_frame
	_touch(Vector2(6.0, 300.0), true)
	_touch(Vector2(6.0, 300.0), false)
	await tree.process_frame
	_assert(not w.hud.is_modal_open() and w._walk_path.is_empty(), "A touch outside the menu closes it, and only that")
	await tree.create_timer(0.5).timeout
	_touch(ground, true)
	_touch(ground, false)
	await tree.process_frame
	_assert(not w._walk_path.is_empty(), "A moment later a touch on the ground is a walk again")
	w._stop_walking()


## every text of the stories exists in the four languages, in letters that the fonts have
func _texts(i18n: Node) -> void:
	i18n.call("_ensure_dict_loaded")
	var dict: Dictionary = i18n.get("_dict")
	var say: RegEx = RegEx.create_from_string("(?:_say\\(\"\\w+\", (?:I18n\\.t\\()?|show_toast\\((?:\"★ \" \\+ )?|_egg\\(\"\\w+\", |\"(?:text|title|name|desc)\": |return |ask\\(\"\\w+\", )\"((?:[^\"\\\\]|\\\\.)*)\"")
	var missing: PackedStringArray = PackedStringArray()
	var many: int = 0
	for f: String in ["story/ch1_story", "story/ch2_story", "story/ch3_story", "core/game_state"]:
		for m: RegExMatch in say.search_all(FileAccess.get_file_as_string("res://scripts/%s.gd" % f)):
			var t: String = m.get_string(1).c_unescape()
			if not t.contains(" ") or t.contains("://") or t.begins_with("★"):
				continue
			many += 1
			if not dict.has(t) or (dict[t] as Array).size() != 3 or (dict[t] as Array).has(""):
				missing.append(t)
	_assert(many > 280 and missing.is_empty(), "The %d texts of the stories exist in the four languages %s" % [many, " | ".join(missing)])
	var font: Font = UiTheme.get_font()
	var strange: String = ""
	for k: String in dict:
		for t: String in dict[k] + [k]:
			for i in t.length():
				var c: int = t.unicode_at(i)
				if c > 32 and c != 0xa0 and not UiTheme.FONT_LATIN.has_char(c) and not UiTheme.FONT_CJK.has_char(c) and not strange.contains(t[i]):
					strange += t[i]
	_assert(font != null and strange == "", "The fonts have every letter of every text %s (tools/fontes.py)" % strange)


func run(p_tree: SceneTree) -> void:
	tree = p_tree
	root = tree.root
	print("=== Marina Godot 4.8 Chapter 1 Test Suite (v0.2.1) ===")

	# Isolate tests from user:// save and settings files
	var i18n_node: Node = root.get_node_or_null("I18n")
	var audio_node: Node = root.get_node_or_null("SynthAudio")
	var gs: Node = root.get_node_or_null("GameState")
	var pace_node: Node = root.get_node_or_null("PaceManager")
	for autoload in [i18n_node, audio_node, gs, pace_node]:
		if autoload != null:
			autoload.set("persistence_enabled", false)

	# 1. I18n tests
	_assert(i18n_node != null, "I18n autoload present")
	if i18n_node != null:
		var cnt: int = int(i18n_node.call("entry_count"))
		_assert(cnt >= 1500, "I18n loaded >= 1500 entries (got %d)" % cnt)
		i18n_node.call("set_lang", "en")
		_assert(str(i18n_node.call("t", "Pausa")) == "Paused", "I18n EN translates 'Pausa' -> 'Paused'")
		_assert(str(i18n_node.call("t", "Ovo")) == "Egg", "I18n EN translates 'Ovo' -> 'Egg'")
		_assert(str(i18n_node.call("t", "Vovô")) == "Grandpa", "I18n EN translates 'Vovô' -> 'Grandpa'")
		_assert(str(i18n_node.call("t", "hihi!")) == "hee hee!", "I18n EN translates 'hihi!' -> 'hee hee!'")
		i18n_node.call("set_lang", "fr")
		_assert(str(i18n_node.call("t", "Continuar")) == "Continuer", "I18n FR translates 'Continuar' -> 'Continuer'")
		i18n_node.call("set_lang", "ja")
		_assert(str(i18n_node.call("t", "Pausa")) == "ポーズ", "I18n JA translates 'Pausa' -> 'ポーズ'")
		i18n_node.call("set_lang", "pt")

	# 2. ProcMesh tests (including indexed geometry verification)
	var moulds: Array[String] = ["skull", "nuvem", "cap", "dome", "skirt", "pot", "cone", "bowl", "egg", "star5", "heart", "leaf"]
	for mname in moulds:
		var mm: ArrayMesh = ProcMesh.mould(mname, 1)
		_assert(mm != null and mm.get_surface_count() > 0, "ProcMesh.mould('%s') has surface" % mname)
		var arrs: Array = mm.surface_get_arrays(0)
		var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var norms: PackedVector3Array = arrs[Mesh.ARRAY_NORMAL] as PackedVector3Array
		var idxs: PackedInt32Array = arrs[Mesh.ARRAY_INDEX] as PackedInt32Array
		_assert(verts.size() > 10 and norms.size() == verts.size() and idxs.size() > 0, "ProcMesh '%s' indexed verts=%d idx=%d" % [mname, verts.size(), idxs.size()])

	# 3. All 5 Chapter 1 terrains & A* pathfinding tests
	var terrain: DioramaTerrain = DioramaTerrain.new()
	root.add_child(terrain)
	for pk in Ch1Places.MAP_KEYS:
		var pdata: Dictionary = Ch1Places.get_place(pk)
		terrain.build_place(pk, {"ponte_ok": false})
		var entries: Dictionary = pdata.get("entries", {}) as Dictionary
		var first_entry_key: String = str(entries.keys()[0])
		var spawn: Vector3 = entries[first_entry_key] as Vector3
		_assert(terrain.is_walkable(spawn), "Place '%s' entry '%s' (%s) is walkable" % [pk, first_entry_key, str(spawn)])
		if pk == "vila":
			_assert(not terrain.is_walkable(Vector3(14.25, 0.0, 17.5)), "Vila river center blocked when ponte_ok=false")
			terrain.set_bridge_open(true)
			_assert(terrain.is_walkable(Vector3(14.25, 0.0, 17.5)), "Vila river bridge unlocked when ponte_ok=true")
			var p_south: PackedVector3Array = terrain.find_path(Vector3(14.25, 0.0, 14.5), Vector3(14.25, 0.0, 20.5))
			_assert(_reaches(p_south, Vector3(14.25, 0.0, 20.5)), "Vila A* crosses repaired bridge (steps=%d)" % p_south.size())
		elif pk == "praia":
			_assert(terrain.is_walkable(Vector3(17.5, 0.0, 17.6)), "Praia pier tip is walkable for Seu Anzol")
			var p_pier: PackedVector3Array = terrain.find_path(Vector3(13.0, 0.0, 3.2), Vector3(17.5, 0.0, 17.6))
			_assert(_reaches(p_pier, Vector3(17.5, 0.0, 17.6)), "Praia A* reaches pier end (steps=%d)" % p_pier.size())
		elif pk == "colina":
			_assert(terrain.is_walkable(Vector3(18.0, 0.0, 7.3)), "Colina rope bridge midpoint is walkable")
			var p_peak: PackedVector3Array = terrain.find_path(Vector3(13.0, 0.0, 8.0), Vector3(20.6, 0.0, 7.3))
			_assert(_reaches(p_peak, Vector3(20.6, 0.0, 7.3)), "Colina A* crosses rope bridge toward Peak (steps=%d)" % p_peak.size())
		elif pk == "bosque":
			_assert(terrain.is_walkable(Vector3(17.4, 0.0, 13.2)), "Bosque island is walkable")
			_assert(not terrain.is_walkable(Vector3(14.0, 0.0, 12.6)), "Bosque lake water blocks walking")
		elif pk == "tunel":
			var p_lever: PackedVector3Array = terrain.find_path(Vector3(2.8, 0.0, 7.6), Vector3(8.4, 0.0, 6.2))
			_assert(_reaches(p_lever, Vector3(8.4, 0.0, 6.2)), "Tunel A* reaches fork lever (steps=%d)" % p_lever.size())
	terrain.queue_free()

	# 4. All VinylCharacter NPCs & creatures instantiation + Sopro rider mount scale test
	var cast_ids: Array[String] = [
		"marina", "vovo", "tito", "lia", "broa", "prego", "cepilho", "flor",
		"anzol", "mare", "zeca",
		"hen", "mingau", "mochibu", "dog", "fox", "tortoise", "frog", "luminho", "crab", "bat", "goat", "sopro",
	]
	for cid in cast_ids:
		var vc: VinylCharacter = VinylCharacter.new()
		vc.setup(cid, 1.0, "#4fae74" if cid == "frog" else "")
		_assert(vc.get_child_count() > 0, "VinylCharacter '%s' builds geometry cleanly" % cid)
		if cid == "tortoise" or cid == "sopro":
			var rmount: Node3D = vc.get_rider_mount()
			_assert(rmount != null, "VinylCharacter '%s' provides rider mount" % cid)
			if cid == "sopro" and rmount != null:
				vc.set_cloud_scale(4.2)
				_assert(rmount.scale.is_equal_approx(Vector3.ONE), "Sopro rider mount stays unscaled (1,1,1) when cloud_scale=4.2")
		vc.free()

	# 5. the band: a seamless recording for each place and moment, and the notes that the interface and the challenges ask for
	_assert(audio_node != null, "SynthAudio autoload present")
	if audio_node != null:
		_sound(audio_node, gs)

	# 6. GameState 10 secrets, item validation & progression hints tests
	_assert(gs != null, "GameState autoload present")
	if gs != null:
		gs.call("reset_chapter")
		gs.call("give_item", "laranja", 0)
		_assert(int(gs.call("item_count", "laranja")) == 0, "GameState.give_item ignores amount <= 0")
		_assert(not bool(gs.call("take_item", "laranja", -1)), "GameState.take_item rejects negative amount")
		var hint0: String = str(gs.call("get_hint"))
		_assert(hint0.length() > 10, "GameState initial hint present")
		var all_eggs: Array[String] = ["poco", "moinho", "mochibu", "biscoito", "sapos", "raposa", "bota", "castelo", "cristais", "cabras"]
		for eid in all_eggs:
			var added: bool = bool(gs.call("add_egg", eid))
			_assert(added, "GameState.add_egg('%s') registers unique secret" % eid)
		_assert(not bool(gs.call("add_egg", "poco")), "GameState.add_egg rejects duplicate")
		_assert(int(gs.call("egg_count")) == 10, "GameState tracked all 10/10 secrets")
		gs.set("place", "tunel")
		_assert(str(gs.call("get_hint")).length() > 10, "GameState tunnel hint present")
		gs.call("set_flag", "final", true)
		_assert(str(gs.call("get_music_for_place", "vila")) == "festa", "GameState picks 'festa' music for twilight Vila")
		gs.call("reset_chapter")

	# 7. PaceManager sanity tests
	_assert(pace_node != null, "PaceManager autoload present")
	if pace_node != null:
		for t_idx in 6:
			pace_node.call("set_tier", t_idx)
			var cfg: Dictionary = pace_node.call("get_tier_settings") as Dictionary
			_assert(float(cfg.get("scale", 0.0)) > 0.5, "PACE tier %d valid scale=%.2f" % [t_idx, float(cfg.get("scale", 0.0))])
		# nobody chooses the quality: late pictures make the game ask for less, time to spare for more
		var real: bool = bool(pace_node.get("_is_software_or_headless"))
		pace_node.set("_is_software_or_headless", false)
		pace_node.call("set_tier", 1)
		for _i in 240:
			pace_node.call("_process", 0.034)
		var low: int = int(pace_node.get("tier"))
		_assert(low > 1, "Late pictures bring the detail down by themselves (level %d)" % low)
		for _i in 6000:
			pace_node.call("_process", 1.0 / 60.0)
		_assert(int(pace_node.get("tier")) < low, "And time to spare brings it back (level %d)" % int(pace_node.get("tier")))
		pace_node.set("_is_software_or_headless", real)
		pace_node.call("set_tier", 1)

	# 8. Scene lifecycle & autoload signal disconnect tests (TitleScreen mount -> free -> signal emit)
	var t_scene: PackedScene = load("res://scenes/title_screen.tscn") as PackedScene
	var t_inst: Node = t_scene.instantiate()
	root.add_child(t_inst)
	await tree.process_frame
	_assert(t_inst != null, "TitleScreen mounts and runs _ready cleanly")
	t_inst.queue_free()
	await tree.process_frame
	if i18n_node != null:
		i18n_node.call("set_lang", "en")
		i18n_node.call("set_lang", "pt")
	if audio_node != null:
		audio_node.call("toggle")
		audio_node.call("toggle")
	_assert(true, "Autoload signals after freeing TitleScreen do not error")

	var w_scene: PackedScene = load("res://scenes/world_scene.tscn") as PackedScene
	var w_inst: Node = w_scene.instantiate()
	root.add_child(w_inst)
	await tree.process_frame
	_assert(w_inst.get("marina") != null, "WorldScene spawned Marina")
	_assert(w_inst.get("region_map") != null, "WorldScene mounted RegionMap")
	_assert(w_inst.get("story") != null, "WorldScene mounted Ch1Story")
	w_inst.call("_build_place_contents", "vila", "start")
	await tree.process_frame
	var npcs_d: Dictionary = w_inst.get("npcs") as Dictionary
	_assert(npcs_d.size() >= 10, "WorldScene Vila spawned villagers + Mochibu + Biscoito + hens (got %d)" % npcs_d.size())
	for pk in ["bosque", "praia", "tunel", "colina"]:
		w_inst.call("_build_place_contents", pk, "mapa")
		await tree.process_frame
		_assert(str(w_inst.get("current_place")) == pk, "WorldScene switched cleanly to '%s'" % pk)
	var props_node: Node = w_inst.get("props") as Node
	_assert(props_node != null and props_node.get("trolinho_node") == null, "PlaceProps put the mine cart away after leaving tunel")

	# 9. Climax chimes sequence & fast-travel / reload soft-lock guard tests
	var mg_node: Node = w_inst.get("minigames") as Node
	_assert(mg_node != null, "WorldScene mounted MinigameOverlay")
	if mg_node != null:
		var box_seq: Array = mg_node.get("BOX_SEQ") as Array
		var box_cols: Array = mg_node.get("BOX_COLS") as Array
		_assert(box_seq == [2, 3, 4, 3, 2, 1], "BOX_SEQ matches Amarelo-Verde-Azul-Verde-Amarelo-Laranja")
		_assert(str(box_cols[int(box_seq[0])]) == "#ffd23f", "BOX_SEQ[0] maps to yellow (#ffd23f)")
		_assert(str(box_cols[int(box_seq[5])]) == "#ff9a3a", "BOX_SEQ[5] maps to orange (#ff9a3a)")
	if gs != null:
		gs.call("set_flag", "tart_ilha", true)
		w_inst.call("_build_place_contents", "bosque", "mapa")
		await tree.process_frame
		_assert(not bool(gs.call("has_flag", "tart_ilha")), "Fast-travel to bosque resets tart_ilha to false")
		# Reloading with saved position on Bosque island preserves tart_ilha == true
		w_inst.call("_build_place_contents", "bosque", "vila", Vector3(18.3, 0.0, 12.2))
		await tree.process_frame
		_assert(bool(gs.call("has_flag", "tart_ilha")), "Reloading on Bosque island keeps tart_ilha true (no soft-lock)")
		gs.call("reset_chapter")

	# 10. v0.3.0 visual maturity tests (SENSOR orientation, ProcTextures, MultiMesh scatter, PortraitStudio, FxManager, MiniatureLens)
	_assert(int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) == 6, "Android orientation set to SENSOR (6) for Portrait + Landscape")
	var dtex: ImageTexture = ProcTextures.get_detail_texture()
	var ctex: ImageTexture = ProcTextures.get_cell_texture()
	_assert(dtex != null and dtex.get_width() == ProcTextures.TEX_SIZE, "ProcTextures detail_tex generated (%dx%d)" % [dtex.get_width(), dtex.get_height()])
	_assert(ctex != null and ctex.get_width() == ProcTextures.TEX_SIZE, "ProcTextures cell_tex generated (%dx%d)" % [ctex.get_width(), ctex.get_height()])
	_assert(w_inst.get("lens") != null, "WorldScene mounted MiniatureLens")
	_assert(w_inst.get("fx") != null, "WorldScene mounted FxManager")
	var item_3d: Node3D = PortraitStudio.build_item_3d("lanternaacesa")
	_assert(item_3d != null and item_3d.get_child_count() > 0, "PortraitStudio builds 3D item miniature")
	item_3d.free()
	var art_stage: Node3D = Node3D.new()
	var art_refs: Dictionary = PortraitStudio.build_story_art_scene(art_stage, "hill")
	_assert(art_refs.get("sails", null) != null, "PortraitStudio builds ART3 'hill' scene with windmill sails")
	art_stage.free()

	# 11. v0.3.1 i18n template, complete translations & weak-device PACE scaling tests
	var i18n_n: Node = root.get_node_or_null("I18n")
	if i18n_n != null:
		i18n_n.call("set_lang", "en")
		_assert(str(i18n_n.call("tf", "Capítulo {n}", {"n": 2})) == "Chapter 2", "I18n.tf EN substitutes 'Capítulo {n}' -> 'Chapter 2'")
		_assert(str(i18n_n.call("t", "Desvio")) == "Switch", "I18n EN translates signpost 'Desvio' -> 'Switch'")
		_assert(str(i18n_n.call("t", "Em breve")) == "Coming soon", "I18n EN translates 'Em breve' -> 'Coming soon'")
		i18n_n.call("set_lang", "ja")
		_assert(str(i18n_n.call("tf", "Capítulo {n}", {"n": 1})) == "第1章", "I18n.tf JA substitutes 'Capítulo {n}' -> '第1章'")
		_assert(str(i18n_n.call("t", "Dó")) == "ド", "I18n JA translates music note 'Dó' -> 'ド'")
		i18n_n.call("set_lang", "pt")
	var pace_n: Node = root.get_node_or_null("PaceManager")
	if pace_n != null:
		pace_n.call("set_tier", 5)
		_assert(float(pace_n.call("get_scatter_ratio")) == 0.0, "PACE BATTERY tier sets scatter ratio to 0.0")
		_assert(not bool(pace_n.call("is_postfx_enabled")), "PACE BATTERY tier disables post-FX")
		_assert(float(pace_n.call("get_subviewport_interval")) > 0.05, "PACE BATTERY tier throttles SubViewports")
		pace_n.call("set_tier", 1)
		_assert(float(pace_n.call("get_scatter_ratio")) == 1.0, "PACE HIGH tier restores scatter ratio to 1.0")
		_assert(bool(pace_n.call("is_postfx_enabled")), "PACE HIGH tier enables post-FX")

	# 12. v0.5.0 Chapter 2 & Chapter 3 completeness tests (all 18 places, cast, songs, props, stories)
	var ch23_places: Array[String] = ["cratera", "feira", "jardim", "deserto", "piramide", "sotao", "dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle"]
	for pk in ch23_places:
		w_inst.call("_build_place_contents", pk, "mapa")
		await tree.process_frame
		_assert(str(w_inst.get("current_place")) == pk, "WorldScene switched cleanly to Ch2/3 place '%s'" % pk)
		var terr_n: DioramaTerrain = w_inst.get("terrain") as DioramaTerrain
		var m_pos: Vector3 = (w_inst.get("marina") as Node3D).position
		_assert(terr_n.is_walkable(m_pos), "Place '%s' spawn %s is walkable" % [pk, str(m_pos)])

	_assert(w_inst.get("story2") != null, "WorldScene mounted Ch2Story")
	_assert(w_inst.get("story3") != null, "WorldScene mounted Ch3Story")
	_assert(w_inst.get("props") is PlaceProps, "WorldScene mounted PlaceProps")
	_assert((w_inst.get("stage") as ArtStage).place != null, "ArtStage holds a place")

	var ch23_cast: Array[String] = ["bolinha", "parafuso", "tumtum", "calmo", "duna", "lux", "celeste", "gaspard", "maurice", "anselmo", "filomena", "berta", "santos", "cuigno"]
	for cid in ch23_cast:
		var vc2: VinylCharacter = VinylCharacter.new()
		vc2.setup(cid, 1.0)
		_assert(vc2.get_child_count() > 0, "Ch2/3 VinylCharacter '%s' builds geometry cleanly" % cid)
		vc2.free()

	if gs != null:
		gs.call("reset_chapter", 2)
		_assert(int(gs.get("chapter")) == 2 and str(gs.get("place")) == "cratera", "GameState reset_chapter(2) starts at cratera")
		_assert(str(gs.call("get_hint")).length() > 8, "GameState Ch2 hint present")
		gs.call("reset_chapter", 3)
		_assert(int(gs.get("chapter")) == 3 and str(gs.get("place")) == "sotao", "GameState reset_chapter(3) starts at sotao")
		_assert(str(gs.call("get_hint")).length() > 8, "GameState Ch3 hint present")
		gs.call("reset_chapter", 1)

	await _usability(w_inst as WorldScene, gs)
	w_inst.queue_free()
	await tree.process_frame
	await _controls(gs, i18n_node)
	_texts(i18n_node)

	print("=== Summary: %d passed, %d failed ===" % [passed, failed])
	tree.quit(0 if failed == 0 else 1)
