class_name GameHUD
extends CanvasLayer
## Responsive mobile-first HUD honoring safe-area insets across phones, tablets, portrait & landscape.

signal pause_requested()
signal restart_requested()
signal title_requested()
signal item_tapped(item_id: String)

var _root: Control
var _safe_margin: MarginContainer
var _top_row: HBoxContainer
var _btn_pause: Button
var _btn_sound: Button
var _toast_panel: PanelContainer
var _toast_label: Label
var _telemetry_panel: PanelContainer
var _telemetry_label: Label

var _inv_dock: PanelContainer
var _inv_hbox: HBoxContainer

var _dlg_catcher: Control
var _dlg_panel: PanelContainer
var _dlg_speaker_panel: PanelContainer
var _dlg_speaker_label: Label
var _dlg_text: RichTextLabel
var _dlg_choices: VBoxContainer
var _dlg_next_hint: Label

var _got_panel: PanelContainer
var _got_small: Label
var _got_name: Label

var _menu_backdrop: ColorRect
var _menu_card: PanelContainer
var _menu_title: Label
var _menu_resume: Button
var _menu_sound: Button
var _menu_lang_btns: Array[Button] = []
var _menu_qual_btns: Array[Button] = []
var _menu_fps_btn: Button
var _menu_restart: Button
var _menu_home: Button

var _dlg_active: bool = false
var _dlg_full_text: String = ""
var _dlg_visible_chars: float = 0.0
var _dlg_done_typing: bool = false
var _dlg_waiting_choice: bool = false
var _dlg_choice_result: int = -1
var _dlg_signal_fired: bool = false
var _toast_timer: float = 0.0
var _got_timer: float = 0.0

signal _dlg_finished()
signal _choice_picked(idx: int)


