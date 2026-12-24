class_name MinigameOverlay
extends Control
## The challenges: a little set lit by its own lamps, in front of the world gone soft. One listens (or looks) and then
## plays it back by touching the things themselves. The sets come from the studio (res://art/pages/set_*).

signal _completed(won: bool)

const BOX_NOTES: Array[int] = [60, 62, 64, 67, 69] # C, D, E, G, A -> [2,3,4,3,2,1] plays E-G-A-G-E-D
const BOX_COLS: Array[String] = ["#f0584c", "#ff9a3a", "#ffd23f", "#5cc552", "#4f8ff0"]
const BOX_SEQ: Array[int] = [2, 3, 4, 3, 2, 1]
const LUMINHOS: int = 5

## what each challenge is called, which notes it sings, how it goes, what its pieces are called (when the picture
## alone does not say it) and its own words for listening, playing, missing, going on and winning
const BEADS: float = 27.0          ## from one bead to the next
const GAMES: Dictionary = {
	"musicbox": {"title": "Caixinha de Música", "notes": BOX_NOTES, "rounds": [BOX_SEQ], "play": "Agora toque nas pedrinhas para lembrar", "bad": "Quase! Escute mais uma vez...", "good": "É essa a canção!"},
	"chimes": {"title": "Sinos de vento", "notes": BOX_NOTES, "rounds": [BOX_SEQ], "hear": "Escute a canção da caixinha...", "play": "Toque a canção da caixinha", "bad": "Fufufu! O vento embaralhou... de novo!", "good": "O vento parou para escutar!"},
	"frogs": {"title": "Coral dos sapos", "notes": [55, 60, 64, 67], "rounds": [[0, 1, 2], [2, 1, 0, 3], [0, 2, 1, 3, 2]], "names": ["Dó", "Sol", "Mi", "Ré"], "hear": "Escute o coral...", "play": "Sua vez de reger!", "bad": "Um sapo desafinou! De novo...", "next": "Croac! Mais uma!", "good": "Que coral!"},
	"cook": {"title": "Receita da Dona Broa", "notes": BOX_NOTES, "rounds": [[0, 1, 2], [0, 1, 2, 3], [0, 1, 2, 3, 4]], "names": ["Ovo", "Açúcar", "Leite", "Farinha", "Canela"], "hear": "Olhe a ordem...", "play": "Sua vez: na mesma ordem!", "bad": "Quase! A ordem é outra...", "next": "Isso! Agora o resto da massa...", "good": "Que cheirinho bom!", "eye": true},
	"rhythm": {"title": "O ritmo da Feira Funk", "notes": [55, 60, 62, 67], "rounds": [[0, 1, 2], [0, 2, 1, 3], [0, 1, 3, 2, 1]], "names": ["TUM", "TÁ", "BUM", "FUNK"], "hear": "Escute o Tum-Tum...", "bad": "Ops! De novo...", "good": "O groove voltou!"},
	"dance": {"title": "Passinho com a Vó Disco", "notes": [60, 64, 67, 72], "rounds": [[0, 2, 1, 3], [3, 1, 2, 0, 3]], "hear": "Olhe os passos da Vó Disco...", "play": "Dance igualzinho!", "bad": "Tropeçou! Mais uma vez...", "next": "Que gingado!", "good": "Rainha da pista!", "eye": true},
	"breathe": {"title": "Respirar com o Gigante", "notes": [55, 60, 64], "rounds": [[0, 1, 2], [0, 1, 2, 0, 1, 2]], "names": ["Inspira", "Segura", "Solta"], "eye": true},
	"dunes": {"title": "Dunas que cantam", "notes": BOX_NOTES, "rounds": [[0, 2, 4], [1, 3, 2, 0], [0, 2, 4, 3, 1]]},
	"floor": {"title": "Pista da Pirâmide", "notes": [57, 60, 64, 69], "rounds": [[0, 1, 2, 3], [3, 2, 0, 1, 3]], "eye": true},
	"crank": {"title": "Dar corda na Nave", "notes": [60, 64, 67, 72], "rounds": [[0, 1, 2, 3], [0, 1, 2, 3, 2, 3]], "good": "A caixinha cantou!"},
	"trunk": {"title": "O baú da Vovó Maria", "notes": [60, 62, 64, 67], "rounds": [[0, 1, 2, 3]], "names": ["Xale", "Cartas", "Fita", "Estojo"], "eye": true},
	"bochas": {"title": "Bochas na Place Dauphine", "notes": [58, 62, 65], "rounds": [[0, 2, 1], [2, 1, 2, 0]], "names": ["Perto", "Meio", "Alvo"], "eye": true},
	"bell_chimes": {"title": "Os sinos de Notre-Dame", "notes": [55, 59, 62, 67, 71], "rounds": [[0, 2, 4], [4, 3, 1, 2, 0]], "hear": "O colar canta...", "play": "Toque os sinos igual ao colar", "bad": "Quase! Escute de novo...", "next": "Isso! Tem mais...", "good": "A catedral inteira ouviu!"},
	"rings": {"title": "Argolas do Carrossel", "notes": [60, 64, 67, 72], "rounds": [[0, 1, 2], [2, 0, 3, 1]], "good": "Bravíssimo!", "eye": true},
	"paints": {"title": "O azul da hora azul", "notes": [60, 63, 67, 70], "rounds": [[0, 1, 2], [0, 2, 1, 3]], "names": ["Anil", "Cobalto", "Céu", "Luz"], "good": "A hora azul!", "eye": true},
	"varnish": {"title": "Envernizar o 14-bis", "notes": [60, 62, 64, 67], "rounds": [[0, 1, 2, 3], [3, 2, 1, 0]], "names": ["Asa E", "Centro", "Asa D", "Leme"], "good": "Lisinha que nem casca de besouro!", "eye": true},
	"watch": {"title": "Acertar o relógio de pulso", "notes": [60, 64, 67, 72], "rounds": [[0, 1, 2, 3], [0, 2, 1, 3, 0]], "names": ["12h", "3h", "6h", "9h"], "good": "Tique... taque... tique...", "eye": true},
	"cocos": {"title": "Os cocos que cantam", "notes": [48, 52, 57, 60, 64], "rounds": [[0, 2, 1], [3, 1, 4, 0], [4, 3, 2, 1, 0]], "hear": "Toc, toc... Escute os cocos!", "play": "Agora bata você!", "bad": "Esse canta diferente... De novo!", "next": "Isso! Mais um toque-toque...", "good": "Que orquestra!"},
	"frutas": {"title": "A banca da Dona Zefa", "notes": BOX_NOTES, "rounds": [[0, 2, 1], [3, 0, 4, 2], [1, 4, 0, 3, 2]], "names": ["Cajá", "Umbu", "Manga", "Cacau", "Banana"], "hear": "A freguesia pediu...", "play": "Separe na mesma ordem!", "bad": "Quase! A freguesia pediu outra coisa...", "next": "Isso! Chegou mais gente...", "good": "Que memória, minha flor!", "eye": true},
	"capoeira": {"title": "Roda de capoeira", "notes": [45, 50, 52, 57], "rounds": [[0, 3, 0], [0, 2, 3, 1], [0, 1, 2, 3, 0]], "names": ["Ginga", "Aú", "Meia-lua", "Esquiva"], "hear": "Olhe o Grilo...", "play": "Responda igualzinho!", "bad": "Caiu rindo! De novo...", "next": "Boa ginga! Mais uma...", "good": "Axé! Que jogo bonito!", "eye": true},
	# here the silences count too: after each beat, how many eighths until the next one
	"tambores": {"title": "Aula de tambor", "notes": [43, 62, 55, 67], "rounds": [[0, 0, 1, 1], [0, 2, 0, 2, 1], [0, 3, 1, 0, 3, 1, 1]], "gaps": [[2, 2, 1, 2], [2, 1, 2, 1, 2], [1, 1, 2, 1, 1, 1, 2]], "names": ["Surdo", "Repique", "Timbal", "Caixa"], "hear": "Escute o Mestre Tião...", "play": "Agora é o seu tambor!", "bad": "Virou outro ritmo! Escute de novo...", "next": "Isso! Agora mais gente na ladeira...", "good": "Olha a Marina no Olodum!"},
	"movel5": {"title": "O móbile da Tereza", "notes": BOX_NOTES, "rounds": [[2, 3, 4], [3, 2, 1], [2, 3, 4, 3, 2, 1]], "hear": "Escute a canção da mamãe...", "play": "Agora é com você, baixinho", "bad": "Quase! O móbile esqueceu de novo...", "next": "Ela parou para ouvir...", "good": "Shhh... Que canção bonita"},
	"jam": {"title": "Conversa de jazz", "notes": [62, 38, 60, 65, 69], "rounds": [[0, 2, 1], [0, 4, 3, 1], [1, 2, 0, 3, 4]], "names": ["Sax", "Contrabaixo", "Caixa", "Prato", "Escaleta"], "hear": "Escute: um fala, o outro responde...", "play": "Sua vez de responder!", "bad": "Falaram todos juntos! De novo...", "next": "Isso é conversa! Continua...", "good": "Achamos a última nota!"},
	"ervas": {"title": "As gavetas do Seu Basílio", "notes": [60, 62, 64, 67, 69, 72], "rounds": [[0, 2, 3], [4, 1, 5, 0], [3, 0, 2, 4, 1]], "names": ["Camomila", "Erva-doce", "Melissa", "Hortelã", "Lavanda", "Canela"], "hear": "Siga o nariz do Seu Basílio...", "play": "Abra na mesma ordem!", "bad": "Atchim! Essa não era...", "next": "Hmmm! Agora mais uma receita...", "good": "Que nariz, menina!", "eye": true},
	"blocos": {"title": "Castelo Impossível", "notes": BOX_NOTES, "rounds": [[0, 3, 1], [2, 4, 0, 3], [1, 0, 4, 2, 3], [4, 2, 1, 3, 0, 2]], "hear": "Olhe a ordem dos blocos...", "play": "Agora empilhe igual!", "bad": "Balançou! Olhe de novo...", "next": "Mais três andares!", "good": "Era só quase impossível!", "eye": true},
	"luminhos": {"title": "Lanterna de luminhos", "notes": [72, 74, 76, 79, 81], "rounds": []},
}

