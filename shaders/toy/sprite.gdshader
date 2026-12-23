shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled, fog_disabled, blend_premul_alpha, depth_draw_never;
// Soft lights and shades that are not solid: 0 shade on the ground, 1 glow, 2 smoke, 3 ring on the ground, 4 star, 5 disc of light.
//   VERTEX: where it stands; UV2: the corner; COLOR: its colour, how strong; CUSTOM0: kind, wide, high, turn; CUSTOM1: how thick a ring is, 1 when it jumps, moments a second
//   UV: where its film begins and how many moments it has (each moment: place and strength, then wide, high, turn, thickness)
#include "res://shaders/toy/light.gdshaderinc"

uniform highp sampler2D tracks : filter_nearest, repeat_disable;
uniform highp float shift = 0.0;
uniform float pace = 1.0;
uniform float strength = 1.0;
varying vec2 v_q;
varying flat vec4 v_c;
varying flat vec2 v_k;

highp vec4 moment(int i) { return texelFetch(tracks, ivec2(i & 255, i >> 8), 0); }

void vertex() {
	highp vec3 o = VERTEX.xzy;
	highp vec4 m = vec4(CUSTOM0.yzw, CUSTOM1.x);
	float a = COLOR.a;
	if (UV.y > 0.5) {
		int n = int(UV.y + 0.5), s = int(UV.x + 0.5);
		highp float f = mod((r3_env.z * pace + shift) * CUSTOM1.z, UV.y);
		int i = min(int(f), n - 1), j = i + 1 >= n ? 0 : i + 1;
		highp float k = CUSTOM1.y > 0.5 ? 0.0 : f - float(i);
		highp vec4 p = mix(moment(s + i * 2), moment(s + j * 2), k);
		m = mix(moment(s + i * 2 + 1), moment(s + j * 2 + 1), k);
		o = p.xyz; a = p.w;
	}
	vec2 q = UV2;
	float c = cos(m.z), z = sin(m.z), sc = length(MODEL_MATRIX[0].xyz);
	highp vec2 r = vec2(q.x * c - q.y * z, q.x * z + q.y * c) * m.xy * sc;
	int kind = int(CUSTOM0.x + 0.5);
	highp vec3 w = (MODEL_MATRIX * vec4(o.xzy, 1.0)).xyz;
	if (kind == 0 || kind == 3 || kind == 5) w += mat3(MODEL_MATRIX) * vec3(r.x, 0.0, r.y) / max(sc, 0.0001);     // flat on whatever it lies on
	else w += INV_VIEW_MATRIX[0].xyz * r.x + INV_VIEW_MATRIX[1].xyz * r.y;
	v_q = q;
	v_c = vec4(COLOR.rgb * COLOR.rgb, a * strength);
	v_k = vec2(float(kind), m.w);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	if (kind == 1 || kind == 4) VERTEX.z += 0.4;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

#include "res://shaders/toy/sprite_fragment.gdshaderinc"
