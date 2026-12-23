class_name TitleScreen
extends Node3D
## Live 3D Vila Ventania diorama start menu with Portrait + Landscape layout, 3-chapter cards,
## full PT/EN/FR/JA language selector, new-game confirmation modal, and quick graphics options.

var _world: WorldScene
var _orbit_t: float = 0.0
const DUO: Vector3 = Vector3(13.5, 0.0, 11.7)      ## where they stand, by the fountain

var _mingau_preview: VinylCharacter = null

var _safe_margin: MarginContainer
var _root_v: VBoxContainer
var _main_split: BoxContainer
var _left_col: VBoxContainer
var _right_col: VBoxContainer
var _mid_sp: Control

var _logo_wrap: Control
var _title_lbl: LogoText
var _sub_pill: PanelContainer
var _sub_lbl: Label
var _btn_sound: Button
var _btn_opts: Button

var _ch1_small: Label
var _ch1_title: Label
var _btn_continue: Button
var _btn_new: Button
var _btn_start: Button

var _ch2_small: Label
var _ch2_title: Label
var _ch2_badge: Label
var _ch3_small: Label
var _ch3_title: Label
var _ch3_badge: Label

var _lang_btns: Array[Button] = []

# Confirmation modal for overwriting an existing save
var _confirm_backdrop: ColorRect
var _confirm_title: Label
var _confirm_body: Label
var _confirm_yes: Button
var _confirm_no: Button

# Quick Graphics / Options modal
var _opts_backdrop: ColorRect
var _opts_title: Label
var _opts_qual_lbl: Label
var _opts_qual_btns: Array[Button] = []
var _opts_fps_btn: Button
var _opts_close: Button

var _launching: bool = false
var _is_portrait_mode: bool = true


func _ready() -> void:
	_world = WorldScene.new()
	_world.preview_mode = true
	add_child(_world)
	_spawn_title_duo()

	_build_ui()
	add_to_group(Pilot.GROUP)
	PaceManager.layout_changed.connect(_on_layout_changed)
	PaceManager.quality_changed.connect(_on_quality_changed)
	I18n.language_changed.connect(_on_language_changed)
	SynthAudio.sound_toggled.connect(_on_sound_toggled)
	_on_layout_changed(PaceManager.layout_info)
	_refresh_labels()
	SynthAudio.play_song("title")
	RenderingServer.frame_post_draw.connect(func() -> void: print("Marina: abertura na tela em %d ms" % Time.get_ticks_msec()), CONNECT_ONE_SHOT)


func _exit_tree() -> void:
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)
	if I18n.language_changed.is_connected(_on_language_changed):
		I18n.language_changed.disconnect(_on_language_changed)
	if SynthAudio.sound_toggled.is_connected(_on_sound_toggled):
		SynthAudio.sound_toggled.disconnect(_on_sound_toggled)


func _spawn_title_duo() -> void:
	if _world == null or _world.marina == null:
		return
	for id: String in _world.npcs:         # nobody has anything to ask before the story begins
		(_world.npcs[id] as VinylCharacter).set_indicator_visible(false)
	# Marina and Mingau by the fountain, suitcase at their feet, glad to see you
	_world.marina.wear("marina")
	_world.marina.position = DUO
	_world.marina.target_yaw = PI * 0.25
	_world.marina.rotation.y = PI * 0.25
	_mingau_preview = VinylCharacter.new()
	_mingau_preview.setup("mingau", 4.2)
	_mingau_preview.mood = "happy"
	_mingau_preview.position = DUO + Vector3(0.78, 0.0, 0.12)
	_mingau_preview.target_yaw = PI * 0.25
	_mingau_preview.rotation.y = PI * 0.25
	_world.add_child(_mingau_preview)
	var bag: MeshInstance3D = ToyModels.toy("mala")
	if bag != null:
		bag.position = DUO + Vector3(-0.5, 0.0, 0.5)
		bag.rotation.y = 0.5
		_world.add_child(bag)


# ---------- without a finger ----------
func pilot_level() -> int:
	if _launching:
		return 0
	return 21 if _confirm_backdrop.visible else (20 if _opts_backdrop.visible else 10)


