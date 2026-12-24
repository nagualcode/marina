extends Control
## The scenes of the little films of the store, one at a time, so that the engine can record them picture by picture with their sound:
## godot --path . --write-movie /tmp/x.avi --fixed-fps 30 --resolution 1920x1080 res://tools/loja/filme.tscn -- scene=livro lang=pt [tier=1]
## tools/loja/filmes.sh records them all and joins them.

var _o: Dictionary = {}
var w: WorldScene
var _layer: CanvasLayer


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	for a in OS.get_cmdline_user_args():
		_o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	SynthAudio.set_enabled(true)
	I18n.set_lang(str(_o.get("lang", "pt")))
	var win: Vector2i = get_window().size
	PaceManager.forced_dots = float(mini(win.x, win.y)) / float(_o.get("points", 430 if win.x > win.y else 393))
	PaceManager.refresh_layout()
	PaceManager.set_tier(int(_o.get("tier", 1)))
	_layer = CanvasLayer.new()
	_layer.layer = 90
	add_child(_layer)
	await call("_" + str(_o.get("scene", "livro")))
	# the picture ends here; the sound goes on for a moment under the next scene
	print("CORTA %d" % Engine.get_process_frames())
	await _wait(0.6)
	get_tree().quit()


func _wait(seconds: float) -> void:
	for _i in int(round(seconds * 30.0)):
		await get_tree().process_frame


## the song from a moment on, as soon as it is there
func _song(id: String, from: float) -> void:
	SynthAudio.play_song(id)
	for _i in 200:
		var d: AudioStreamPlayer = SynthAudio._decks[SynthAudio._deck]
		if SynthAudio._asked == "" and d.playing:
			d.seek(from)
			return
		await get_tree().process_frame


## a place with nobody touching it. What comes before "ação" is cut out by filmes.sh: it only settles
func _place(ch: int, place: String, flags: Array, at: Vector3, song: String, from: float, hud: bool = false) -> void:
	GameState.reset_chapter(ch)
	for f: String in ["intro_seen", "intro2", "intro3", "intro4", "intro5"] + Ch1Places.ALL_KEYS.map(func(k: String) -> String: return "viu_" + k) + flags:
		GameState.flags[f] = true
	for k: String in Ch1Places.ALL_KEYS:
		GameState.seen_places[k] = true
	GameState.place = place
	GameState.entry_key = "mapa"
	GameState.player_pos = at
	w = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate() as WorldScene
	add_child(w)
	await get_tree().process_frame
	w.hud.visible = hud
	w.hud._toast_timer = 0.0
	SynthAudio.stop_song()
	await _wait(1.6)
	await _song(song, from)


func _action() -> void:
	print("AÇÃO %d" % Engine.get_process_frames())


## the camera goes from one look to another, slowly: [where, how near]
func _glide(a: Array, b: Array, seconds: float) -> void:
	var r: DioramaCamera = w.camera_rig
	r.set_process(false)
	var n: int = int(round(seconds * 30.0))
	for k in n:
		var u: float = float(k) / float(maxi(1, n - 1))
		u = u * u * (3.0 - 2.0 * u)
		r._s = r.base_scale() * exp(lerpf(log(float(a[1])), log(float(b[1])), u))
		r._c = DioramaCamera.flat((a[0] as Vector3).lerp(b[0], u) + Vector3(0.0, 0.6, 0.0))
		r._limit()
		r._apply()
		await get_tree().process_frame


func _look(a: Array) -> void:
	await _glide(a, a, 0.04)


# ---------- the scenes ----------
## the book: the cover, and then the pages of the five chapters
func _livro() -> void:
	TitleScreen.open_at = 0
	var t: TitleScreen = (load("res://scenes/title_screen.tscn") as PackedScene).instantiate() as TitleScreen
	add_child(t)
	await _wait(1.2)
	await _song("title", 0.1)
	_action()
	await _wait(1.3)
	for n in range(1, 6):
		t.turn_to(n)
		await _wait(1.12 if n < 5 else 1.5)


func _vila() -> void:
	await _place(1, "vila", [], Vector3(12.2, 0.0, 10.2), "vila", 8.0)
	await _look([Vector3(12.6, 0.0, 9.8), 0.95])
	_action()
	w._walk_to(Vector3(16.4, 0.0, 12.6))
	await _glide([Vector3(12.6, 0.0, 9.8), 0.95], [Vector3(15.2, 0.0, 11.2), 0.70], 3.6)


func _praia() -> void:
	await _place(1, "praia", [], Vector3(14.6, 0.0, 7.6), "praia", 8.0)
	await _look([Vector3(16.6, 0.0, 8.0), 0.66])
	_action()
	w._walk_to(Vector3(19.8, 0.0, 7.6))
	await _glide([Vector3(16.6, 0.0, 8.0), 0.66], [Vector3(20.6, 0.0, 6.8), 0.72], 3.6)


func _pista() -> void:
	await _place(2, "piramide", ["festa", "cap2"], Vector3(12.4, 0.0, 12.6), "piramide", 32.0)
	w.marina.mode = "dance"
	var wide: bool = get_window().size.x > get_window().size.y
	var from: Array = [Vector3(14.6, 0.0, 9.4), 0.95] if wide else [Vector3(14.0, 0.0, 10.0), 0.70]
	await _look(from)
	_action()
	await _glide(from, [Vector3(13.0, 0.0, 11.2), 0.62] if wide else [Vector3(12.9, 0.0, 11.3), 0.54], 3.8)


func _feira() -> void:
	await _place(2, "feira", ["groove"], Vector3(12.4, 0.0, 9.6), "feira", 16.0)
	w.marina.mode = "dance"
	await _look([Vector3(12.4, 0.0, 9.8), 0.95])
	_action()
	await _glide([Vector3(12.4, 0.0, 9.8), 0.95], [Vector3(13.6, 0.0, 9.4), 0.62], 3.8)


