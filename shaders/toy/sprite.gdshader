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
	if (kind == 0 || kind == 3 || kind == 5) w += vec3(r.x, 0.0, r.y);
	else w += INV_VIEW_MATRIX[0].xyz * r.x + INV_VIEW_MATRIX[1].xyz * r.y;
	v_q = q;
	v_c = vec4(COLOR.rgb * COLOR.rgb, a * strength);
	v_k = vec2(float(kind), m.w);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	if (kind == 1 || kind == 4) VERTEX.z += 0.4;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float d2 = dot(v_q, v_q);
	if (d2 > 1.0 || PROJECTION_MATRIX[3][3] > 0.5) discard;
	float d = sqrt(d2), a = v_c.a;
	int k = int(v_k.x + 0.5);
	vec3 s0 = sqrt(max(v_c.rgb, 0.0)), c = s0 * (1.2053 - 0.3524 * s0 + 0.1471 * v_c.rgb), o;
	float A;
	if (k == 0) { float u = max(1.0 - d2, 0.0); a *= u * sqrt(u); o = c * a; A = a; }
	else if (k == 1 || k == 5) { float u = max(1.0 - d, 0.0), g = u * u * sqrt(sqrt(u)); o = c * (g * a); A = min(max(o.r, max(o.g, o.b)), 1.0) * 0.72; } // a glow keeps its colour over bright ground instead of burning it white
	else if (k == 2) { a *= smoothstep(1.0, 0.35, d); o = c * a; A = a; }
	else if (k == 3) { a *= smoothstep(1.0, 0.93, d) * smoothstep(v_k.y - 0.07, v_k.y, d); o = c * a; A = a; }
	else { vec2 q = abs(v_q); float t = sqrt(q.x) + sqrt(q.y), r = clamp(1.0 - t * t, 0.0, 1.0), u = clamp(1.0 - d * 1.7, 0.0, 1.0), g = u * u * 0.5; a *= clamp(r * 2.2 + g, 0.0, 1.0); o = c * a; A = a * 0.55; }
	ALBEDO = to_screen(o);
	ALPHA = A;
}