func pilot_choices() -> Array[Dictionary]:
	if _confirm_backdrop.visible:
		return Pilot.buttons([_confirm_yes, _confirm_no], _confirm_no)
	if _opts_backdrop.visible:
		return Pilot.buttons(_opts_qual_btns + [_opts_fps_btn, _opts_close], _opts_close)
	# it starts on the adventure that was played last
	var L: Array = []
	var main: Button = null
	var when: int = 0
	for ch in _ch_cards:
		var c: Dictionary = _ch_cards[ch]
		var b: Button = c["cont"] if (c["cont"] as Button).visible else c["start"]
		L.append_array([b, c["new"]])
		var t: int = int(FileAccess.get_modified_time(GameState.save_path_for(int(ch)))) if (c["cont"] as Button).visible else 0
		if main == null or t > when:
			main = b
			when = t
	return Pilot.buttons(L + _lang_btns + [_btn_opts, _btn_sound], main)


func pilot_back() -> void:
	if _confirm_backdrop.visible or _opts_backdrop.visible:
		SynthAudio.play_sfx("tap")
		_confirm_backdrop.visible = false
		_opts_backdrop.visible = false
	elif OS.has_feature("android"):
		get_tree().quit()


func _on_language_changed(_lang: String) -> void:
	_refresh_labels()


func _on_sound_toggled(_enabled: bool) -> void:
	_refresh_labels()


func _on_quality_changed(_tier: int, _cfg: Dictionary) -> void:
	_refresh_labels()


func _build_ui() -> void:
	var cl: CanvasLayer = CanvasLayer.new()
	cl.layer = 5
	add_child(cl)

	_safe_margin = MarginContainer.new()
	_safe_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_safe_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_safe_margin)

	_root_v = VBoxContainer.new()
	_root_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_v.add_theme_constant_override("separation", 10)
	_safe_margin.add_child(_root_v)

	# Top utility bar: Options + Sound pill
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_v.add_child(top_bar)

	var sp_top: Control = Control.new()
	sp_top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(sp_top)

	_btn_opts = UiIcon.button("gear", 44.0)
	_btn_opts.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_opts_backdrop.visible = true
		UiTheme.pop_in(_opts_backdrop.get_node("Center/Card") as Control)
	)
	top_bar.add_child(_btn_opts)

	_btn_sound = UiIcon.button("sound", 44.0)
	_btn_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
	)
	top_bar.add_child(_btn_sound)

	# Responsive main split container (vertical in Portrait, horizontal in Landscape)
	_main_split = BoxContainer.new()
	_main_split.vertical = true
	_main_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_main_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_main_split.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_split.add_theme_constant_override("separation", 12)
	_root_v.add_child(_main_split)

	# LEFT / TOP: Floating Logo + clear diorama view
	_left_col = VBoxContainer.new()
	_left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_col.add_theme_constant_override("separation", 6)
	_main_split.add_child(_left_col)

	var logo_cc: CenterContainer = CenterContainer.new()
	logo_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_col.add_child(logo_cc)

	var logo_v: VBoxContainer = VBoxContainer.new()
	logo_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_v.add_theme_constant_override("separation", 2)
	logo_cc.add_child(logo_v)
	_logo_wrap = logo_v

	_title_lbl = LogoText.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo_v.add_child(_title_lbl)

	var sub_cc: CenterContainer = CenterContainer.new()
	sub_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_v.add_child(sub_cc)

	var sub_pill: PanelContainer = PanelContainer.new()
	sub_pill.add_theme_stylebox_override("panel", UiTheme.paper(22, 21, 3, 4, UiTheme.COL_GOLD))
	sub_cc.add_child(sub_pill)
	_sub_pill = sub_pill

	_sub_lbl = Label.new()
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_sub_lbl, UiTheme.COL_COCOA, 22)
	sub_pill.add_child(_sub_lbl)

	_mid_sp = Control.new()
	_mid_sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mid_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_col.add_child(_mid_sp)

	# RIGHT / BOTTOM: Chapter cards + Language pills
	_right_col = VBoxContainer.new()
	_right_col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_right_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_right_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right_col.add_theme_constant_override("separation", 8)
	_main_split.add_child(_right_col)

	_build_chapter_cards(_right_col)
	_build_language_bar(_right_col)

	var ver_lbl: Label = Label.new()
	var app_ver: String = str(ProjectSettings.get_setting("application/config/version", "0.3.1"))
	ver_lbl.text = "v%s • Godot 4.8" % app_ver
	ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(ver_lbl, Color("#fffdf8"), 12)
	ver_lbl.add_theme_color_override("font_shadow_color", Color(0.18, 0.22, 0.28, 0.65))
	ver_lbl.add_theme_constant_override("shadow_offset_y", 1)
	_right_col.add_child(ver_lbl)

	_build_confirm_modal(cl)
	_build_options_modal(cl)


