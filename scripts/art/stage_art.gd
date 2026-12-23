class_name StageArt
extends Resource
## A little scene for the screens, as the studio baked it (tools/art_baker/pages.py): an illustrated page of the story,
## or the set of a challenge with one version of each piece at rest ("!l2") and one while it sounds ("l2").

@export var key: String = ""
@export var meshes: Array[ArrayMesh] = []
@export var whens: PackedStringArray = PackedStringArray()
@export_group("Challenge")
@export var pieces: int = 0
@export var spots: PackedVector4Array = PackedVector4Array()       ## where each piece is and how far around it one may touch
@export var tall: PackedFloat32Array = PackedFloat32Array()        ## and how far up and down, for long things
@export var colors: PackedColorArray = PackedColorArray()
@export var size: Vector2 = Vector2(3.0, 3.0)                      ## how much room the set takes
@export var depth: float = 0.6
@export var middle: float = 1.0                                    ## the height that falls in the middle
@export var extent: Rect2 = Rect2()                                ## what is seen of the set, around its middle: x to the right, y up
@export var tilt: float = 0.3                                      ## 0: seen from above like the world; 0.6: straight ahead
@export var day: bool = false                                      ## colours have to be seen as they are
@export var lamp: float = 1.0
@export var veil: Color = Color("#191233")
@export_group("Page")
@export var sky: PackedColorArray = PackedColorArray()             ## from the top down
@export var half_way: float = 0.6
@export var stars: float = 0.0
@export var foot: float = 0.8                                      ## how far down the ground falls, in parts of the height
@export var eye: float = 0.2                                       ## how high one looks from
@export var light: Dictionary = {}                                 ## what its lamps change: sunC, sky, gnd, lights


## which meshes are on the stage while the piece `lit` sounds (-1: none)
func shows(k: int, lit: int) -> bool:
	return PlaceArt.holds(whens[k], {"l%d" % lit: true})


const SE: float = 0.625      ## the sine of how far down the game looks


## the room the set takes in the picture, piece by piece; only the importer asks for this, it goes through every point.
## What hangs higher than `roof` may stay out of the picture (a mirror ball, the top of a tree)
func measure(roof: float = INF) -> Rect2:
	var a: float = asin(SE) - tilt
	var low: Vector2 = Vector2(INF, INF)
	var top: Vector2 = Vector2(-INF, -INF)
	for m in meshes:
		for i in m.get_surface_count():
			for p: Vector3 in (m.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				if p.y > roof:
					continue
				var q: Vector2 = Vector2(p.x, (p.y - middle) * cos(a) - p.z * sin(a))
				low = low.min(q)
				top = top.max(q)
	return Rect2(low, top - low) if low.x < INF else Rect2(-1.5, -1.5, 3.0, 3.0)
