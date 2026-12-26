class_name MusicMarks
extends Control
## How loud the songs are: a note and five marks, on a button of the menu. A finger touches the mark it wants, or the button to
## go to the next one (after the last there is silence, and then the first); the arrows left and right take them one by one.

const MARKS: int = 5
const STEP: float = 13.0
const EDGE: float = 18.0

var ink: Color = UiTheme.COL_COCOA


static func on(b: Button) -> MusicMarks:
	var m: MusicMarks = MusicMarks.new()
	m.name = "Marks"
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(m)
	b.pressed.connect(m._pressed)
	SynthAudio.sound_toggled.connect(m._changed)
	return m


func _changed(_on: bool) -> void:
	queue_redraw()


func _pressed() -> void:
	var from: float = size.x - EDGE - STEP * MARKS
	var x: float = get_local_mouse_position().x
	if not Pilot.by_keys and x >= from - STEP * 0.8:
		take(clampi(int(floorf((x - from) / STEP)) + 1, 0, MARKS))
	else:
		take((SynthAudio.music_level + 1) % (MARKS + 1) if SynthAudio.enabled else maxi(1, SynthAudio.music_level))


## one mark more, one mark less
func slide(way: int) -> void:
	take(clampi((SynthAudio.music_level if SynthAudio.enabled else 0) + way, 0, MARKS))


func take(level: int) -> void:
	SynthAudio.set_music_level(level)
	SynthAudio.play_sfx("tick")


func _draw() -> void:
	var level: int = SynthAudio.music_level if SynthAudio.enabled else 0
	var y: float = size.y * 0.5
	for k in MARKS:
		var x: float = size.x - EDGE - STEP * float(MARKS - k) + STEP * 0.5
		var h: float = 7.0 + 2.6 * float(k)
		var full: bool = k < level
		draw_style_box(_mark(full), Rect2(x - 3.5, y + 9.0 - h, 7.0, h))
	# a note: its head, its stem and its tail
	var c: Vector2 = Vector2(25.0, y + 6.0)
	var pale: Color = ink if level > 0 else Color(ink, 0.45)
	draw_set_transform(c, -0.35, Vector2(1.0, 0.76))
	draw_circle(Vector2.ZERO, 5.2, pale, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_line(c + Vector2(4.2, -1.0), c + Vector2(4.2, -16.0), pale, 2.4, true)
	draw_polyline(PackedVector2Array([c + Vector2(4.2, -15.4), c + Vector2(7.4, -12.6), c + Vector2(9.6, -9.6), c + Vector2(9.2, -6.0)]), pale, 2.4, true)


func _mark(full: bool) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = UiTheme.COL_CORAL if full else Color(ink, 0.18)
	s.set_corner_radius_all(3)
	s.corner_detail = 4
	return s