var _ch_cards: Dictionary = {}
var _pending_new_chapter: int = 1


func _build_chapter_cards(parent: VBoxContainer) -> void:
	_ch_cards.clear()
	for ch in [1, 2, 3]:
		_ch_cards[ch] = _make_chapter_card(parent, ch)


func _make_chapter_card(parent: VBoxContainer, ch: int) -> Dictionary:
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(364, 0)
	card.add_theme_stylebox_override("panel", UiTheme.paper(22, 9, 8, 4))
	parent.add_child(card)

	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 11)
	card.add_child(h)

	# a little model of where the chapter begins
	var tile: Panel = Panel.new()
	tile.custom_minimum_size = Vector2(56, 52)
	tile.add_theme_stylebox_override("panel", UiTheme.box([Color("#bfe8f4"), Color("#4a3a86"), Color("#f3e0bd")][ch - 1], 15, Color.TRANSPARENT, 0, 0, 0, 0))
	h.add_child(tile)
	var pic: TextureRect = UiTheme.photo_rect(["mini_vila", "mini_cratera", "mini_marte"][ch - 1], 82.0)
	pic.position = Vector2(-13, [-26, -25, -22][ch - 1])
	pic.size = Vector2(82, 82)
	tile.add_child(pic)

	var txt: VBoxContainer = VBoxContainer.new()
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	txt.add_theme_constant_override("separation", 1)
	h.add_child(txt)

	var sm: Label = Label.new()
	UiTheme.style_label(sm, UiTheme.COL_COCOA_SOFT, 12)
	txt.add_child(sm)

	var ti: Label = Label.new()
	UiTheme.style_label(ti, UiTheme.COL_COCOA, 17)
	txt.add_child(ti)

	var btns: HBoxContainer = HBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	btns.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(btns)

	var has_save: bool = GameState.has_save(ch)
	var btn_col: Color = UiTheme.COL_CORAL if ch == 1 else (Color("#7c4ec8") if ch == 2 else Color("#2f6b5a"))
	var btn_border: Color = UiTheme.COL_CORAL_DARK if ch == 1 else btn_col.darkened(0.24)

	var btn_cont: Button = Button.new()
	btn_cont.custom_minimum_size = Vector2(104, 42)
	UiTheme.style_button(btn_cont, btn_col, Color("#ffffff"), 18, btn_border, 2, 15, 12, 6)
	btn_cont.visible = has_save
	btn_cont.pressed.connect(func() -> void: _launch_chapter(ch, false))
	btns.add_child(btn_cont)

	var btn_new: Button = UiIcon.button("restart", 42.0, UiTheme.COL_CREAM_SOFT)
	btn_new.visible = has_save
	btn_new.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_pending_new_chapter = ch
		_confirm_body.text = I18n.tf("A aventura salva do Capítulo {n} será apagada.", {"n": ch})
		_confirm_backdrop.visible = true
		UiTheme.pop_in(_confirm_backdrop.get_node("Center/Card") as Control)
	)
	btns.add_child(btn_new)

	var btn_start: Button = Button.new()
	btn_start.custom_minimum_size = Vector2(96, 42)
	UiTheme.style_button(btn_start, btn_col, Color("#ffffff"), 20, btn_border, 2, 16, 14, 6)
	btn_start.visible = not has_save
	btn_start.pressed.connect(func() -> void: _launch_chapter(ch, true))
	btns.add_child(btn_start)

	return {"card": card, "small": sm, "title": ti, "cont": btn_cont, "new": btn_new, "start": btn_start}


