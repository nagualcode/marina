class_name GameHUD
extends CanvasLayer
## What lies over the world: a few round buttons, the bag, the talking box with a living portrait, the illustrated
## pages of the story, the pause card. Everything is measured in points and keeps clear of notches and rounded corners.

signal map_requested()
signal restart_requested()
signal title_requested()
signal item_tapped(item_id: String)
signal _dlg_finished()
signal _choice_picked(idx: int)
signal _story_btn_picked(idx: int)

## the story asks for its pages by these names; here is which picture each one is
const PAGES: Dictionary = {
	"hill": "colina", "window": "janela", "end": "sono",
	"1:end": "sono", "2:end": "manha", "3:end": "ferias",
	"2:0": "sono", "2:1": "voo", "2:2": "voo", "2:3": "manha",
	"3:0": "chuva", "3:1": "escada", "3:2": "aurora", "3:3": "vortice",
}
const EDGE: float = 10.0

var _root: Control
var _safe: Control                  ## the part of the screen nothing covers
var _btn_pause: Button
var _btn_map: Button
var _btn_sound: Button
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_small: Label
var _telemetry_panel: PanelContainer
var _telemetry_label: Label
var _bag: HFlowContainer

var _dlg_catcher: Control
var _dlg_box: PanelContainer
var _dlg_row: HBoxContainer
var _dlg_name: PanelContainer
var _dlg_name_label: Label
var _dlg_frame: Panel
var _dlg_picture: TextureRect
var _dlg_studio: PhotoStudio
var _dlg_person: VinylCharacter
var _dlg_who: String = ""
var _dlg_text: RichTextLabel
var _dlg_choices: VBoxContainer
var _dlg_next: UiIcon

var _got_panel: PanelContainer
var _got_photo: Control
var _got_small: Label
var _got_name: Label

var _menu_backdrop: ColorRect
var _menu_card: PanelContainer
var _menu_title: Label
var _menu_resume: Button
var _menu_map: Button
var _menu_sound: Button
var _menu_lang_btns: Array[Button] = []
var _menu_qual_lbl: Label
var _menu_qual_btns: Array[Button] = []
var _menu_bag: Button             ## only for those who play with keys
var _menu_fps_btn: Button
var _menu_restart: Button
var _menu_home: Button

var _story_backdrop: Control
var _story_still: StillWorld
var _story_card: PanelContainer
var _story_split: BoxContainer
var _story_art: TextureRect
var _story_studio: PhotoStudio
var _story_words: VBoxContainer
var _story_title: Label
var _story_body: Label
var _story_stars: HBoxContainer
var _story_meta: Label
var _story_btns: BoxContainer

var _wipe_rect: ColorRect

var speaker: String = ""
var line_mood: String = "normal"
var _dlg_active: bool = false
var _dlg_visible_chars: float = 0.0
var _dlg_done_typing: bool = false
var _dlg_waiting_choice: bool = false
var _dlg_signal_fired: bool = false
var _toast_timer: float = 0.0
var _toast_fall: Tween
var _bag_open: bool = false          ## the arrows are choosing a thing in the bag
var _got_timer: float = 0.0
var _telemetry_accum: float = 0.0
var _sv_accum: float = 0.0
var _t: float = 0.0
var _bag_seen: Dictionary = {}


func _ready() -> void:
	layer = 10
	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)
	PaceManager.quality_changed.connect(_on_quality_changed)
	PaceManager.telemetry_toggled.connect(_on_telemetry_toggled)
	I18n.language_changed.connect(_on_language_changed)
	GameState.inventory_changed.connect(refresh_inventory)
	SynthAudio.sound_toggled.connect(_on_sound_toggled)
	Pilot.hand_changed.connect(_on_hand_changed)
	add_to_group(Pilot.GROUP)
	_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())
	refresh_inventory()
	_refresh_labels()
	_on_layout_changed(PaceManager.layout_info)


func _exit_tree() -> void:
	if Pilot.hand_changed.is_connected(_on_hand_changed):
		Pilot.hand_changed.disconnect(_on_hand_changed)
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)
	if PaceManager.telemetry_toggled.is_connected(_on_telemetry_toggled):
		PaceManager.telemetry_toggled.disconnect(_on_telemetry_toggled)
	if I18n.language_changed.is_connected(_on_language_changed):
		I18n.language_changed.disconnect(_on_language_changed)
	if GameState.inventory_changed.is_connected(refresh_inventory):
		GameState.inventory_changed.disconnect(refresh_inventory)
	if SynthAudio.sound_toggled.is_connected(_on_sound_toggled):
		SynthAudio.sound_toggled.disconnect(_on_sound_toggled)


func _on_quality_changed(_tier: int, _cfg: Dictionary) -> void:
	for s: PhotoStudio in [_dlg_studio, _story_studio]:
		if s != null:
			s.msaa_3d = PaceManager.get_subviewport_msaa()
			s.shadows = not PaceManager.is_low_power()


func _on_language_changed(_lang: String) -> void:
	_refresh_labels()
	refresh_inventory()


func _on_sound_toggled(_enabled: bool) -> void:
	_refresh_labels()


func _on_telemetry_toggled(enabled: bool) -> void:
	if _telemetry_panel != null:
		_telemetry_panel.visible = enabled
	_refresh_labels()


# ---------- building ----------
static func _full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


