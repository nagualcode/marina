extends Node
## Draws the few signs of the interface (menu, map, sound...) with round strokes, once, in a single picture: res://art/tex/signs.res.
## In the game each of them is then one little square, and all of them together cost less than one used to (UiIcon). Under them
## there is a disc, from which every panel and every button is cut (PaperBox): one picture for the whole interface.
## xvfb-run godot --rendering-driver opengl3 --path . res://tools/art_import/signs.tscn

const BIG: int = 512          ## drawn four times larger than kept

class Pen:
	extends Node2D
	## measures: a sheet of 24 by 24. Everything is worked out in dots before it is drawn, so that every edge is one dot soft
	var kind: String = "menu"
	var ink: Color = Color.WHITE
	var none: Color = Color.BLACK
	var u: float = 1.0
	var o: Vector2 = Vector2.ZERO

	func _at(pts: Array) -> PackedVector2Array:
		var p: PackedVector2Array = PackedVector2Array()
		for q: Vector2 in pts:
			p.append(q * u + o)
		return p

	func _dot(c: Vector2, r: float) -> void:
		draw_circle(c * u + o, r * u, ink, true, -1.0, true)

	## round where it begins, where it turns and where it ends
	func _line(pts: Array, w: float) -> void:
		for k in pts.size():
			_dot(pts[k], w * 0.5)
			if k > 0:
				draw_line(pts[k - 1] * u + o, pts[k] * u + o, ink, w * u, true)

	func _arc(c: Vector2, r: float, from: float, to: float, w: float) -> void:
		draw_arc(c * u + o, r * u, from, to, 90, ink, w * u, true)

	func _fill(pts: Array) -> void:
		var p: PackedVector2Array = _at(pts)
		draw_colored_polygon(p, ink)
		p.append(p[0])
		draw_polyline(p, ink, 1.5, true)

	func _draw() -> void:
		match kind:
			"menu":
				for y: float in [6.0, 12.0, 18.0]:
					_line([Vector2(4, y), Vector2(20, y)], 3.0)
			"map":
				# a folded map with the way on it
				for p: Array in [[Vector2(3, 6), Vector2(9, 3.6), Vector2(9, 18), Vector2(3, 20.4), Vector2(3, 6)], [Vector2(9, 3.6), Vector2(15, 6), Vector2(15, 20.4), Vector2(9, 18)], [Vector2(15, 6), Vector2(21, 3.6), Vector2(21, 18), Vector2(15, 20.4)]]:
					_line(p, 2.2)
				_dot(Vector2(12, 10.2), 1.1)
				_dot(Vector2(12.4, 13.4), 1.1)
			"sound", "mute":
				_dot(Vector2(6.6, 18.0), 2.9)
				_dot(Vector2(17.0, 16.0), 2.9)
				_line([Vector2(8.7, 18), Vector2(8.7, 6.4), Vector2(19.1, 4.2), Vector2(19.1, 16)], 2.4)
				_line([Vector2(8.7, 8.4), Vector2(19.1, 6.2)], 3.0)
				if kind == "mute":
					draw_line(Vector2(3, 3.4) * u + o, Vector2(21.4, 21) * u + o, none, 5.4 * u, true)
					_line([Vector2(3.4, 3.8), Vector2(21, 20.6)], 2.6)
			"close":
				_line([Vector2(6, 6), Vector2(18, 18)], 3.2)
				_line([Vector2(18, 6), Vector2(6, 18)], 3.2)
			"again":
				# a note and the waves it makes
				_dot(Vector2(6.2, 17.4), 3.4)
				_line([Vector2(9.0, 17.0), Vector2(9.0, 5.0), Vector2(13.2, 6.6)], 2.5)
				for r: float in [5.0, 9.0]:
					_arc(Vector2(11.4, 13.0), r, -0.72, 0.72, 2.4)
			"eye":
				var p0: Array = []
				for k in 97:
					var a: float = float(k) / 96.0 * TAU
					p0.append(Vector2(12.0 + cos(a) * 10.0, 12.0 + sin(a) * 6.4 * (1.0 - 0.22 * absf(cos(a)))))
				draw_polyline(_at(p0), ink, 2.4 * u, true)
				_dot(Vector2(12, 12), 3.4)
			"home":
				_line([Vector2(3.4, 12), Vector2(12, 4.2), Vector2(20.6, 12)], 2.8)
				_line([Vector2(6.2, 11.6), Vector2(6.2, 19.6), Vector2(17.8, 19.6), Vector2(17.8, 11.6)], 2.6)
				_line([Vector2(12, 19.4), Vector2(12, 15.0)], 3.4)
			"restart":
				_arc(Vector2(12, 12.6), 7.4, -0.9, TAU - 1.9, 2.8)
				_fill([Vector2(13.2, 1.8), Vector2(20.2, 4.4), Vector2(14.6, 9.6)])
			"bag":
				# her satchel: the strap, the flap and its button
				_arc(Vector2(12, 9.4), 6.2, PI + 0.25, TAU - 0.25, 2.4)
				_line([Vector2(4.4, 9.8), Vector2(19.6, 9.8), Vector2(19.6, 19.6), Vector2(4.4, 19.6), Vector2(4.4, 9.8)], 2.6)
				_line([Vector2(4.8, 10.2), Vector2(12, 15.0), Vector2(19.2, 10.2)], 2.2)
				_dot(Vector2(12, 15.2), 2.1)
			"play", "next":
				var p: Array = [Vector2(7.2, 4.6), Vector2(19.6, 12), Vector2(7.2, 19.4)] if kind == "play" else [Vector2(4.4, 7.6), Vector2(19.6, 7.6), Vector2(12, 17.8)]
				_fill(p)
				for k in 3:
					_line([p[k], p[(k + 1) % 3]], 2.4 if kind == "play" else 2.6)
			"star":
				_fill(Array(UiIcon.star(Vector2(12, 12.6), 10.6, 5.1)))


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var v: SubViewport = SubViewport.new()
	v.size = Vector2i(BIG, BIG)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var night: ColorRect = ColorRect.new()
	night.color = Color.BLACK
	night.size = Vector2(BIG, BIG)
	v.add_child(night)
	var pen: Pen = Pen.new()
	pen.u = float(BIG) / UiIcon.ROOM
	pen.o = Vector2.ONE * (UiIcon.ROOM - 24.0) * 0.5 * pen.u
	v.add_child(pen)
	add_child(v)
	var side: int = UiIcon.CELL
	var rows: int = ceili(float(UiIcon.KINDS.size()) / UiIcon.ACROSS)
	var sheet: Image = Image.create_empty(side * UiIcon.ACROSS, side * (rows + 2), false, Image.FORMAT_LA8)
	sheet.fill(Color(1, 1, 1, 0))
	# the disc all paper is cut from (PaperBox), as wide as two signs
	for y in side * 2:
		for x in side * 2:
			var q: Vector2 = Vector2(x + 0.5, y + 0.5 + side * rows)
			sheet.set_pixelv(Vector2i(q), Color(1, 1, 1, clampf(PaperBox.DISC + 0.5 - q.distance_to(PaperBox.MIDDLE), 0.0, 1.0)))
	for k in UiIcon.KINDS.size():
		pen.kind = UiIcon.KINDS[k]
		pen.queue_redraw()
		for i in 3:
			await RenderingServer.frame_post_draw
		var im: Image = v.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(side, side, Image.INTERPOLATE_LANCZOS)
		for y in side:
			for x in side:
				sheet.set_pixel(x + side * (k % UiIcon.ACROSS), y + side * (k / UiIcon.ACROSS), Color(1, 1, 1, im.get_pixel(x, y).r))
	sheet.generate_mipmaps()
	var err: int = ResourceSaver.save(ImageTexture.create_from_image(sheet), "res://art/tex/signs.res", ResourceSaver.FLAG_COMPRESS)
	print("signs.res: ", error_string(err), " ", sheet.get_size())
	get_tree().quit()
