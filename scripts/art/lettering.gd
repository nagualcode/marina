class_name Lettering
extends RefCounted
## Words with a body: on the signs of the places, and those that the hand of the easel draws.


static func make(text: String, h: float) -> TextMesh:
	var t: TextMesh = TextMesh.new()
	t.font = UiTheme.get_font()
	t.font_size = 40
	t.pixel_size = absf(h) * 0.769 / 40.0
	t.depth = 0.014
	t.curve_step = 2.0
	t.text = I18n.t(text)
	return t


## the boards were cut for the words in Portuguese: a longer one is set in narrower letters, and a little smaller
static func to_fit(text: String, t: TextMesh) -> Vector3:
	var f: Font = UiTheme.get_font()
	var room: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.font_size).x * 1.12
	var over: float = f.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.font_size).x / maxf(1.0, room)
	return Vector3(1.0 / over, 1.0 / pow(over, 0.45), 1.0) if over > 1.0 else Vector3.ONE