func _build_ui() -> void:
	_root = _full(Control.new())
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_safe = _full(Control.new())
	_safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_safe)

	_btn_pause = UiIcon.button("menu")
	_btn_pause.pressed.connect(open_menu)
	_safe.add_child(_btn_pause)

	_btn_sound = UiIcon.button("sound")
	_btn_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
	)
	_safe.add_child(_btn_sound)

	_btn_map = UiIcon.button("map")
	_btn_map.pressed.connect(func() -> void:
		if not is_modal_open():
			SynthAudio.play_sfx("tap")
			map_requested.emit()
	)
	_safe.add_child(_btn_map)

	# the name of a place, a hint: a slip of paper that comes down from the top
	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", UiTheme.paper(24, 18, 7, 4))
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	var tv: VBoxContainer = VBoxContainer.new()
	tv.add_theme_constant_override("separation", -3)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label = Label.new()
	UiTheme.style_label(_toast_label, UiTheme.COL_CORAL, 19)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_small = Label.new()
	UiTheme.style_label(_toast_small, UiTheme.COL_COCOA_SOFT, 13)
	_toast_small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tv.add_child(_toast_label)
	tv.add_child(_toast_small)
	_toast_panel.add_child(tv)
	_safe.add_child(_toast_panel)

	_telemetry_panel = PanelContainer.new()
	_telemetry_panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.22, 0.16, 0.20, 0.72), 12, Color.TRANSPARENT, 0, 10, 3, 0))
	_telemetry_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_telemetry_label = Label.new()
	UiTheme.style_label(_telemetry_label, Color("#fff8e8"), 12)
	_telemetry_panel.add_child(_telemetry_label)
	_safe.add_child(_telemetry_panel)

	# what she has just been given
	_got_panel = PanelContainer.new()
	_got_panel.add_theme_stylebox_override("panel", UiTheme.paper(24, 18, 9, 5))
	_got_panel.visible = false
	_got_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var got_h: HBoxContainer = HBoxContainer.new()
	got_h.add_theme_constant_override("separation", 12)
	got_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_got_photo = Control.new()
	_got_photo.custom_minimum_size = Vector2(64, 60)
	_got_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	got_h.add_child(_got_photo)
	var got_v: VBoxContainer = VBoxContainer.new()
	got_v.add_theme_constant_override("separation", -2)
	got_v.alignment = BoxContainer.ALIGNMENT_CENTER
	got_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_got_small = Label.new()
	UiTheme.style_label(_got_small, UiTheme.COL_COCOA_SOFT, 13)
	_got_name = Label.new()
	UiTheme.style_label(_got_name, UiTheme.COL_COCOA, 20)
	got_v.add_child(_got_small)
	got_v.add_child(_got_name)
	got_h.add_child(got_v)
	_got_panel.add_child(got_h)
	_safe.add_child(_got_panel)

	# the bag
	_bag = HFlowContainer.new()
	_bag.add_theme_constant_override("h_separation", 8)
	_bag.add_theme_constant_override("v_separation", 9)
	_bag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe.add_child(_bag)

	_build_dialogue()
	_build_story_modal()
	_build_menu_modal()

	_wipe_rect = ColorRect.new()
	_wipe_rect.color = Color(1.0, 0.95, 0.86, 0.0)
	_full(_wipe_rect)
	_wipe_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wipe_rect.visible = false
	_root.add_child(_wipe_rect)


func _build_dialogue() -> void:
	_dlg_catcher = _full(Control.new())
	_dlg_catcher.visible = false
	_dlg_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_dlg_catcher.gui_input.connect(_on_dlg_catcher_input)
	_root.add_child(_dlg_catcher)

	_dlg_box = PanelContainer.new()
	_dlg_box.add_theme_stylebox_override("panel", UiTheme.paper(24, 13, 12, 5))
	_dlg_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_dlg_box.resized.connect(_place_name_tag)
	_dlg_box.minimum_size_changed.connect(_dlg_box.reset_size, CONNECT_DEFERRED)
	_dlg_catcher.add_child(_dlg_box)

	_dlg_row = HBoxContainer.new()
	_dlg_row.add_theme_constant_override("separation", 13)
	_dlg_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_box.add_child(_dlg_row)

	# the portrait: alive while the words come out, at rest (and free of charge) the remaining time
	_dlg_frame = Panel.new()
	_dlg_frame.custom_minimum_size = Vector2(94, 94)
	_dlg_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dlg_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_row.add_child(_dlg_frame)
	_dlg_studio = PhotoStudio.new()
	_dlg_studio.name = "PortraitStudio"
	add_child(_dlg_studio)
	_dlg_picture = TextureRect.new()
	_dlg_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_picture.stretch_mode = TextureRect.STRETCH_SCALE
	_dlg_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_picture.texture = _dlg_studio.get_texture()
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/ui/picture.gdshader")
	_dlg_picture.material = m
	_dlg_frame.add_child(_dlg_picture)

	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 9)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_row.add_child(v)

	_dlg_text = RichTextLabel.new()
	_dlg_text.bbcode_enabled = true
	_dlg_text.fit_content = true
	_dlg_text.scroll_active = false
	_dlg_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_dlg_text.custom_minimum_size = Vector2(0, 50)
	_dlg_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for f: String in ["normal_font", "bold_font", "italics_font"]:
		_dlg_text.add_theme_font_override(f, UiTheme.get_font())
	for f: String in ["normal_font_size", "bold_font_size", "italics_font_size"]:
		_dlg_text.add_theme_font_size_override(f, 17)
	_dlg_text.add_theme_constant_override("line_separation", 1)
	v.add_child(_dlg_text)

	_dlg_choices = VBoxContainer.new()
	_dlg_choices.add_theme_constant_override("separation", 9)
	_dlg_choices.visible = false
	v.add_child(_dlg_choices)

	# the name, half over the edge of the box, and the little arrow that says there is more
	_dlg_name = PanelContainer.new()
	_dlg_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_name_label = Label.new()
	UiTheme.style_label(_dlg_name_label, Color.WHITE, 15)
	_dlg_name.add_child(_dlg_name_label)
	_dlg_catcher.add_child(_dlg_name)
	_dlg_next = UiIcon.make("next", 17.0, UiTheme.COL_CORAL)
	_dlg_next.visible = false
	_dlg_catcher.add_child(_dlg_next)


