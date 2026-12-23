class_name GameHUD
extends CanvasLayer
## Responsive mobile-first HUD honoring safe-area insets, Region Map button, fade wipes, story pages & End Card.

signal map_requested()
signal restart_requested()
signal title_requested()
signal item_tapped(item_id: String)
signal _dlg_finished()
signal _choice_picked(idx: int)
signal _story_btn_picked(idx: int)

var _root: Control
var _safe_margin: MarginContainer
var _btn_pause: Button
var _btn_map: Button
var _btn_sound: Button
var _toast_panel: PanelContainer
var _toast_label: Label
var _telemetry_panel: PanelContainer
var _telemetry_label: Label

var _inv_dock: PanelContainer
var _inv_scroll: ScrollContainer
var _inv_hbox: HBoxContainer

var _dlg_catcher: Control
var _dlg_box: PanelContainer
var _dlg_speaker_panel: PanelContainer
var _dlg_speaker_label: Label
var _dlg_portrait_panel: PanelContainer
var _dlg_portrait_vp: SubViewport
var _dlg_portrait_stage: Node3D
var _dlg_portrait_cam: Camera3D
var _dlg_portrait_char: VinylCharacter
var _dlg_portrait_speaker: String = ""
var _dlg_text: RichTextLabel
var _dlg_choices: VBoxContainer
var _dlg_next_hint: Label

var _got_panel: PanelContainer
var _got_icon_holder: CenterContainer
var _got_small: Label
var _got_name: Label

var _menu_backdrop: ColorRect
var _menu_title: Label
var _menu_resume: Button
var _menu_map: Button
var _menu_sound: Button
var _menu_lang_btns: Array[Button] = []
var _menu_qual_btns: Array[Button] = []
var _menu_fps_btn: Button
var _menu_restart: Button
var _menu_home: Button

var _story_backdrop: ColorRect
var _story_art_panel: PanelContainer
var _story_art_vp: SubViewport
var _story_art_stage: Node3D
var _story_art_refs: Dictionary = {}
var _story_title: Label
var _story_body: Label
var _story_meta: Label
var _story_btns: HBoxContainer

var _wipe_rect: ColorRect

var speaker: String = ""
var line_mood: String = "normal"
var _dlg_active: bool = false
var _dlg_visible_chars: float = 0.0
var _dlg_done_typing: bool = false
var _dlg_waiting_choice: bool = false
var _dlg_signal_fired: bool = false
var _toast_timer: float = 0.0
var _got_timer: float = 0.0
var _telemetry_accum: float = 0.0
var _sv_accum: float = 0.0


func _ready() -> void:
	layer = 10
	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)
	PaceManager.quality_changed.connect(_on_quality_changed)
	PaceManager.telemetry_toggled.connect(_on_telemetry_toggled)
	I18n.language_changed.connect(_on_language_changed)
	GameState.inventory_changed.connect(refresh_inventory)
	SynthAudio.sound_toggled.connect(_on_sound_toggled)
	_on_layout_changed(PaceManager.layout_info)
	_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())
	refresh_inventory()
	_refresh_labels()


func _exit_tree() -> void:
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
	var msaa: Viewport.MSAA = PaceManager.get_subviewport_msaa()
	if _dlg_portrait_vp != null:
		_dlg_portrait_vp.msaa_3d = msaa
	if _story_art_vp != null:
		_story_art_vp.msaa_3d = msaa


func _on_language_changed(_lang: String) -> void:
	_refresh_labels()
	refresh_inventory()


func _on_sound_toggled(_enabled: bool) -> void:
	_refresh_labels()