func _ready() -> void:
	layer = 10
	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)
	I18n.language_changed.connect(_on_lang_changed)
	GameState.inventory_changed.connect(refresh_inventory)
	SynthAudio.sound_toggled.connect(_on_sound_toggled)
	_on_layout_changed(PaceManager.layout_info)
	refresh_inventory()
	_refresh_labels()


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_safe_margin = MarginContainer.new()
	_safe_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_safe_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_safe_margin)

	var main_v: VBoxContainer = VBoxContainer.new()
	main_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_v.add_theme_constant_override("separation", 10)
	_safe_margin.add_child(main_v)

	# ---- Top bar ----
	_top_row = HBoxContainer.new()
	_top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_row.add_theme_constant_override("separation", 10)
	main_v.add_child(_top_row)

	_btn_pause = Button.new()
	_btn_pause.text = "☰"
	_btn_pause.custom_minimum_size = Vector2(54, 54)
	UiTheme.style_button(_btn_pause, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 27, UiTheme.COL_GOLD, 2, 22, 10, 8)
	_btn_pause.pressed.connect(open_menu)
	_top_row.add_child(_btn_pause)

	# Center spacer & place toast
	var top_center: Control = Control.new()
	top_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_row.add_child(top_center)

	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 22, UiTheme.COL_GOLD, 2, 18, 8, 6))
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	_toast_label = Label.new()
	UiTheme.style_label(_toast_label, UiTheme.COL_COCOA, 18)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_panel.add_child(_toast_label)
	var center_holder: CenterContainer = CenterContainer.new()
	center_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_holder.add_child(_toast_panel)
	top_center.add_child(center_holder)

	_btn_sound = Button.new()
	_btn_sound.custom_minimum_size = Vector2(54, 54)
	UiTheme.style_button(_btn_sound, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 27, Color("#e8d4bc"), 2, 20, 10, 8)
	_btn_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
	)
	_top_row.add_child(_btn_sound)

	# Optional PACE telemetry badge
	var tele_row: HBoxContainer = HBoxContainer.new()
	tele_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_v.add_child(tele_row)
	_telemetry_panel = PanelContainer.new()
	_telemetry_panel.add_theme_stylebox_override("panel", UiTheme.box(Color(0.22, 0.16, 0.20, 0.72), 14, Color.TRANSPARENT, 0, 12, 4, 0))
	_telemetry_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_telemetry_label = Label.new()
	UiTheme.style_label(_telemetry_label, Color("#fff8e8"), 13)
	_telemetry_panel.add_child(_telemetry_label)
	tele_row.add_child(_telemetry_panel)

	# Spacer pushing inventory & dialogue to bottom
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_v.add_child(spacer)

	# ---- Item-get banner ----
	var got_center: CenterContainer = CenterContainer.new()
	got_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_v.add_child(got_center)
	_got_panel = PanelContainer.new()
	_got_panel.add_theme_stylebox_override("panel", UiTheme.box(Color("#fff8e0"), 24, UiTheme.COL_GOLD, 3, 24, 12, 8))
	_got_panel.visible = false
	_got_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var got_v: VBoxContainer = VBoxContainer.new()
	got_v.add_theme_constant_override("separation", 2)
	_got_small = Label.new()
	UiTheme.style_label(_got_small, UiTheme.COL_CORAL, 14)
	_got_small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_got_name = Label.new()
	UiTheme.style_label(_got_name, UiTheme.COL_COCOA, 22)
	_got_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	got_v.add_child(_got_small)
	got_v.add_child(_got_name)
	_got_panel.add_child(got_v)
	got_center.add_child(_got_panel)

	# ---- Bottom Inventory Dock ----
	var inv_center: CenterContainer = CenterContainer.new()
	inv_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_v.add_child(inv_center)
	_inv_dock = PanelContainer.new()
	_inv_dock.add_theme_stylebox_override("panel", UiTheme.box(Color(1.0, 0.99, 0.96, 0.94), 24, Color("#edd8bc"), 2, 12, 8, 6))
	_inv_hbox = HBoxContainer.new()
	_inv_hbox.add_theme_constant_override("separation", 8)
	_inv_dock.add_child(_inv_hbox)
	inv_center.add_child(_inv_dock)

	# ---- Dialogue full-screen tap catcher & storybook box ----
	_dlg_catcher = Control.new()
	_dlg_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dlg_catcher.visible = false
	_dlg_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_dlg_catcher.gui_input.connect(_on_dlg_catcher_input)
	_root.add_child(_dlg_catcher)

	var dlg_margin: MarginContainer = MarginContainer.new()
	dlg_margin.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dlg_margin.offset_top = -280
	dlg_margin.add_theme_constant_override("margin_left", 18)
	dlg_margin.add_theme_constant_override("margin_right", 18)
	dlg_margin.add_theme_constant_override("margin_bottom", 22)
	dlg_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_catcher.add_child(dlg_margin)

	var dlg_wrap: VBoxContainer = VBoxContainer.new()
	dlg_wrap.alignment = BoxContainer.ALIGNMENT_END
	dlg_wrap.add_theme_constant_override("separation", -6)
	dlg_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_margin.add_child(dlg_wrap)

	var sp_row: HBoxContainer = HBoxContainer.new()
	sp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_wrap.add_child(sp_row)
	_dlg_speaker_panel = PanelContainer.new()
	_dlg_speaker_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CORAL, 16, UiTheme.COL_CREAM, 2, 16, 6, 4))
	_dlg_speaker_label = Label.new()
	UiTheme.style_label(_dlg_speaker_label, Color("#ffffff"), 17)
	_dlg_speaker_panel.add_child(_dlg_speaker_label)
	sp_row.add_child(_dlg_speaker_panel)

	_dlg_panel = PanelContainer.new()
	_dlg_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 24, UiTheme.COL_GOLD, 3, 22, 20, 10))
	_dlg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_wrap.add_child(_dlg_panel)

	var dlg_v: VBoxContainer = VBoxContainer.new()
	dlg_v.add_theme_constant_override("separation", 12)
	dlg_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_panel.add_child(dlg_v)

	_dlg_text = RichTextLabel.new()
	_dlg_text.bbcode_enabled = true
	_dlg_text.fit_content = true
	_dlg_text.scroll_active = false
	_dlg_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_text.add_theme_font_override("normal_font", UiTheme.get_font())
	_dlg_text.add_theme_font_override("bold_font", UiTheme.get_font())
	_dlg_text.add_theme_font_size_override("normal_font_size", 21)
	_dlg_text.add_theme_font_size_override("bold_font_size", 21)
	_dlg_text.add_theme_color_override("default_color", UiTheme.COL_COCOA)
	dlg_v.add_child(_dlg_text)

	_dlg_choices = VBoxContainer.new()
	_dlg_choices.add_theme_constant_override("separation", 8)
	_dlg_choices.visible = false
	dlg_v.add_child(_dlg_choices)

	_dlg_next_hint = Label.new()
	_dlg_next_hint.text = "▼"
	_dlg_next_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UiTheme.style_label(_dlg_next_hint, UiTheme.COL_CORAL, 16)
	dlg_v.add_child(_dlg_next_hint)

	# ---- Pause / Settings Modal ----
	_build_menu_modal()