var _backdrop: Control
var _still: StillWorld
var _studio: PhotoStudio
var _picture: TextureRect
var _over: Control
var _head: PanelContainer
var _title_lbl: Label
var _status_lbl: Label
var _btn_replay: Button
var _btn_close: Button

var _active: bool = false
var _kind: String = "musicbox"
var _game: Dictionary = {}
var _art: StageArt
var _input_enabled: bool = false
var _rounds: Array = []
var _round_idx: int = 0
var _step: int = 0
var _misses: int = 0
var _idle: float = 0.0
var _marks: Array = []             ## the beads: the colour of each step already heard or played, and when
var _bursts: Array = []            ## [where, when, colour] of the last touches
var _bubbles: Array = []           ## [where, when, words]
var _hit_at: float = -9.0
var _run_token: int = 0
var _t: float = 0.0
var _lum: Array[Dictionary] = []
var _lum_caught: int = 0
var _lamp: MeshInstance3D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _sv_accum: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()
	add_to_group(Pilot.GROUP)
	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)
	PaceManager.quality_changed.connect(_on_quality_changed)
	_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())


func _exit_tree() -> void:
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(_tier: int, _cfg: Dictionary) -> void:
	if _studio != null:
		_studio.msaa_3d = PaceManager.get_subviewport_msaa()
		_studio.shadows = not PaceManager.is_low_power()
		_on_layout_changed(PaceManager.layout_info)          # other dots, other measures: the names stay under their pieces