func _on_telemetry_toggled(enabled: bool) -> void:
	if _telemetry_panel != null:
		_telemetry_panel.visible = enabled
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
	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_theme_constant_override("separation", 8)
	main_v.add_child(top_row)

	_btn_pause = Button.new()
	_btn_pause.text = "☰"
	_btn_pause.custom_minimum_size = Vector2(52, 52)
	UiTheme.style_button(_btn_pause, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 26, UiTheme.COL_GOLD, 2, 22, 10, 6)
	_btn_pause.pressed.connect(open_menu)
	top_row.add_child(_btn_pause)

	_btn_map = Button.new()
	_btn_map.custom_minimum_size = Vector2(76, 52)
	UiTheme.style_button(_btn_map, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 24, Color("#b8d4e8"), 2, 16, 12, 6)
	_btn_map.pressed.connect(func() -> void:
		if not is_modal_open():
			SynthAudio.play_sfx("tap")
			map_requested.emit()
	)
	top_row.add_child(_btn_map)

	var top_center: Control = Control.new()
	top_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_child(top_center)

	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 22, UiTheme.COL_GOLD, 2, 16, 8, 6))
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	_toast_label = Label.new()
	UiTheme.style_label(_toast_label, UiTheme.COL_COCOA, 17)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_panel.add_child(_toast_label)
	var center_holder: CenterContainer = CenterContainer.new()
	center_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_holder.add_child(_toast_panel)
	top_center.add_child(center_holder)

	_btn_sound = Button.new()
	_btn_sound.custom_minimum_size = Vector2(52, 52)
	UiTheme.style_button(_btn_sound, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 26, Color("#e8d4bc"), 2, 20, 10, 6)
	_btn_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
	)
	top_row.add_child(_btn_sound)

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
	var got_h: HBoxContainer = HBoxContainer.new()
	got_h.add_theme_constant_override("separation", 10)
	got_h.alignment = BoxContainer.ALIGNMENT_CENTER
	_got_icon_holder = CenterContainer.new()
	_got_icon_holder.custom_minimum_size = Vector2(44, 44)
	_got_icon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	got_h.add_child(_got_icon_holder)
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
	got_h.add_child(got_v)
	_got_panel.add_child(got_h)
	got_center.add_child(_got_panel)

	# ---- Bottom Inventory Dock (scrollable horizontally with 3D miniature icons) ----
	var inv_center: CenterContainer = CenterContainer.new()
	inv_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_v.add_child(inv_center)
	_inv_dock = PanelContainer.new()
	_inv_dock.add_theme_stylebox_override("panel", UiTheme.box(Color(1.0, 0.99, 0.96, 0.94), 24, Color("#edd8bc"), 2, 10, 7, 6))
	_inv_scroll = ScrollContainer.new()
	_inv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_inv_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inv_scroll.custom_minimum_size = Vector2(120, 52)
	_inv_hbox = HBoxContainer.new()
	_inv_hbox.add_theme_constant_override("separation", 8)
	_inv_scroll.add_child(_inv_hbox)
	_inv_dock.add_child(_inv_scroll)
	inv_center.add_child(_inv_dock)

	# ---- Dialogue box with Live 3D Speaker Portrait ----
	_dlg_catcher = Control.new()
	_dlg_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dlg_catcher.visible = false
	_dlg_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_dlg_catcher.gui_input.connect(_on_dlg_catcher_input)
	_root.add_child(_dlg_catcher)

	var dlg_margin: MarginContainer = MarginContainer.new()
	dlg_margin.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dlg_margin.offset_top = -320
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

	var dlg_panel: PanelContainer = PanelContainer.new()
	dlg_panel.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 24, UiTheme.COL_GOLD, 3, 18, 16, 10))
	dlg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_wrap.add_child(dlg_panel)
	_dlg_box = dlg_panel

	var dlg_row: HBoxContainer = HBoxContainer.new()
	dlg_row.add_theme_constant_override("separation", 14)
	dlg_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_panel.add_child(dlg_row)

	# Live 3D Portrait frame (paused when dialogue is closed -> 0% GPU in gameplay!)
	_dlg_portrait_panel = PanelContainer.new()
	_dlg_portrait_panel.custom_minimum_size = Vector2(92, 92)
	_dlg_portrait_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dlg_portrait_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_portrait_panel.add_theme_stylebox_override("panel", UiTheme.box(Color("#ffeeda"), 20, UiTheme.COL_GOLD, 2, 3, 3, 2))
	var p_svc: SubViewportContainer = SubViewportContainer.new()
	p_svc.custom_minimum_size = Vector2(86, 86)
	p_svc.stretch = true
	p_svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_portrait_vp = SubViewport.new()
	_dlg_portrait_vp.size = Vector2i(172, 172)
	_dlg_portrait_vp.own_world_3d = true
	_dlg_portrait_vp.world_3d = PortraitStudio.create_studio_world(Color(0, 0, 0, 0), true)
	_dlg_portrait_vp.transparent_bg = true
	_dlg_portrait_vp.msaa_3d = Viewport.MSAA_2X
	_dlg_portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	p_svc.add_child(_dlg_portrait_vp)
	_dlg_portrait_stage = Node3D.new()
	_dlg_portrait_vp.add_child(_dlg_portrait_stage)
	PortraitStudio.add_studio_lights(_dlg_portrait_stage)
	_dlg_portrait_cam = Camera3D.new()
	_dlg_portrait_cam.fov = 30.0
	_dlg_portrait_stage.add_child(_dlg_portrait_cam)
	_dlg_portrait_cam.look_at_from_position(Vector3(0.0, 0.92, 1.38), Vector3(0.0, 0.84, 0.0), Vector3.UP)
	_dlg_portrait_panel.add_child(p_svc)
	dlg_row.add_child(_dlg_portrait_panel)

	var dlg_v: VBoxContainer = VBoxContainer.new()
	dlg_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dlg_v.add_theme_constant_override("separation", 10)
	dlg_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_row.add_child(dlg_v)

	_dlg_text = RichTextLabel.new()
	_dlg_text.bbcode_enabled = true
	_dlg_text.fit_content = true
	_dlg_text.scroll_active = false
	_dlg_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_text.add_theme_font_override("normal_font", UiTheme.get_font())
	_dlg_text.add_theme_font_override("bold_font", UiTheme.get_font())
	_dlg_text.add_theme_font_size_override("normal_font_size", 20)
	_dlg_text.add_theme_font_size_override("bold_font_size", 20)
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

	_build_story_modal()
	_build_menu_modal()

	# Screen fade wipe overlay
	_wipe_rect = ColorRect.new()
	_wipe_rect.color = Color(1.0, 0.95, 0.86, 0.0)
	_wipe_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wipe_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wipe_rect.visible = false
	_root.add_child(_wipe_rect)


