class_name VinylCharacter
extends Node3D
## Articulated procedural vinyl-toy character matching Marina's charming proportions & expressive moods.

const LOOKS: Dictionary = {
	"marina": {
		"size": "kid", "skin": "#ffdcc6", "cheek": "#ff8f86", "hair": "#6b3a26", "hair2": "#8a5236",
		"hair_style": "braids", "ribbon": "#ff4f5e", "top": "#fffaf0", "low": "dress",
		"dress": "#ee4f3f", "dress2": "#c93a2c", "legs": "#fff6ea", "shoes": "#7a4632",
		"bag": "#c4874a", "scarf": "#ffcf3f", "eye": "#2a1712", "name": "Marina",
	},
	"vovo": {
		"size": "old", "skin": "#f6cdb0", "cheek": "#f29a8a", "hair": "#f4f1ea",
		"hair_style": "bald", "beard": "big", "glasses": true, "top": "#fff6e6",
		"vest": "#5f9e64", "low": "pants", "pants": "#7b5a44", "shoes": "#5a3a2a", "eye": "#3b2218", "name": "Vovô",
	},
	"tito": {
		"size": "kid", "skin": "#ffd7bb", "cheek": "#ff9a86", "hair": "#3f2a22",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#4f7fc9", "top": "#7fc0ee",
		"low": "shorts", "pants": "#8a6a4e", "legs": "#ffd7bb", "shoes": "#6b4532", "eye": "#2b1a12", "name": "Tito",
	},
	"lia": {
		"size": "kid", "skin": "#ffd7bb", "cheek": "#ff9a86", "hair": "#3f2a22", "hair2": "#5a3d2e",
		"hair_style": "bob", "ribbon": "#7fc0ee", "top": "#fffaf0", "low": "dress",
		"dress": "#ffcf3f", "dress2": "#e3aa24", "legs": "#ffffff", "shoes": "#c9412f", "eye": "#2b1a12", "name": "Lia",
	},
	"broa": {
		"size": "big", "skin": "#ffd2b8", "cheek": "#ff8f86", "hair": "#c46a3c",
		"hair_style": "short", "hat": "chef", "top": "#ffe7d6", "low": "skirt",
		"skirt": "#e98aa0", "apron": "#ffffff", "shoes": "#8a5a3a", "eye": "#3b2218", "name": "Dona Broa",
	},
	"prego": {
		"size": "adult", "skin": "#f4c9a8", "cheek": "#ef9a86", "hair": "#55463f",
		"hair_style": "short", "mustache": "#55463f", "glasses": true, "top": "#d9e6ee",
		"apron": "#5d7f99", "low": "pants", "pants": "#4f5560", "shoes": "#3f3a3a", "eye": "#2b1a12", "name": "Seu Prego",
	},
	"cepilho": {
		"size": "big", "skin": "#e9b58e", "cheek": "#e08a72", "hair": "#2f2622",
		"hair_style": "short", "hat": "bandana", "hat_col": "#e8453c", "beard": "stubble",
		"top": "#f3e2c4", "straps": "#5a6f8a", "low": "pants", "pants": "#5a6f8a", "shoes": "#4a3328", "eye": "#2b1a12", "name": "Mestre Cepilho",
	},
	"flor": {
		"size": "old", "skin": "#f8d4bb", "cheek": "#f59a9a", "hair": "#e9e4dc",
		"hair_style": "bun", "hat": "sun", "hat_col": "#f4d27a", "top": "#9ed27a",
		"low": "skirt", "skirt": "#5fae6a", "apron": "#fff4e0", "shoes": "#7a4a33", "glasses": true, "eye": "#3b2218", "name": "Dona Flor",
	},
}

const SPEAKER_COLORS: Dictionary = {
	"marina": Color("#ee4f3f"),
	"vovo": Color("#5f9e64"),
	"tito": Color("#4f7fc9"),
	"lia": Color("#e3aa24"),
	"broa": Color("#e98aa0"),
	"prego": Color("#5d7f99"),
	"cepilho": Color("#b86b3a"),
	"flor": Color("#5fae6a"),
	"narr": Color("#7c6470"),
}