func _build_menu_modal() -> void:
	_menu_backdrop = ColorRect.new()
	_menu_backdrop.color = Color(0.16, 0.12, 0.22, 0.56)
	_menu_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_backdrop.visible = false
	_menu_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_menu_backdrop)

	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_backdrop.add_child(cc)

	_menu_card = PanelContainer.new()
	_menu_card.custom_minimum_size = Vector2(360, 0)
	_menu_card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 28, UiTheme.COL_GOLD, 3, 24, 22, 14))
	cc.add_child(_menu_card)

	var mv: VBoxContainer = VBoxContainer.new()
	mv.add_theme_constant_override("separation", 10)
	_menu_card.add_child(mv)

	_menu_title = Label.new()
	_menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_menu_title, UiTheme.COL_COCOA, 26)
	mv.add_child(_menu_title)

	_menu_resume = Button.new()
	_menu_resume.custom_minimum_size = Vector2(0, 52)
	UiTheme.style_button(_menu_resume, UiTheme.COL_CORAL, Color("#ffffff"), 22, UiTheme.COL_CORAL_DARK, 2, 20)
	_menu_resume.pressed.connect(close_menu)
	mv.add_child(_menu_resume)

	_menu_sound = Button.new()
	_menu_sound.custom_minimum_size = Vector2(0, 48)
	UiTheme.style_button(_menu_sound, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 20, Color("#e8d4bc"), 2, 18)
	_menu_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
		_refresh_labels()
	)
	mv.add_child(_menu_sound)

	# Language row
	var lang_row: HBoxContainer = HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 6)
	mv.add_child(lang_row)
	_menu_lang_btns.clear()
	for code in I18n.LANGS:
		var b: Button = Button.new()
		b.text = str(I18n.LANG_SHORT[code])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 44)
		b.pressed.connect(func() -> void:
			I18n.set_lang(code)
			SynthAudio.play_sfx("tap")
		)
		lang_row.add_child(b)
		_menu_lang_btns.append(b)

	# Quality row (PACE override)
	var qual_row: HBoxContainer = HBoxContainer.new()
	qual_row.add_theme_constant_override("separation", 6)
	mv.add_child(qual_row)
	_menu_qual_btns.clear()
	var modes: Array[int] = [PaceManager.Mode.AUTO, PaceManager.Mode.HIGH, PaceManager.Mode.MEDIUM, PaceManager.Mode.LOW]
	for qm in modes:
		var qb: Button = Button.new()
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		qb.custom_minimum_size = Vector2(0, 42)
		qb.pressed.connect(func() -> void:
			PaceManager.set_mode(qm)
			SynthAudio.play_sfx("tap")
			_refresh_labels()
		)
		qual_row.add_child(qb)
		_menu_qual_btns.append(qb)

	_menu_fps_btn = Button.new()
	_menu_fps_btn.custom_minimum_size = Vector2(0, 42)
	_menu_fps_btn.pressed.connect(func() -> void:
		PaceManager.set_show_telemetry(not PaceManager.show_telemetry)
		SynthAudio.play_sfx("tap")
		_refresh_labels()
	)
	mv.add_child(_menu_fps_btn)

	_menu_restart = Button.new()
	_menu_restart.custom_minimum_size = Vector2(0, 46)
	UiTheme.style_button(_menu_restart, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 20, Color("#e8d4bc"), 2, 17)
	_menu_restart.pressed.connect(func() -> void:
		close_menu()
		restart_requested.emit()
	)
	mv.add_child(_menu_restart)

	_menu_home = Button.new()
	_menu_home.custom_minimum_size = Vector2(0, 46)
	UiTheme.style_button(_menu_home, Color("#efe5d8"), UiTheme.COL_COCOA, 20, Color("#decbb4"), 2, 17)
	_menu_home.pressed.connect(func() -> void:
		close_menu()
		title_requested.emit()
	)
	mv.add_child(_menu_home)


func _on_layout_changed(info: Dictionary) -> void:
	var ins: Dictionary = info.get("safe_insets", {}) as Dictionary
	var l: int = int(maxf(14.0, float(ins.get("left", 0.0)) + 14.0))
	var r: int = int(maxf(14.0, float(ins.get("right", 0.0)) + 14.0))
	var t: int = int(maxf(14.0, float(ins.get("top", 0.0)) + 14.0))
	var b: int = int(maxf(16.0, float(ins.get("bottom", 0.0)) + 16.0))
	_safe_margin.add_theme_constant_override("margin_left", l)
	_safe_margin.add_theme_constant_override("margin_right", r)
	_safe_margin.add_theme_constant_override("margin_top", t)
	_safe_margin.add_theme_constant_override("margin_bottom", b)
	_telemetry_panel.visible = PaceManager.show_telemetry