func _build_story_modal() -> void:
	_story_backdrop = ColorRect.new()
	_story_backdrop.color = Color(0.14, 0.12, 0.22, 0.72)
	_story_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_story_backdrop.visible = false
	_story_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_story_backdrop)

	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_story_backdrop.add_child(cc)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(360, 0)
	card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 28, UiTheme.COL_GOLD, 4, 24, 20, 16))
	cc.add_child(card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	# Live 3D ART3 Illustrated Diorama Banner
	_story_art_panel = PanelContainer.new()
	_story_art_panel.visible = false
	_story_art_panel.add_theme_stylebox_override("panel", UiTheme.box(Color("#88ccf4"), 18, UiTheme.COL_GOLD, 2, 0, 0, 4))
	var art_svc: SubViewportContainer = SubViewportContainer.new()
	art_svc.custom_minimum_size = Vector2(360, 175)
	art_svc.stretch = true
	art_svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_story_art_vp = SubViewport.new()
	_story_art_vp.size = Vector2i(480, 232)
	_story_art_vp.own_world_3d = true
	_story_art_vp.world_3d = PortraitStudio.create_studio_world(Color("#88ccf4"), false)
	_story_art_vp.msaa_3d = Viewport.MSAA_2X
	_story_art_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	art_svc.add_child(_story_art_vp)
	_story_art_stage = Node3D.new()
	_story_art_vp.add_child(_story_art_stage)
	_story_art_panel.add_child(art_svc)
	v.add_child(_story_art_panel)

	_story_title = Label.new()
	_story_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_story_title, UiTheme.COL_CORAL, 26)
	v.add_child(_story_title)

	_story_body = Label.new()
	_story_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_body.custom_minimum_size = Vector2(340, 0)
	_story_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_story_body, UiTheme.COL_COCOA, 18)
	v.add_child(_story_body)

	_story_meta = Label.new()
	_story_meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_story_meta, UiTheme.COL_MINT, 17)
	v.add_child(_story_meta)

	_story_btns = HBoxContainer.new()
	_story_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	_story_btns.add_theme_constant_override("separation", 12)
	v.add_child(_story_btns)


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

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(360, 0)
	card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 28, UiTheme.COL_GOLD, 3, 24, 22, 14))
	cc.add_child(card)

	var mv: VBoxContainer = VBoxContainer.new()
	mv.add_theme_constant_override("separation", 9)
	card.add_child(mv)

	_menu_title = Label.new()
	_menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_menu_title, UiTheme.COL_COCOA, 26)
	mv.add_child(_menu_title)

	_menu_resume = Button.new()
	_menu_resume.custom_minimum_size = Vector2(0, 50)
	UiTheme.style_button(_menu_resume, UiTheme.COL_CORAL, Color("#ffffff"), 22, UiTheme.COL_CORAL_DARK, 2, 20)
	_menu_resume.pressed.connect(close_menu)
	mv.add_child(_menu_resume)

	_menu_map = Button.new()
	_menu_map.custom_minimum_size = Vector2(0, 46)
	UiTheme.style_button(_menu_map, Color("#d8eef8"), UiTheme.COL_COCOA, 20, Color("#98c4dc"), 2, 18)
	_menu_map.pressed.connect(func() -> void:
		close_menu()
		map_requested.emit()
	)
	mv.add_child(_menu_map)

	_menu_sound = Button.new()
	_menu_sound.custom_minimum_size = Vector2(0, 46)
	UiTheme.style_button(_menu_sound, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 20, Color("#e8d4bc"), 2, 18)
	_menu_sound.pressed.connect(func() -> void:
		SynthAudio.toggle()
		SynthAudio.play_sfx("tap")
		_refresh_labels()
	)
	mv.add_child(_menu_sound)

	var lang_row: HBoxContainer = HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 6)
	mv.add_child(lang_row)
	_menu_lang_btns.clear()
	for code in I18n.LANGS:
		var b: Button = Button.new()
		b.text = str(I18n.LANG_SHORT[code])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 42)
		b.pressed.connect(func() -> void:
			I18n.set_lang(code)
			SynthAudio.play_sfx("tap")
		)
		lang_row.add_child(b)
		_menu_lang_btns.append(b)

	var qual_row: HBoxContainer = HBoxContainer.new()
	qual_row.add_theme_constant_override("separation", 6)
	mv.add_child(qual_row)
	_menu_qual_btns.clear()
	for qm in [PaceManager.Mode.AUTO, PaceManager.Mode.HIGH, PaceManager.Mode.MEDIUM, PaceManager.Mode.LOW]:
		var qb: Button = Button.new()
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		qb.custom_minimum_size = Vector2(0, 40)
		qb.pressed.connect(func() -> void:
			PaceManager.set_mode(qm)
			SynthAudio.play_sfx("tap")
			_refresh_labels()
		)
		qual_row.add_child(qb)
		_menu_qual_btns.append(qb)

	_menu_fps_btn = Button.new()
	_menu_fps_btn.custom_minimum_size = Vector2(0, 40)
	_menu_fps_btn.pressed.connect(func() -> void:
		PaceManager.set_show_telemetry(not PaceManager.show_telemetry)
		SynthAudio.play_sfx("tap")
		_refresh_labels()
	)
	mv.add_child(_menu_fps_btn)

	_menu_restart = Button.new()
	_menu_restart.custom_minimum_size = Vector2(0, 44)
	UiTheme.style_button(_menu_restart, UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 20, Color("#e8d4bc"), 2, 16)
	_menu_restart.pressed.connect(func() -> void:
		close_menu()
		restart_requested.emit()
	)
	mv.add_child(_menu_restart)

	_menu_home = Button.new()
	_menu_home.custom_minimum_size = Vector2(0, 44)
	UiTheme.style_button(_menu_home, Color("#efe5d8"), UiTheme.COL_COCOA, 20, Color("#decbb4"), 2, 16)
	_menu_home.pressed.connect(func() -> void:
		close_menu()
		title_requested.emit()
	)
	mv.add_child(_menu_home)


