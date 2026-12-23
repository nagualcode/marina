class_name TitleScreen
extends Node3D
## Live 3D Vila Ventania diorama start menu with Portrait + Landscape layout, 3-chapter cards,
## full PT/EN/FR/JA language selector, new-game confirmation modal, and quick graphics options.

var _world: WorldScene
var _orbit_t: float = 0.0
var _mingau_preview: VinylCharacter = null

var _safe_margin: MarginContainer
var _root_v: VBoxContainer
var _main_split: BoxContainer
var _left_col: VBoxContainer
var _right_col: VBoxContainer
var _mid_sp: Control

var _logo_wrap: Control
var _title_lbl: Label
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
	PaceManager.layout_changed.connect(_on_layout_changed)
	PaceManager.quality_changed.connect(_on_quality_changed)
	I18n.language_changed.connect(_on_language_changed)
	SynthAudio.sound_toggled.connect(_on_sound_toggled)
	_on_layout_changed(PaceManager.layout_info)
	_refresh_labels()
	SynthAudio.play_song("title")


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
	# Frame Marina & Mingau happily near the sunny Vila square fountain
	_world.marina.position = Vector3(13.4, 0.0, 12.1)
	_world.marina.target_yaw = 0.25
	_world.marina.rotation.y = 0.25
	_world.marina.mood = "happy"
	_world.marina.mode = "wave"

	_mingau_preview = VinylCharacter.new()
	_mingau_preview.setup("mingau", 4.2)
	_mingau_preview.position = Vector3(14.35, 0.0, 12.25)
	_mingau_preview.target_yaw = -0.35
	_mingau_preview.rotation.y = -0.35
	_world.add_child(_mingau_preview)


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

	_btn_opts = Button.new()
	_btn_opts.custom_minimum_size = Vector2(48, 44)
	UiTheme.style_button(_btn_opts, Color(1.0, 0.985, 0.95, 0.94), UiTheme.COL_COCOA, 22, Color("#e8d4bc"), 2, 16, 14, 6)
	_btn_opts.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_opts_backdrop.visible = true
	)
	top_bar.add_child(_btn_opts)

	_btn_sound = Button.new()
	_btn_sound.custom_minimum_size = Vector2(128, 44)
	UiTheme.style_button(_btn_sound, Color(1.0, 0.985, 0.95, 0.94), UiTheme.COL_COCOA, 22, Color("#e8d4bc"), 2, 16, 14, 6)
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
	logo_v.add_theme_constant_override("separation", -4)
	logo_cc.add_child(logo_v)
	_logo_wrap = logo_v

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_title_lbl, UiTheme.COL_CORAL, 72)
	_title_lbl.add_theme_constant_override("outline_size", 12)
	_title_lbl.add_theme_color_override("font_outline_color", Color("#ffffff"))
	_title_lbl.add_theme_color_override("font_shadow_color", Color(0.54, 0.18, 0.24, 0.55))
	_title_lbl.add_theme_constant_override("shadow_offset_y", 5)
	logo_v.add_child(_title_lbl)

	var sub_cc: CenterContainer = CenterContainer.new()
	sub_cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_v.add_child(sub_cc)

	var sub_pill: PanelContainer = PanelContainer.new()
	sub_pill.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_GOLD, 99, Color("#ffffff"), 3, 22, 6, 8))
	sub_cc.add_child(sub_pill)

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


func _build_chapter_cards(parent: VBoxContainer) -> void:
	# Chapter 1 (Playable!)
	var ch1_card: PanelContainer = PanelContainer.new()
	ch1_card.custom_minimum_size = Vector2(360, 0)
	ch1_card.add_theme_stylebox_override("panel", UiTheme.box(Color(1.0, 0.99, 0.96, 0.95), 22, Color("#ffffff"), 3, 16, 12, 8))
	parent.add_child(ch1_card)

	var ch1_h: HBoxContainer = HBoxContainer.new()
	ch1_h.add_theme_constant_override("separation", 10)
	ch1_card.add_child(ch1_h)

	var ch1_txt: VBoxContainer = VBoxContainer.new()
	ch1_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch1_txt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ch1_txt.add_theme_constant_override("separation", 1)
	ch1_h.add_child(ch1_txt)

	_ch1_small = Label.new()
	UiTheme.style_label(_ch1_small, UiTheme.COL_COCOA_SOFT, 13)
	ch1_txt.add_child(_ch1_small)

	_ch1_title = Label.new()
	UiTheme.style_label(_ch1_title, UiTheme.COL_COCOA, 18)
	ch1_txt.add_child(_ch1_title)

	var ch1_btns: HBoxContainer = HBoxContainer.new()
	ch1_btns.add_theme_constant_override("separation", 6)
	ch1_btns.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ch1_h.add_child(ch1_btns)

	var has_save: bool = GameState.has_save()

	_btn_continue = Button.new()
	_btn_continue.custom_minimum_size = Vector2(106, 44)
	UiTheme.style_button(_btn_continue, UiTheme.COL_CORAL, Color("#ffffff"), 20, UiTheme.COL_CORAL_DARK, 2, 16, 14, 8)
	_btn_continue.visible = has_save
	_btn_continue.pressed.connect(func() -> void: _launch_chapter(false))
	ch1_btns.add_child(_btn_continue)

	_btn_new = Button.new()
	_btn_new.custom_minimum_size = Vector2(96, 44)
	UiTheme.style_button(_btn_new, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 20, Color("#e8d4bc"), 2, 15, 12, 8)
	_btn_new.visible = has_save
	_btn_new.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_confirm_backdrop.visible = true
	)
	ch1_btns.add_child(_btn_new)

	_btn_start = Button.new()
	_btn_start.custom_minimum_size = Vector2(124, 46)
	UiTheme.style_button(_btn_start, UiTheme.COL_CORAL, Color("#ffffff"), 22, UiTheme.COL_CORAL_DARK, 2, 18, 18, 8)
	_btn_start.visible = not has_save
	_btn_start.pressed.connect(func() -> void: _launch_chapter(true))
	ch1_btns.add_child(_btn_start)

	# Chapter 2 (Coming soon)
	var ch2_refs: Dictionary = _make_future_chapter_card(parent)
	_ch2_small = ch2_refs["small"] as Label
	_ch2_title = ch2_refs["title"] as Label
	_ch2_badge = ch2_refs["badge"] as Label

	# Chapter 3 (Coming soon)
	var ch3_refs: Dictionary = _make_future_chapter_card(parent)
	_ch3_small = ch3_refs["small"] as Label
	_ch3_title = ch3_refs["title"] as Label
	_ch3_badge = ch3_refs["badge"] as Label


