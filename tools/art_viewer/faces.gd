extends Control
## Everybody who speaks, as the talking box frames them: … res://tools/art_viewer/faces.tscn -- out=/tmp/f.png who=marina,vovo mood=happy

func _ready() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var k: int = a.find("=")
		o[a.substr(0, k)] = a.substr(k + 1)
	var names: Array = str(o["who"]).split(",") if o.has("who") else VinylCharacter.LOOKS.keys().filter(func(k: String) -> bool: return k != "narr")
	add_child(ArtStage.new())
	var bg: ColorRect = ColorRect.new()
	bg.color = Color("#cfe4d8")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var side: float = float(o.get("side", "84"))
	var cols: int = int(size.x / (side + 12.0))
	for k in names.size():
		var who: String = names[k]
		var up: float = side * 0.2
		var s: PhotoStudio = PhotoStudio.new()
		s.open(Vector2i(int(side * 1.3), int((side + up) * 1.3)))
		s.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(s)
		if who == "capitao":
			var bird: LiveBody = ToyModels.toy("papagaio", s) as LiveBody
			bird.rotation.y = float(Portraits.of(who)[4]) - PI * 0.5
			s.show_thing(bird, 0.5, Vector3(0.0, 0.2, 0.0))
		else:
			var c: VinylCharacter = VinylCharacter.new()
			c.studio = s
			c.setup(who, 1.0)
			c.mood = str(o.get("mood", "happy"))
			s.show_person(c, who, Vector2(s.size))
		var f: Array = Portraits.of(who)
		var dots: Vector2 = Vector2(s.size)
		s.frame(dots, dots.x * float(f[0]) * 1.08, dots.x * float(f[1]), dots.y - dots.x + dots.x * (float(f[2]) * 1.08 - 0.06), float(f[3]))
		var p: Panel = Panel.new()
		var col: Color = VinylCharacter.SPEAKER_COLORS.get(who, UiTheme.COL_GOLD) as Color
		p.add_theme_stylebox_override("panel", UiTheme.box(col.lerp(Color("#fff3dc"), 0.72), 18, col.lerp(Color.WHITE, 0.45), 2, 0, 0, 0))
		p.position = Vector2(8.0 + float(k % cols) * (side + 12.0), 22.0 + float(k / cols) * (side + 34.0))
		p.size = Vector2(side, side)
		add_child(p)
		var t: TextureRect = TextureRect.new()
		t.texture = s.get_texture()
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.position = Vector2(0, -up)
		t.size = Vector2(side, side + up)
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = preload("res://shaders/ui/picture.gdshader")
		m.set_shader_parameter("dots", t.size)
		m.set_shader_parameter("head", up)
		m.set_shader_parameter("corners", Vector4(18, 18, 18, 18))
		t.material = m
		p.add_child(t)
		var l: Label = Label.new()
		UiTheme.style_label(l, UiTheme.COL_COCOA, 11)
		l.text = who
		l.position = Vector2(4, side)
		p.add_child(l)
	for _i in int(o.get("wait", 8)):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/faces.png")))
	get_tree().quit()