func _on_layout_changed(info: Dictionary) -> void:
	var ins: Dictionary = info.get("safe_insets", {}) as Dictionary
	_safe_margin.add_theme_constant_override("margin_left", int(maxf(14.0, float(ins.get("left", 0.0)) + 14.0)))
	_safe_margin.add_theme_constant_override("margin_right", int(maxf(14.0, float(ins.get("right", 0.0)) + 14.0)))
	_safe_margin.add_theme_constant_override("margin_top", int(maxf(14.0, float(ins.get("top", 0.0)) + 14.0)))
	_safe_margin.add_theme_constant_override("margin_bottom", int(maxf(16.0, float(ins.get("bottom", 0.0)) + 16.0)))
	_telemetry_panel.visible = PaceManager.show_telemetry
	call_deferred("_update_inv_dock_size")


func _refresh_labels() -> void:
	_btn_sound.text = "♪" if SynthAudio.enabled else "✕"
	_btn_map.text = I18n.t("Mapa")
	_menu_title.text = I18n.t("Pausa")
	_menu_resume.text = I18n.t("Continuar")
	_menu_map.text = I18n.t("Mapa da região")
	_menu_sound.text = I18n.t("Som: ligado" if SynthAudio.enabled else "Som: desligado")
	_menu_restart.text = I18n.t("Reiniciar Capítulo")
	_menu_home.text = I18n.t("Tela inicial")
	var fps_state: String = I18n.t("Ligado" if PaceManager.show_telemetry else "Desligado")
	_menu_fps_btn.text = "%s: %s" % [I18n.t("Mostrar FPS"), fps_state]
	UiTheme.style_button(_menu_fps_btn, Color("#e8f4fa") if PaceManager.show_telemetry else UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 18, Color("#c8dce8"), 2, 16)
	for i in I18n.LANGS.size():
		var active: bool = I18n.lang == I18n.LANGS[i]
		UiTheme.style_button(_menu_lang_btns[i], UiTheme.COL_GOLD if active else UiTheme.COL_CREAM_SOFT, UiTheme.COL_COCOA, 16, UiTheme.COL_GOLD_DARK if active else Color("#e8d4bc"), 2, 15, 6, 6)
	var q_keys: Array[String] = ["Auto", "Alto", "Médio", "Leve"]
	for i in q_keys.size():
		_menu_qual_btns[i].text = I18n.t(q_keys[i])
		var active: bool = PaceManager.mode == i
		UiTheme.style_button(_menu_qual_btns[i], UiTheme.COL_MINT if active else UiTheme.COL_CREAM_SOFT, Color("#ffffff") if active else UiTheme.COL_COCOA, 15, Color("#499450") if active else Color("#e8d4bc"), 2, 14, 6, 6)
	_telemetry_panel.visible = PaceManager.show_telemetry