func _build_language_bar(parent: VBoxContainer) -> void:
	var cc: CenterContainer = CenterContainer.new()
	parent.add_child(cc)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	cc.add_child(row)

	_lang_btns.clear()
	for code in I18n.LANGS:
		var lb: Button = Button.new()
		lb.text = str(I18n.LANG_LABELS[code])
		lb.custom_minimum_size = Vector2(78, 38)
		lb.pressed.connect(func() -> void:
			I18n.set_lang(code)
			SynthAudio.play_sfx("tap")
		)
		row.add_child(lb)
		_lang_btns.append(lb)


func _build_confirm_modal(cl: CanvasLayer) -> void:
	_confirm_backdrop = ColorRect.new()
	_confirm_backdrop.color = Color(0.18, 0.12, 0.16, 0.50)
	_confirm_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_backdrop.visible = false
	_confirm_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	cl.add_child(_confirm_backdrop)

	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.name = "Center"
	_confirm_backdrop.add_child(cc)

	var card: PanelContainer = PanelContainer.new()
	card.name = "Card"
	card.custom_minimum_size = Vector2(340, 0)
	card.add_theme_stylebox_override("panel", UiTheme.paper(28, 22, 18, 7))
	cc.add_child(card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	_confirm_title = Label.new()
	_confirm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_confirm_title, UiTheme.COL_COCOA, 24)
	v.add_child(_confirm_title)

	_confirm_body = Label.new()
	_confirm_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_body.custom_minimum_size = Vector2(300, 0)
	UiTheme.style_label(_confirm_body, UiTheme.COL_COCOA_SOFT, 17)
	v.add_child(_confirm_body)

	var btns: HBoxContainer = HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 10)
	v.add_child(btns)

	_confirm_yes = Button.new()
	_confirm_yes.custom_minimum_size = Vector2(138, 46)
	UiTheme.style_button(_confirm_yes, UiTheme.COL_CORAL, Color("#ffffff"), 20, UiTheme.COL_CORAL_DARK, 2, 16)
	_confirm_yes.pressed.connect(func() -> void:
		_confirm_backdrop.visible = false
		_launch_chapter(_pending_new_chapter, true)
	)
	btns.add_child(_confirm_yes)

	_confirm_no = Button.new()
	_confirm_no.custom_minimum_size = Vector2(106, 46)
	UiTheme.style_button(_confirm_no, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 20, Color("#e8d4bc"), 2, 16)
	_confirm_no.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_confirm_backdrop.visible = false
	)
	btns.add_child(_confirm_no)


func _build_options_modal(cl: CanvasLayer) -> void:
	_opts_backdrop = ColorRect.new()
	_opts_backdrop.color = Color(0.18, 0.12, 0.16, 0.50)
	_opts_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_opts_backdrop.visible = false
	_opts_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	cl.add_child(_opts_backdrop)

	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.name = "Center"
	_opts_backdrop.add_child(cc)

	var card: PanelContainer = PanelContainer.new()
	card.name = "Card"
	card.custom_minimum_size = Vector2(350, 0)
	card.add_theme_stylebox_override("panel", UiTheme.paper(28, 20, 18, 7))
	cc.add_child(card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)

	_opts_title = Label.new()
	_opts_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_opts_title, UiTheme.COL_COCOA, 24)
	v.add_child(_opts_title)

	_opts_qual_lbl = Label.new()
	_opts_qual_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_opts_qual_lbl, UiTheme.COL_COCOA_SOFT, 15)
	v.add_child(_opts_qual_lbl)

	var qrow: HBoxContainer = HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 6)
	v.add_child(qrow)

	_opts_qual_btns.clear()
	for qm in [PaceManager.Mode.AUTO, PaceManager.Mode.HIGH, PaceManager.Mode.MEDIUM, PaceManager.Mode.LOW]:
		var qb: Button = Button.new()
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		qb.custom_minimum_size = Vector2(0, 40)
		qb.pressed.connect(func() -> void:
			PaceManager.set_mode(qm)
			SynthAudio.play_sfx("tap")
			_refresh_labels()
		)
		qrow.add_child(qb)
		_opts_qual_btns.append(qb)

	_opts_fps_btn = Button.new()
	_opts_fps_btn.custom_minimum_size = Vector2(0, 42)
	_opts_fps_btn.pressed.connect(func() -> void:
		PaceManager.set_show_telemetry(not PaceManager.show_telemetry)
		SynthAudio.play_sfx("tap")
		_refresh_labels()
	)
	v.add_child(_opts_fps_btn)

	_opts_close = Button.new()
	_opts_close.custom_minimum_size = Vector2(0, 44)
	UiTheme.style_button(_opts_close, UiTheme.COL_CORAL, Color("#ffffff"), 20, UiTheme.COL_CORAL_DARK, 2, 17)
	_opts_close.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_opts_backdrop.visible = false
	)
	v.add_child(_opts_close)


