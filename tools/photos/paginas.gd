extends Node
## Photographs the pictures of the book of the title screen (art/pages), and the name of the game for the opening
## (assets/abertura and, for Android's own opening, tools/ci/abertura). The book shows these the moment it opens; on a
## device that can afford it, the living picture then comes in over the photograph, dot by dot in the same place.
## xvfb-run godot --rendering-driver opengl3 --path . res://tools/photos/paginas.tscn            (or -- capa voo logo)

const OUT: String = "res://art/pages/"


func _ready() -> void:
	call_deferred("_run")


func _wait(n: int) -> void:
	for _i in n:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _run() -> void:
	var some: PackedStringArray = OS.get_cmdline_user_args()
	var clock: ArtStage = ArtStage.new()
	add_child(clock)
	var studio: PhotoStudio = PhotoStudio.new()
	studio.msaa_3d = Viewport.MSAA_8X
	add_child(studio)
	for what: String in TitleScreen.PICTURES:
		if not some.is_empty() and not some.has(what):
			continue
		clock.time = 1.2                   # the moment when she looks at us with her eyes open
		var d: Vector2 = Vector2(TitleScreen.WIDE, roundf(TitleScreen.WIDE * float(TitleScreen.PICTURES[what])))
		studio.open(Vector2i(d))
		studio.show_page(Easel.page(what), d)
		studio.live = true
		await _wait(6)
		var im: Image = studio.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_webp(OUT + what + ".webp", true, 0.93)
		print("photo ", what, " ", im.get_size())
	studio.queue_free()
	if some.is_empty() or some.has("logo"):
		await _logo()
	get_tree().quit()


func _logo() -> void:
	var v: SubViewport = SubViewport.new()
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var l: LogoText = LogoText.new()
	l.text = "Marina"
	l.px = 300
	l.set_process(false)
	v.size = Vector2i(l.size.ceil()) + Vector2i(48, 72)
	l.position = Vector2(24, 24)
	v.add_child(l)
	await _wait(4)
	var im: Image = v.get_texture().get_image()
	im = im.get_region(im.get_used_rect().grow(2).intersection(Rect2i(Vector2i.ZERO, im.get_size())))
	var name_: Image = im.duplicate() as Image
	name_.save_png("res://assets/abertura/logo.png")
	# the engine's own opening, and Android's: the same name in the middle of nothing
	for q: Array in [["res://assets/abertura/boot.png", 1024, Veil.SMALL], ["res://tools/ci/abertura/logo.png", 1152, 0.64]]:
		var side: int = q[1]
		var w: int = roundi(side * float(q[2]))
		var small: Image = im.duplicate() as Image
		small.resize(w, roundi(float(w) * im.get_height() / im.get_width()), Image.INTERPOLATE_LANCZOS)
		var c: Image = Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
		c.blit_rect(small, Rect2i(Vector2i.ZERO, small.get_size()), (Vector2i(side, side) - small.get_size()) / 2)
		c.save_png(q[0])
	print("photo logo ", im.get_size())