func _build_ui() -> void:
	_backdrop = Control.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.visible = false
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.gui_input.connect(_on_touch)
	add_child(_backdrop)
	_still = StillWorld.new()
	_backdrop.add_child(_still)
	_studio = PhotoStudio.new()
	_studio.name = "SetStudio"
	add_child(_studio)
	_picture = TextureRect.new()
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_SCALE
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.material = PhotoStudio.over()
	_picture.texture = _studio.get_texture()
	_backdrop.add_child(_picture)
	_over = Control.new()
	_over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_over)
	_backdrop.add_child(_over)

	_head = PanelContainer.new()
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_head.add_theme_stylebox_override("panel", UiTheme.paper(22, 20, 7, 5))
	_backdrop.add_child(_head)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", -3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_head.add_child(v)
	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_title_lbl, UiTheme.COL_COCOA_SOFT, 13)
	v.add_child(_title_lbl)
	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_status_lbl, UiTheme.COL_CORAL, 19)
	v.add_child(_status_lbl)

	_btn_replay = Button.new()
	_btn_replay.custom_minimum_size = Vector2(0, 50)
	UiTheme.style_button(_btn_replay, UiTheme.COL_GOLD, UiTheme.COL_COCOA, 25, UiTheme.COL_GOLD_DARK, 2, 17, 0, 4)
	UiTheme.room_for_icon(_btn_replay, 52.0, 22.0)
	_btn_replay.pressed.connect(func() -> void:
		if _active and _kind != "luminhos" and (_input_enabled or _marks.is_empty()):
			SynthAudio.play_sfx("tap")
			_play_sequence()
	)
	_backdrop.add_child(_btn_replay)
	var ic: UiIcon = UiIcon.make("again", 25.0)
	ic.name = "Icon"
	ic.position = Vector2(17, 12)
	_btn_replay.add_child(ic)

	_btn_close = UiIcon.button("close", 46.0)
	_btn_close.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_finish(false)
	)
	_backdrop.add_child(_btn_close)


# ---------- where everything goes ----------
func _view() -> Vector2:
	return PaceManager.layout_info.get("size", Vector2(411, 914)) as Vector2


func _dots() -> float:
	var win: Vector2 = Vector2(get_window().size) if is_inside_tree() else Vector2.ZERO
	var d: float = clampf(win.x / maxf(1.0, _view().x), 1.0, 4.0) if win.x > 0.0 else 1.0
	return d * PaceManager.world_scale(win)


func _on_layout_changed(_info: Dictionary) -> void:
	if not _active or _art == null:
		return
	var sz: Vector2 = _view()
	var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
	var top: float = float(ins.get("top", 0.0))
	var low: float = float(ins.get("bottom", 0.0))
	var right: float = float(ins.get("right", 0.0))
	var lying: bool = sz.x > sz.y
	var d: float = _dots()
	var dots: Vector2 = (sz * d).floor()
	_studio.open(Vector2i(maxi(8, int(dots.x)), maxi(8, int(dots.y))))
	var free: Rect2 = _area()
	_studio.place_set(dots, Rect2(free.position * d, free.size * d))
	_btn_close.position = Vector2(sz.x - right - 58.0, top + 12.0)
	_btn_replay.reset_size()
	_btn_replay.position = Vector2(sz.x - right - _btn_replay.size.x - 16.0, sz.y - low - 72.0) if lying else Vector2((sz.x - _btn_replay.size.x) * 0.5, sz.y - low - 92.0)
	_place_head()
	# a picture of another size is empty until it is taken again
	_studio.render_target_update_mode = SubViewport.UPDATE_ONCE if PaceManager.get_subviewport_interval() > 0.0 else SubViewport.UPDATE_ALWAYS


