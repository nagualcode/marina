extends Control
## The wide pictures of the store, with the name of the game in each language:
## … res://tools/loja/arte.tscn -- out=/tmp/loja/arte langs=pt,en,fr,ja
## destaque_<lang>.png (1024x500, the feature graphic) and tv_<lang>.png (1280x720, the banner of Android TV)

const PICTURES: Array = [["destaque", Vector2i(1024, 500), 262.0, 0.70, 0.905], ["tv", Vector2i(1280, 720), 352.0, 0.70, 0.90]]
const TWICE: int = 2           ## painted twice as big, and then made smaller: clean edges

var _o: Dictionary = {}


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	for a in OS.get_cmdline_user_args():
		_o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	PaceManager.set_tier(0)
	var dir: String = str(_o.get("out", "/tmp/loja/arte"))
	DirAccess.make_dir_recursive_absolute(dir)
	var stage: ArtStage = ArtStage.new()
	add_child(stage)
	stage.frozen = true
	stage.time = float(_o.get("time", 3.0))
	RenderingServer.global_shader_parameter_set("r3_env", Vector4(0.0, 0.0, stage.time, 0.0))
	for q: Array in PICTURES:
		var dots: Vector2 = Vector2(q[1]) * TWICE
		var s: PhotoStudio = PhotoStudio.new()
		s.open(Vector2i(dots))
		s.msaa_3d = Viewport.MSAA_4X
		s.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(s)
		var art: StageArt = load("res://art/pages/capa.res") as StageArt
		s.show_page(art, dots)
		s._aim_lamp(Vector3(0.0, 0.62, 0.0), 2.6)
		s.frame(dots, float(q[2]) * TWICE, dots.x * float(q[3]), dots.y * float(q[4]), art.eye, 11.0)
		for lang: String in str(_o.get("langs", "pt")).split(","):
			I18n.set_lang(lang)
			var v: SubViewport = SubViewport.new()
			v.size = Vector2i(dots)
			v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			add_child(v)
			var back: TextureRect = TextureRect.new()
			back.texture = s.get_texture()
			back.size = dots
			v.add_child(back)
			_name(v, Rect2(Vector2(dots.x * 0.035, dots.y * 0.17), Vector2(dots.x * 0.44, dots.y * 0.62)))
			for _i in 6:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im: Image = v.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			im.resize(q[1].x, q[1].y, Image.INTERPOLATE_LANCZOS)
			im.save_png(dir.path_join("%s_%s.png" % [q[0], lang]))
			print("FOTO ", q[0], " ", lang)
			v.queue_free()
		s.queue_free()
	get_tree().quit()


## the name as on the cover of the book: fat letters and a yellow label
func _name(where: Node, r: Rect2) -> void:
	var logo: LogoText = LogoText.new()
	logo.text = I18n.t("Marina")
	var w: float = UiTheme.get_font().get_string_size(logo.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x + 24.0
	logo.px = int(minf(r.size.y * 0.66, r.size.x / w * 100.0))
	where.add_child(logo)
	var px: int = int(float(logo.px) * 0.27)
	var words: String = I18n.t("Está de Férias")
	var pill: Vector2 = UiTheme.get_font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px) + Vector2(px * 1.4, px * 0.42)
	var high: float = logo.size.y + pill.y + float(logo.px) * 0.06
	logo.position = Vector2(r.get_center().x - logo.size.x * 0.5, r.get_center().y - high * 0.5)
	var label: Control = Control.new()
	label.size = pill
	label.pivot_offset = pill * 0.5
	label.rotation = -0.04
	label.position = Vector2(r.get_center().x - pill.x * 0.5, logo.position.y + logo.size.y + float(logo.px) * 0.06)
	where.add_child(label)
	label.draw.connect(func() -> void:
		for q: Array in [[Vector2(0.0, px * 0.16), 3.0, Color(0.25, 0.16, 0.30, 0.28)], [Vector2.ZERO, px * 0.12, Color.WHITE], [Vector2.ZERO, 0.0, UiTheme.COL_GOLD]]:
			var b: StyleBoxFlat = StyleBoxFlat.new()
			b.bg_color = q[2]
			b.set_corner_radius_all(int(pill.y * 0.5 + q[1]))
			b.corner_detail = 24
			b.anti_aliasing_size = 2.0
			label.draw_style_box(b, Rect2(q[0], pill).grow(q[1]))
		var f: Font = UiTheme.get_font()
		label.draw_string(f, Vector2((pill.x - f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) * 0.5, pill.y * 0.5 + (f.get_ascent(px) - f.get_descent(px)) * 0.5), words, HORIZONTAL_ALIGNMENT_LEFT, -1, px, UiTheme.COL_COCOA))
