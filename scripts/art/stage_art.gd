class_name StageArt
extends RefCounted
## A little scene for the screens: an illustrated page of the story, or the set of a challenge, piece by piece. The
## drawing itself is done by the hand of the easel; here is only what one has to know about it.

const SE: float = 0.625      ## the sine of how far down the game looks

var key: String = ""
var kind: String = "page"                                  ## page or set
# a challenge
var pieces: int = 0
var spots: PackedVector4Array = PackedVector4Array()       ## where each piece is and how far around it one may touch
var tall: PackedFloat32Array = PackedFloat32Array()        ## and how far up and down, for long things
var colors: PackedColorArray = PackedColorArray()
var size: Vector2 = Vector2(3.0, 3.0)                      ## how much room the set takes
var depth: float = 0.6
var middle: float = 1.0                                    ## the height that falls in the middle
var extent: Rect2 = Rect2(-1.5, -1.5, 3.0, 3.0)            ## what is seen of the set, around its middle: x to the right, y up
var tilt: float = 0.3                                      ## 0: seen from above like the world; 0.6: straight ahead
var day: bool = false                                      ## colours have to be seen as they are
var lamp: float = 1.0
var veil: Color = Color("#191233")
# a page
var sky: PackedColorArray = PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])             ## from the top down
var half_way: float = 0.6
var stars: float = 0.0
var foot: float = 0.8                                      ## how far down the ground falls, in parts of the height
var eye: float = 0.2                                       ## how high one looks from
var light: Dictionary = {}                                 ## what its lamps change: sunC, sky, gnd, lights


static func of_page(what: String) -> StageArt:
	var a: StageArt = StageArt.new()
	a.key = what
	if Easel.hand == null:
		return a
	var d: Dictionary = Easel.hand.page_of(what)
	var L: Array = []
	for q: Array in d["ceu"]:
		if L.is_empty() or float(q[0]) > float(L[-1][0]):
			L.append(q)
	if not L.is_empty():
		a.sky = PackedColorArray([Color(str(L[0][1])), Color(str(L[1][1])) if L.size() > 2 else Color(str(L[0][1])).lerp(Color(str(L[-1][1])), 0.5), Color(str(L[-1][1]))])
		a.half_way = float(L[1][0]) if L.size() > 2 else 0.5
	a.stars = 1.0 if bool(d["estrelas"]) else 0.0
	var o: Dictionary = d["o"]
	a.foot = float(o.get("y", 0.8))
	a.eye = float(o.get("el", 0.2))
	a.light = o.get("env", {})
	return a


static func of_set(what: String) -> StageArt:
	var a: StageArt = StageArt.new()
	a.key = what
	a.kind = "set"
	if Easel.hand == null:
		return a
	var id: int = Easel.hand.raise("set", what, {})
	var j: Dictionary = Easel.hand.set_of(id)
	a.size = Vector2(float(Easel.WIDER.get(what, j["w"])), float(j["h"]))
	a.depth = float(j["d"])
	a.middle = float(j["mid"])
	a.tilt = float(j["tilt"])
	a.day = float(j["day"]) > 0.0
	a.lamp = float(j["lamp"]) if float(j["lamp"]) > 0.0 else 1.0
	a.veil = Color(str(j["veil"])) if j["veil"] != null else Color("#191233")
	a.pieces = int(j["n"])
	for q: Array in j["pos"]:
		a.spots.append(Vector4(q[0], q[2], q[1], q[3]))
		a.tall.append(float(q[4]) if q.size() > 4 else 0.0)
	for c in (j["col"] if j["col"] != null else []):
		a.colors.append(Color(str(c)))
	var r: PackedFloat32Array = Easel.hand.measure(id, a.middle, asin(SE) - a.tilt, float(Easel.ROOFS.get(what, 1e9)))
	a.extent = Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1])
	Easel.hand.let_go(id)
	return a