const SIZES: Dictionary = {
	"kid": {"hip": 0.27, "sh": 0.54, "head": 0.84, "hr": 0.27, "w": 0.14, "arm": 0.24, "leg": 0.27},
	"adult": {"hip": 0.40, "sh": 0.79, "head": 1.09, "hr": 0.255, "w": 0.17, "arm": 0.35, "leg": 0.40},
	"big": {"hip": 0.36, "sh": 0.77, "head": 1.08, "hr": 0.268, "w": 0.225, "arm": 0.33, "leg": 0.36},
	"old": {"hip": 0.35, "sh": 0.73, "head": 1.01, "hr": 0.256, "w": 0.175, "arm": 0.325, "leg": 0.35},
}

var char_id: String = "marina"
var mode: String = "idle"
var seed_v: float = 0.0
var is_moving: bool = false
var target_yaw: float = 0.0

var _body_pivot: Node3D
var _head_pivot: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _eye_l: MeshInstance3D
var _eye_r: MeshInstance3D
var _lift_item_node: Node3D
var _indicator_node: Node3D
var _shadow_disc: MeshInstance3D
var _phase: float = 0.0
var _time: float = 0.0
var _blink_timer: float = 2.4
var _sz: Dictionary = {}
var _is_hen: bool = false
var _is_cat: bool = false


func setup(look_id: String, custom_seed: float = 0.0) -> void:
	char_id = look_id
	seed_v = custom_seed
	_blink_timer = 1.6 + fmod(absf(custom_seed * 1.37), 2.5)
	if look_id == "hen":
		_build_hen()
		return
	if look_id == "mingau":
		_build_cat()
		return
	var look: Dictionary = LOOKS.get(look_id, LOOKS["marina"]) as Dictionary
	var skey: String = str(look.get("size", "kid"))
	_sz = SIZES.get(skey, SIZES["kid"]) as Dictionary
	_build_humanoid(look)


func _part(parent: Node3D, mesh: Mesh, hex_col: Variant, gloss: float = 0.45, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, cast_sh: bool = true) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = ToyMaterial.get_mat(hex_col, gloss)
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _add_contact_shadow(rx: float, rz: float) -> void:
	var sm: MeshInstance3D = MeshInstance3D.new()
	sm.mesh = ProcMesh.cylinder(1.0, 1.0, 0.015, 0.0, 14)
	sm.scale = Vector3(rx, 1.0, rz)
	sm.position = Vector3(0.0, 0.008, 0.0)
	sm.material_override = ToyMaterial.get_unshaded(Color(0.16, 0.24, 0.14), 0.19)
	sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sm)
	_shadow_disc = sm