func _on_lang_changed(_lang: String) -> void:
	_refresh_labels()
	refresh_inventory()


func _on_sound_toggled(_on: bool) -> void:
	_refresh_labels()


func _refresh_labels() -> void:
	_btn_sound.text = "♪" if SynthAudio.enabled else "✕"
	_menu_title.text = I18n.t("Pausa")
	_menu_resume.text = I18n.t("Continuar")
	_menu_sound.text = I18n.t("Som: ligado" if SynthAudio.enabled else "Som: desligado")
	_menu_restart.text = I18n.t("Reiniciar Capítulo")
	_menu_home.text = I18n.t("Tela inicial")
	var fps_state: String = I18n.t("Ligado" if PaceManager.show_telemetry else "Desligado")
	_menu_fps_btn.text = "%s: %s" % [I18n.t("Mostrar FPS"), fps_state]
	UiTheme.style_button(_menu_fps_btn, Color("#e8f4fa") if PaceManager.show_telemetry else UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 18, Color("#c8dce8"), 2, 16)

	for i in I18n.LANGS.size():
		var code: String = I18n.LANGS[i]
		var active: bool = I18n.lang == code
		UiTheme.style_button(_menu_lang_btns[i], UiTheme.COL_GOLD if active else UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 16, UiTheme.COL_GOLD_DARK if active else Color("#e8d4bc"), 2, 15, 6, 6)

	var q_keys: Array[String] = ["Auto (PACE)", "Alto", "Médio", "Leve"]
	for i in q_keys.size():
		var lbl_text: String = "Auto" if i == 0 else I18n.t(q_keys[i])
		_menu_qual_btns[i].text = lbl_text
		var active: bool = PaceManager.mode == i
		UiTheme.style_button(_menu_qual_btns[i], UiTheme.COL_MINT if active else UiTheme.COL_CREAM_SOFT, Color("#ffffff") if active else UiTheme.COL_COCOA, 15, Color("#499450") if active else Color("#e8d4bc"), 2, 14, 6, 6)

	_telemetry_panel.visible = PaceManager.show_telemetry


func refresh_inventory() -> void:
	for ch in _inv_hbox.get_children():
		ch.queue_free()
	var any: bool = false
	for item_id in GameState.ITEM_ORDER:
		var cnt: int = GameState.item_count(item_id)
		if cnt <= 0:
			continue
		any = true
		var info: Dictionary = GameState.get_item_info(item_id)
		var btn: Button = Button.new()
		var item_name: String = I18n.t(str(info.get("name", item_id)))
		btn.text = "%s%s" % [item_name, (" x%d" % cnt) if cnt > 1 else ""]
		btn.custom_minimum_size = Vector2(0, 44)
		var c: Color = Color.html(str(info.get("color", "#ffd23f")))
		UiTheme.style_button(btn, c.lightened(0.62), UiTheme.COL_COCOA, 18, c, 2, 15, 14, 6)
		btn.pressed.connect(func() -> void:
			SynthAudio.play_sfx("tap")
			item_tapped.emit(item_id)
		)
		_inv_hbox.add_child(btn)
	_inv_dock.visible = any


func show_toast(text_key: String, dur: float = 3.2) -> void:
	_toast_label.text = I18n.t(text_key)
	_toast_panel.visible = true
	_toast_timer = dur


func show_got(item_id: String, amount: int = 1) -> void:
	var info: Dictionary = GameState.get_item_info(item_id)
	_got_small.text = I18n.t("Você ganhou!")
	var n: String = I18n.t(str(info.get("name", item_id)))
	_got_name.text = "%s%s" % [n, (" x%d" % amount) if amount > 1 else ""]
	_got_panel.visible = true
	_got_timer = 2.4


func open_menu() -> void:
	SynthAudio.play_sfx("tap")
	_refresh_labels()
	_menu_backdrop.visible = true


func close_menu() -> void:
	SynthAudio.play_sfx("tap")
	_menu_backdrop.visible = false


func is_modal_open() -> bool:
	return _menu_backdrop.visible or _dlg_active


func say(speaker_id: String, text_key: String) -> void:
	await _open_dialogue(speaker_id, text_key, [])


func ask(speaker_id: String, text_key: String, options: Array[String]) -> int:
	return await _open_dialogue(speaker_id, text_key, options)


