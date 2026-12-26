class_name TitleScreen
extends Control
## The game opens as a picture book lying on a picnic cloth: the cover, one page for each chapter, and a last, quiet page
## that says who made it and for whom. Markers at the top go straight to a chapter. A finger drags the page and it turns
## after it; the arrows and the shoulders of a joystick turn it too. Lying down one sees two pages at a time.

## the chapters: their name, their picture (art/pages), the colour of their marker, and what is told before one goes in
const CHAPTERS: Dictionary = {
	1: ["A gatinha e o vento", "colina", "#ee4f3f", "Na casa do Vovô João, o vento levou a Safira para passear. Por onde anda uma gatinha que segue o vento?"],
	2: ["O sonho das estrelas", "voo", "#7c4ec8", "A nave caiu num planeta esquisito, dançante e cheio de amigos. Faltam quatro peças para voltar para casa!"],
	3: ["O colar do tempo", "aurora", "#2f7a62", "Um colar no baú da Vovó Maria leva a Marina para a Paris de 1906. Será que um inventor conserta o tempo?"],
	4: ["O mar da Bahia", "chegada4", "#0d8aa2", "Seis picolés, uma prova no mar e os tambores do Olodum. Depois, é só achar o caminho do aeroporto..."],
	5: ["O dia dos cochichos", "casa5", "#e8862e", "A Tereza chora, os blocos se espalham e todo mundo anda cochichando. O que será que ninguém conta para a Marina?"],
}
const LAST: int = 6                       ## the page with the names
const COVER_ART: String = "capa"
const LAST_ART: String = "natal"
const LAST_COLOUR: String = "#c9748c"
const SITE: String = "https://jardimsonoro.com/marina"
const SITE_NAME: String = "jardimsonoro.com/marina"
const PRIVACY: String = "https://jardimsonoro.com/marina/policy/"   ## the stores ask for it inside the app too
const CLOTH: Color = Color("#d8463a")     ## what the covers are bound in
const PAPER: Color = Color("#fff9ed")
const TAB: float = 46.0                   ## how much of the markers one sees
const OVER: Vector2 = Vector2(8.0, 7.0)   ## how much the covers stand out around the pages
const TURN: float = 0.62                  ## seconds
## the pictures of the book, photographed beforehand (tools/photos/paginas.gd): how high each of them is for how wide. Whatever
## shape a page has, its picture is a piece of the photograph
const PICTURES: Dictionary = {"capa": 2.1, "colina": 1.47, "voo": 1.47, "aurora": 1.47, "chegada4": 1.47, "casa5": 1.47, "natal": 1.47}
const WIDE: float = 960.0                 ## dots
const WORLD: String = "res://scenes/world_scene.tscn"
const CALM: float = 0.9                   ## seconds without a finger or a key: then the game gets the rest ready

static var open_at: int = 0               ## who comes back from a chapter finds the book open there

var _at: int = 0
var _lying: bool = false                  ## two pages
var _page: Vector2 = Vector2(340, 560)
var _top: float = 100.0
var _t: float = 0.0
var _launching: bool = false

var _table: ColorRect
var _photo: TextureRect
var _book: Control                        ## its origin is where the pages are sewn, at the top
var _boards: Control
var _tabs: Array[BookTab] = []
var _pages: Control
var _shade: Control
var _leaves: Control
var _prev: Button
var _next: Button
var _shield: Control                      ## while a page turns nobody presses what is written on it
var _btn_sound: Button
var _btn_lang: Button
var _right: Control = null
var _left: Control = null
var _open: float = 0.0                    ## 0: closed, in the middle; 1: open
var _photos: Dictionary = {}             ## the photographs at hand, and those on their way (null)
var _studio: SubViewport = null           ## where the picture of the page one is looking at comes alive (PhotoStudio)
var _alive: String = ""                   ## which one it is
var _calm: float = 0.0                    ## how long nobody has touched anything
var _warm: WarmUp = null
var _drawn: int = 0                       ## how many pictures of the finished book there have been

var _turn: Dictionary = {}                ## the page that is turning
var _then: int = -1                       ## the page asked for meanwhile
var _press: Vector2 = Vector2.INF
var _drag: float = 0.0
var _speed: float = 0.0
var _song_at: float = -1.0

var _ask: Control
var _ask_title: Label
var _ask_body: Label
var _ask_yes: Button
var _ask_no: Button
var _asked: Callable = Callable()
var _langs: Control
var _lang_btns: Array[Button] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	add_to_group(Pilot.GROUP)
	PaceManager.layout_changed.connect(_on_layout_changed)
	PaceManager.quality_changed.connect(_on_quality_changed)
	I18n.language_changed.connect(_on_language_changed)
	SynthAudio.sound_toggled.connect(_on_sound_toggled)
	_at = clampi(open_at, 0, LAST)
	_open = 1.0 if _at > 0 else 0.0
	_on_sound_toggled(SynthAudio.enabled)
	_measure()
	_show_now()
	SynthAudio.play_song(_song_of(_at))
	RenderingServer.frame_post_draw.connect(func() -> void: print("Marina: abertura na tela em %d ms" % Time.get_ticks_msec()), CONNECT_ONE_SHOT)


func _exit_tree() -> void:
	PaceManager.calm(self, false)
	for q: Array in [[PaceManager.layout_changed, _on_layout_changed], [PaceManager.quality_changed, _on_quality_changed], [I18n.language_changed, _on_language_changed], [SynthAudio.sound_toggled, _on_sound_toggled]]:
		if (q[0] as Signal).is_connected(q[1]):
			(q[0] as Signal).disconnect(q[1])