func _build_humanoid(look: Dictionary) -> void:
	var hip_y: float = float(_sz["hip"])
	var sh_y: float = float(_sz["sh"])
	var head_y: float = float(_sz["head"])
	var hr: float = float(_sz["hr"])
	var w: float = float(_sz["w"])
	var leg_len: float = float(_sz["leg"])
	var arm_len: float = float(_sz["arm"])

	_add_contact_shadow(w * 1.68, w * 1.68)

	# Forward direction of character is +Z!
	# Legs
	var low_type: String = str(look.get("low", "pants"))
	var leg_col: String = str(look.get("pants", look.get("legs", look.get("skin", "#ffdcc6"))))
	if low_type == "dress" or low_type == "skirt":
		leg_col = str(look.get("legs", look.get("skin", "#ffdcc6")))
	var shoe_col: String = str(look.get("shoes", "#7a4632"))

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var lp: Node3D = Node3D.new()
		lp.position = Vector3(side * w * 0.46, hip_y, 0.0)
		add_child(lp)
		_part(lp, ProcMesh.tapered_capsule(0.056, 0.048, leg_len - 0.03, 10), leg_col, 0.35, Vector3(0, -leg_len + 0.03, 0))
		_part(lp, ProcMesh.sphere(0.072, 0.058, 0.105, 10), shoe_col, 0.62, Vector3(0, -leg_len + 0.052, 0.032))
		if i == 0:
			_leg_l = lp
		else:
			_leg_r = lp

	# Body pivot (hips up)
	_body_pivot = Node3D.new()
	_body_pivot.position = Vector3(0.0, hip_y, 0.0)
	add_child(_body_pivot)
	var torso_h: float = sh_y - hip_y

	# Shorts / Pants base
	if low_type == "pants" or low_type == "shorts":
		var pc: String = str(look.get("pants", "#5a6f8a"))
		_part(_body_pivot, ProcMesh.cylinder(w * 0.94, w * 0.88, 0.16, 0.05, 14), pc, 0.38, Vector3(0, -0.05, 0))
		if look.has("straps"):
			var sc: String = str(look["straps"])
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.tapered_capsule(0.025, 0.022, torso_h * 0.9, 8), sc, 0.4, Vector3(s * w * 0.45, 0.05, w * 0.66))

	# Dress / Skirt
	if low_type == "dress":
		var dc: String = str(look.get("dress", "#ee4f3f"))
		var dc2: String = str(look.get("dress2", "#c93a2c"))
		_part(_body_pivot, ProcMesh.mould("skirt", 1), dc, 0.46, Vector3(0, -0.09, 0), Vector3.ZERO, Vector3(w * 1.56, torso_h * 1.02, w * 1.56))
		_part(_body_pivot, ProcMesh.torus(w * 1.48, 0.02, 18, 8), dc2, 0.45, Vector3(0, -0.08, 0))
		_part(_body_pivot, ProcMesh.cylinder(w * 1.05, w * 0.82, torso_h * 0.95, 0.06, 16), str(look.get("top", "#fffaf0")), 0.36, Vector3(0, 0.06, 0))
		_part(_body_pivot, ProcMesh.cylinder(w * 0.96, w * 0.86, torso_h * 0.56, 0.05, 16), dc, 0.44, Vector3(0, 0.04, 0))
	elif low_type == "skirt":
		var skc: String = str(look.get("skirt", "#e98aa0"))
		_part(_body_pivot, ProcMesh.mould("skirt", 1), skc, 0.4, Vector3(0, -0.22, 0), Vector3.ZERO, Vector3(w * 1.45, 0.34, w * 1.45))
		_part(_body_pivot, ProcMesh.cylinder(w * 1.02, w * 0.82, torso_h * 0.96, 0.06, 16), str(look.get("top", "#fff6e6")), 0.35, Vector3(0, 0.04, 0))
	else:
		_part(_body_pivot, ProcMesh.cylinder(w * 1.0, w * 0.82, torso_h * 0.98, 0.06, 16), str(look.get("top", "#fff6e6")), 0.35, Vector3(0, 0.02, 0))

	# Shoulders rounded cap
	_part(_body_pivot, ProcMesh.sphere(w * 0.95, 0.08, w * 0.78, 12), str(look.get("top", "#fff6e6")), 0.35, Vector3(0, torso_h * 0.94, 0))

	# Apron
	if look.has("apron"):
		_part(_body_pivot, ProcMesh.rounded_box(Vector3(w * 1.25, 0.34, 0.05), 0.02, 2), str(look["apron"]), 0.34, Vector3(0, 0.03, w * 0.78))
		_part(_body_pivot, ProcMesh.torus(w * 1.02, 0.018, 16, 8), str(look["apron"]), 0.34, Vector3(0, 0.12, 0))

	# Vest
	if look.has("vest"):
		_part(_body_pivot, ProcMesh.cylinder(w * 1.06, w * 0.92, torso_h * 0.86, 0.05, 14), str(look["vest"]), 0.36, Vector3(0, 0.02, 0))
		# Brass vest buttons
		for bz in [0.09, 0.18]:
			_part(_body_pivot, ProcMesh.sphere(0.018, 0.018, 0.018, 8), "#ffcf4a", 0.85, Vector3(0, bz, w * 0.98))

	# Scarf (Marina's bright golden scarf!)
	if look.has("scarf"):
		var sfc: String = str(look["scarf"])
		_part(_body_pivot, ProcMesh.torus(w * 0.78, 0.046, 16, 8), sfc, 0.42, Vector3(0, torso_h * 0.98, 0))
		_part(_body_pivot, ProcMesh.rounded_box(Vector3(0.075, 0.18, 0.035), 0.016, 2), sfc, 0.42, Vector3(0.09, torso_h * 0.72, w * 0.80), Vector3(0.18, 0.0, -0.22))

	# Backpack (Marina's cozy leather satchel!)
	if look.has("bag"):
		var bgc: String = str(look["bag"])
		_part(_body_pivot, ProcMesh.rounded_box(Vector3(w * 1.55, 0.22, 0.12), 0.045, 2), bgc, 0.52, Vector3(0, torso_h * 0.48, -w * 0.86))
		_part(_body_pivot, ProcMesh.sphere(0.025, 0.025, 0.025, 8), "#ffcf4a", 0.85, Vector3(0, torso_h * 0.52, -w * 0.96 - 0.05))

	# Arms
	var slv_col: String = str(look.get("vest", look.get("top", "#fffaf0")))
	var skin_col: String = str(look.get("skin", "#ffdcc6"))
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var ap: Node3D = Node3D.new()
		ap.position = Vector3(side * (w * 0.98), torso_h * 0.88, 0.0)
		_body_pivot.add_child(ap)
		_part(ap, ProcMesh.tapered_capsule(0.052, 0.044, arm_len * 0.82, 10), slv_col, 0.36, Vector3(0, -arm_len * 0.82, 0))
		_part(ap, ProcMesh.sphere(0.048, 0.048, 0.048, 10), skin_col, 0.48, Vector3(0, -arm_len * 0.92, 0))
		if i == 0:
			_arm_l = ap
		else:
			_arm_r = ap

	# Head pivot
	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, head_y - hip_y, 0.0)
	_body_pivot.add_child(_head_pivot)

	# Smooth sculpted vinyl skull head (facing +Z: rotate -PI/2 around Y so +X skull front -> +Z)
	_part(_head_pivot, ProcMesh.mould("skull", 1), skin_col, 0.42, Vector3.ZERO, Vector3(0, -PI * 0.5, 0), Vector3(hr, hr, hr))

	# Ears
	for s in [-1.0, 1.0]:
		_part(_head_pivot, ProcMesh.sphere(hr * 0.14, hr * 0.21, hr * 0.15, 8), skin_col, 0.42, Vector3(s * hr * 0.96, -hr * 0.06, -hr * 0.04))

	# Face: glossy eyes, highlights, rosy cheeks, tiny cute nose, smile!
	var eye_col: String = str(look.get("eye", "#2a1712"))
	for i in 2:
		var s: float = -1.0 if i == 0 else 1.0
		var ex: float = s * hr * 0.34
		var ey: float = -hr * 0.02
		var ez: float = hr * 0.92
		var eye: MeshInstance3D = _part(_head_pivot, ProcMesh.sphere(hr * 0.115, hr * 0.145, hr * 0.08, 10), eye_col, 0.95, Vector3(ex, ey, ez), Vector3.ZERO, Vector3.ONE, false)
		# Crisp white eye sparkle dot
		_part(eye, ProcMesh.sphere(hr * 0.045, hr * 0.045, hr * 0.03, 6), "#ffffff", 0.95, Vector3(-s * hr * 0.028, hr * 0.055, hr * 0.068), Vector3.ZERO, Vector3.ONE, false)
		if i == 0:
			_eye_l = eye
		else:
			_eye_r = eye
		# Rosy cheeks
		_part(_head_pivot, ProcMesh.sphere(hr * 0.15, hr * 0.10, hr * 0.05, 8), str(look.get("cheek", "#ff8f86")), 0.22, Vector3(s * hr * 0.56, -hr * 0.18, hr * 0.80), Vector3(0, s * 0.45, 0), Vector3.ONE, false)

	# Tiny button nose
	_part(_head_pivot, ProcMesh.sphere(hr * 0.08, hr * 0.065, hr * 0.08, 8), ToyMaterial.shade(skin_col, 0.94), 0.45, Vector3(0, -hr * 0.14, hr * 0.99), Vector3.ZERO, Vector3.ONE, false)
	# Warm smile arc
	_part(_head_pivot, ProcMesh.torus(hr * 0.15, hr * 0.026, 12, 6), "#9a3b42", 0.45, Vector3(0, -hr * 0.28, hr * 0.90), Vector3(PI * 0.5, 0, 0), Vector3(1.0, 0.45, 0.6), false)

	# Glasses
	if bool(look.get("glasses", false)):
		for s in [-1.0, 1.0]:
			_part(_head_pivot, ProcMesh.torus(hr * 0.21, hr * 0.025, 14, 6), "#6a4834", 0.78, Vector3(s * hr * 0.34, -hr * 0.02, hr * 0.96), Vector3(PI * 0.5, 0, 0))
		_part(_head_pivot, ProcMesh.rounded_box(Vector3(hr * 0.26, hr * 0.032, hr * 0.03), 0.006, 1), "#6a4834", 0.78, Vector3(0, -hr * 0.01, hr * 0.97))

	# Beard & Mustache
	var beard_kind: String = str(look.get("beard", ""))
	if beard_kind == "big":
		var bc: String = str(look.get("hair", "#f4f1ea"))
		_part(_head_pivot, ProcMesh.sphere(hr * 0.72, hr * 0.48, hr * 0.52, 12), bc, 0.38, Vector3(0, -hr * 0.55, hr * 0.42))
		_part(_head_pivot, ProcMesh.sphere(hr * 0.48, hr * 0.42, hr * 0.42, 10), bc, 0.38, Vector3(0, -hr * 0.90, hr * 0.48))
	elif beard_kind == "stubble":
		_part(_head_pivot, ProcMesh.sphere(hr * 0.84, hr * 0.52, hr * 0.70, 12), ToyMaterial.shade(skin_col, 0.78), 0.25, Vector3(0, -hr * 0.42, hr * 0.22))
	if look.has("mustache"):
		var mc: String = str(look["mustache"])
		for s in [-1.0, 1.0]:
			_part(_head_pivot, ProcMesh.sphere(hr * 0.26, hr * 0.11, hr * 0.13, 8), mc, 0.45, Vector3(s * hr * 0.20, -hr * 0.28, hr * 0.96), Vector3(0, 0, -s * 0.28))

	# Hair
	_build_hair(look, hr)

	# Hat
	_build_hat(look, hr)

	# Lift item anchor above head
	_lift_item_node = Node3D.new()
	_lift_item_node.position = Vector3(0.0, head_y + hr * 1.85, 0.0)
	_lift_item_node.visible = false
	add_child(_lift_item_node)

	# Floating golden interact indicator for NPCs
	if char_id != "marina":
		_indicator_node = Node3D.new()
		_indicator_node.position = Vector3(0.0, head_y + hr * 2.1, 0.0)
		_indicator_node.visible = false
		_part(_indicator_node, ProcMesh.mould("star5", 0), "#ffd23f", 0.85, Vector3.ZERO, Vector3(PI * 0.5, 0, 0), Vector3(0.18, 0.18, 0.18), false)
		add_child(_indicator_node)