## what is left for the set between the words, the beads and the button, in points
func _area() -> Rect2:
	var sz: Vector2 = _view()
	var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
	var top: float = float(ins.get("top", 0.0))
	var low: float = float(ins.get("bottom", 0.0)) + (18.0 if _game.has("names") else 4.0)
	if sz.x > sz.y:
		return Rect2(188.0, top + 72.0, sz.x - 376.0, sz.y - top - low - 80.0)
	return Rect2(12.0, top + 178.0, sz.x - 24.0, sz.y - top - low - 178.0 - 104.0)


## the beads that count the notes: under the words, or in the corner when there is no height to spare
func _bead(k: int, many: int) -> Vector2:
	var sz: Vector2 = _view()
	if sz.x > sz.y:
		var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
		return Vector2(float(ins.get("left", 0.0)) + 34.0 + float(k) * BEADS, float(ins.get("top", 0.0)) + 36.0)
	return Vector2(sz.x * 0.5 + (float(k) - float(many - 1) * 0.5) * BEADS, _head.position.y + _head.size.y + 24.0)


func _place_head() -> void:
	var sz: Vector2 = _view()
	var top: float = float((PaceManager.layout_info.get("safe_insets", {}) as Dictionary).get("top", 0.0))
	# lying down, the beads are in the corner and the words keep clear of them
	var beads: int = LUMINHOS if _kind == "luminhos" else ((_rounds[_round_idx] as Array).size() if _round_idx < _rounds.size() else 5)
	var most: float = sz.x - (2.0 * (46.0 + float(beads) * BEADS) if sz.x > sz.y else 60.0)
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	_status_lbl.custom_minimum_size.x = 0.0
	if UiTheme.get_font().get_string_size(_status_lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > most - 44.0:
		_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_status_lbl.custom_minimum_size.x = most - 44.0
	_head.reset_size()
	_head.position = Vector2(roundf((sz.x - _head.size.x) * 0.5), top + (10.0 if sz.x > sz.y else 70.0))


func _say(words: String, joy: bool = false) -> void:
	_status_lbl.text = I18n.t(words)
	_head.add_theme_stylebox_override("panel", UiTheme.paper(22, 20, 7, 5, Color("#ffe58a") if joy else UiTheme.COL_CREAM))
	_place_head()
	if is_inside_tree():
		_place_head.call_deferred()
		_head.pivot_offset = _head.size * 0.5
		_head.scale = Vector2(1.08, 1.08)
		_head.create_tween().tween_property(_head, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ---------- opening and closing ----------
func is_open() -> bool:
	return _active


func play_musicbox() -> bool:
	return await _start_memory("musicbox")


func play_cook() -> bool:
	return await _start_memory("cook")


func play_frogs() -> bool:
	return await _start_memory("frogs")


func play_chimes() -> bool:
	return await _start_memory("chimes")


# Chapter 2
func play_rhythm() -> bool:
	return await _start_memory("rhythm")


func play_dance() -> bool:
	return await _start_memory("dance")


func play_breathe() -> bool:
	return await _start_memory("breathe")


func play_dunes() -> bool:
	return await _start_memory("dunes")


func play_floor() -> bool:
	return await _start_memory("floor")


func play_crank() -> bool:
	return await _start_memory("crank")


# Chapter 3
func play_trunk() -> bool:
	return await _start_memory("trunk")


func play_bochas() -> bool:
	return await _start_memory("bochas")


func play_bell_chimes() -> bool:
	return await _start_memory("bell_chimes")


func play_rings() -> bool:
	return await _start_memory("rings")


func play_paints() -> bool:
	return await _start_memory("paints")


func play_varnish() -> bool:
	return await _start_memory("varnish")


func play_watch() -> bool:
	return await _start_memory("watch")


# Chapter 4
func play_cocos() -> bool:
	return await _start_memory("cocos")


func play_frutas() -> bool:
	return await _start_memory("frutas")


func play_capoeira() -> bool:
	return await _start_memory("capoeira")


func play_tambores() -> bool:
	return await _start_memory("tambores")


# ----------------------------------------------------------------- chapter 5
## The mobile over the cot, played very softly: the baby is listening.
func play_movel5() -> bool:
	return await _start_memory("movel5")


## A conversation in jazz: one speaks, another answers.
func play_jam() -> bool:
	return await _start_memory("jam")


## The drawers of Seu Basílio, each one with its own scent.
func play_ervas() -> bool:
	return await _start_memory("ervas")


## The Impossible Castle, one brick over the other.
func play_blocos() -> bool:
	return await _start_memory("blocos")


func _open_set(kind: String) -> void:
	_active = true
	_run_token += 1
	_kind = kind
	_game = GAMES[kind]
	_art = load("res://art/pages/set_%s.res" % kind) as StageArt
	_rounds = _game["rounds"]
	_round_idx = 0
	_step = 0
	_misses = 0
	_idle = 0.0
	_marks.clear()
	_bursts.clear()
	_bubbles.clear()
	_input_enabled = false
	_title_lbl.text = I18n.t(str(_game["title"]))
	_btn_replay.visible = kind != "luminhos"
	(_btn_replay.get_node("Icon") as UiIcon).kind = "eye" if bool(_game.get("eye", false)) else "again"
	_btn_replay.text = I18n.t("Ver de novo" if bool(_game.get("eye", false)) else "Ouvir de novo")
	SynthAudio.hush(true)
	var world: Node = get_parent()
	_still.take(Color(_art.veil, 0.6))
	var place: Dictionary = {}
	var st: ArtStage = world.get("stage") as ArtStage if world != null else null
	if st != null:
		place = st.light
	_studio.show_set(_art, _view(), place, _area())
	_on_layout_changed(PaceManager.layout_info)
	_backdrop.visible = true
	_picture.pivot_offset = _view() * Vector2(0.5, 0.62)
	_picture.scale = Vector2(0.9, 0.9)
	_picture.modulate.a = 0.0
	var tw: Tween = _picture.create_tween().set_parallel(true)
	tw.tween_property(_picture, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_picture, "modulate:a", 1.0, 0.2)


func _finish(won: bool) -> void:
	if not _active:
		return
	_active = false
	_run_token += 1
	_backdrop.visible = false
	_studio.close()
	_still.wake()
	_lum.clear()
	_lamp = null
	SynthAudio.hush(false)
	_completed.emit(won)


# ---------- listen, then play it back ----------
func _start_memory(kind: String) -> bool:
	_open_set(kind)
	if kind == "chimes":
		_say(str(_game["play"]))
		_input_enabled = true
	else:
		_play_sequence()
	var won: bool = await _completed
	return won


func _wait(sec: float) -> bool:
	var tok: int = _run_token
	await get_tree().create_timer(sec).timeout
	return tok == _run_token and _active


func _color(k: int) -> Color:
	return _art.colors[k] if _art != null and k < _art.colors.size() else Color(BOX_COLS[k % BOX_COLS.size()])


## who plays each challenge: [player, how far from the written note, how strong]. A list inside the list: one for each piece
const VOICES: Dictionary = {
	"musicbox": [["bell", 12, 0.62], ["kal", 0, 0.34]],
	"chimes": [["bell", 0, 0.85], ["bell", 12, 0.16], ["kal", -12, 0.22]],
	"frogs": [["wah", 0, 1.68], ["reed", 0, 1.26], ["rub", 0, 0.71]],
	"cook": [[["wood", 16, 0.39], ["kal", 0, 0.58]], [["shaker", 0, 0.94], ["bell", 0, 0.39]], [["drip", 0, 0.62], ["ep", 0, 0.47]], [["whisper", 0, 0.7], ["rub", 0, 0.58]], [["shaker", 0, 0.78], ["harp", 0, 0.43], ["bell", 12, 0.16]]],
	"rhythm": [[["kick2", 0, 0.86], ["fbass", -24, 0.29]], [["snare", 0, 0.94], ["fbass", -24, 0.22]], [["tom", 0, 0.58], ["fbass", -24, 0.29]], [["prato", 0, 0.86], ["clap", 0, 0.58], ["fbass", -24, 0.29]]],
	"dance": [[["fbass", -24, 0.39], ["ep", 0, 0.3], ["kick2", 0, 0.39]], [["fbass", -24, 0.39], ["ep", 0, 0.3], ["clap", 0, 0.39]], [["fbass", -24, 0.39], ["ep", 0, 0.3], ["kick2", 0, 0.39]], [["fbass", -24, 0.39], ["ep", 0, 0.3], ["clap", 0, 0.39]]],
	"breathe": [["whisper", 0, 1.9], ["str", 0, 1.33], ["vox", 0, 0.57], ["bell", 12, 0.38]],
	"dunes": [["bell", 0, 0.7], ["kal", -12, 0.4], ["vox", -12, 0.5]],
	"floor": [["ep", 12, 0.4], ["ep", 0, 0.22], ["clap", 0, 0.18]],
	"crank": [["bell", 12, 0.54], ["kal", 0, 0.31], ["ep", -12, 0.14]],
	"trunk": [["harp", 0, 0.7], ["bell", 12, 0.35]],
	"bochas": [["wood", -7, 0.56], ["pan", 0, 0.35], ["kal", 12, 0.17]],
	"bell_chimes": [["bell", 0, 0.77], ["bell", 12, 0.26], ["pan", -12, 0.26]],
	"rings": [["bell", 12, 0.5], ["vibe", 0, 0.5], ["kal", 0, 0.3]],
	"paints": [["drip", 0, 0.7], ["kal", 0, 0.5], ["vibe", 0, 0.4]],
	"varnish": [["swish", 0, 1.2], ["rub", 0, 0.7], ["pan", 0, 0.25]],
	"watch": [["rim", 0, 0.7], ["wood", 12, 0.4], ["bell", 12, 0.4], ["pno", 0, 0.4]],
	"cocos": [["wood", 0, 0.75], ["tom", 0, 0.5], ["kal", 0, 0.3]],
	"frutas": [["kal", 0, 0.6], ["pan", 0, 0.35], ["wood", 12, 0.2]],
	"capoeira": [["kal", 0, 0.9], ["shaker", 0, 0.6], ["clap", 0, 0.3]],
	"movel5": [["bell", 12, 0.5], ["kal", 0, 0.3], ["vibe", 0, 0.25]],
	"jam": [[["sax", 0, 1.0]], [["cbaixo", 0, 1.1]], [["snare", 0, 0.7], ["rim", 0, 0.3]], [["prato", 0, 0.55], ["hat", 0, 0.4]], [["reed", 0, 0.95]]],
	"ervas": [["wood", 0, 0.4], ["vibe", 0, 0.55], ["whisper", 0, 0.35]],
	"blocos": [["wood", 0, 0.6], ["kal", 0, 0.5], ["rub", 12, 0.25]],
	"tambores": [[["kick2", 0, 1.0], ["tom", 0, 0.8]], [["snare", 0, 0.45], ["rim", 0, 0.8]], [["tom", 7, 0.9], ["wood", 0, 0.35]], [["snare", 0, 0.8], ["shaker", 0, 0.7]]],
}


func _sound(k: int) -> void:
	var note: int = int((_game["notes"] as Array)[k])
	var who: Array = VOICES.get(_kind, VOICES["musicbox"])
	if (who[0] as Array)[0] is Array:
		who = who[k]
	for q: Array in who:
		SynthAudio.play_note(q[0], note + int(q[1]), q[2])


func _strike(k: int) -> void:
	_sound(k)
	_hit_at = _t
	_studio.light_piece(k)
	_bursts.append([k, _t, _color(k)])
	if _bursts.size() > 6:
		_bursts.pop_front()


func _play_sequence() -> void:
	_run_token += 1
	_input_enabled = false
	_step = 0
	_marks.clear()
	_say(str(_game.get("hear", "Olhe a ordem..." if bool(_game.get("eye", false)) else "Escute...")))
	if not await _wait(0.75):
		return
	var seq: Array = _rounds[_round_idx] as Array
	var gaps: Array = (_game["gaps"] as Array)[_round_idx] if _game.has("gaps") else []
	for k in seq.size():
		_marks.append([_color(int(seq[k])), _t])
		_strike(int(seq[k]))
		if not await _wait(0.62 if gaps.is_empty() else EIGHTH * float(gaps[k])):
			return
	if not await _wait(0.25):
		return
	_marks.clear()
	_say(str(_game.get("play", "Sua vez!")))
	_input_enabled = true
	_idle = 0.0


func _on_touch(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT or not _active:
		return
	_backdrop.accept_event()
	if _kind == "luminhos":
		_touch_luminho(mb.position)
		return
	if not _input_enabled:
		return
	var d: float = _dots()
	var px: float = _studio.scale_of_table() / d
	var best: int = -1
	var near: float = 1.45
	for k in _art.pieces:
		var a: Vector2 = _studio.spot(k) / d
		var r: float = maxf(34.0, _art.spots[k].w * px)
		var off: Vector2 = (mb.position - a).abs()
		var far: float = maxf(off.x, maxf(0.0, off.y - _art.tall[k] * px)) if _art.tall[k] > 0.0 else off.length()
		if far / r < near:
			near = far / r
			best = k
	if best >= 0:
		_on_pad_pressed(best)


# ---------- without a finger ----------
func pilot_level() -> int:
	return 45 if _active else 0


## the pieces of the set (or the luminhos, wherever they are flying now), the button to hear it again, the way out
func pilot_choices() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not _backdrop.visible or _art == null:
		return out
	var d: float = _dots()
	if _kind == "luminhos":
		for i in _lum.size():
			var l: Dictionary = _lum[i]
			if float(l["caught"]) < 0.0 and l["at"] != Vector3.ZERO:
				var at: Vector2 = _studio.on_screen(l["at"]) / d
				out.append({"id": "l%d" % i, "rect": Rect2(at - Vector2(23, 23), Vector2(46, 46)), "press": _touch_luminho.bind(at), "main": i == 2})
	else:
		var px: float = _studio.scale_of_table() / d
		for k in _art.pieces:
			var c: Vector2 = _studio.spot(k) / d
			var r: float = maxf(22.0, _art.spots[k].w * px * 0.92)
			var half: Vector2 = Vector2(r, maxf(r, _art.tall[k] * px + r * 0.6 if _art.tall[k] > 0.0 else r))
			out.append({"id": "p%d" % k, "rect": Rect2(c - half, half * 2.0), "press": _on_pad_pressed.bind(k), "main": k == _art.pieces / 2, "dim": not _input_enabled})
	out.append_array(Pilot.buttons([_btn_replay, _btn_close]))
	return out


func pilot_back() -> void:
	if _backdrop.visible:
		_btn_close.pressed.emit()


func _on_pad_pressed(idx: int) -> void:
	if not _active or not _input_enabled:
		return
	_idle = 0.0
	_strike(idx)
	var seq: Array = _rounds[_round_idx] as Array
	if idx == int(seq[_step]):
		_marks.append([_color(idx), _t])
		_step += 1
		if _step < seq.size():
			return
		_input_enabled = false
		_misses = 0
		var last: bool = _round_idx + 1 >= _rounds.size()
		if not await _wait(0.25):
			return
		SynthAudio.play_sfx("item" if last else "ok")
		_say(str(_game.get("good", "Muito bem!")) if last else str(_game.get("next", "Muito bem!")), true)
		if last and _kind == "tambores":
			if not await _groove():
				return
		elif last:
			_party()
		if not await _wait(1.5 if last else 1.0):
			return
		_round_idx += 1
		if last:
			_finish(true)
		else:
			_play_sequence()
	else:
		_input_enabled = false
		_misses += 1
		if not await _wait(0.2):
			return
		_say(str(_game.get("bad", "Tente de novo!")))
		SynthAudio.play_sfx("bad")
		if not await _wait(1.1):
			return
		_play_sequence()


## the four drums together, two bars of samba-reggae: this is what she has been learning
const GROOVE: Array[String] = ["X...X...X...X.X.", "..XX..X...XX..XX", "X..X..X.X..X..X.", ".X.X.X.X.X.X.XXX"]
const EIGHTH: float = 0.36                  ## seconds from one eighth to the next when the master shows how it goes


func _groove() -> bool:
	if not await _wait(0.35):
		return false
	for step in 32:
		for k in 4:
			if GROOVE[k][step % 16] == "X":
				_strike(k)
		if not await _wait(0.145):
			return false
	_strike(0)
	return true


## everything lights up once, from one side to the other
func _party() -> void:
	for k in _art.pieces:
		get_tree().create_timer(0.1 * float(k) + 0.1).timeout.connect(func() -> void:
			if _active:
				_hit_at = _t
				_studio.light_piece(k)
				_bursts.append([k, _t, _color(k)])
		)


# ---------- the luminhos: they come close, they flee laughing, and in the end they lend their light ----------
func play_luminhos() -> bool:
	_open_set("luminhos")
	_lum_caught = 0
	_lum.clear()
	_lamp = ToyModels.item("lanterna")
	_lamp.scale = Vector3.ONE * 1.9
	_lamp.position = Vector3(0.0, 0.42, 1.25)
	_studio.add_to_set(_lamp)
	for i in 6:
		var c: VinylCharacter = VinylCharacter.new()
		c.in_studio = true
		c.setup("luminho", float(i) * 1.7)
		c.rotation.y = PI * 0.25          # they were drawn looking at the camera of the world
		c.target_yaw = c.rotation.y
		c.scale = Vector3.ONE * 1.9
		_studio.add_to_set(c)
		_lum.append({"who": c, "home": Vector3(-1.15 + 0.46 * float(i), 1.35 + 0.62 * float((i * 2) % 3), 0.75 + 0.2 * float(i % 2)), "ph": float(i) * 1.3, "at": Vector3.ZERO, "caught": -1.0})
	_say("Toque nos luminhos, bem de levinho")
	var won: bool = await _completed
	return won


func _touch_luminho(p: Vector2) -> void:
	if _lum_caught >= LUMINHOS:
		return
	var d: float = _dots()
	var best: Dictionary = {}
	var near: float = 54.0
	for l in _lum:
		if float(l["caught"]) < 0.0:
			var a: Vector2 = _studio.on_screen(l["at"]) / d
			if a.distance_to(p) < near:
				near = a.distance_to(p)
				best = l
	if best.is_empty():
		return
	if _lum_caught < 4 and _rng.randf() < 0.25:
		# a giggle, and it is somewhere else
		SynthAudio.play_sfx("pop")
		_bubbles.append([_studio.on_screen(best["at"]) / d, _t, I18n.t("hihi!")])
		var h: Vector3 = best["home"]
		best["home"] = Vector3(clampf(-h.x + _rng.randf_range(-0.3, 0.3), -1.2, 1.2), clampf(h.y + _rng.randf_range(-0.6, 0.6), 1.2, 2.9), h.z)
		return
	best["caught"] = _t
	_lum_caught += 1
	_marks.append([Color("#dfff9a"), _t])
	SynthAudio.play_sfx("catch")
	SynthAudio.play_note("bell", int((_game["notes"] as Array)[_lum_caught - 1]), 0.5)
	if _lum_caught == 1:
		_say("Bem de levinho...")
	if _lum_caught >= LUMINHOS:
		_input_enabled = false
		if not await _wait(0.65):
			return
		var lit: MeshInstance3D = ToyModels.item("lanternaacesa")
		lit.transform = _lamp.transform
		_studio.add_to_set(lit)
		_lamp.visible = false
		for l in _lum:
			if float(l["caught"]) >= 0.0:
				(l["who"] as Node3D).visible = false
		var tw: Tween = lit.create_tween()
		tw.tween_property(lit, "scale", Vector3.ONE * 2.5, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(lit, "scale", Vector3.ONE * 2.1, 0.3)
		SynthAudio.play_sfx("item")
		_say("Muito bem!", true)
		if await _wait(1.4):
			_finish(true)


func _fly(delta: float) -> void:
	for l in _lum:
		var c: Node3D = l["who"]
		var ph: float = l["ph"]
		var to: Vector3 = l["home"] + Vector3(sin(_t * 0.9 + ph) * 0.24, sin(_t * 1.7 + ph * 2.0) * 0.14, cos(_t * 0.7 + ph) * 0.16)
		if float(l["caught"]) >= 0.0:
			var u: float = minf(1.0, (_t - float(l["caught"])) / 0.5)
			var a: float = _t * 2.6 + ph
			to = Vector3(0.0, 0.62, 1.25) + Vector3(cos(a) * 0.13, sin(_t * 3.0 + ph) * 0.12, sin(a) * 0.13)
			c.scale = Vector3.ONE * lerpf(1.9, 0.75, u)
			l["at"] = (l["at"] as Vector3).lerp(to, 1.0 - exp(-delta * (4.0 + u * 14.0)))
		elif l["at"] == Vector3.ZERO:
			l["at"] = to
		else:
			l["at"] = (l["at"] as Vector3).lerp(to, 1.0 - exp(-delta * 5.0))
		c.position = l["at"]


# ---------- what is drawn over the set ----------
func _process(delta: float) -> void:
	if not _active:
		return
	_t += delta
	_idle += delta
	var since: float = _t - _hit_at
	if _studio.lit >= 0:
		if since > 0.36:
			_studio.light_piece(-1)
		else:
			_studio.swell(_studio.lit, 1.0 + 0.1 * sin(minf(1.0, since / 0.3) * PI))
	if _kind == "luminhos":
		_fly(delta)
	_over.queue_redraw()
	var iv: float = PaceManager.get_subviewport_interval()
	if iv > 0.0:
		_sv_accum += delta
		if _sv_accum >= iv or since < 0.05:
			_sv_accum = 0.0
			_studio.render_target_update_mode = SubViewport.UPDATE_ONCE


func _draw_over() -> void:
	if not _active or _art == null:
		return
	var d: float = _dots()
	var px: float = _studio.scale_of_table() / d
	var f: Font = UiTheme.get_font()
	# the beads: how far the tune has gone
	var many: int = LUMINHOS if _kind == "luminhos" else ((_rounds[_round_idx] as Array).size() if _round_idx < _rounds.size() else _marks.size())
	for k in many:
		var p: Vector2 = _bead(k, many)
		var on: bool = k < _marks.size()
		var r: float = 8.5 * (1.0 + (0.55 * maxf(0.0, 1.0 - (_t - float(_marks[k][1])) * 4.0) if on else 0.0))
		_over.draw_circle(p + Vector2(0, 2), r + 2.5, Color(0.08, 0.04, 0.12, 0.35), true, -1.0, true)
		_over.draw_circle(p, r + 2.5, UiTheme.COL_CREAM, true, -1.0, true)
		_over.draw_circle(p, r, _marks[k][0] if on else Color("#6d5a80"), true, -1.0, true)
		if on:
			_over.draw_circle(p + Vector2(-r * 0.3, -r * 0.35), r * 0.28, Color(1, 1, 1, 0.75), true, -1.0, true)
	# the names of the pieces that need one
	var names: Array = _game.get("names", [])
	for k in mini(names.size(), _art.pieces):
		var q: Vector4 = _art.spots[k]
		var p: Vector2 = _studio.on_screen(Vector3(q.x, maxf(0.0, q.y - q.w * 0.6), q.z + q.w * 0.5)) / d + Vector2(0, 15.0)
		var s: String = I18n.t(str(names[k]))
		var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 17.0
		var box: Rect2 = Rect2(roundf(p.x - w * 0.5), roundf(p.y - 11.0), roundf(w), 22.0)
		var hot: bool = _studio.lit == k
		_over.draw_style_box(UiTheme.box(_color(k).lerp(Color.WHITE, 0.35) if hot else UiTheme.COL_CREAM, 11, _color(k), 2, 0, 0, 3), box)
		_over.draw_string(f, Vector2(box.position.x, box.position.y + 15.6), s, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 13, UiTheme.COL_COCOA)
	# where a finger has just been
	for b: Array in _bursts:
		var u: float = (_t - float(b[1])) / 0.5
		if u < 0.0 or u >= 1.0:
			continue
		var c: Vector2 = _studio.spot(int(b[0])) / d
		var r: float = maxf(26.0, _art.spots[int(b[0])].w * px)
		var col: Color = b[2]
		_over.draw_arc(c, r * (0.75 + u * 0.85), 0.0, TAU, 44, Color(col.lerp(Color.WHITE, 0.45), (1.0 - u) * 0.9), 5.0 * (1.0 - u) + 1.0, true)
		for k in 6:
			var a: float = float(k) / 6.0 * TAU + float(b[1])
			var s: float = 8.0 * (1.0 - u)
			_over.draw_colored_polygon(UiIcon.star(c + Vector2(cos(a), sin(a)) * r * (0.9 + u * 0.9), s, s * 0.45, a), Color(1.0, 0.95, 0.7, 1.0 - u))
	# forgotten? the next one glows by itself
	if _input_enabled and _kind != "luminhos" and (_misses >= 2 and _idle > 1.4 or _idle > 9.0):
		var k: int = int((_rounds[_round_idx] as Array)[_step])
		var c: Vector2 = _studio.spot(k) / d
		var r: float = maxf(26.0, _art.spots[k].w * px)
		_over.draw_arc(c, r * (1.0 + 0.08 * sin(_t * 6.0)), 0.0, TAU, 44, Color(1.0, 0.95, 0.65, 0.55 + 0.4 * sin(_t * 6.0)), 4.0, true)
	for b: Array in _bubbles:
		var u: float = (_t - float(b[1])) / 0.9
		if u < 0.0 or u >= 1.0:
			continue
		var s: String = b[2]
		var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 22.0
		var p: Vector2 = (b[0] as Vector2) + Vector2(-w * 0.5, -44.0 - u * 22.0)
		_over.draw_style_box(UiTheme.paper(14, 0, 0, 3), Rect2(p, Vector2(w, 29.0)))
		_over.draw_string(f, p + Vector2(0, 20), s, HORIZONTAL_ALIGNMENT_CENTER, w, 16, UiTheme.COL_CORAL)