func _build_story_modal() -> void:
	_story_backdrop = _full(Control.new())
	_story_backdrop.visible = false
	_story_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_story_backdrop)
	_story_still = StillWorld.new()
	_story_backdrop.add_child(_story_still)

	_story_card = PanelContainer.new()
	_story_card.add_theme_stylebox_override("panel", UiTheme.paper(28, 9, 9, 7))
	_story_card.minimum_size_changed.connect(_settle_story, CONNECT_DEFERRED)
	_story_backdrop.add_child(_story_card)
	_story_split = BoxContainer.new()
	_story_split.vertical = true
	_story_split.add_theme_constant_override("separation", 12)
	_story_card.add_child(_story_split)

	_story_studio = PhotoStudio.new()
	_story_studio.name = "PageStudio"
	add_child(_story_studio)
	_story_art = TextureRect.new()
	_story_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_story_art.stretch_mode = TextureRect.STRETCH_SCALE
	_story_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_story_art.texture = _story_studio.get_texture()
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/ui/picture.gdshader")
	_story_art.material = m
	_story_split.add_child(_story_art)

	var mg: MarginContainer = MarginContainer.new()
	for s: String in ["left", "right"]:
		mg.add_theme_constant_override("margin_" + s, 11)
	mg.add_theme_constant_override("margin_bottom", 9)
	mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_story_split.add_child(mg)
	_story_words = VBoxContainer.new()
	_story_words.add_theme_constant_override("separation", 7)
	mg.add_child(_story_words)

	_story_title = Label.new()
	_story_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_story_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.style_label(_story_title, UiTheme.COL_CORAL, 25)
	_story_words.add_child(_story_title)
	_story_body = Label.new()
	_story_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.style_label(_story_body, UiTheme.COL_COCOA, 17)
	_story_body.add_theme_constant_override("line_spacing", 3)
	_story_words.add_child(_story_body)
	_story_stars = HBoxContainer.new()
	_story_stars.alignment = BoxContainer.ALIGNMENT_CENTER
	_story_stars.add_theme_constant_override("separation", 3)
	_story_words.add_child(_story_stars)
	_story_meta = Label.new()
	_story_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_story_meta, UiTheme.COL_COCOA_SOFT, 14)
	_story_words.add_child(_story_meta)
	_story_btns = BoxContainer.new()
	_story_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	_story_btns.add_theme_constant_override("separation", 12)
	_story_words.add_child(_story_btns)


func _wide_button(kind: String, bg: Color, ink: Color, high: float = 46.0) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(0, high)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_button(b, bg, ink, 20, Color.WHITE if bg == UiTheme.COL_CREAM_SOFT else bg.darkened(0.16), 2, 17, 16, 4)
	var i: UiIcon = UiIcon.make(kind, 21.0, ink)
	i.name = "Icon"
	i.visible = kind != ""
	i.position = Vector2(17, high * 0.5 - 10.5)
	b.add_child(i)
	return b


func _build_menu_modal() -> void:
	_menu_backdrop = ColorRect.new()
	_menu_backdrop.color = Color(0.16, 0.1, 0.22, 0.52)
	_full(_menu_backdrop)
	_menu_backdrop.visible = false
	_menu_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_menu_backdrop)

	_menu_card = PanelContainer.new()
	_menu_card.add_theme_stylebox_override("panel", UiTheme.paper(28, 20, 16, 7))
	_menu_backdrop.add_child(_menu_card)
	var mv: VBoxContainer = VBoxContainer.new()
	mv.name = "Column"
	mv.add_theme_constant_override("separation", 10)
	_menu_card.add_child(mv)

	_menu_title = Label.new()
	_menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_menu_title, UiTheme.COL_CORAL, 25)
	mv.add_child(_menu_title)

	var grid: GridContainer = GridContainer.new()
	grid.name = "Keys"
	grid.columns = 1
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	mv.add_child(grid)
	_menu_resume = _wide_button("play", UiTheme.COL_CORAL, Color.WHITE)
	_menu_resume.pressed.connect(close_menu)
	grid.add_child(_menu_resume)
	_menu_map = _wide_button("map", UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA)
	_menu_map.pressed.connect(func() -> void:
		close_menu()
		map_requested.emit()
	)
	grid.add_child(_menu_map)
	_menu_sound = _wide_button("sound", UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA)
	_menu_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
		_refresh_labels()
	)
	grid.add_child(_menu_sound)
	_menu_restart = _wide_button("restart", UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA)
	_menu_restart.pressed.connect(func() -> void:
		close_menu()
		restart_requested.emit()
	)
	grid.add_child(_menu_restart)
	_menu_home = _wide_button("home", UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA)
	_menu_home.pressed.connect(func() -> void:
		close_menu()
		title_requested.emit()
	)
	grid.add_child(_menu_home)
	_menu_bag = _wide_button("bag", UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA)
	_menu_bag.pressed.connect(func() -> void:
		close_menu()
		open_bag()
	)
	grid.add_child(_menu_bag)
	_menu_fps_btn = _wide_button("", UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA)
	_menu_fps_btn.pressed.connect(func() -> void:
		PaceManager.set_show_telemetry(not PaceManager.show_telemetry)
		SynthAudio.play_sfx("tap")
		_refresh_labels()
	)
	grid.add_child(_menu_fps_btn)

	var lang_row: HBoxContainer = HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 7)
	mv.add_child(lang_row)
	_menu_lang_btns.clear()
	for code in I18n.LANGS:
		var b: Button = Button.new()
		b.text = str(I18n.LANG_SHORT[code])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 38)
		b.pressed.connect(func() -> void:
			I18n.set_lang(code)
			SynthAudio.play_sfx("tap")
		)
		lang_row.add_child(b)
		_menu_lang_btns.append(b)

	var qual_row: HBoxContainer = HBoxContainer.new()
	qual_row.add_theme_constant_override("separation", 7)
	mv.add_child(qual_row)
	_menu_qual_btns.clear()
	for qm in [PaceManager.Mode.AUTO, PaceManager.Mode.HIGH, PaceManager.Mode.MEDIUM, PaceManager.Mode.LOW]:
		var qb: Button = Button.new()
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		qb.custom_minimum_size = Vector2(0, 38)
		qb.pressed.connect(func() -> void:
			PaceManager.set_mode(qm)
			SynthAudio.play_sfx("tap")
			_refresh_labels()
		)
		qual_row.add_child(qb)
		_menu_qual_btns.append(qb)


# ---------- where everything goes ----------
func _view() -> Vector2:
	return PaceManager.layout_info.get("size", Vector2(411, 914)) as Vector2


## how many dots of the screen a point takes
func _dots() -> float:
	var win: Vector2 = Vector2(get_window().size) if is_inside_tree() else Vector2.ZERO
	return clampf(win.x / maxf(1.0, _view().x), 1.0, 4.0) if win.x > 0.0 else 1.0