# ---------- what never changes ----------
func _build() -> void:
	_photo = TextureRect.new()
	_photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_SCALE
	_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/ui/table.gdshader")
	_photo.material = m
	add_child(_photo)

	_book = _layer(self)
	_boards = _layer(_book)
	_boards.draw.connect(_draw_boards)
	for n in LAST + 1:
		var b: BookTab = BookTab.new()
		b.number = n
		b.sign_of = "home" if n == 0 else ("heart" if n == LAST else "")
		b.colour = CLOTH if n == 0 else Color(LAST_COLOUR if n == LAST else str(CHAPTERS[n][2]))
		b.pressed.connect(func() -> void:
			if n != _at or not _turn.is_empty():
				turn_to(n)
			else:
				SynthAudio.play_sfx("tick"))
		_book.add_child(b)
		_tabs.append(b)
	_pages = _layer(_book)
	_shade = _layer(_book)
	_shade.draw.connect(_draw_shade)
	_prev = _arrow(-1)
	_next = _arrow(1)
	_leaves = _layer(_book)

	_shield = Control.new()
	_shield.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shield.visible = false
	add_child(_shield)

	_btn_sound = UiIcon.button("sound", 44.0)
	_btn_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap"))
	add_child(_btn_sound)
	_btn_lang = Button.new()
	_btn_lang.custom_minimum_size = Vector2(52, 44)
	UiTheme.style_button(_btn_lang, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 22, Color.WHITE, 3, 17, 10, 0)
	_btn_lang.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_langs.visible = true
		UiTheme.pop_in(_langs.get_node("Middle/Card") as Control))
	add_child(_btn_lang)
	_build_languages()
	_build_question()


func _layer(to: Node) -> Control:
	var c: Control = Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(c)
	return c


func _arrow(way: int) -> Button:
	var b: Button = UiIcon.button("play", 42.0, UiTheme.COL_CREAM_SOFT)
	var i: UiIcon = b.get_node("Icon") as UiIcon
	if way < 0:
		i.pivot_offset = i.size * 0.5
		i.scale.x = -1.0
	b.pressed.connect(func() -> void: turn_to(_at + way))
	_book.add_child(b)
	return b


## a card in the middle, with the rest of the screen darker: touching outside it means no
func _modal() -> Control:
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.18, 0.12, 0.16, 0.5)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.visible = false
	back.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			pilot_back())
	add_child(back)
	var mid: CenterContainer = CenterContainer.new()
	mid.name = "Middle"
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.add_child(mid)
	var card: PanelContainer = PanelContainer.new()
	card.name = "Card"
	card.add_theme_stylebox_override("panel", UiTheme.paper(28, 20, 18, 7))
	mid.add_child(card)
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "V"
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)
	return back


func _build_languages() -> void:
	_langs = _modal()
	var v: VBoxContainer = _langs.get_node("Middle/Card/V") as VBoxContainer
	for code: String in I18n.LANGS:
		var b: Button = Button.new()
		b.text = str(I18n.LANG_LABELS[code])
		b.custom_minimum_size = Vector2(220, 50)
		b.pressed.connect(func() -> void:
			SynthAudio.play_sfx("tap")
			_langs.visible = false
			I18n.set_lang(code))
		v.add_child(b)
		_lang_btns.append(b)


func _build_question() -> void:
	_ask = _modal()
	var v: VBoxContainer = _ask.get_node("Middle/Card/V") as VBoxContainer
	_ask_title = Label.new()
	_ask_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_ask_title, UiTheme.COL_COCOA, 24)
	v.add_child(_ask_title)
	_ask_body = Label.new()
	_ask_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ask_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ask_body.custom_minimum_size = Vector2(300, 0)
	UiTheme.style_label(_ask_body, UiTheme.COL_COCOA_SOFT, 17)
	v.add_child(_ask_body)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	_ask_yes = Button.new()
	_ask_yes.custom_minimum_size = Vector2(138, 48)
	UiTheme.style_button(_ask_yes, UiTheme.COL_CORAL, Color.WHITE, 24, UiTheme.COL_CORAL_DARK, 2, 17)
	_ask_yes.pressed.connect(func() -> void:
		_ask.visible = false
		_asked.call())
	row.add_child(_ask_yes)
	_ask_no = Button.new()
	_ask_no.custom_minimum_size = Vector2(110, 48)
	UiTheme.style_button(_ask_no, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 24, Color("#e8d4bc"), 2, 17)
	_ask_no.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_ask.visible = false)
	row.add_child(_ask_no)


func _question(title: String, body: String, yes: String, no: String, what: Callable) -> void:
	SynthAudio.play_sfx("tap")
	_ask_title.text = title
	_ask_body.text = body
	_ask_yes.text = yes
	_ask_no.text = no
	_asked = what
	_ask.visible = true
	UiTheme.pop_in(_ask.get_node("Middle/Card") as Control)


# ---------- without a finger ----------
func pilot_level() -> int:
	if _launching:
		return 0
	return 21 if _ask.visible else (22 if _langs.visible else 10)


func pilot_choices() -> Array[Dictionary]:
	if _ask.visible:
		return Pilot.buttons([_ask_yes, _ask_no], _ask_no)
	if _langs.visible:
		return Pilot.buttons(_lang_btns, _lang_btns[I18n.LANGS.find(I18n.lang)])
	if not _turn.is_empty():
		return []
	var mine: Array = _right.get_meta("buttons", []) as Array if _right != null else []
	var out: Array[Dictionary] = Pilot.buttons(mine, mine[0] if not mine.is_empty() else null)
	for c in out:
		c["row"] = "page"
	for c in Pilot.buttons([_btn_lang] + _tabs + [_btn_sound]):
		c["row"] = "top"
		out.append(c)
	return out


func pilot_side(way: Vector2i) -> bool:
	if way.x == 0 or _ask.visible or _langs.visible or Pilot.row() == "top":
		return false
	return _turn_by(way.x)


func pilot_turn(way: int) -> void:
	if not _ask.visible and not _langs.visible:
		_turn_by(way)


func _turn_by(way: int) -> bool:
	var to: int = (_then if _then >= 0 else (int(_turn["to"]) if not _turn.is_empty() else _at)) + way
	if to < 0 or to > LAST:
		return false
	turn_to(to)
	return true


func pilot_back() -> void:
	if _ask.visible or _langs.visible:
		SynthAudio.play_sfx("tap")
		_ask.visible = false
		_langs.visible = false
	elif _at > 0:
		turn_to(0)
	elif OS.has_feature("android"):
		get_tree().quit()


# ---------- the room there is ----------
func _on_layout_changed(_info: Dictionary) -> void:
	_drop_turn()
	_measure()
	_show_now()


func _on_quality_changed(_tier: int, _cfg: Dictionary) -> void:
	if _alive != "" and not PaceManager.can_play():
		_rest_studio()


func _on_language_changed(_lang: String) -> void:
	_drop_turn()
	_show_now()


func _on_sound_toggled(_enabled: bool) -> void:
	(_btn_sound.get_node("Icon") as UiIcon).kind = "sound" if SynthAudio.enabled else "mute"