func _launch_chapter(ch: int, is_new_game: bool) -> void:
	if _launching:
		return
	_launching = true
	SynthAudio.play_sfx("ok")
	if is_new_game:
		GameState.reset_chapter(ch)
	else:
		GameState.load_game(ch)
	get_tree().change_scene_to_file("res://scenes/world_scene.tscn")


func _on_layout_changed(info: Dictionary) -> void:
	var ins: Dictionary = info.get("safe_insets", {}) as Dictionary
	var is_portrait: bool = bool(info.get("is_portrait", true))
	var sz: Vector2 = info.get("size", Vector2(720, 1280)) as Vector2

	_safe_margin.add_theme_constant_override("margin_left", int(maxf(14.0, float(ins.get("left", 0.0)) + 14.0)))
	_safe_margin.add_theme_constant_override("margin_right", int(maxf(14.0, float(ins.get("right", 0.0)) + 14.0)))
	_safe_margin.add_theme_constant_override("margin_top", int(maxf(14.0, float(ins.get("top", 0.0)) + 14.0)))
	_safe_margin.add_theme_constant_override("margin_bottom", int(maxf(16.0, float(ins.get("bottom", 0.0)) + 16.0)))

	# Switch between Portrait (vertical stack) and Landscape (2-column side-by-side) like HTML .lying #title
	_is_portrait_mode = is_portrait
	_main_split.vertical = is_portrait
	_mid_sp.visible = is_portrait
	_right_col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if is_portrait else Control.SIZE_SHRINK_END

	# the name takes what is left of the width beside the chapters, or the whole of it above them
	var l: float = maxf(14.0, float(ins.get("left", 0.0)) + 14.0) + maxf(14.0, float(ins.get("right", 0.0)) + 14.0)
	_title_room = sz.x - l - 20.0 if is_portrait else sz.x - l - 364.0 - 60.0
	_title_high = 104.0 if is_portrait and sz.y > 760.0 else 84.0
	_card_wide = minf(sz.x - l, 460.0) if is_portrait else 364.0
	_size_logo()
	_fit_cards()


var _title_room: float = 360.0
var _title_high: float = 100.0


var _card_wide: float = 364.0


## the names of the chapters fit beside their buttons in any language, on the narrowest phone
func _fit_cards() -> void:
	for ch in _ch_cards:
		var card: Control = _ch_cards[ch]["card"] as Control
		card.custom_minimum_size.x = _card_wide
		var btns: Control = (_ch_cards[ch]["start"] as Control).get_parent() as Control
		UiTheme.fit_text(_ch_cards[ch]["title"] as Label, 17, _card_wide - 56.0 - 22.0 - 20.0 - btns.get_combined_minimum_size().x)