func _on_layout_changed(info: Dictionary) -> void:
	var ins: Dictionary = info.get("safe_insets", {}) as Dictionary
	var sz: Vector2 = _view()
	_safe.offset_left = float(ins.get("left", 0.0)) + EDGE
	_safe.offset_right = -float(ins.get("right", 0.0)) - EDGE
	_safe.offset_top = float(ins.get("top", 0.0)) + EDGE
	_safe.offset_bottom = -float(ins.get("bottom", 0.0)) - EDGE - 4.0
	var room: Vector2 = Vector2(sz.x + _safe.offset_right - _safe.offset_left, sz.y + _safe.offset_bottom - _safe.offset_top)
	_btn_pause.position = Vector2.ZERO
	_btn_map.position = Vector2(room.x - 46.0, 0.0)
	_btn_sound.position = Vector2(room.x - 100.0, 0.0)
	_telemetry_panel.position = Vector2(0.0, 56.0)
	_telemetry_panel.visible = PaceManager.show_telemetry
	_place_bag()
	_place_dialogue()
	_place_menu()
	if _story_backdrop.visible:
		_place_story()


func _place_bag() -> void:
	var room: Vector2 = _view() - Vector2(_safe.offset_left - _safe.offset_right, _safe.offset_top - _safe.offset_bottom)
	var n: int = _bag.get_child_count()
	if n == 0:
		return
	var many: int = maxi(1, int((room.x * (1.0 if room.y > room.x else 0.7) + 8.0) / 60.0))
	var rows: int = ceili(float(n) / float(many))
	_bag.size = Vector2(minf(float(mini(n, many)) * 60.0 - 7.0, room.x), float(rows) * 61.0 - 9.0)
	_bag.position = Vector2(0.0, room.y - _bag.size.y)


func _place_dialogue() -> void:
	var sz: Vector2 = _view()
	var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
	var l: float = float(ins.get("left", 0.0)) + EDGE
	var r: float = sz.x - float(ins.get("right", 0.0)) - EDGE
	var wide: float = minf(720.0, r - l)
	var side: float = 94.0 if sz.y > 500.0 else 84.0
	_dlg_frame.custom_minimum_size = Vector2(side, side)
	# the words are told how wide they are, so that they know at once how high they will be
	var words: float = wide - (36.0 if not _dlg_frame.visible else 26.0 + side + 13.0)
	_dlg_text.custom_minimum_size = Vector2(words, 50.0)
	_dlg_text.size = Vector2(words, 50.0)
	for b: Button in _dlg_choices.get_children():
		UiTheme.fit_button(b, words)
	_dlg_box.custom_minimum_size = Vector2(wide, 0.0)
	_dlg_box.reset_size()
	_dlg_box.position.x = (l + r - wide) * 0.5
	_size_portrait()
	_place_name_tag()


## the head may stand out a little above its frame
func _size_portrait() -> void:
	var side: float = _dlg_frame.custom_minimum_size.x
	var up: float = side * 0.2
	_dlg_picture.position = Vector2(0.0, -up)
	_dlg_picture.size = Vector2(side, side + up)
	var d: float = _dots() * (0.75 if PaceManager.is_low_power() else 1.0)
	_dlg_studio.size = Vector2i(int(side * d), int((side + up) * d))
	var m: ShaderMaterial = _dlg_picture.material as ShaderMaterial
	m.set_shader_parameter("dots", _dlg_picture.size)
	m.set_shader_parameter("head", up)
	m.set_shader_parameter("corners", Vector4(18, 18, 18, 18))
	if _dlg_who != "":
		_frame_portrait()


func _frame_portrait() -> void:
	var f: Array = Portraits.of(_dlg_who)
	var dots: Vector2 = Vector2(_dlg_studio.size)
	var side: float = dots.x
	var up: float = dots.y - dots.x
	_dlg_studio.frame(dots, side * float(f[0]) * 1.08, side * float(f[1]), up + side * (float(f[2]) * 1.08 - 0.06), float(f[3]))


func _place_name_tag() -> void:
	if _dlg_name == null or _dlg_box == null:
		return
	var sz: Vector2 = _view()
	var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
	_dlg_box.position.y = sz.y - float(ins.get("bottom", 0.0)) - EDGE - 5.0 - _dlg_box.size.y
	_dlg_name.reset_size()
	_dlg_name.position = _dlg_box.position + Vector2(_dlg_frame.custom_minimum_size.x + 24.0, -_dlg_name.size.y * 0.56)
	_dlg_next.position = _dlg_box.position + _dlg_box.size - Vector2(30.0, 25.0)


func _place_menu() -> void:
	var sz: Vector2 = _view()
	var lying: bool = sz.x > sz.y
	var grid: GridContainer = _menu_card.get_node("Column/Keys") as GridContainer
	grid.columns = 2 if lying else 1
	var wide: float = minf(sz.x - 32.0, 560.0 if lying else 340.0)
	for b: Button in [_menu_resume, _menu_map, _menu_sound, _menu_restart, _menu_home, _menu_bag, _menu_fps_btn]:
		b.custom_minimum_size = Vector2(0.0, 44.0 if lying else 46.0)
		(b.get_node("Icon") as Control).position.y = b.custom_minimum_size.y * 0.5 - 10.5
	_menu_card.custom_minimum_size = Vector2(wide, 0.0)
	_menu_card.reset_size()
	_menu_card.position = ((sz - _menu_card.size) * 0.5).round()


func _place_story() -> void:
	var sz: Vector2 = _view()
	var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
	var room: Vector2 = Vector2(sz.x - float(ins.get("left", 0.0)) - float(ins.get("right", 0.0)) - 26.0, sz.y - float(ins.get("top", 0.0)) - float(ins.get("bottom", 0.0)) - 28.0)
	var lying: bool = sz.x > sz.y * 1.05
	_story_split.vertical = not lying
	var art: Vector2
	if lying:
		var h: float = minf(room.y - 20.0, 400.0)
		art = Vector2(minf(h * 1.32, room.x * 0.5), h)
		_story_card.custom_minimum_size = Vector2(minf(room.x, art.x + 400.0), 0.0)
	else:
		var w: float = minf(room.x, 560.0) - 18.0
		art = Vector2(w, minf(w / 1.42, room.y * 0.5))
		_story_card.custom_minimum_size = Vector2(w + 18.0, 0.0)
	_story_art.custom_minimum_size = art
	var d: float = _dots() * (0.7 if PaceManager.is_low_power() else 1.0)
	_story_studio.size = Vector2i(int(art.x * d), int(art.y * d))
	_story_studio.page_size(art * d)
	var m: ShaderMaterial = _story_art.material as ShaderMaterial
	m.set_shader_parameter("dots", art)
	m.set_shader_parameter("corners", Vector4(20, 20, 20, 20))
	var words: float = (_story_card.custom_minimum_size.x - art.x - 54.0) if lying else art.x - 22.0
	for l: Label in [_story_title, _story_body]:
		l.custom_minimum_size.x = words
		l.size = Vector2(words, 0.0)          # a label only knows how high it is once it knows how wide
	# two buttons side by side, or one over the other when their words are long; lying down there is no height to spare
	for small: bool in [false, true]:
		var row: float = -12.0
		for b: Button in _story_btns.get_children():
			b.add_theme_font_size_override("font_size", 15 if small else 18)
			b.custom_minimum_size = Vector2(110.0 if small else 150.0, 42.0 if small else 48.0)
			b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			row += b.get_combined_minimum_size().x + 12.0
		_story_btns.vertical = row > words
		if not _story_btns.vertical or not lying:
			break
	if _story_btns.vertical:
		for b: Button in _story_btns.get_children():
			b.custom_minimum_size.x = minf(words, 260.0)
	_settle_story()


