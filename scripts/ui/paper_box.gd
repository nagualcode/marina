class_name PaperBox
extends StyleBox
## The paper the interface is cut from: a face, its rim, and the side one sees below. It is put together from pieces of a
## disc that lives in the same picture as the signs (art/tex/signs.res): a whole page of panels, buttons and signs is then
## a single drawing for the graphics card, where every StyleBoxFlat is one of its own, with hundreds of triangles.

const SHEET: Texture2D = preload("res://art/tex/signs.res")
const MIDDLE: Vector2 = Vector2(128, 512)      ## where the disc is in that picture
const DISC: float = 118.0                      ## its radius
const AIR: float = 9.0                         ## what is left around it, for its soft edge

var radius: float = 20.0
var rim: float = 0.0                           ## how wide the rim is
var face_color: Color = Color.WHITE
var rim_color: Color = Color.WHITE
var side_color: Color = Color.TRANSPARENT
var side: Vector2 = Vector2.ZERO               ## how much of the side one sees, and how much wider than the face it is
var down: float = 0.0                          ## a key that is pressed goes down by this


func _draw(to: RID, r: Rect2) -> void:
	r.position.y += down
	if side_color.a > 0.0:
		_cut(to, Rect2(r.position + Vector2(0.0, side.x), r.size).grow(side.y), radius + side.y, side_color)
	if rim > 0.0:
		_cut(to, r, radius, rim_color)
	_cut(to, r.grow(-rim), radius - rim, face_color)


func _get_draw_rect(r: Rect2) -> Rect2:
	return r.grow(maxf(4.0, side.x + side.y + absf(down) + 2.0))


static func _cut(to: RID, r: Rect2, round_by: float, c: Color) -> void:
	var q: float = clampf(round_by, 0.5, minf(r.size.x, r.size.y) * 0.5)
	var air: float = AIR * q / DISC
	# four lines each way: where the soft edge begins, where the corner ends, where the other one begins, and its edge
	var x: PackedFloat32Array = [r.position.x - air, r.position.x + q, r.end.x - q, r.end.x + air]
	var y: PackedFloat32Array = [r.position.y - air, r.position.y + q, r.end.y - q, r.end.y + air]
	for j in 3:
		if y[j + 1] - y[j] < 0.01:
			continue
		for i in 3:
			if x[i + 1] - x[i] >= 0.01:
				RenderingServer.canvas_item_add_texture_rect_region(to, Rect2(x[i], y[j], x[i + 1] - x[i], y[j + 1] - y[j]), SHEET.get_rid(), Rect2(MIDDLE + Vector2(FROM[i], FROM[j]), Vector2(WIDE[i], WIDE[j])), c, false, false)


const FROM: PackedFloat32Array = [-DISC - AIR, -1.0, 0.0]
const WIDE: PackedFloat32Array = [DISC + AIR, 2.0, DISC + AIR]