func _clear_children(container: Node) -> void:
	for ch in container.get_children():
		container.remove_child(ch)
		ch.queue_free()


func refresh_inventory() -> void:
	_clear_children(_inv_hbox)
	var any: bool = false
	for item_id in GameState.ITEM_ORDER:
		var cnt: int = GameState.item_count(item_id)
		if cnt <= 0:
			continue
		any = true
		var info: Dictionary = GameState.get_item_info(item_id)
		var c: Color = Color.html(str(info.get("color", "#ffd23f")))
		var pill: PanelContainer = PanelContainer.new()
		pill.add_theme_stylebox_override("panel", UiTheme.box(c.lightened(0.68), 18, c, 2, 8, 4, 3))
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		var icon_w: SubViewportContainer = PortraitStudio.create_item_icon_widget(item_id, 34)
		row.add_child(icon_w)
		var btn: Button = Button.new()
		btn.text = "%s%s" % [I18n.t(str(info.get("name", item_id))), (" x%d" % cnt) if cnt > 1 else ""]
		btn.custom_minimum_size = Vector2(0, 38)
		UiTheme.style_button(btn, Color(0, 0, 0, 0), UiTheme.COL_COCOA, 12, Color.TRANSPARENT, 0, 14, 6, 4)
		btn.pressed.connect(func() -> void:
			SynthAudio.play_sfx("tap")
			item_tapped.emit(item_id)
		)
		row.add_child(btn)
		pill.add_child(row)
		_inv_hbox.add_child(pill)
	_inv_dock.visible = any
	if any:
		call_deferred("_update_inv_dock_size")


func _update_inv_dock_size() -> void:
	if _inv_scroll == null or _inv_hbox == null:
		return
	var vp_w: float = (PaceManager.layout_info.get("size", Vector2(720, 1280)) as Vector2).x
	var ins: Dictionary = PaceManager.layout_info.get("safe_insets", {}) as Dictionary
	var safe_x: float = float(ins.get("left", 0.0)) + float(ins.get("right", 0.0))
	var max_w: float = maxf(200.0, vp_w - safe_x - 56.0)
	var need_w: float = _inv_hbox.get_combined_minimum_size().x + 6.0
	_inv_scroll.custom_minimum_size = Vector2(minf(maxf(need_w, 80.0), max_w), 54.0)


