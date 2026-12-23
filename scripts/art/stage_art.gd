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
