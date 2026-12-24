class_name UiIcon
extends Control
## The few signs of the interface, with round strokes (no font has them all). They were drawn once, big, in a single picture
## (tools/art_import/signs.gd): on the screen each one is a little square.

const KINDS: PackedStringArray = ["menu", "map", "sound", "mute", "close", "again", "eye", "home", "restart", "bag", "play", "next", "star"]
const CELL: int = 128              ## dots of each sign in that picture
const ACROSS: int = 5
const ROOM: float = 26.0           ## a sign is 24 wide and has a little air around it

var kind: String = "menu":
	set(v):
		kind = v
		queue_redraw()
var ink: Color = UiTheme.COL_COCOA:
	set(v):
		ink = v
		queue_redraw()


static func make(p_kind: String, side: float = 24.0, p_ink: Color = UiTheme.COL_COCOA) -> UiIcon:
	var i: UiIcon = UiIcon.new()
	i.kind = p_kind
	i.ink = p_ink
	i.custom_minimum_size = Vector2(side, side)
	i.size = Vector2(side, side)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return i


## a round button with a sign on it
static func button(p_kind: String, side: float = 46.0, bg: Color = UiTheme.COL_CREAM, p_ink: Color = UiTheme.COL_COCOA) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(side, side)
	UiTheme.style_button(b, bg, p_ink, int(side * 0.5), Color.WHITE, 3, 16, 0, 0)
	var i: UiIcon = make(p_kind, side * 0.52, p_ink)
	i.name = "Icon"
	i.position = Vector2(side, side) * 0.24
	b.add_child(i)
	return b


func _draw() -> void:
	var k: int = KINDS.find(kind)
	if k < 0:
		return
	var side: float = minf(size.x, size.y) * ROOM / 24.0
	draw_texture_rect_region(preload("res://art/tex/signs.res"), Rect2((size - Vector2(side, side)) * 0.5, Vector2(side, side)), Rect2(CELL * (k % ACROSS), CELL * (k / ACROSS), CELL, CELL), ink)


## a star with soft points
static func star(c: Vector2, r1: float, r0: float, turn: float = -PI * 0.5) -> PackedVector2Array:
	var p: PackedVector2Array = PackedVector2Array()
	for k in 10:
		var a: float = turn + float(k) * PI / 5.0
		var r: float = r1 if k % 2 == 0 else r0
		if k % 2 == 0:
			# the point is a little round
			p.append(c + Vector2(cos(a - 0.12), sin(a - 0.12)) * r * 0.93)
			p.append(c + Vector2(cos(a), sin(a)) * r)
			p.append(c + Vector2(cos(a + 0.12), sin(a + 0.12)) * r * 0.93)
		else:
			p.append(c + Vector2(cos(a), sin(a)) * r)
	return p