func _build_hair(look: Dictionary, hr: float) -> void:
	var hc: String = str(look.get("hair", "#6b3a26"))
	var hc2: String = str(look.get("hair2", hc))
	var style: String = str(look.get("hair_style", "short"))
	match style:
		"bald":
			for s in [-1.0, 1.0]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.28, hr * 0.36, hr * 0.42, 10), hc, 0.42, Vector3(s * hr * 0.82, -hr * 0.06, -hr * 0.16))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.72, hr * 0.34, hr * 0.38, 10), hc, 0.42, Vector3(0, -hr * 0.12, -hr * 0.68))
		"braids":
			_part(_head_pivot, ProcMesh.sphere(hr * 1.08, hr * 0.99, hr * 1.02, 14), hc, 0.58, Vector3(0, hr * 0.16, -hr * 0.12))
			# Cute side bangs framing face
			for bx in [-0.52, -0.18, 0.18, 0.52]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.30, hr * 0.24, hr * 0.22, 8), hc2 if absf(bx) < 0.3 else hc, 0.58, Vector3(bx * hr, hr * 0.66, hr * 0.68))
			# Two bouncy braids with red ribbons
			var rib: String = str(look.get("ribbon", "#ff4f5e"))
			for s in [-1.0, 1.0]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.22, hr * 0.15, hr * 0.15, 8), rib, 0.65, Vector3(s * hr * 1.02, -hr * 0.16, -hr * 0.06))
				for k in 4:
					var fk: float = float(k)
					var rr: float = hr * (0.28 - fk * 0.032)
					_part(_head_pivot, ProcMesh.sphere(rr, rr * 0.88, rr, 8), hc2 if k % 2 == 1 else hc, 0.58, Vector3(s * hr * (1.04 + fk * 0.05), -hr * (0.38 + fk * 0.28), -hr * (0.10 + fk * 0.06)))
		"bob":
			_part(_head_pivot, ProcMesh.sphere(hr * 1.08, hr * 0.96, hr * 1.04, 14), hc, 0.58, Vector3(0, hr * 0.16, -hr * 0.12))
			_part(_head_pivot, ProcMesh.sphere(hr * 1.06, hr * 0.58, hr * 0.82, 12), hc, 0.58, Vector3(0, -hr * 0.32, -hr * 0.24))
			for bx in [-0.46, 0.0, 0.46]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.36, hr * 0.22, hr * 0.22, 8), hc2 if bx == 0.0 else hc, 0.58, Vector3(bx * hr, hr * 0.66, hr * 0.66))
			if look.has("ribbon"):
				_part(_head_pivot, ProcMesh.sphere(hr * 0.26, hr * 0.14, hr * 0.16, 8), str(look["ribbon"]), 0.62, Vector3(hr * 0.62, hr * 0.78, hr * 0.24))
		"bun":
			_part(_head_pivot, ProcMesh.sphere(hr * 1.05, hr * 0.92, hr * 1.02, 14), hc, 0.52, Vector3(0, hr * 0.15, -hr * 0.10))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.40, hr * 0.38, hr * 0.38, 10), hc, 0.52, Vector3(0, hr * 0.18, -hr * 1.06))
		_:
			var has_hat: bool = look.has("hat")
			var hy_scl: float = 0.68 if has_hat else 0.88
			var hy_off: float = 0.06 if has_hat else 0.16
			_part(_head_pivot, ProcMesh.sphere(hr * (0.96 if has_hat else 1.04), hr * hy_scl, hr * (0.94 if has_hat else 1.00), 12), hc, 0.52, Vector3(0, hr * hy_off, -hr * 0.12))