func show_toast(text_key: String, dur: float = 3.2) -> void:
	_toast_label.text = I18n.t(text_key)
	_toast_panel.visible = true
	_toast_timer = dur


func show_got(item_id: String, amount: int = 1) -> void:
	var info: Dictionary = GameState.get_item_info(item_id)
	_clear_children(_got_icon_holder)
	_got_icon_holder.visible = true
	_got_icon_holder.add_child(PortraitStudio.create_item_icon_widget(item_id, 42))
	_got_small.text = I18n.t("Você ganhou")
	_got_name.text = "%s%s" % [I18n.t(str(info.get("name", item_id))), (" x%d" % amount) if amount > 1 else ""]
	_got_panel.visible = true
	_got_timer = 2.4


func show_egg(egg_count: int) -> void:
	_clear_children(_got_icon_holder)
	_got_icon_holder.visible = false
	_got_small.text = I18n.t("Segredo descoberto!")
	_got_name.text = "★ %d / %d" % [egg_count, GameState.TOTAL_EGGS]
	_got_panel.visible = true
	_got_timer = 2.8
	SynthAudio.play_sfx("item")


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


func _mount_story_art(art_key: String) -> void:
	if art_key.is_empty():
		_story_art_panel.visible = false
		_story_art_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_story_art_refs.clear()
		return
	var bg_col: Color = Color("#88ccf4") if art_key == "hill" else (Color("#ffe6c8") if art_key == "window" else Color("#2f3366"))
	if _story_art_vp.world_3d != null and _story_art_vp.world_3d.environment != null:
		_story_art_vp.world_3d.environment.background_color = bg_col
		_story_art_vp.world_3d.environment.ambient_light_color = Color("#d4d8ff") if art_key == "end" else Color("#fff4e4")
	_story_art_refs = PortraitStudio.build_story_art_scene(_story_art_stage, art_key)
	_story_art_panel.visible = true
	_story_art_vp.render_target_update_mode = SubViewport.UPDATE_ONCE if PaceManager.get_subviewport_interval() > 0.0 else SubViewport.UPDATE_ALWAYS


func show_story_page(title_key: String, body_key: String, btn_key: String, art_key: String = "") -> void:
	_story_title.text = I18n.t(title_key)
	_story_body.text = I18n.t(body_key)
	_story_meta.visible = false
	_mount_story_art(art_key)
	_clear_children(_story_btns)
	var b: Button = Button.new()
	b.text = I18n.t(btn_key)
	b.custom_minimum_size = Vector2(200, 50)
	UiTheme.style_button(b, UiTheme.COL_CORAL, Color("#ffffff"), 24, UiTheme.COL_CORAL_DARK, 2, 19)
	b.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		_story_backdrop.visible = false
		_story_art_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_story_btn_picked.emit(0)
	)
	_story_btns.add_child(b)
	_story_backdrop.visible = true
	await _story_btn_picked


func show_story_cards(cards: Array[Dictionary]) -> void:
	var art_keys: Array[String] = ["intro0", "intro1", "intro2", "end"]
	for i in cards.size():
		var c: Dictionary = cards[i]
		var art_idx: int = clampi(int(c.get("art", i)), 0, art_keys.size() - 1)
		var btn_lbl: String = "Continuar" if i < cards.size() - 1 else "Começar"
		await show_story_page(str(c.get("title", "")), str(c.get("text", "")), btn_lbl, art_keys[art_idx])