func _measure() -> void:
	var sz: Vector2 = get_viewport_rect().size
	var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
	var l: float = float(ins.get("left", 0.0)) + 12.0
	var r: float = sz.x - float(ins.get("right", 0.0)) - 12.0
	var t: float = float(ins.get("top", 0.0)) + 10.0
	var b: float = sz.y - float(ins.get("bottom", 0.0)) - 14.0
	_lying = sz.x > sz.y * 1.05
	if _lying:
		var room: Vector2 = Vector2((r - l - 2.0 * 62.0) * 0.5 - OVER.x, b - t - TAB - OVER.y)
		_page = Vector2(minf(minf(room.x, 540.0), room.y * 1.08), 0.0)
		_page.y = minf(room.y, _page.x * 1.32)
		_top = t + TAB + (b - t - TAB - OVER.y - _page.y) * 0.5
	else:
		var room: Vector2 = Vector2(r - l - OVER.x * 2.0, b - t - 50.0 - TAB - OVER.y)
		_page = Vector2(minf(room.x, 620.0), 0.0)
		_page.y = minf(room.y, _page.x * 2.0)
		_top = t + 50.0 + TAB + (room.y - _page.y) * 0.5
	_btn_lang.position = Vector2(l, t)
	_btn_lang.size = Vector2(52, 44)
	_btn_sound.position = Vector2(r - 44.0, t)
	var gap: float = 5.0
	var w: float = minf(48.0, (_page.x - 30.0) / float(LAST + 1) - gap)
	for n in _tabs.size():
		_tabs[n].position = Vector2(15.0 + float(n) * (w + gap), -TAB)
		_tabs[n].size = Vector2(w, TAB)
	_prev.position = Vector2(-_page.x + 12.0 if _lying else 12.0, _page.y - 54.0)
	_next.position = Vector2(_page.x - 54.0, _page.y - 54.0)
	_shade.position = Vector2(-_page.x if _lying else 0.0, 0.0)
	_shade.size = Vector2(_page.x * (2.0 if _lying else 1.0), _page.y)
	_shade.clip_contents = true
	_place()
	var photo: Texture2D = _picture_of_table(sz.x > sz.y)
	_photo.texture = photo
	var m: ShaderMaterial = _photo.material as ShaderMaterial
	var a: float = sz.x / maxf(1.0, sz.y)
	var p: float = float(photo.get_width()) / float(photo.get_height()) if photo != null else a
	m.set_shader_parameter("crop", Vector2(1.0, p / a) if a > p else Vector2(a / p, 1.0))
	m.set_shader_parameter("wide", a)


func _picture_of_table(wide: bool) -> Texture2D:
	var path: String = "res://art/tex/mesa_%s.webp" % ("l" if wide else "p")
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## the book slides from the middle to the side as it opens, when there is room for two pages
func _place() -> void:
	var sz: Vector2 = get_viewport_rect().size
	var x: float = sz.x * 0.5
	x += lerpf(-_page.x * 0.5, 0.0, _open) if _lying else -_page.x * 0.5
	_book.position = Vector2(roundf(x), roundf(_top))
	_boards.queue_redraw()


# ---------- the pages ----------
func _song_of(n: int) -> String:
	return ["title", "vila", "feira", "dauphine", "pelourinho", "praca", "title"][n]


func _art_of(n: int) -> String:
	return COVER_ART if n == 0 else (LAST_ART if n == LAST else str(CHAPTERS[n][1]))


## the book as it is now, without turning anything
func _show_now() -> void:
	for c: Node in _pages.get_children():
		_pages.remove_child(c)
		c.queue_free()
	_right = _make("cover" if _at == 0 else ("text" if _lying else "whole"), _at)
	_pages.add_child(_right)
	_left = null
	if _lying and _at > 0:
		_left = _make("art", _at)
		_left.position.x = -_page.x
		_pages.add_child(_left)
	_refresh_edges(true)
	_btn_lang.text = str(I18n.lang).to_upper()
	for i in I18n.LANGS.size():
		var on: bool = I18n.lang == I18n.LANGS[i]
		UiTheme.style_button(_lang_btns[i], UiTheme.COL_GOLD if on else UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 25, UiTheme.COL_GOLD_DARK if on else Color("#e8d4bc"), 2, 19, 12, 4)
	_rest_studio()
	_look_ahead()


func _refresh_edges(at_once: bool = false) -> void:
	for n in _tabs.size():
		_tabs[n].set_open(n == _at, at_once)
	_prev.visible = _at > 0
	_next.visible = _at > 0 and _at < LAST
	_boards.queue_redraw()


## kind: cover, whole (picture and words), art (only the picture), text (only the words)
func _make(kind: String, n: int) -> Control:
	var c: Control = _layer_free()
	c.size = _page
	c.set_meta("kind", kind)
	c.set_meta("buttons", [])
	if kind == "cover":
		_make_cover(c)
		return c
	c.draw.connect(_draw_paper.bind(c, kind == "art"))
	var pad: float = 13.0
	match kind:
		"art":
			_add_picture(c, n, Rect2(pad, pad, _page.x - pad * 2.0, _page.y - pad * 2.0))
			_add_stamp(c, n, Vector2(_page.x - pad - 18.0, pad + 16.0))
		"text":
			_add_words(c, n, Rect2(20.0, 14.0, _page.x - 38.0, _page.y - 24.0))
		"whole":
			var words: Control = _add_words(c, n, Rect2(18.0, 0.0, _page.x - 36.0, 0.0))
			var h: float = _height_of(words)
			var art: float = clampf(_page.y - h - pad - 22.0, 120.0, _page.x * 1.36)
			var spare: float = maxf(0.0, _page.y - h - pad - art - 20.0)
			_add_picture(c, n, Rect2(pad, pad, _page.x - pad * 2.0, art))
			_add_stamp(c, n, Vector2(_page.x - pad - 18.0, pad + 16.0))
			words.position = Vector2(18.0, pad + art + 10.0 + spare * 0.5)
			words.size = Vector2(_page.x - 36.0, h)
	return c


func _layer_free() -> Control:
	var c: Control = Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## a label that knows its height before it is on the screen: how much is left for the picture depends on it