func _festa() -> void:
	await _place(4, "pelourinho", ["festa", "viu_festa", "medalha", "prova_ok"], Vector3(10.2, 0.0, 13.8), "olodum", 24.0)
	w.story4._everybody("dance")
	w.marina.mode = "drum"
	await _look([Vector3(10.0, 0.0, 14.2), 0.98])
	_action()
	await _glide([Vector3(10.0, 0.0, 14.2), 0.98], [Vector3(10.6, 0.0, 11.4), 0.56], 3.8)


func _praca() -> void:
	await _place(5, "praca", ["berco5", "movel5", "lista5", "jam5"], Vector3(9.4, 0.0, 11.6), "praca", 20.0)
	await _look([Vector3(9.0, 0.0, 8.0), 1.0])
	_action()
	await _glide([Vector3(9.0, 0.0, 8.0), 1.0], [Vector3(10.6, 0.0, 10.2), 0.64], 3.8)


func _rua() -> void:
	await _place(5, "rua", ["berco5", "movel5", "lista5"], Vector3(8.6, 0.0, 5.0), "rua", 12.0)
	await _look([Vector3(9.6, 0.0, 6.4), 0.62])
	_action()
	w._walk_to(Vector3(13.6, 0.0, 5.4))
	await _glide([Vector3(9.6, 0.0, 6.4), 0.62], [Vector3(13.0, 0.0, 6.6), 0.62], 3.6)


## the challenge: the trio plays, and she answers
func _desafio() -> void:
	await _place(5, "praca", ["berco5", "movel5", "lista5", "lola5"], Vector3(9.4, 0.0, 11.6), "", 0.0, true)
	var g: MinigameOverlay = w.minigames
	g._start_memory("jam")
	_action()
	var played: int = 0
	for k in int(5.4 * 30.0):
		await get_tree().process_frame
		if g._input_enabled and k % 13 == 0 and played < 8:
			played += 1
			var piece: int = int((g._rounds[g._round_idx] as Array)[g._step])
			var e: InputEventMouseButton = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = true
			e.position = g._studio.spot(piece) / g._dots()
			g._backdrop.gui_input.emit(e)


## a picture of the book as big as the screen: what is painted there is alive
func _page(art_id: String, scale: float, at: Vector2, eye_foot: bool = true) -> PhotoStudio:
	var stage: ArtStage = ArtStage.new()
	add_child(stage)
	var dots: Vector2 = Vector2(get_window().size)
	var s: PhotoStudio = PhotoStudio.new()
	s.open(Vector2i(dots))
	s.msaa_3d = Viewport.MSAA_4X
	s.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(s)
	var art: StageArt = load("res://art/pages/%s.res" % art_id) as StageArt
	s.show_page(art, dots)
	if scale > 0.0:
		s._aim_lamp(Vector3(0.0, 0.62, 0.0), 2.6)
		s.frame(dots, dots.y * scale, dots.x * at.x, dots.y * at.y, art.eye, 11.0)
	var r: TextureRect = TextureRect.new()
	r.texture = s.get_texture()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(r)
	return s


func _voo() -> void:
	var s: PhotoStudio = _page("aurora", 0.44, Vector2(0.60, 0.84))
	var dots: Vector2 = Vector2(s.size)
	await _wait(1.2)
	await _song("voo3", 14.0)
	_action()
	# the camera comes nearer while they fly by
	for k in 114:
		var u: float = float(k) / 113.0
		u = u * u * (3.0 - 2.0 * u)
		s.frame(dots, dots.y * lerpf(0.44, 0.56, u), dots.x * lerpf(0.60, 0.47, u), dots.y * lerpf(0.84, 0.885, u), s.art.eye, 11.0)
		await get_tree().process_frame


## the end: the cover without its book, the name and where it lives
func _fim() -> void:
	var size_now: Vector2 = get_viewport_rect().size
	var wide: bool = size_now.x > size_now.y
	_page("capa", 0.489 if wide else 0.0, Vector2(0.70, 0.90))
	var arte: GDScript = load("res://tools/loja/arte.gd") as GDScript
	var name_box: Control = Control.new()
	add_child(name_box)
	(arte.new() as Control).call("_name", name_box, Rect2(Vector2(size_now.x * 0.035, size_now.y * 0.12), Vector2(size_now.x * 0.44, size_now.y * 0.58)) if wide else Rect2(Vector2(size_now.x * 0.07, size_now.y * 0.07), Vector2(size_now.x * 0.86, size_now.y * 0.22)))
	var url: Label = Label.new()
	url.text = "jardimsonoro.com/marina"
	var px: int = int(size_now.y * (0.040 if wide else 0.024))
	var middle: Vector2 = size_now * (Vector2(0.255, 0.40) if wide else Vector2(0.5, 0.18))
	UiTheme.style_label(url, UiTheme.COL_COCOA, px)
	add_child(url)
	url.position = Vector2(middle.x - UiTheme.get_font().get_string_size(url.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x * 0.5, size_now.y * (0.72 if wide else 0.325))
	name_box.modulate.a = 0.0
	url.modulate.a = 0.0
	await _wait(1.2)
	await _song("title", 24.0)
	_action()
	name_box.pivot_offset = middle
	name_box.scale = Vector2.ONE * 0.8
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(name_box, "modulate:a", 1.0, 0.25).set_delay(0.25)
	tw.tween_property(name_box, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.25)
	tw.tween_property(url, "modulate:a", 1.0, 0.5).set_delay(1.1)
	await _wait(4.4)
