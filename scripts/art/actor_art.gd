class_name ActorArt
extends Resource
## One person or animal as the studio baked it: a mesh, the film of its poses, the versions of its face.

@export var key: String = ""
@export var mesh: ArrayMesh
@export var film: Texture2D
@export var bones: int = 0
@export var clips: Dictionary = {}      ## pose -> [where it begins in the film, moments, moments a second, …]
@export var face: Dictionary = {}       ## "mood:sad" -> [eyes, brows, mouth]; "head" -> the middle of the head
@export var bounds: AABB
@export var states: Dictionary = {}     ## for spirits: name -> mesh with its own film


## the same creature in another colour: every shade of the old one moves to the same shade of the new
func recolored(from: Color, to: Color) -> ArrayMesh:
	var out: ArrayMesh = ArrayMesh.new()
	var src: ArrayMesh = mesh if mesh != null else states.values()[0]
	for s in src.get_surface_count():
		var a: Array = src.surface_get_arrays(s)
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for k in c.size():
			for q: float in [1.0, 0.92, 0.86, 0.5]:
				var f: Color = shade(from, q)
				if absf(c[k].r - enc(f.r)) + absf(c[k].g - enc(f.g)) + absf(c[k].b - enc(f.b)) < 0.03:
					var t: Color = shade(to, q)
					c[k] = Color(enc(t.r), enc(t.g), enc(t.b), c[k].a)
					break
		a[Mesh.ARRAY_COLOR] = c
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, src.surface_get_format(s) & ~((1 << Mesh.ARRAY_FORMAT_CUSTOM_BASE) - 1))
		out.surface_set_material(s, src.surface_get_material(s))
	return out


static func shade(c: Color, k: float) -> Color:
	return c if k == 1.0 else c.lerp(Color("#3a2230"), 1.0 - k)


## how a colour is written in the mesh: the square root of its light
static func enc(v: float) -> float:
	return pow(v, 1.1)