func show_end_card(minutes: int, eggs_found: int, eggs_total: int, title_key: String = "Fim do Capítulo 1", body_key: String = "O Mingau voltou para casa, o Sopro ganhou uma amiga e a Marina ganhou um caminho: o Porto das Nuvens. Naquela noite, a caixinha de música tocou até ela dormir... e a Marina sonhou.", explore_key: String = "Passear pela vila") -> int:
	_story_title.text = I18n.t(title_key)
	_story_body.text = I18n.t(body_key)
	_story_meta.text = "%d %s  •  ★ %d/%d (%s)" % [minutes, I18n.t("min de aventura"), eggs_found, eggs_total, I18n.t("de 10 segredos")]
	_story_meta.visible = true
	_mount_story_art("end")
	_clear_children(_story_btns)
	var labels: Array[String] = [explore_key, "Tela inicial"]
	for i in labels.size():
		var b: Button = Button.new()
		b.text = I18n.t(labels[i])
		b.custom_minimum_size = Vector2(150, 48)
		UiTheme.style_button(b, UiTheme.COL_CORAL if i == 0 else UiTheme.COL_CREAM_SOFT, Color("#ffffff") if i == 0 else UiTheme.COL_COCOA, 22, UiTheme.COL_CORAL_DARK if i == 0 else Color("#e8d4bc"), 2, 17)
		b.pressed.connect(func() -> void:
			SynthAudio.play_sfx("tap")
			_story_backdrop.visible = false
			_story_art_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
			_story_btn_picked.emit(i)
		)
		_story_btns.add_child(b)
	_story_backdrop.visible = true
	var idx: int = await _story_btn_picked
	return idx


func open_menu() -> void:
	SynthAudio.play_sfx("tap")
	_refresh_labels()
	_menu_backdrop.visible = true


func close_menu() -> void:
	SynthAudio.play_sfx("tap")
	_menu_backdrop.visible = false


func is_modal_open() -> bool:
	return _menu_backdrop.visible or _dlg_active or _story_backdrop.visible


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
		_dlg_portrait_panel.visible = false
		_dlg_portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	# Map story speaker aliases to VinylCharacter look IDs
	var look_id: String = speaker_id
	match speaker_id:
		"raposo":
			look_id = "fox"
		"tartaruga":
			look_id = "tortoise"
		"capitao":
			look_id = "mare"
		"sapo":
			look_id = "frog"
		"cabra":
			look_id = "goat"
	if _dlg_portrait_speaker != look_id or not is_instance_valid(_dlg_portrait_char):
		if is_instance_valid(_dlg_portrait_char):
			_dlg_portrait_stage.remove_child(_dlg_portrait_char)
			_dlg_portrait_char.queue_free()
		_dlg_portrait_char = VinylCharacter.new()
		_dlg_portrait_char.setup(look_id, 1.0, "#4fae74" if look_id == "frog" else "")
		_dlg_portrait_char.target_yaw = 0.16
		_dlg_portrait_char.rotation.y = 0.16
		_dlg_portrait_stage.add_child(_dlg_portrait_char)
		_dlg_portrait_speaker = look_id

		# Frame camera tightly on head/bust depending on creature vs humanoid size
		var look_y: float = 0.86
		var cam_z: float = 1.32
		match look_id:
			"marina", "tito", "lia", "zeca":
				look_y = 0.84
				cam_z = 1.18
			"vovo", "broa", "prego", "cepilho", "flor", "anzol", "mare":
				look_y = 1.05
				cam_z = 1.24
			"mingau", "dog", "fox", "goat", "frog":
				look_y = 0.34
				cam_z = 1.12
			"mochibu":
				look_y = 0.56
				cam_z = 1.15
			"sopro":
				look_y = 0.05
				cam_z = 1.38
			"tortoise":
				look_y = 0.58
				cam_z = 2.45
		_dlg_portrait_cam.look_at_from_position(Vector3(0.0, look_y + 0.08, cam_z), Vector3(0.0, look_y, 0.0), Vector3.UP)

	var sp_col: Color = VinylCharacter.SPEAKER_COLORS.get(speaker_id, UiTheme.COL_GOLD) as Color
	_dlg_portrait_panel.add_theme_stylebox_override("panel", UiTheme.box(sp_col.lightened(0.76), 20, sp_col, 2, 3, 3, 2))
	_dlg_portrait_char.is_talking = true
	_dlg_portrait_char.mood = line_mood if line_mood != "normal" or speaker_id != "marina" else "happy"
	_dlg_portrait_panel.visible = true
	_dlg_portrait_vp.render_target_update_mode = SubViewport.UPDATE_ONCE if PaceManager.get_subviewport_interval() > 0.0 else SubViewport.UPDATE_ALWAYS