func _make_future_chapter_card(parent: VBoxContainer) -> Dictionary:
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(360, 0)
	card.add_theme_stylebox_override("panel", UiTheme.box(Color(1.0, 0.985, 0.95, 0.78), 20, Color(1.0, 1.0, 1.0, 0.8), 2, 16, 9, 4))
	parent.add_child(card)

	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	card.add_child(h)

	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)

	var sm: Label = Label.new()
	UiTheme.style_label(sm, UiTheme.COL_COCOA_SOFT, 12)
	v.add_child(sm)

	var ti: Label = Label.new()
	UiTheme.style_label(ti, UiTheme.COL_COCOA_SOFT, 16)
	v.add_child(ti)

	var badge_p: PanelContainer = PanelContainer.new()
	badge_p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge_p.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM_SOFT, 14, Color("#e8d4bc"), 1, 10, 4, 0))
	h.add_child(badge_p)

	var badge: Label = Label.new()
	UiTheme.style_label(badge, UiTheme.COL_COCOA_SOFT, 13)
	badge_p.add_child(badge)

	return {"small": sm, "title": ti, "badge": badge}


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
	_confirm_backdrop.add_child(cc)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(340, 0)
	card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 26, UiTheme.COL_GOLD, 3, 24, 20, 14))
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
		_launch_chapter(true)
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
	_opts_backdrop.add_child(cc)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(350, 0)
	card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 26, UiTheme.COL_GOLD, 3, 22, 20, 14))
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


func _launch_chapter(is_new_game: bool) -> void:
	if _launching:
		return
	_launching = true
	SynthAudio.play_sfx("ok")
	if is_new_game:
		GameState.reset_chapter()
	else:
		GameState.load_game()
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

	var title_sz: int = 72 if is_portrait else (56 if sz.y >= 540.0 else 44)
	_title_lbl.add_theme_font_size_override("font_size", title_sz)
	var sub_sz: int = 22 if is_portrait else 18
	_sub_lbl.add_theme_font_size_override("font_size", sub_sz)


func _refresh_labels() -> void:
	_title_lbl.text = I18n.t("Marina")
	_sub_lbl.text = I18n.t("Está de Férias")
	_btn_sound.text = I18n.t("♪ Som ligado" if SynthAudio.enabled else "♪ Som desligado")
	_btn_opts.text = "⚙ %s" % I18n.t("Gráficos")

	_ch1_small.text = I18n.tf("Capítulo {n}", {"n": 1})
	_ch1_title.text = I18n.t("O gatinho e o vento")
	_btn_continue.text = I18n.t("Continuar")
	_btn_new.text = I18n.t("Novo jogo")
	_btn_start.text = I18n.t("Começar")

	_ch2_small.text = I18n.tf("Capítulo {n}", {"n": 2})
	_ch2_title.text = I18n.t("O sonho das estrelas")
	_ch2_badge.text = I18n.t("Em breve")

	_ch3_small.text = I18n.tf("Capítulo {n}", {"n": 3})
	_ch3_title.text = I18n.t("O colar do tempo")
	_ch3_badge.text = I18n.t("Em breve")

	_confirm_title.text = I18n.t("Começar de novo?")
	_confirm_body.text = I18n.tf("A aventura salva do Capítulo {n} será apagada.", {"n": 1})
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
	if _logo_wrap != null:
		_logo_wrap.position.y = sin(_orbit_t * 1.6) * 4.0

	if _world == null or _world.camera_rig == null:
		return
	# Animate Marina waving & dancing next to Mingau just like HTML dtitle
	if _world.marina != null:
		var u: float = fmod(_orbit_t, 14.0)
		_world.marina.mode = "wave" if (u > 0.8 and u < 3.6) else ("dance" if (u > 7.5 and u < 10.6) else "idle")
		_world.marina.mood = "happy"

	# Frame the duo slightly to the left in Landscape so chapter cards on the right never cover them
	var offset_x: float = 0.0 if _is_portrait_mode else 2.2
	_world.camera_rig.yaw_deg = sin(_orbit_t * 0.14) * 16.0
	_world.camera_rig.focus_on(Vector3(13.8 + offset_x + sin(_orbit_t * 0.12) * 0.8, 0.55, 11.4), 18.5 if _is_portrait_mode else 16.5)