func _build_hat(look: Dictionary, hr: float) -> void:
	if not look.has("hat"):
		return
	var kind: String = str(look["hat"])
	var col: String = str(look.get("hat_col", "#4f7fc9"))
	match kind:
		"flatcap":
			_part(_head_pivot, ProcMesh.mould("cap", 1), col, 0.48, Vector3(0, hr * 0.36, -hr * 0.06), Vector3(-0.1, 0, 0), Vector3(hr * 1.08, hr * 0.82, hr * 1.08))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.66, hr * 0.09, hr * 0.45, 10), ToyMaterial.shade(col, 0.82), 0.48, Vector3(0, hr * 0.38, hr * 0.82), Vector3(0.14, 0, 0))
		"chef":
			_part(_head_pivot, ProcMesh.cylinder(hr * 0.88, hr * 0.92, hr * 0.64, 0.04, 16), "#ffffff", 0.38, Vector3(0, hr * 0.38, -hr * 0.06))
			for k in 6:
				var a: float = TAU * float(k) / 6.0
				_part(_head_pivot, ProcMesh.sphere(hr * 0.48, hr * 0.42, hr * 0.48, 10), "#ffffff", 0.38, Vector3(cos(a) * hr * 0.52, hr * 1.12, -hr * 0.06 + sin(a) * hr * 0.52))
			_part(_head_pivot, ProcMesh.torus(hr * 0.92, hr * 0.09, 16, 8), "#ffd9e0", 0.4, Vector3(0, hr * 0.48, -hr * 0.06))
		"bandana":
			_part(_head_pivot, ProcMesh.mould("cap", 1), col, 0.42, Vector3(0, hr * 0.28, -hr * 0.06), Vector3.ZERO, Vector3(hr * 1.08, hr * 0.92, hr * 1.08))
			_part(_head_pivot, ProcMesh.torus(hr * 1.02, hr * 0.10, 16, 8), ToyMaterial.shade(col, 0.84), 0.42, Vector3(0, hr * 0.36, -hr * 0.04))
		"sun":
			_part(_head_pivot, ProcMesh.cylinder(hr * 1.66, hr * 1.72, hr * 0.10, 0.025, 22), col, 0.35, Vector3(0, hr * 0.42, -hr * 0.04), Vector3(-0.08, 0, 0))
			_part(_head_pivot, ProcMesh.mould("cap", 1), col, 0.35, Vector3(0, hr * 0.44, -hr * 0.04), Vector3.ZERO, Vector3(hr * 0.98, hr * 0.92, hr * 0.98))
			_part(_head_pivot, ProcMesh.torus(hr * 0.96, hr * 0.085, 18, 8), "#ef5a4d", 0.5, Vector3(0, hr * 0.52, -hr * 0.04))