## the card is just as high as what is written on it, and stands in the middle
func _settle_story() -> void:
	_story_card.reset_size()
	_story_card.position = ((_view() - _story_card.size) * 0.5).round()


# ---------- words ----------
func _refresh_labels() -> void:
	(_btn_sound.get_node("Icon") as UiIcon).kind = "sound" if SynthAudio.enabled else "mute"
	(_menu_sound.get_node("Icon") as UiIcon).kind = "sound" if SynthAudio.enabled else "mute"
	_btn_map.tooltip_text = I18n.t("Mapa")
	_menu_title.text = I18n.t("Pausa")
	_menu_resume.text = I18n.t("Continuar")
	_menu_map.text = I18n.t("Mapa da região")
	_menu_sound.text = I18n.t("Som: ligado" if SynthAudio.enabled else "Som: desligado")
	_menu_restart.text = I18n.t("Reiniciar Capítulo")
	_menu_home.text = I18n.t("Tela inicial")
	_menu_bag.text = I18n.t("Mochila")
	_menu_bag.visible = Pilot.by_keys and _bag.get_child_count() > 0      # a finger goes straight to the bag
	_menu_fps_btn.visible = not _menu_bag.visible
	_menu_fps_btn.text = "%s: %s" % [I18n.t("Mostrar FPS"), I18n.t("Ligado" if PaceManager.show_telemetry else "Desligado")]
	for i in I18n.LANGS.size():
		var active: bool = I18n.lang == I18n.LANGS[i]
		UiTheme.style_button(_menu_lang_btns[i], UiTheme.COL_GOLD if active else UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 16, UiTheme.COL_GOLD_DARK if active else Color.WHITE, 2, 15, 6, 4)
	var q_keys: Array[String] = ["Auto", "Alto", "Médio", "Leve"]
	for i in q_keys.size():
		_menu_qual_btns[i].text = I18n.t(q_keys[i])
		var active: bool = PaceManager.mode == i
		UiTheme.style_button(_menu_qual_btns[i], UiTheme.COL_MINT if active else UiTheme.COL_CREAM_SOFT, Color("#ffffff") if active else UiTheme.COL_COCOA, 16, Color("#499450") if active else Color.WHITE, 2, 14, 4, 4)
	_telemetry_panel.visible = PaceManager.show_telemetry


func _clear_children(container: Node) -> void:
	for ch in container.get_children():
		container.remove_child(ch)
		ch.queue_free()


# ---------- the bag ----------
func refresh_inventory() -> void:
	_clear_children(_bag)
	var now: Dictionary = {}
	for item_id in GameState.ITEM_ORDER:
		var cnt: int = GameState.item_count(item_id)
		if cnt <= 0:
			continue
		now[item_id] = cnt
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(52, 52)
		UiTheme.style_button(b, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 16, Color.WHITE, 3, 12, 0, 0)
		b.tooltip_text = I18n.t(str(GameState.get_item_info(item_id).get("name", item_id)))
		var p: TextureRect = UiTheme.photo_rect("item_" + str(item_id), 46.0)
		p.position = Vector2(3, 3)
		p.size = Vector2(46, 46)
		b.add_child(p)
		if cnt > 1:
			var badge: PanelContainer = PanelContainer.new()
			badge.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CORAL, 10, Color.WHITE, 2, 5, 0, 0))
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var l: Label = Label.new()
			l.text = str(cnt)
			UiTheme.style_label(l, Color.WHITE, 12)
			badge.add_child(l)
			badge.position = Vector2(35, -7)
			b.add_child(badge)
		b.pressed.connect(func() -> void:
			SynthAudio.play_sfx("tap")
			item_tapped.emit(item_id)
		)
		_bag.add_child(b)
		if int(_bag_seen.get(item_id, 0)) < cnt and is_inside_tree():
			b.pivot_offset = Vector2(26, 26)
			b.scale = Vector2(0.3, 0.3)
			b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bag_seen = now
	_bag.visible = not now.is_empty()
	_place_bag()