func _open_dialogue(speaker_id: String, text_key: String, options: Array[String]) -> int:
	_dlg_active = true
	speaker = speaker_id
	line_mood = Moods.of(text_key)
	_dlg_waiting_choice = options.size() > 0
	_dlg_signal_fired = false

	if speaker_id == "narr" or speaker_id.is_empty():
		_dlg_speaker_panel.visible = false
	else:
		_dlg_speaker_panel.visible = true
		var look: Dictionary = VinylCharacter.LOOKS.get(speaker_id, {}) as Dictionary
		_dlg_speaker_label.text = I18n.t(str(look.get("name", speaker_id.capitalize())))
		var sp_col: Color = VinylCharacter.SPEAKER_COLORS.get(speaker_id, UiTheme.COL_CORAL) as Color
		_dlg_speaker_panel.add_theme_stylebox_override("panel", UiTheme.box(sp_col, 16, UiTheme.COL_CREAM, 2, 16, 6, 4))
	_set_dialogue_portrait(speaker_id)

	_dlg_text.text = I18n.t_bbcode(text_key)
	_dlg_text.visible_characters = 0
	_dlg_visible_chars = 0.0
	_dlg_done_typing = false
	_dlg_next_hint.visible = false

	_clear_children(_dlg_choices)
	_dlg_choices.visible = false
	for i in options.size():
		var opt_btn: Button = Button.new()
		opt_btn.text = I18n.t(options[i])
		opt_btn.custom_minimum_size = Vector2(0, 48)
		UiTheme.style_button(opt_btn, UiTheme.COL_CORAL if i == 0 else UiTheme.COL_CREAM_SOFT, Color("#ffffff") if i == 0 else UiTheme.COL_COCOA, 20, UiTheme.COL_CORAL_DARK if i == 0 else Color("#e8d4bc"), 2, 18)
		opt_btn.pressed.connect(func() -> void:
			if _dlg_signal_fired:
				return
			_dlg_signal_fired = true
			SynthAudio.play_sfx("tap")
			_close_dialogue()
			_choice_picked.emit(i)
		)
		_dlg_choices.add_child(opt_btn)

	_dlg_catcher.visible = true
	if _dlg_waiting_choice:
		var chosen: int = await _choice_picked
		return chosen
	await _dlg_finished
	return 0


func _close_dialogue() -> void:
	_dlg_active = false
	_dlg_catcher.visible = false
	_dlg_choices.visible = false
	_dlg_next_hint.visible = false
	_dlg_portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(_dlg_portrait_char):
		_dlg_portrait_char.is_talking = false


func _on_dlg_catcher_input(event: InputEvent) -> void:
	# Control.gui_input receives emulated MouseButton from touch on mobile; ignore ScreenTouch here to prevent double-fire!
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT or mb.is_echo():
		return
	if not _dlg_active:
		return
	_dlg_catcher.accept_event()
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
	if is_instance_valid(_dlg_portrait_char):
		_dlg_portrait_char.is_talking = false
	if _dlg_waiting_choice:
		_dlg_choices.visible = true
		_dlg_next_hint.visible = false
	else:
		_dlg_next_hint.visible = true


func _process(delta: float) -> void:
	if _dlg_active and not _dlg_done_typing:
		_dlg_visible_chars += delta * 48.0
		if int(_dlg_visible_chars) >= _dlg_text.get_total_character_count():
			_finish_typing()
		else:
			_dlg_text.visible_characters = int(_dlg_visible_chars)
	if _story_backdrop.visible and _story_art_refs.has("sails"):
		var sails: Node3D = _story_art_refs["sails"] as Node3D
		if is_instance_valid(sails):
			sails.rotation.z -= delta * 0.85
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
	if _got_timer > 0.0:
		_got_timer -= delta
		if _got_timer <= 0.0:
			_got_panel.visible = false
	var sv_iv: float = PaceManager.get_subviewport_interval()
	if sv_iv > 0.0:
		_sv_accum += delta
		if _sv_accum >= sv_iv:
			_sv_accum = 0.0
			if _dlg_active and _dlg_portrait_panel.visible:
				_dlg_portrait_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			if _story_backdrop.visible and _story_art_panel.visible:
				_story_art_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	if _telemetry_panel.visible:
		_telemetry_accum += delta
		if _telemetry_accum >= 0.25:
			_telemetry_accum = 0.0
			_telemetry_label.text = PaceManager.get_telemetry_text()