func _build_hen() -> void:
	_is_hen = true
	_add_contact_shadow(0.22, 0.22)
	_body_pivot = Node3D.new()
	add_child(_body_pivot)
	_part(_body_pivot, ProcMesh.sphere(0.18, 0.16, 0.22, 12), "#fff9f0", 0.45, Vector3(0, 0.21, 0))
	_part(_body_pivot, ProcMesh.sphere(0.11, 0.11, 0.12, 10), "#fff9f0", 0.45, Vector3(0, 0.36, 0.14))
	_part(_body_pivot, ProcMesh.mould("cone", 0), "#ff9e2c", 0.55, Vector3(0, 0.35, 0.26), Vector3(PI * 0.5, 0, 0), Vector3(0.05, 0.11, 0.05))
	_part(_body_pivot, ProcMesh.sphere(0.035, 0.065, 0.08, 8), "#ee4a3f", 0.55, Vector3(0, 0.47, 0.14))
	for s in [-1.0, 1.0]:
		_part(_body_pivot, ProcMesh.sphere(0.02, 0.022, 0.02, 6), "#2a1712", 0.95, Vector3(s * 0.06, 0.39, 0.22), Vector3.ZERO, Vector3.ONE, false)
		_part(_body_pivot, ProcMesh.cylinder(0.018, 0.014, 0.12, 0.0, 6), "#e8922d", 0.4, Vector3(s * 0.06, 0.0, 0.0))
	_part(_body_pivot, ProcMesh.sphere(0.12, 0.14, 0.08, 8), "#fff2e0", 0.4, Vector3(0, 0.28, -0.22), Vector3(-0.4, 0, 0))


