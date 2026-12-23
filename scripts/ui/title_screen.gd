class_name TitleScreen
extends Node3D
## Live 3D rotating Vila Ventania diorama preview with cozy mobile-first title overlay.

var _world: WorldScene
var _orbit_t: float = 0.0

var _safe_margin: MarginContainer
var _title_lbl: Label
var _sub_lbl: Label
var _btn_play: Button
var _btn_continue: Button
var _btn_sound: Button
var _lang_btns: Array[Button] = []
var _launching: bool = false


func _ready() -> void:
	# Mount live 3D Vila diorama in preview mode
	_world = WorldScene.new()
	_world.preview_mode = true
	add_child(_world)

	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)
	I18n.language_changed.connect(_on_language_changed)
	SynthAudio.sound_toggled.connect(_on_sound_toggled)
	_on_layout_changed(PaceManager.layout_info)
	_refresh_labels()
	SynthAudio.play_song("title")


func _exit_tree() -> void:
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)
	if I18n.language_changed.is_connected(_on_language_changed):
		I18n.language_changed.disconnect(_on_language_changed)
	if SynthAudio.sound_toggled.is_connected(_on_sound_toggled):
		SynthAudio.sound_toggled.disconnect(_on_sound_toggled)


func _on_language_changed(_lang: String) -> void:
	_refresh_labels()


func _on_sound_toggled(_enabled: bool) -> void:
	_refresh_labels()


func _build_ui() -> void:
	var cl: CanvasLayer = CanvasLayer.new()
	cl.layer = 5
	add_child(cl)

	_safe_margin = MarginContainer.new()
	_safe_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_safe_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_safe_margin)

	var root_v: VBoxContainer = VBoxContainer.new()
	root_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_v.add_theme_constant_override("separation", 14)
	_safe_margin.add_child(root_v)

	# Top bar: Language pills + Sound toggle
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	root_v.add_child(top_bar)

	_lang_btns.clear()
	for code in I18n.LANGS:
		var lb: Button = Button.new()
		lb.text = str(I18n.LANG_SHORT[code])
		lb.custom_minimum_size = Vector2(52, 48)
		lb.pressed.connect(func() -> void:
			I18n.set_lang(code)
			SynthAudio.play_sfx("tap")
		)
		top_bar.add_child(lb)
		_lang_btns.append(lb)

	var sp_top: Control = Control.new()
	sp_top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(sp_top)

	_btn_sound = Button.new()
	_btn_sound.custom_minimum_size = Vector2(52, 48)
	UiTheme.style_button(_btn_sound, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 24, Color("#e8d4bc"), 2, 20, 10, 6)
	_btn_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
	)
	top_bar.add_child(_btn_sound)

	# Title Crest floating softly over sunlit sky
	var title_box: PanelContainer = PanelContainer.new()
	title_box.add_theme_stylebox_override("panel", UiTheme.box(Color(1.0, 0.985, 0.95, 0.90), 30, UiTheme.COL_GOLD, 3, 28, 18, 10))
	var title_center: CenterContainer = CenterContainer.new()
	title_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_center.add_child(title_box)
	root_v.add_child(title_center)

	var tv: VBoxContainer = VBoxContainer.new()
	tv.add_theme_constant_override("separation", 2)
	title_box.add_child(tv)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_title_lbl, UiTheme.COL_CORAL, 46)
	tv.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_sub_lbl, UiTheme.COL_COCOA, 22)
	tv.add_child(_sub_lbl)

	# Center clear viewport so live 3D village shines!
	var mid_sp: Control = Control.new()
	mid_sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_v.add_child(mid_sp)

	# Bottom CTA Buttons
	var cta_center: CenterContainer = CenterContainer.new()
	root_v.add_child(cta_center)
	var cta_v: VBoxContainer = VBoxContainer.new()
	cta_v.add_theme_constant_override("separation", 10)
	cta_center.add_child(cta_v)

	_btn_continue = Button.new()
	_btn_continue.custom_minimum_size = Vector2(260, 56)
	UiTheme.style_button(_btn_continue, UiTheme.COL_GOLD, UiTheme.COL_COCOA, 28, UiTheme.COL_GOLD_DARK, 3, 22)
	_btn_continue.visible = GameState.has_save()
	_btn_continue.pressed.connect(func() -> void:
		if _launching:
			return
		_launching = true
		SynthAudio.play_sfx("ok")
		GameState.load_game()
		get_tree().change_scene_to_file("res://scenes/world_scene.tscn")
	)
	cta_v.add_child(_btn_continue)

	_btn_play = Button.new()
	_btn_play.custom_minimum_size = Vector2(260, 62)
	UiTheme.style_button(_btn_play, UiTheme.COL_CORAL, Color("#ffffff"), 31, UiTheme.COL_CORAL_DARK, 3, 24)
	_btn_play.pressed.connect(func() -> void:
		if _launching:
			return
		_launching = true
		SynthAudio.play_sfx("ok")
		GameState.reset_chapter()
		get_tree().change_scene_to_file("res://scenes/world_scene.tscn")
	)
	cta_v.add_child(_btn_play)

	var ver_lbl: Label = Label.new()
	var app_ver: String = str(ProjectSettings.get_setting("application/config/version", "0.2.1"))
	ver_lbl.text = "v%s • Godot 4.8 • Mobile-First" % app_ver
	ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(ver_lbl, Color("#fffdf8"), 13)
	ver_lbl.add_theme_color_override("font_shadow_color", Color(0.18, 0.22, 0.28, 0.65))
	ver_lbl.add_theme_constant_override("shadow_offset_y", 1)
	root_v.add_child(ver_lbl)