# ---------- slips of paper ----------
func show_toast(text_key: String, dur: float = 3.2) -> void:
	var all: String = I18n.t(text_key)
	var cut: int = text_key.find(" — ")
	# the name of a place and what it is like go on two lines, each in its own words; a hint is only a hint
	var place: bool = cut > 0 and Ch1Places.SUBTITLES.values().has(text_key.substr(cut + 3))
	var title: String = I18n.t(text_key.substr(0, cut)) if place else ""
	_toast_small.visible = place
	_toast_small.text = I18n.t(text_key.substr(cut + 3)) if place else ""
	_toast_label.text = title if title != "" else all
	var is_hint: bool = not place and all.length() > 26
	UiTheme.style_label(_toast_label, UiTheme.COL_COCOA if is_hint else UiTheme.COL_CORAL, 15 if is_hint else 19)
	# a hint has a line of its own; the name of a place fits between the button on the left and the two on the right
	var all_room: float = _view().x - (_safe.offset_left - _safe.offset_right)
	var room: float = minf(all_room - 44.0, 460.0) if is_hint else all_room - 54.0 - 108.0 - 36.0
	_toast_label.custom_minimum_size.x = 0.0
	UiTheme.fit_text(_toast_label, 15 if is_hint else 19, room, 15 if is_hint else 14)
	if _toast_label.autowrap_mode != TextServer.AUTOWRAP_OFF:
		_toast_label.custom_minimum_size.x = room
		_toast_label.size.x = room
	if title != "":
		UiTheme.fit_text(_toast_small, 13, room, 9)
	var fresh: bool = not _toast_panel.visible
	if _toast_fall != null:
		_toast_fall.kill()                    # the one before may still be falling into place
	_toast_panel.modulate.a = 1.0
	_toast_panel.visible = true
	_toast_timer = dur
	_toast_panel.reset_size()
	var settle: Callable = func() -> void:
		_toast_panel.reset_size()
		var x: float = (all_room - _toast_panel.size.x) * 0.5
		_toast_panel.position.x = roundf(x if is_hint else maxf(54.0, minf(x, all_room - 108.0 - _toast_panel.size.x)))
	settle.call()
	var y: float = 56.0 if is_hint and _view().x < 700.0 else 0.0
	_toast_panel.position.y = y
	if is_inside_tree():
		settle.call_deferred()
		if fresh:
			_toast_panel.modulate.a = 0.0
			_toast_panel.position.y = y - 70.0
			_toast_fall = _toast_panel.create_tween().set_parallel(true)
			_toast_fall.tween_property(_toast_panel, "position:y", y, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_toast_fall.tween_property(_toast_panel, "modulate:a", 1.0, 0.16)


func show_got(item_id: String, amount: int = 1) -> void:
	_show_found(UiTheme.photo_rect("item_" + item_id, 70.0), I18n.t("Você ganhou"), "%s%s" % [I18n.t(str(GameState.get_item_info(item_id).get("name", item_id))), ("  ×%d" % amount) if amount > 1 else ""], 2.4)


func show_egg(egg_count: int) -> void:
	_show_found(UiIcon.make("star", 58.0, UiTheme.COL_GOLD), I18n.t("Segredo descoberto!"), "%d / %d" % [egg_count, GameState.TOTAL_EGGS], 2.8)
	SynthAudio.play_sfx("item")


func _show_found(picture: Control, small: String, big: String, dur: float) -> void:
	_clear_children(_got_photo)
	picture.size = picture.custom_minimum_size
	picture.position = (_got_photo.custom_minimum_size - picture.size) * 0.5
	picture.pivot_offset = picture.size * 0.5
	_got_photo.add_child(picture)
	_got_small.text = small
	_got_name.text = big
	_got_panel.visible = true
	_got_timer = dur
	_got_panel.reset_size()
	var place: Callable = func() -> void:
		_got_panel.reset_size()
		# above Marina, or beside her when there is no height to spare: she is holding the thing over her head
		var free: float = _view().x - (_safe.offset_left - _safe.offset_right) - _got_panel.size.x
		_got_panel.position = Vector2(roundf(free * 0.5), roundf(_view().y * 0.15)) if _view().y > _view().x else Vector2(roundf(free * 0.92), roundf(_view().y * 0.3))
	place.call()
	if is_inside_tree():
		place.call_deferred()
		UiTheme.pop_in(_got_panel, 0.7, 0.36)
		picture.scale = Vector2(0.4, 0.4)
		var tw: Tween = picture.create_tween()
		tw.tween_property(picture, "scale", Vector2(1.12, 1.12), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(picture, "scale", Vector2.ONE, 0.25)


# ---------- the curtain between two places ----------
func fade_to_color(col: Color, dur: float = 0.28) -> void:
	_wipe_rect.color = Color(col.r, col.g, col.b, 0.0)
	_wipe_rect.visible = true
	var tw: Tween = create_tween()
	tw.tween_property(_wipe_rect, "color:a", 1.0, dur)
	await tw.finished


func fade_from_color(dur: float = 0.34) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(_wipe_rect, "color:a", 0.0, dur)
	await tw.finished
	_wipe_rect.visible = false


# ---------- the illustrated pages ----------
func _open_story(page: String) -> void:
	var a: StageArt = load("res://art/pages/%s.res" % page) as StageArt if page != "" else null
	_story_art.visible = a != null
	if a != null:
		var d: Vector2 = _story_art.custom_minimum_size * _dots()
		_story_studio.show_page(a, d if d.x > 1.0 else Vector2(480, 320))
	if not _story_backdrop.visible:
		await _story_still.take(Color(0.14, 0.09, 0.2, 0.42), [self as CanvasLayer])
		_story_backdrop.visible = true
	_place_story()
	_story_studio.render_target_update_mode = (SubViewport.UPDATE_ONCE if PaceManager.get_subviewport_interval() > 0.0 else SubViewport.UPDATE_ALWAYS) if a != null else SubViewport.UPDATE_DISABLED
	UiTheme.pop_in(_story_card, 0.9, 0.32)


func _close_story() -> void:
	_story_backdrop.visible = false
	_story_still.wake()
	_story_studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_story_studio.clear()


func _story_button(label: String, idx: int, main: bool) -> Button:
	var b: Button = Button.new()
	b.text = I18n.t(label)
	b.custom_minimum_size = Vector2(150, 48)
	UiTheme.style_button(b, UiTheme.COL_CORAL if main else UiTheme.COL_CREAM_SOFT, Color.WHITE if main else UiTheme.COL_COCOA, 24, UiTheme.COL_CORAL_DARK if main else Color.WHITE, 2, 18, 22, 4)
	b.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_story_btn_picked.emit(idx)
	)
	return b


func show_story_page(title_key: String, body_key: String, btn_key: String, art_key: String = "", keep: bool = false) -> void:
	_story_title.text = I18n.t(title_key)
	_story_body.text = I18n.t(body_key)
	_story_meta.visible = false
	_story_stars.visible = false
	_clear_children(_story_btns)
	_story_btns.add_child(_story_button(btn_key, 0, true))
	await _open_story(str(PAGES.get(art_key, art_key)))
	await _story_btn_picked
	if not keep:
		_close_story()


func show_story_cards(cards: Array[Dictionary]) -> void:
	for i in cards.size():
		var c: Dictionary = cards[i]
		var last: bool = i == cards.size() - 1
		await show_story_page(str(c.get("title", "")), str(c.get("text", "")), "Começar" if last else "Continuar", "%d:%d" % [GameState.chapter, int(c.get("art", i))], not last)


func show_end_card(minutes: int, eggs_found: int, eggs_total: int, title_key: String = "Fim do Capítulo 1", body_key: String = "O Mingau voltou para casa, o Sopro ganhou uma amiga e a Marina ganhou um caminho: o Porto das Nuvens. Naquela noite, a caixinha de música tocou até ela dormir... e a Marina sonhou.", explore_key: String = "Passear pela vila") -> int:
	_story_title.text = I18n.t(title_key)
	_story_body.text = I18n.t(body_key)
	_story_meta.text = "%d %s  •  %d/%d (%s)" % [minutes, I18n.t("min de aventura"), eggs_found, eggs_total, I18n.t("de 10 segredos")]
	_story_meta.visible = true
	_story_stars.visible = true
	_clear_children(_story_stars)
	for k in eggs_total:
		_story_stars.add_child(UiIcon.make("star", 21.0, UiTheme.COL_GOLD if k < eggs_found else Color("#eadfcf")))
	_clear_children(_story_btns)
	_story_btns.add_child(_story_button(explore_key, 0, true))
	_story_btns.add_child(_story_button("Tela inicial", 1, false))
	await _open_story(str(PAGES.get("%d:end" % GameState.chapter, "sono")))
	var idx: int = await _story_btn_picked
	_close_story()
	return idx


# ---------- the pause card ----------
func open_menu() -> void:
	_bag_open = false
	SynthAudio.play_sfx("tap")
	_refresh_labels()
	_menu_backdrop.visible = true
	_place_menu()
	UiTheme.pop_in(_menu_card, 0.9, 0.24)


func close_menu() -> void:
	SynthAudio.play_sfx("tap")
	_menu_backdrop.visible = false


func is_modal_open() -> bool:
	return _menu_backdrop.visible or _dlg_active or _story_backdrop.visible


# ---------- without a finger ----------
func pilot_level() -> int:
	if _menu_backdrop.visible:
		return 50
	if _story_backdrop.visible:
		return 40
	if _dlg_active:
		return 30
	return 20 if _bag_open and _bag.get_child_count() > 0 else 0


func pilot_choices() -> Array[Dictionary]:
	if _menu_backdrop.visible:
		var L: Array = [_menu_resume, _menu_map, _menu_sound, _menu_restart, _menu_home, _menu_bag, _menu_fps_btn]
		return Pilot.buttons(L + _menu_lang_btns + _menu_qual_btns, _menu_resume)
	if _story_backdrop.visible:
		return Pilot.buttons(_story_btns.get_children(), _story_btns.get_child(0) as Button if _story_btns.get_child_count() > 0 else null)
	if _dlg_active:
		return Pilot.buttons(_dlg_choices.get_children(), _dlg_choices.get_child(0) as Button) if _dlg_waiting_choice and _dlg_done_typing else [] as Array[Dictionary]
	return Pilot.buttons(_bag.get_children())


func pilot_act() -> bool:
	if _menu_backdrop.visible or _story_backdrop.visible or not _dlg_active or _dlg_waiting_choice and _dlg_done_typing:
		return false
	_advance()
	return true


## the clever key: it closes, it says no, it hurries the words
func pilot_back() -> void:
	if _menu_backdrop.visible:
		close_menu()
	elif _story_backdrop.visible:
		if _story_btns.get_child_count() == 1:
			(_story_btns.get_child(0) as Button).pressed.emit()
	elif _dlg_active:
		if _dlg_waiting_choice and _dlg_done_typing:
			(_dlg_choices.get_child(_dlg_choices.get_child_count() - 1) as Button).pressed.emit()
		else:
			_advance()
	else:
		_bag_open = false
		SynthAudio.play_sfx("tick")


func pilot_key(_action: String) -> void:
	if _bag_open and not _dlg_active and not _menu_backdrop.visible:
		_bag_open = false
		SynthAudio.play_sfx("tick")


## the ring goes to the things in the bag; the arrows go from one to the next
func open_bag() -> void:
	if _bag.get_child_count() == 0:
		SynthAudio.play_sfx("bad")
		return
	_bag_open = true
	SynthAudio.play_sfx("tap")


func _on_hand_changed(by_keys: bool) -> void:
	if not by_keys:
		_bag_open = false
	_refresh_labels()
	if _menu_backdrop.visible:
		_place_menu()


# ---------- the talking box ----------
## who is speaking (while the words are still coming out)
func voice() -> String:
	return speaker if _dlg_active and not _dlg_done_typing else ""


func is_talking() -> bool:
	return _dlg_active


## how much of the screen the words take, in canvas dots
func dialogue_height() -> float:
	return _dlg_box.size.y if _dlg_active and _dlg_box != null else 0.0


func say(speaker_id: String, text_key: String) -> void:
	await _open_dialogue(speaker_id, text_key, [])


func ask(speaker_id: String, text_key: String, options: Array[String]) -> int:
	return await _open_dialogue(speaker_id, text_key, options)


func _set_dialogue_portrait(speaker_id: String) -> void:
	if speaker_id == "narr" or speaker_id.is_empty():
		_dlg_frame.visible = false
		_dlg_studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	var look: String = VinylCharacter.marina_look() if speaker_id == "marina" else speaker_id
	if _dlg_who != speaker_id or not is_instance_valid(_dlg_person) or _dlg_person.char_id != look:
		_dlg_who = speaker_id
		_dlg_person = null
		if speaker_id == "capitao":
			# the parrot on Dona Maré's shoulder
			var bird: MeshInstance3D = ToyModels.toy("papagaio")
			bird.rotation.y = float(Portraits.of(speaker_id)[4]) - PI * 0.5
			_dlg_studio.show_thing(bird, 0.5, Vector3(0.0, 0.2, 0.0))
		else:
			_dlg_person = VinylCharacter.new()
			_dlg_person.in_studio = true
			_dlg_person.setup(look, 1.0)
			_dlg_studio.show_person(_dlg_person, speaker_id, Vector2(_dlg_studio.size))
		_frame_portrait()
	var col: Color = VinylCharacter.SPEAKER_COLORS.get(speaker_id, UiTheme.COL_GOLD) as Color
	_dlg_frame.add_theme_stylebox_override("panel", UiTheme.box(col.lerp(Color("#fff3dc"), 0.72), 18, col.lerp(Color.WHITE, 0.45), 2, 0, 0, 0))
	if _dlg_person != null:
		_dlg_person.is_talking = true
		_dlg_person.mood = line_mood if line_mood != "normal" or speaker_id != "marina" else "happy"
	_dlg_frame.visible = true
	_dlg_studio.render_target_update_mode = SubViewport.UPDATE_ONCE if PaceManager.get_subviewport_interval() > 0.0 else SubViewport.UPDATE_ALWAYS


func _open_dialogue(speaker_id: String, text_key: String, options: Array[String]) -> int:
	_dlg_active = true
	speaker = speaker_id
	line_mood = Moods.of(text_key)
	_dlg_waiting_choice = options.size() > 0
	_dlg_signal_fired = false
	var narr: bool = speaker_id == "narr" or speaker_id.is_empty()
	_dlg_name.visible = not narr
	if not narr:
		var look: Dictionary = VinylCharacter.LOOKS.get(speaker_id, {}) as Dictionary
		_dlg_name_label.text = I18n.t(str(look.get("name", speaker_id.capitalize())))
		_dlg_name.add_theme_stylebox_override("panel", UiTheme.paper(15, 13, 2, 2, VinylCharacter.SPEAKER_COLORS.get(speaker_id, UiTheme.COL_CORAL) as Color))
	_dlg_box.add_theme_stylebox_override("panel", UiTheme.paper(24, 18, 13, 5, UiTheme.COL_NIGHT, Color(1.0, 1.0, 1.0, 0.28)) if narr else UiTheme.paper(24, 13, 12, 5))
	_dlg_text.add_theme_color_override("default_color", Color("#fff6e6") if narr else UiTheme.COL_COCOA)
	_dlg_next.ink = Color("#ffd27a") if narr else UiTheme.COL_CORAL
	_set_dialogue_portrait(speaker_id)

	var words: String = I18n.t_bbcode(text_key)
	_dlg_text.text = "[center]%s[/center]" % words.replace("#d94e3f", "#ffd27a") if narr else words
	_dlg_text.visible_characters = 0
	_dlg_visible_chars = 0.0
	_dlg_done_typing = false
	_dlg_next.visible = false

	_clear_children(_dlg_choices)
	_dlg_choices.visible = false
	for i in options.size():
		var b: Button = Button.new()
		b.text = I18n.t(options[i])
		b.custom_minimum_size = Vector2(0, 44)
		var main: bool = i == 0
		UiTheme.style_button(b, UiTheme.COL_CORAL if main else UiTheme.COL_CREAM_SOFT, Color.WHITE if main else UiTheme.COL_COCOA, 21, UiTheme.COL_CORAL_DARK if main else Color("#ecd9c0"), 2, 16, 14, 6)
		b.pressed.connect(func() -> void:
			if _dlg_signal_fired:
				return
			_dlg_signal_fired = true
			SynthAudio.play_sfx("tap")
			_close_dialogue()
			_choice_picked.emit(i)
		)
		_dlg_choices.add_child(b)

	var fresh: bool = not _dlg_catcher.visible
	_dlg_catcher.visible = true
	_place_dialogue()
	if is_inside_tree():
		_place_dialogue.call_deferred()
		if fresh:
			_dlg_catcher.modulate.a = 0.0
			_dlg_catcher.create_tween().tween_property(_dlg_catcher, "modulate:a", 1.0, 0.14)
	if _dlg_waiting_choice:
		var chosen: int = await _choice_picked
		return chosen
	await _dlg_finished
	return 0


func _close_dialogue() -> void:
	_dlg_active = false
	_dlg_catcher.visible = false
	_dlg_choices.visible = false
	_dlg_next.visible = false
	_dlg_studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(_dlg_person):
		_dlg_person.is_talking = false


func _on_dlg_catcher_input(event: InputEvent) -> void:
	# a touch arrives here as the left button of a mouse as well: only that one counts, or each tap would count twice
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT or mb.is_echo():
		return
	if not _dlg_active:
		return
	_dlg_catcher.accept_event()
	_advance()


## the words that are still coming out come out at once; the next time, on to the next ones
func _advance() -> void:
	if not _dlg_done_typing:
		_finish_typing()
		return
	if _dlg_waiting_choice:
		return
	if not _dlg_signal_fired:
		_dlg_signal_fired = true
		SynthAudio.play_sfx("tick")
		_close_dialogue()
		_dlg_finished.emit()


func _finish_typing() -> void:
	_dlg_done_typing = true
	_dlg_text.visible_characters = -1
	if is_instance_valid(_dlg_person):
		_dlg_person.is_talking = false
	if _dlg_waiting_choice:
		_dlg_choices.visible = true
		_place_dialogue()
	else:
		_dlg_next.visible = true


func _process(delta: float) -> void:
	_t += delta
	if _dlg_active and not _dlg_done_typing:
		_dlg_visible_chars += delta * 48.0
		if int(_dlg_visible_chars) >= _dlg_text.get_total_character_count():
			_finish_typing()
		else:
			_dlg_text.visible_characters = int(_dlg_visible_chars)
	if _dlg_next.visible:
		_dlg_next.position.y = _dlg_box.position.y + _dlg_box.size.y - 27.0 + sin(_t * 7.0) * 2.4
	# while somebody talks, the bag and the map step aside
	var away: float = 0.0 if _dlg_active or _story_backdrop.visible else 1.0
	if _bag.modulate.a != away:
		_bag.modulate.a = move_toward(_bag.modulate.a, away, delta * 5.0)
		_btn_map.modulate.a = _bag.modulate.a
		_btn_sound.modulate.a = _bag.modulate.a
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer < 0.25:
			_toast_panel.modulate.a = maxf(0.0, _toast_timer * 4.0)
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
			_toast_panel.modulate.a = 1.0
	if _got_timer > 0.0:
		_got_timer -= delta
		if _got_timer < 0.2:
			_got_panel.modulate.a = maxf(0.0, _got_timer * 5.0)
		if _got_timer <= 0.0:
			_got_panel.visible = false
			_got_panel.modulate.a = 1.0
	var sv_iv: float = PaceManager.get_subviewport_interval()
	if sv_iv > 0.0:
		_sv_accum += delta
		if _sv_accum >= sv_iv:
			_sv_accum = 0.0
			if _dlg_active and _dlg_frame.visible:
				_dlg_studio.render_target_update_mode = SubViewport.UPDATE_ONCE
			if _story_backdrop.visible and _story_art.visible:
				_story_studio.render_target_update_mode = SubViewport.UPDATE_ONCE
	if _telemetry_panel.visible:
		_telemetry_accum += delta
		if _telemetry_accum >= 0.25:
			_telemetry_accum = 0.0
			_telemetry_label.text = PaceManager.get_telemetry_text()