func _build_cat() -> void:
	_is_cat = true
	_add_contact_shadow(0.24, 0.24)
	_body_pivot = Node3D.new()
	add_child(_body_pivot)
	_part(_body_pivot, ProcMesh.sphere(0.16, 0.15, 0.24, 12), "#fffaf2", 0.48, Vector3(0, 0.20, 0))
	_part(_body_pivot, ProcMesh.sphere(0.15, 0.14, 0.14, 12), "#fffaf2", 0.48, Vector3(0, 0.35, 0.16))
	for s in [-1.0, 1.0]:
		_part(_body_pivot, ProcMesh.mould("cone", 0), "#fffaf2", 0.48, Vector3(s * 0.09, 0.45, 0.16), Vector3(0, 0, -s * 0.22), Vector3(0.055, 0.11, 0.055))
		_part(_body_pivot, ProcMesh.sphere(0.02, 0.024, 0.015, 6), "#2a1712", 0.95, Vector3(s * 0.055, 0.37, 0.29), Vector3.ZERO, Vector3.ONE, false)
	_part(_body_pivot, ProcMesh.torus(0.13, 0.026, 14, 6), "#4f8ff0", 0.65, Vector3(0, 0.28, 0.12))
	_part(_body_pivot, ProcMesh.sphere(0.032, 0.032, 0.032, 8), "#ffd23f", 0.9, Vector3(0, 0.25, 0.24))


func set_indicator_visible(vis: bool) -> void:
	if _indicator_node != null:
		_indicator_node.visible = vis