func _label(text: String, px: int, col: Color, wide: float, least: int = 0, lead: int = 0) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.style_label(l, col, px)
	if least > 0:
		UiTheme.fit_text(l, px, wide, least)
		px = l.get_theme_font_size("font_size")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing", lead)
	var f: Font = UiTheme.get_font()
	var one: float = f.get_height(px)
	var all: float = f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, wide, px, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y
	var rows: int = maxi(1, roundi(all / one))
	l.custom_minimum_size = Vector2(wide, ceilf(float(rows) * one + float(rows - 1) * float(lead)))
	return l


func _add_words(c: Control, n: int, r: Rect2) -> Control:
	var v: VBoxContainer = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.position = r.position
	c.add_child(v)
	var low: bool = _lying and _page.y < 330.0
	var big: bool = _page.y > (400.0 if _lying else 690.0)
	v.add_theme_constant_override("separation", 5 if low else 8)
	var wide: float = r.size.x
	if n == LAST:
		_add_names(c, v, wide, low)
	else:
		var col: Color = Color(str(CHAPTERS[n][2]))
		v.add_child(_label(I18n.tf("Capítulo {n}", {"n": n}), 17 if big else 15, col, wide))
		v.add_child(_label(I18n.t(str(CHAPTERS[n][0])), 27 if low else (33 if big else 30), UiTheme.COL_COCOA, wide, 24))
		v.add_child(_label(I18n.t(str(CHAPTERS[n][3])), 16 if low else (20 if big else 18), UiTheme.COL_COCOA_SOFT, wide, 0, 1 if low else 3))
		var seen: Dictionary = GameState.peek(n)
		if not seen.is_empty():
			v.add_child(_stars(int(seen["eggs"])))
		v.add_child(_gap(2.0 if low else 6.0))
		v.add_child(_play_row(c, n, not seen.is_empty(), col))
	v.add_child(_gap(4.0 if low else (22.0 if _lying else 14.0)))
	if r.size.y > 0.0:
		v.size = r.size
	return v


## a column that is not on the screen yet says it has no height: this adds up what is in it
static func _height_of(v: Control) -> float:
	var h: float = 0.0
	for c: Node in v.get_children():
		h += maxf((c as Control).custom_minimum_size.y, (c as Control).get_combined_minimum_size().y)
	return h + float(maxi(0, v.get_child_count() - 1)) * float(v.get_theme_constant("separation"))


func _gap(h: float) -> Control:
	var g: Control = _layer_free()
	g.custom_minimum_size.y = h
	return g


func _stars(found: int) -> Control:
	var h: HBoxContainer = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 2)
	h.custom_minimum_size.y = 19.0
	for k in GameState.TOTAL_EGGS:
		h.add_child(UiIcon.make("star", 19.0, UiTheme.COL_GOLD if k < found else Color("#eadfcf")))
	return h


func _play_row(page: Control, n: int, saved: bool, col: Color) -> Control:
	var h: HBoxContainer = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 10)
	h.custom_minimum_size.y = 52.0
	var b: Button = Button.new()
	b.text = I18n.t("Continuar" if saved else "Começar")
	b.custom_minimum_size = Vector2(178, 52)
	UiTheme.style_button(b, col, Color.WHITE, 26, col.darkened(0.2), 2, 20, 18, 5)
	b.pressed.connect(func() -> void: _launch(n, not saved))
	h.add_child(b)
	var mine: Array = page.get_meta("buttons") as Array
	mine.append(b)
	if saved:
		var again: Button = UiIcon.button("restart", 48.0, UiTheme.COL_CREAM_SOFT)
		again.tooltip_text = I18n.t("Novo jogo")
		again.pressed.connect(func() -> void:
			_question(I18n.t("Começar de novo?"), I18n.tf("A aventura salva do Capítulo {n} será apagada.", {"n": n}), I18n.t("Sim, de novo"), I18n.t("Não"), func() -> void: _launch(n, true)))
		h.add_child(again)
		mine.append(again)
	return h


## who made it, and for whom
func _add_names(page: Control, v: VBoxContainer, wide: float, low: bool) -> void:
	v.add_child(_label(I18n.t("Desenvolvido por"), 14, UiTheme.COL_COCOA_SOFT, wide))
	v.add_child(_label(I18n.t("Frederico e Octávio"), 20 if low else 22, UiTheme.COL_COCOA, wide, 17))
	v.add_child(_label(I18n.t("como um presente de Natal para"), 14, UiTheme.COL_COCOA_SOFT, wide))
	v.add_child(_label(I18n.t("Marina"), 30 if low else 34, UiTheme.COL_CORAL, wide, 24))
	v.add_child(_gap(2.0 if low else 8.0))
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.custom_minimum_size.y = 40.0
	v.add_child(row)
	row.add_child(_way_out(page, SITE_NAME, SITE))
	var foot: HBoxContainer = HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_theme_constant_override("separation", 10)
	v.add_child(foot)
	foot.add_child(_way_out(page, I18n.t("Privacidade"), PRIVACY, true))
	var mark: Label = Label.new()
	mark.text = "v%s" % str(ProjectSettings.get_setting("application/config/version", ""))
	UiTheme.style_label(mark, Color(UiTheme.COL_COCOA_SOFT, 0.7), 12)
	foot.add_child(mark)


## a button that opens a page of our site, after asking for a grown-up
func _way_out(page: Control, says: String, to: String, small: bool = false) -> Button:
	var b: Button = Button.new()
	b.text = says
	b.custom_minimum_size = Vector2(0, 32 if small else 40)
	UiTheme.style_button(b, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA_SOFT, 16 if small else 20, Color("#ecdcc6"), 2, 13 if small else 15, 12 if small else 16, 2)
	if PaceManager.on_tv():                # a television has nowhere to open it
		b.disabled = true
	else:
		b.pressed.connect(func() -> void:
			_question(I18n.t("Sair do jogo?"), I18n.t("Este botão abre um site na internet. Chame um adulto!"), I18n.t("Abrir o site"), I18n.t("Não"), func() -> void: OS.shell_open(to)))
		(page.get_meta("buttons") as Array).append(b)
	return b


func _add_picture(c: Control, n: int, r: Rect2, corner: float = 13.0) -> void:
	var p: BookPicture = BookPicture.new()
	p.what = _art_of(n)
	p.position = r.position
	p.size = r.size
	p.frame(float(PICTURES[p.what]), Easel.page(p.what).foot, corner)
	c.add_child(p)
	c.move_child(p, 0)
	c.set_meta("picture", p)
	_ask_for(p.what)
	if _photos.get(p.what) != null:
		p.show_photo(_photos[p.what] as Texture2D, true)