func _on_layout_changed(info: Dictionary) -> void:
	var ins: Dictionary = info.get("safe_insets", {}) as Dictionary
	_safe_margin.add_theme_constant_override("margin_left", int(maxf(18.0, float(ins.get("left", 0.0)) + 18.0)))
	_safe_margin.add_theme_constant_override("margin_right", int(maxf(18.0, float(ins.get("right", 0.0)) + 18.0)))
	_safe_margin.add_theme_constant_override("margin_top", int(maxf(20.0, float(ins.get("top", 0.0)) + 20.0)))
	_safe_margin.add_theme_constant_override("margin_bottom", int(maxf(24.0, float(ins.get("bottom", 0.0)) + 24.0)))


func _refresh_labels() -> void:
	_title_lbl.text = "Marina"
	match I18n.lang:
		"en":
			_sub_lbl.text = "on Vacation"
		"fr":
			_sub_lbl.text = "est en Vacances"
		"ja":
			_title_lbl.text = "マリーナ"
			_sub_lbl.text = "のなつやすみ"
		_:
			_sub_lbl.text = "Está de Férias"
	_btn_play.text = I18n.t("Jogar")
	_btn_continue.text = I18n.t("Continuar")
	_btn_sound.text = "♪" if SynthAudio.enabled else "✕"
	for i in I18n.LANGS.size():
		var code: String = I18n.LANGS[i]
		var active: bool = I18n.lang == code
		UiTheme.style_button(_lang_btns[i], UiTheme.COL_GOLD if active else Color(1, 0.99, 0.96, 0.92), UiTheme.COL_COCOA, 18, UiTheme.COL_GOLD_DARK if active else Color("#e8d4bc"), 2, 15, 10, 6)


func _process(delta: float) -> void:
	if _world == null or _world.camera_rig == null:
		return
	_orbit_t += delta
	_world.camera_rig.yaw_deg = sin(_orbit_t * 0.14) * 20.0
	_world.camera_rig.focus_on(Vector3(14.0 + sin(_orbit_t * 0.12) * 1.4, 0.6, 10.6), 23.0)