func show_lift_item(color_hex: String) -> void:
	if _lift_item_node == null:
		return
	for ch in _lift_item_node.get_children():
		ch.queue_free()
	_part(_lift_item_node, ProcMesh.sphere(0.19, 0.19, 0.19, 12), color_hex, 0.78, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
	_part(_lift_item_node, ProcMesh.mould("star5", 0), "#fff3a0", 0.95, Vector3(0.18, 0.20, 0.0), Vector3(PI * 0.5, 0, 0), Vector3(0.10, 0.10, 0.10), false)
	_lift_item_node.visible = true
	mode = "lift"


func hide_lift_item() -> void:
	if _lift_item_node != null:
		_lift_item_node.visible = false
	if mode == "lift":
		mode = "idle"


func face_toward(world_pos: Vector3) -> void:
	var d: Vector3 = world_pos - global_position
	if d.x * d.x + d.z * d.z > 0.001:
		target_yaw = atan2(d.x, d.z)


func _process(delta: float) -> void:
	_time += delta
	if _indicator_node != null and _indicator_node.visible:
		_indicator_node.rotation.y = _time * 1.8
		_indicator_node.position.y = float(_sz.get("head", 0.84)) + float(_sz.get("hr", 0.27)) * 2.15 + sin(_time * 4.0) * 0.08
	if _lift_item_node != null and _lift_item_node.visible:
		_lift_item_node.rotation.y = _time * 2.6

	if _is_hen or _is_cat:
		var hop: float = absf(sin(_time * 5.0 + seed_v)) * (0.04 if is_moving else 0.015)
		_body_pivot.position.y = hop
		_body_pivot.rotation.x = sin(_time * 6.5 + seed_v) * (0.16 if not is_moving and _is_hen else 0.05)
		rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 8.0))
		return

	rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 10.0))

	# Periodic eye blink
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = 2.6 + fmod(absf(sin(_time + seed_v) * 10.0), 2.4)
	var blink: bool = _blink_timer < 0.11
	if _eye_l != null and _eye_r != null:
		var sy: float = 0.18 if blink else 1.0
		_eye_l.scale.y = sy
		_eye_r.scale.y = sy

	var hip_y: float = float(_sz["hip"])
	var b: float = sin(_time * 2.4 + seed_v)

	if is_moving:
		_phase += delta * 10.5
		var swing: float = sin(_phase)
		_leg_l.rotation.x = swing * 0.62
		_leg_r.rotation.x = -swing * 0.62
		_arm_l.rotation.x = -swing * 0.55
		_arm_r.rotation.x = swing * 0.55
		_arm_l.rotation.z = 0.18
		_arm_r.rotation.z = -0.18
		_body_pivot.position.y = hip_y + absf(sin(_phase)) * 0.048
		_body_pivot.rotation.x = 0.10
		_body_pivot.rotation.z = swing * 0.055
		_body_pivot.scale = Vector3(1.0, 1.0 + absf(sin(_phase)) * 0.04, 1.0)
		_head_pivot.rotation.x = -0.05
		_head_pivot.rotation.z = -swing * 0.04
	else:
		_leg_l.rotation.x = lerpf(_leg_l.rotation.x, 1.2 if mode == "sit" else 0.0, minf(1.0, delta * 10.0))
		_leg_r.rotation.x = lerpf(_leg_r.rotation.x, 1.2 if mode == "sit" else 0.0, minf(1.0, delta * 10.0))
		_body_pivot.position.y = hip_y - (0.08 if mode == "sit" else 0.0) + b * 0.008
		_body_pivot.rotation.x = 0.0
		_body_pivot.rotation.z = 0.0
		_body_pivot.scale = Vector3(1.0 - b * 0.012, 1.0 + b * 0.015, 1.0 - b * 0.012)
		_head_pivot.rotation.x = sin(_time * 1.4 + seed_v) * 0.04
		_head_pivot.rotation.z = sin(_time * 0.9 + seed_v) * 0.04
		match mode:
			"lift":
				_arm_l.rotation.x = -2.65
				_arm_r.rotation.x = -2.65
				_arm_l.rotation.z = 0.25
				_arm_r.rotation.z = -0.25
				_head_pivot.rotation.x = -0.24
			"work":
				var w_osc: float = sin(_time * 6.5 + seed_v)
				_arm_l.rotation.x = -0.85 + w_osc * 0.35
				_arm_r.rotation.x = -0.95 - w_osc * 0.30
				_arm_l.rotation.z = 0.22
				_arm_r.rotation.z = -0.22
				_body_pivot.rotation.x = 0.08
			"wave":
				_arm_r.rotation.x = -2.5 + sin(_time * 8.0) * 0.22
				_arm_r.rotation.z = -0.45
				_arm_l.rotation.x = 0.0
				_arm_l.rotation.z = 0.16
			"kite":
				_arm_r.rotation.x = -1.65 + sin(_time * 3.0) * 0.18
				_arm_r.rotation.z = -0.25
				_arm_l.rotation.x = -0.75
				_arm_l.rotation.z = 0.2
				_head_pivot.rotation.x = -0.22
			"sit":
				_arm_l.rotation.x = -0.55
				_arm_r.rotation.x = -0.55
				_arm_l.rotation.z = 0.18
				_arm_r.rotation.z = -0.18
			_:
				_arm_l.rotation.x = lerpf(_arm_l.rotation.x, 0.0, minf(1.0, delta * 10.0))
				_arm_r.rotation.x = lerpf(_arm_r.rotation.x, 0.0, minf(1.0, delta * 10.0))
				_arm_l.rotation.z = 0.16 + b * 0.025
				_arm_r.rotation.z = -0.16 - b * 0.025