func _size_logo() -> void:
	var w: float = UiTheme.get_font().get_string_size(_title_lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x + 24.0
	_title_lbl.px = int(minf(_title_high, _title_room / w * 100.0))
	_sub_lbl.add_theme_font_size_override("font_size", clampi(int(float(_title_lbl.px) * 0.27), 17, 27))


func _refresh_labels() -> void:
	_title_lbl.text = I18n.t("Marina")
	_sub_lbl.text = I18n.t("Está de Férias")
	_size_logo()
	(_btn_sound.get_node("Icon") as UiIcon).kind = "sound" if SynthAudio.enabled else "mute"
	_btn_opts.tooltip_text = I18n.t("Gráficos")

	var ch_titles: Dictionary = {
		1: "O gatinho e o vento",
		2: "O sonho das estrelas",
		3: "O colar do tempo",
	}
	for ch in [1, 2, 3]:
		var refs: Dictionary = _ch_cards.get(ch, {}) as Dictionary
		if refs.is_empty():
			continue
		(refs["small"] as Label).text = I18n.tf("Capítulo {n}", {"n": ch})
		(refs["title"] as Label).text = I18n.t(str(ch_titles[ch]))
		(refs["cont"] as Button).text = I18n.t("Continuar")
		(refs["new"] as Button).tooltip_text = I18n.t("Novo jogo")
		(refs["start"] as Button).text = I18n.t("Começar")
	_fit_cards()

	_confirm_title.text = I18n.t("Começar de novo?")
	_confirm_body.text = I18n.tf("A aventura salva do Capítulo {n} será apagada.", {"n": _pending_new_chapter})
	_confirm_yes.text = I18n.t("Sim, de novo")
	_confirm_no.text = I18n.t("Não")

	_opts_title.text = I18n.t("Gráficos")
	_opts_qual_lbl.text = I18n.t("Qualidade")
	var q_keys: Array[String] = ["Auto", "Alto", "Médio", "Leve"]
	for i in q_keys.size():
		_opts_qual_btns[i].text = I18n.t(q_keys[i])
		var active: bool = PaceManager.mode == i
		UiTheme.style_button(_opts_qual_btns[i], UiTheme.COL_MINT if active else UiTheme.COL_CREAM_SOFT, Color("#ffffff") if active else UiTheme.COL_COCOA, 15, Color("#499450") if active else Color("#e8d4bc"), 2, 14, 6, 6)
	var fps_state: String = I18n.t("Ligado" if PaceManager.show_telemetry else "Desligado")
	_opts_fps_btn.text = "%s: %s" % [I18n.t("Mostrar FPS"), fps_state]
	UiTheme.style_button(_opts_fps_btn, Color("#e8f4fa") if PaceManager.show_telemetry else UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 18, Color("#c8dce8"), 2, 16)
	_opts_close.text = I18n.t("Fechar")

	for i in I18n.LANGS.size():
		var code: String = I18n.LANGS[i]
		var active: bool = I18n.lang == code
		UiTheme.style_button(_lang_btns[i], UiTheme.COL_GOLD if active else Color(1.0, 0.99, 0.96, 0.92), UiTheme.COL_COCOA, 18, UiTheme.COL_GOLD_DARK if active else Color("#e8d4bc"), 2, 14, 12, 6)


func _process(delta: float) -> void:
	_orbit_t += delta
	# Gentle bob on floating logo (like CSS @keyframes float)
	if _sub_pill != null:
		_sub_pill.pivot_offset = _sub_pill.size * 0.5
		_sub_pill.rotation = -0.044 + sin(_orbit_t * 1.1) * 0.012

	if _world == null or _world.camera_rig == null:
		return
	# hello! ... a few steps of a dance ... and back to looking around
	var t: float = _orbit_t
	var u: float = fmod(t, 17.0)
	if _world.marina != null:
		_world.marina.mode = "wave" if u > 1.0 and u < 3.8 else ("dance" if u > 9.0 and u < 12.2 else "idle")
		_world.marina.mood = "happy2" if u > 1.0 and u < 4.4 or u > 9.0 and u < 12.6 else "happy"
	# the pair stands in the free space between the name and the chapters, whatever the screen
	var cam: DioramaCamera = _world.camera_rig
	var view: Vector2 = get_viewport().get_visible_rect().size
	var logo: Rect2 = _logo_wrap.get_global_rect() if _logo_wrap != null else Rect2(0, 0, view.x, view.y * 0.2)
	var cards: Rect2 = _cards_rect()
	var free: Rect2 = Rect2(0.0, logo.end.y, view.x, maxf(80.0, cards.position.y - logo.end.y))
	if cards.position.x > logo.end.x - 20.0:
		free = Rect2(logo.position.x, logo.end.y, logo.size.x, view.y - logo.end.y - 8.0)
	var room: float = free.size.y / cam._per
	var s: float = clampf(room * 0.74 / 58.0, cam.base_scale() * 0.8, cam.base_scale() * 1.42)
	cam.pose(DUO + Vector3(0.1, 0.573, 0.16), s, free.get_center() + Vector2(-sin(t * 0.21) * 9.0 * s, free.size.y * 0.02 - cos(t * 0.16) * 4.0 * s) , delta)


func _cards_rect() -> Rect2:
	return _right_col.get_global_rect()