## the chapter was played to its end
func _add_stamp(c: Control, n: int, corner: Vector2) -> void:
	if n < 1 or n > 5 or not bool(GameState.peek(n).get("done", false)):
		return
	var s: PanelContainer = PanelContainer.new()
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col: Color = Color(str(CHAPTERS[n][2]))
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.99, 0.95, 0.88)
	sb.set_corner_radius_all(9)
	sb.set_border_width_all(3)
	sb.border_color = col
	sb.set_content_margin_all(5.0)
	sb.content_margin_left = 11.0
	sb.content_margin_right = 11.0
	s.add_theme_stylebox_override("panel", sb)
	var l: Label = Label.new()
	l.text = I18n.t("Concluído!")
	UiTheme.style_label(l, col, 17)
	s.add_child(l)
	c.add_child(s)
	s.size = s.get_combined_minimum_size()
	s.pivot_offset = s.size * 0.5
	s.position = corner - Vector2(s.size.x, 0.0)
	s.rotation = 0.14


# ---------- the cover ----------
func _make_cover(c: Control) -> void:
	var r: Rect2 = Rect2(Vector2(0.0, -OVER.y), _page + Vector2(OVER.x, OVER.y * 2.0))
	c.draw.connect(func() -> void:
		var b: StyleBoxFlat = _side_box(CLOTH, 5.0, 17.0)
		c.draw_style_box(b, r))
	var inner: Rect2 = Rect2(17.0, -OVER.y + 9.0, r.size.x - 26.0, r.size.y - 18.0)
	_add_picture(c, 0, inner, 14.0)
	var lines: Control = _layer_free()
	c.add_child(lines)
	lines.draw.connect(func() -> void:
		# the back it is bound with, and two threads of gold
		lines.draw_rect(Rect2(6.0, r.position.y + 5.0, 1.6, r.size.y - 10.0), Color(CLOTH.darkened(0.3), 0.55))
		lines.draw_rect(Rect2(10.0, r.position.y + 5.0, 2.4, r.size.y - 10.0), Color(CLOTH.darkened(0.34), 0.7))
		lines.draw_style_box(_frame(Color("#ffd873"), 12.0, 2), inner.grow(-6.0)))
	var logo: LogoText = LogoText.new()
	logo.hops = PaceManager.can_play()
	logo.text = I18n.t("Marina")
	var w: float = UiTheme.get_font().get_string_size(logo.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x + 24.0
	logo.px = int(minf(inner.size.y * (0.27 if _lying else 0.17), (inner.size.x - 34.0) / w * 100.0))
	c.add_child(logo)
	logo.position = Vector2(inner.get_center().x - logo.size.x * 0.5, inner.position.y + (6.0 if _lying else 22.0))
	var pill: PanelContainer = PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_stylebox_override("panel", UiTheme.paper(20, 18, 2, 4, UiTheme.COL_GOLD))
	var sub: Label = Label.new()
	sub.text = I18n.t("Está de Férias")
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var px: int = clampi(int(float(logo.px) * 0.27), 16, 30)
	UiTheme.style_label(sub, UiTheme.COL_COCOA, px)
	pill.add_child(sub)
	c.add_child(pill)
	pill.size = UiTheme.get_font().get_string_size(sub.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px) + Vector2(38.0, 6.0)
	pill.pivot_offset = pill.size * 0.5
	pill.position = Vector2(inner.get_center().x - pill.size.x * 0.5, logo.position.y + logo.size.y + float(logo.px) * 0.02)
	pill.rotation = -0.04
	var b: Button = Button.new()
	b.text = I18n.t("Abrir o livro")
	b.custom_minimum_size = Vector2(190, 52)
	UiTheme.style_button(b, UiTheme.COL_CORAL, Color.WHITE, 26, Color.WHITE, 3, 20, 22, 5)
	b.pressed.connect(func() -> void: turn_to(_best_page()))
	c.add_child(b)
	b.size = b.get_combined_minimum_size()
	b.position = Vector2(inner.get_center().x - b.size.x * 0.5, inner.end.y - b.size.y - (15.0 if _lying else 26.0))
	c.set_meta("buttons", [b])


## the adventure played last, or the first one
func _best_page() -> int:
	var best: int = 1
	var when: int = 0
	for n: int in CHAPTERS:
		if GameState.has_save(n):
			var t: int = int(FileAccess.get_modified_time(GameState.save_path_for(n)))
			if t > when:
				when = t
				best = n
	return best


# ---------- paper, boards, shade ----------
## round only where the page is free, square where it is sewn
static func _side_box(col: Color, sewn: float, free: float, left: bool = false) -> StyleBoxFlat:
	var b: StyleBoxFlat = StyleBoxFlat.new()
	b.bg_color = col
	b.corner_radius_top_left = int(free if left else sewn)
	b.corner_radius_bottom_left = int(free if left else sewn)
	b.corner_radius_top_right = int(sewn if left else free)
	b.corner_radius_bottom_right = int(sewn if left else free)
	b.corner_detail = 10
	return b


static func _frame(col: Color, radius: float, wide: int) -> StyleBoxFlat:
	var b: StyleBoxFlat = StyleBoxFlat.new()
	b.draw_center = false
	b.set_corner_radius_all(int(radius))
	b.set_border_width_all(wide)
	b.border_color = col
	b.corner_detail = 10
	return b


func _draw_paper(c: Control, left: bool) -> void:
	c.draw_style_box(_side_box(PAPER, 1.0, 15.0, left), Rect2(Vector2.ZERO, _page))
	# it goes down towards where it is sewn
	var x0: float = _page.x if left else 0.0
	var way: float = -1.0 if left else 1.0
	var dark: Color = Color(0.42, 0.25, 0.20, 0.26)
	for q: Array in [[0.0, 12.0, dark, Color(dark, 0.10)], [12.0, 46.0, Color(dark, 0.10), Color(dark, 0.0)]]:
		var a: float = x0 + way * q[0]
		var b: float = x0 + way * q[1]
		c.draw_polygon(PackedVector2Array([Vector2(a, 0.0), Vector2(b, 0.0), Vector2(b, _page.y), Vector2(a, _page.y)]), PackedColorArray([q[2], q[3], q[3], q[2]]))


func _draw_boards() -> void:
	var opening: bool = not _turn.is_empty() and (int(_turn["from"]) == 0 or int(_turn["to"]) == 0)
	var full: Vector2 = _page + Vector2(OVER.x, OVER.y * 2.0)
	var two: bool = _lying and _at > 0 and not opening
	# the shade of the whole book on the cloth
	var s: StyleBoxFlat = _side_box(Color(0.0, 0.0, 0.0, 0.0), 16.0, 18.0)
	s.shadow_color = Color(0.16, 0.08, 0.10, 0.34)
	s.shadow_size = 16
	s.shadow_offset = Vector2(3.0, 9.0)
	_boards.draw_style_box(s, Rect2(-full.x if two else -10.0, -OVER.y, full.x * 2.0 if two else full.x + 10.0, full.y))
	var back: Color = CLOTH.darkened(0.1)
	_boards.draw_style_box(_side_box(back, 4.0, 17.0), Rect2(Vector2(0.0, -OVER.y), full))
	if two:
		_boards.draw_style_box(_side_box(back, 4.0, 17.0, true), Rect2(Vector2(-full.x, -OVER.y), full))
	else:
		_boards.draw_style_box(_side_box(back.darkened(0.08), 9.0, 2.0), Rect2(Vector2(-10.0, -OVER.y), Vector2(12.0, full.y)))
	# the pages that are still to come, and those already read, seen from the side
	var rest: int = LAST - _at
	for k in range(rest + 1, 0, -1):
		_boards.draw_style_box(_side_box(PAPER.darkened(0.05 + 0.05 * float(k % 2)), 1.0, 15.0), Rect2(Vector2(0.0, 0.0), _page + Vector2(0.8 * float(k), 0.75 * float(k))))
	if two:
		for k in range(_at + 1, 0, -1):
			_boards.draw_style_box(_side_box(PAPER.darkened(0.05 + 0.05 * float(k % 2)), 1.0, 15.0, true), Rect2(Vector2(-_page.x - 0.8 * float(k), 0.0), _page + Vector2(0.8 * float(k), 0.75 * float(k))))


func _draw_shade() -> void:
	if _turn.is_empty():
		return
	for q: Dictionary in _turn["leaves"]:
		(q["leaf"] as BookLeaf).shade_on(_shade, Vector2(_page.x if _lying else 0.0, 0.0))


# ---------- turning ----------
func turn_to(n: int) -> void:
	n = clampi(n, 0, LAST)
	if _launching:
		return
	if not _turn.is_empty():
		_then = n                        # one page at a time
		return
	if n == _at:
		return
	_begin(n)
	SynthAudio.play_sfx("page")


func _begin(to: int) -> void:
	var on: bool = to > _at
	var n: int = 1 if absi(to - _at) < 2 else mini(3, absi(to - _at))
	_turn = {"from": _at, "to": to, "on": on, "leaves": [], "clock": 0.0, "hand": false}
	_shield.visible = true
	_prev.visible = false
	_next.visible = false
	var words: String = "cover" if to == 0 else ("text" if _lying else "whole")
	var new_right: Control = _make(words, to)
	var new_left: Control = _make("art", to) if _lying and to > 0 else null
	_turn["new_right"] = new_right
	_turn["new_left"] = new_left
	for k in n:
		var leaf: BookLeaf = BookLeaf.new()
		_leaves.add_child(leaf)
		var first: bool = k == 0
		var last: bool = k == n - 1
		var front: Control = null
		var back: Control = null
		if on:
			front = _right if first else null
			back = new_left if last else null
		else:
			front = new_right if last else null
			back = _left if first else null
		var hard: bool = front != null and str(front.get_meta("kind")) == "cover"
		_dress(leaf, front, back, hard)
		leaf.t = 0.0 if on else 1.0
		(_turn["leaves"] as Array).append({"leaf": leaf, "wait": 0.11 * float(k)})
	if on:
		_pages.add_child(new_right)
		_pages.move_child(new_right, 0)
	elif new_left != null:
		new_left.position.x = -_page.x
		_pages.add_child(new_left)
		_pages.move_child(new_left, 0)
	for i in _tabs.size():
		_tabs[i].set_open(i == to)
	_layer_leaves()
	_boards.queue_redraw()
	_rest_studio()
	_calm = 0.0


## a cover is wider than a page and carries its own board
func _dress(leaf: BookLeaf, front: Control, back: Control, hard: bool) -> void:
	if not hard:
		leaf.position = Vector2.ZERO
		leaf.dress(_page, front, back, false, PAPER)
		return
	var full: Vector2 = _page + Vector2(OVER.x, OVER.y * 2.0)
	leaf.position = Vector2(0.0, -OVER.y)
	var inside: Control = _layer_free()
	inside.size = full
	inside.draw.connect(func() -> void: inside.draw_style_box(_side_box(CLOTH.darkened(0.1), 4.0, 17.0, true), Rect2(Vector2.ZERO, full)))
	leaf.dress(full, front, inside, true, CLOTH.darkened(0.1))
	front.position = OVER * Vector2(0.0, 1.0)
	if back != null:
		if back.get_parent() != null:
			back.reparent(inside, false)
		else:
			inside.add_child(back)
		back.position = OVER


func _finish_turn() -> void:
	var to: int = _turn["to"]
	var new_right: Control = _turn["new_right"]
	var new_left: Control = _turn["new_left"]
	for q: Array in [[new_right, 0.0], [new_left, -_page.x]]:
		var c: Control = q[0]
		if c == null:
			continue
		if c.get_parent() != _pages:
			c.reparent(_pages, false)
		c.position = Vector2(q[1], 0.0)
	for c: Node in _pages.get_children():
		if c != new_right and c != new_left:
			_pages.remove_child(c)
			c.queue_free()
	_right = new_right
	_left = new_left
	_at = to
	_end()
	_song_at = 0.35
	_look_ahead()


## the finger let it go too soon: everything as it was
func _give_up_turn() -> void:
	for q: Array in [[_right, 0.0], [_left, -_page.x]]:
		var c: Control = q[0]
		if c == null:
			continue
		if c.get_parent() != _pages:
			c.reparent(_pages, false)
		c.position = Vector2(q[1], 0.0)
	for c: Control in [_turn["new_right"], _turn["new_left"]]:
		if c != null:
			if c.get_parent() != null:
				c.get_parent().remove_child(c)
			c.queue_free()
	_end()


func _end() -> void:
	for c: Node in _leaves.get_children():
		_leaves.remove_child(c)
		c.queue_free()
	_turn = {}
	_shield.visible = false
	_open = 1.0 if _at > 0 else 0.0
	_place()
	_refresh_edges()
	_shade.queue_redraw()
	if _then >= 0 and _then != _at:
		var n: int = _then
		_then = -1
		turn_to(n)
	_then = -1


## the screen changed while a page was turning
func _drop_turn() -> void:
	if _turn.is_empty():
		return
	_at = int(_turn["to"])
	for c: Control in [_turn["new_right"], _turn["new_left"]]:
		if c != null and c.get_parent() == null:
			c.queue_free()
	for c: Node in _leaves.get_children():
		_leaves.remove_child(c)
		c.queue_free()
	_turn = {}
	_then = -1
	_shield.visible = false
	_open = 1.0 if _at > 0 else 0.0


func _input(e: InputEvent) -> void:
	if e.is_pressed() or e is InputEventMouseMotion and _press != Vector2.INF or e is InputEventJoypadMotion:
		_calm = 0.0


func _process(delta: float) -> void:
	_t += delta
	_hand_out()
	_unveil()
	_get_ready(delta)
	PaceManager.calm(self, _turn.is_empty() and not PaceManager.can_play())      # a book of photographs: nothing moves by itself
	if _alive != "":
		Easel.now = _t                    # what moves in the pictures reads the time here
		RenderingServer.global_shader_parameter_set("r3_env", Vector4(0.0, 0.0, _t, 0.0))
	if PaceManager.can_play():            # the wind in the tree over the cloth
		(_photo.material as ShaderMaterial).set_shader_parameter("now", _t)
	if _song_at > 0.0 and _turn.is_empty():
		_song_at -= delta
		if _song_at <= 0.0:
			SynthAudio.play_song(_song_of(_at))
	if not _turn.is_empty() and not bool(_turn["hand"]):
		_turn["clock"] = float(_turn["clock"]) + minf(delta, 0.09)
		var all: bool = true
		for q: Dictionary in _turn["leaves"]:
			var u: float = clampf((float(_turn["clock"]) - float(q["wait"])) / TURN, 0.0, 1.0)
			var from: float = float(q.get("start", 0.0 if _turn["on"] else 1.0))
			var goal: float = float(q.get("goal", 1.0 if _turn["on"] else 0.0))
			(q["leaf"] as BookLeaf).t = lerpf(from, goal, 1.0 - pow(1.0 - u, 2.2) if q.has("start") else u * u * (3.0 - 2.0 * u))
			all = all and u >= 1.0
		_layer_leaves()
		if all:
			if bool(_turn.get("undo", false)):
				_give_up_turn()
			else:
				_finish_turn()
			return
	if not _turn.is_empty():
		if int(_turn["from"]) == 0 or int(_turn["to"]) == 0:
			var lead: float = 0.0
			for q: Dictionary in _turn["leaves"]:
				var leaf: BookLeaf = q["leaf"]
				if leaf.hard:
					lead = leaf.t
			_open = lead
			_place()
		_shade.queue_redraw()
		_boards.queue_redraw()


## of several leaves in the air, the first to leave is on top of where they come from, and below the others where they land
func _layer_leaves() -> void:
	var L: Array = _turn["leaves"]
	if L.size() < 2:
		return
	var order: Array = range(L.size())
	var high: Callable = func(k: int) -> int:
		var landed: bool = (L[k]["leaf"] as BookLeaf).t > 0.5 if _turn["on"] else (L[k]["leaf"] as BookLeaf).t < 0.5
		return k if landed else -k
	order.sort_custom(func(a: int, b: int) -> bool: return high.call(a) < high.call(b))
	for k in order.size():
		_leaves.move_child(L[order[k]]["leaf"], k)


# ---------- the finger ----------
func _gui_input(e: InputEvent) -> void:
	if _launching:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var b: InputEventMouseButton = e as InputEventMouseButton
		if b.pressed:
			_press = b.position
			_drag = 0.0
			_speed = 0.0
		elif _press != Vector2.INF:
			var from: Vector2 = _press
			_press = Vector2.INF
			if not _turn.is_empty() and bool(_turn["hand"]):
				_let_go()
			elif absf(_drag) < 12.0:
				_tap(from)
	elif e is InputEventMouseMotion and _press != Vector2.INF:
		var m: InputEventMouseMotion = e as InputEventMouseMotion
		_drag = m.position.x - _press.x
		_speed = lerpf(_speed, m.velocity.x, 0.5)
		if _turn.is_empty() and absf(_drag) > 14.0 and absf(_drag) > absf(m.position.y - _press.y) * 1.2:
			var to: int = _at + (1 if _drag < 0.0 else -1)
			if _at == 0 and to == 1:
				to = _best_page()
			if to < 0 or to > LAST:
				return
			_begin(to)
			while (_turn["leaves"] as Array).size() > 1:      # by hand there is only one leaf
				_only_one_leaf()
			_turn["hand"] = true
			_shield.visible = false
		if not _turn.is_empty() and bool(_turn["hand"]):
			_follow_finger()


## a jump of several pages, but turned by hand: the first and the last leaf become one
func _only_one_leaf() -> void:
	var L: Array = _turn["leaves"]
	var a: BookLeaf = L[0]["leaf"]
	var z: BookLeaf = L[L.size() - 1]["leaf"]
	var front: Control = a.front if a.front != null else z.front
	var back: Control = z.back if z.back != null else a.back
	var hard: bool = a.hard or z.hard
	if hard:                             # what is inside the cover is dressed again below
		var h: BookLeaf = a if a.hard else z
		front = h.front
		back = z.back if a.hard else a.back
	var one: BookLeaf = BookLeaf.new()
	_leaves.add_child(one)
	_dress(one, front, back, hard)
	one.t = 0.0 if _turn["on"] else 1.0
	for q: Dictionary in L:
		var leaf: BookLeaf = q["leaf"]
		_leaves.remove_child(leaf)
		leaf.queue_free()
	_turn["leaves"] = [{"leaf": one, "wait": 0.0}]


## the free edge of the page goes where the finger goes
func _follow_finger() -> void:
	var leaf: BookLeaf = _turn["leaves"][0]["leaf"]
	var w: float = leaf.page.x
	var go: float = _drag * 1.75
	var want: float = clampf(w + go if _turn["on"] else -w + go, -w, w)
	var a: float = 0.0
	var b: float = 1.0
	for _k in 9:                         # the further it has turned, the more to the left its edge is
		leaf.t = (a + b) * 0.5
		if leaf.edge() > want:
			a = leaf.t
		else:
			b = leaf.t


func _let_go() -> void:
	var q: Dictionary = _turn["leaves"][0]
	var leaf: BookLeaf = q["leaf"]
	var done: float = leaf.t if _turn["on"] else 1.0 - leaf.t
	var push: float = -_speed if _turn["on"] else _speed
	var goes: bool = done > 0.34 or push > 420.0
	_turn["hand"] = false
	_turn["clock"] = 0.0
	_turn["undo"] = not goes
	q["wait"] = 0.0
	q["start"] = leaf.t
	q["goal"] = (1.0 if _turn["on"] else 0.0) if goes else (0.0 if _turn["on"] else 1.0)
	_shield.visible = true
	if goes:
		SynthAudio.play_sfx("page")


## a touch on the outer side of a page turns it; a touch on the cover opens the book
func _tap(at: Vector2) -> void:
	if not _turn.is_empty():
		return
	var p: Vector2 = at - _book.position
	if p.y < -OVER.y or p.y > _page.y + OVER.y:
		return
	if _at == 0:
		if p.x > 0.0 and p.x < _page.x:
			turn_to(_best_page())
	elif p.x > _page.x * 0.74 and p.x < _page.x + 20.0:
		turn_to(mini(LAST, _at + 1))
	elif p.x < (-_page.x * 0.74 if _lying else _page.x * 0.20) and p.x > (-_page.x if _lying else 0.0) - 20.0:
		turn_to(maxi(0, _at - 1))


# ---------- the pictures ----------
func _ask_for(what: String) -> void:
	if not _photos.has(what):
		_photos[what] = null
		ResourceLoader.load_threaded_request("res://art/pages/%s.webp" % what)


## the photographs that have just been read go to the pages that wait for them
func _hand_out() -> void:
	for what: String in _photos:
		if _photos[what] == null and ResourceLoader.load_threaded_get_status("res://art/pages/%s.webp" % what) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_photos[what] = ResourceLoader.load_threaded_get("res://art/pages/%s.webp" % what)
			for p: Node in find_children("", "BookPicture", true, false):
				if (p as BookPicture).what == what:
					(p as BookPicture).show_photo(_photos[what] as Texture2D)


func _picture_of(page: Control) -> BookPicture:
	return page.get_meta("picture", null) as BookPicture if page != null else null


func _here() -> BookPicture:
	return _picture_of(_left if _lying and _at > 0 else _right)


## is there nothing missing in what one sees?
func is_dressed() -> bool:
	var p: BookPicture = _here()
	return p == null or p.dressed


## the book has been painted: whatever was over it goes
func _unveil() -> void:
	if _launching or Veil.here == null or not Veil.here.visible or _drawn > 2 or not is_dressed():
		return
	_drawn += 1 if _drawn < 2 or Veil.here.was_seen() else 0
	if _drawn > 2:
		print("Marina: a abertura acabou em %d ms" % Time.get_ticks_msec())       # for whoever reads the logcat
		Veil.here.lift()


## the pages beside this one are read before anybody asks for them
func _look_ahead() -> void:
	var near: PackedStringArray = PackedStringArray([_art_of(_at)])
	for n: int in [_at + 1, _at - 1]:
		if n >= 0 and n <= LAST:
			near.append(_art_of(n))
			_ask_for(_art_of(n))
	for k: String in _photos.keys():
		if not k in near and _photos[k] != null:
			_photos.erase(k)


## On a device that can afford it, the picture one is looking at comes alive after a moment: the same people in the same places,
## and now they breathe
func _liven() -> void:
	var p: BookPicture = _here()
	if p == null or not p.dressed or _alive == p.what and p.living() or not PaceManager.can_play() or _warm == null or not _warm.done:
		return
	if _studio == null:
		_studio = (load("res://scripts/art/photo_studio.gd") as GDScript).new() as SubViewport
		add_child(_studio)
	_studio.set("msaa_3d", PaceManager.get_subviewport_msaa())
	_studio.set("shadows", not PaceManager.is_low_power())
	var win: Vector2 = Vector2(get_window().size)
	var d: Vector2 = (p.size * clampf(win.x / maxf(1.0, get_viewport_rect().size.x), 1.0, 4.0)).floor()
	_studio.call("open", Vector2i(d))
	_studio.call("show_page", Easel.page(p.what), d)
	_studio.set("live", true)
	_alive = p.what
	p.come_alive(_studio.get_texture())


func _rest_studio() -> void:
	if _studio != null and _alive != "":
		_studio.set("live", false)
		_alive = ""


## While nobody touches anything the game gets ready what it will need: its ways of painting, one at a time (some of them hold
## the picture for a moment: nothing moves here just then), and the scene of the world
func _get_ready(delta: float) -> void:
	_calm += delta
	if _warm == null:
		_warm = WarmUp.of(get_tree())
	if _calm < CALM or not _turn.is_empty() or _press != Vector2.INF or Veil.here != null and Veil.here.visible:
		return
	if _warm.asked == "":
		_warm.read(WORLD)
	_warm.breathe(delta)
	if _calm > CALM + 0.6:
		_liven()


# ---------- into a chapter ----------
func _launch(n: int, fresh: bool) -> void:
	if _launching:
		return
	_launching = true
	open_at = n
	SynthAudio.play_sfx("ok")
	if fresh:
		GameState.reset_chapter(n)
	else:
		GameState.load_game(n)
	# one goes into the picture, and the paws show that somebody is on the way
	var c: Vector2 = _book.position + (Vector2(-_page.x * 0.5, _page.y * 0.5) if _lying else Vector2(_page.x * 0.5, _page.y * 0.3))
	_book.pivot_offset = c - _book.position
	create_tween().tween_property(_book, "scale", Vector2.ONE * 1.35, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_rest_studio()
	await Veil.over(get_tree()).cover(Veil.CREAM, Veil.HONEY, 0.3).finished
	if _warm == null:
		_warm = WarmUp.of(get_tree())
	_warm.read(WORLD)
	while not _warm.ready_for(WORLD):          # what there was no time for
		_warm.step()
		await get_tree().process_frame
	get_tree().change_scene_to_packed(_warm.what_was_read(WORLD))