func _open_dialogue(speaker_id: String, text_key: String, options: Array[String]) -> int:
	_dlg_active = true
	_dlg_waiting_choice = options.size() > 0
	_dlg_choice_result = -1
	_dlg_signal_fired = false

	# Speaker badge
	if speaker_id == "narr" or speaker_id.is_empty():
		_dlg_speaker_panel.visible = false
	else:
		_dlg_speaker_panel.visible = true
		var look: Dictionary = VinylCharacter.LOOKS.get(speaker_id, {}) as Dictionary
		var sp_name: String = str(look.get("name", speaker_id.capitalize()))
		_dlg_speaker_label.text = I18n.t(sp_name)
		var sp_col: Color = VinylCharacter.SPEAKER_COLORS.get(speaker_id, UiTheme.COL_CORAL) as Color
		_dlg_speaker_panel.add_theme_stylebox_override("panel", UiTheme.box(sp_col, 16, UiTheme.COL_CREAM, 2, 16, 6, 4))

	_dlg_full_text = I18n.t_bbcode(text_key)
	_dlg_text.text = _dlg_full_text
	_dlg_text.visible_characters = 0
	_dlg_visible_chars = 0.0
	_dlg_done_typing = false
	_dlg_next_hint.visible = false

	# Clear and prepare choice buttons
	for ch in _dlg_choices.get_children():
		ch.queue_free()
	_dlg_choices.visible = false
	for i in options.size():
		var opt_btn: Button = Button.new()
		opt_btn.text = I18n.t(options[i])
		opt_btn.custom_minimum_size = Vector2(0, 48)
		var bg: Color = UiTheme.COL_CORAL if i == 0 else UiTheme.COL_CREAM_SOFT
		var fg: Color = Color("#ffffff") if i == 0 else UiTheme.COL_COCOA
		UiTheme.style_button(opt_btn, bg, fg, 20, UiTheme.COL_CORAL_DARK if i == 0 else Color("#e8d4bc"), 2, 18)
		opt_btn.pressed.connect(func() -> void:
			if _dlg_signal_fired:
				return
			_dlg_signal_fired = true
			_dlg_choice_result = i
			SynthAudio.play_sfx("tap")
			_close_dialogue()
			_choice_picked.emit(i)
		)
		_dlg_choices.add_child(opt_btn)

	_dlg_catcher.visible = true
	if _dlg_waiting_choice:
		var chosen: int = await _choice_picked
		return chosen
	else:
		await _dlg_finished
		return 0


func _close_dialogue() -> void:
	_dlg_active = false
	_dlg_catcher.visible = false
	_dlg_choices.visible = false
	_dlg_next_hint.visible = false


func _on_dlg_catcher_input(event: InputEvent) -> void:
	var pressed: bool = false
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			pressed = true
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			pressed = true
	if not pressed or not _dlg_active:
		return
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
	if _dlg_waiting_choice:
		_dlg_choices.visible = true
		_dlg_next_hint.visible = false
	else:
		_dlg_next_hint.visible = true


func show_dialogue_preview(speaker_id: String, text_key: String) -> void:
	# Helper for deterministic visual verification screenshots
	_dlg_active = true
	_dlg_waiting_choice = false
	var look: Dictionary = VinylCharacter.LOOKS.get(speaker_id, {}) as Dictionary
	_dlg_speaker_label.text = I18n.t(str(look.get("name", speaker_id.capitalize())))
	var sp_col: Color = VinylCharacter.SPEAKER_COLORS.get(speaker_id, UiTheme.COL_CORAL) as Color
	_dlg_speaker_panel.add_theme_stylebox_override("panel", UiTheme.box(sp_col, 16, UiTheme.COL_CREAM, 2, 16, 6, 4))
	_dlg_speaker_panel.visible = true
	_dlg_text.text = I18n.t_bbcode(text_key)
	_dlg_text.visible_characters = -1
	_dlg_done_typing = true
	_dlg_choices.visible = false
	_dlg_next_hint.visible = true
	_dlg_catcher.visible = true


func _process(delta: float) -> void:
	if _dlg_active and not _dlg_done_typing:
		_dlg_visible_chars += delta * 46.0
		var total: int = _dlg_text.get_total_character_count()
		if int(_dlg_visible_chars) >= total:
			_finish_typing()
		else:
			_dlg_text.visible_characters = int(_dlg_visible_chars)
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
	if _got_timer > 0.0:
		_got_timer -= delta
		if _got_timer <= 0.0:
			_got_panel.visible = false
	if _telemetry_panel.visible:
		_telemetry_label.text = PaceManager.get_telemetry_text()
