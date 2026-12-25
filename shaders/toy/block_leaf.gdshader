shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Leaves, wood and rock that stand still: their paint is on the chart too; what they have besides makes it a little darker here and
// lighter there, and turns each dot its own way. Nearly all leaves are balls, and the creases of a ball are known beforehand
// (tools/folhas.gd).
//   VERTEX, NORMAL: where they are; COLOR: what the lamps add (square root of half of it), how much of the shade that gathers near the ground
//   CUSTOM0: where its paint is on the chart (2) and how many dots across, in sixteens, + 16 x pattern; how much the wind takes it (square root) / 2
//   CUSTOM1: where on its own mould, whether that is a ball; CUSTOM2: how it is turned, one over its size; where its second paint is on the
//   chart (2, the last one + 128 x how many dots across): that of a leaf in its creases, that of what is between two stripes
#define GRAIN
#define CELLS
#include "res://shaders/toy/painted.gdshaderinc"
#include "res://shaders/toy/pattern.gdshaderinc"
uniform mediump samplerCube green : filter_linear_mipmap;       // the creases of a ball of leaves
uniform mediump samplerCube fall : filter_linear_mipmap;        // of leaves in autumn
varying mediump vec3 v_n;            // which way it faces
varying highp vec3 v_w;              // where it is
varying highp vec3 v_l;              // where on its own mould
varying flat highp vec4 v_c;         // on the chart, in the shade: the middle of its paint (2), how far it goes across and down
varying flat highp vec4 v_o;         // the same of its second paint
varying flat highp vec4 v_r;         // how it is turned (2); how much further across a paint is in the sun, for each dot of its middle; pattern, + 8 if it is a ball

void vertex() {
	highp vec3 w = VERTEX.xzy;
	mediump vec3 n = NORMAL.xzy;
#ifndef LOOSE
	if (CUSTOM0.w > 0.002) w.xy += breeze(w.xy) * (CUSTOM0.w * CUSTOM0.w * 4.0);
#endif
	PAINTED(w, n, COLOR)
	highp vec3 q = floor(CUSTOM0.xyz * 255.0 + 0.5);
	highp float p = floor(q.z / 16.0), s = (q.z - p * 16.0) * 16.0;
	highp vec2 one = 1.0 / vec2(textureSize(paints, 0));
	v_c = vec4((q.xy * 16.0 + s * 0.5) * one, one * (0.5 * (s - 1.0)));
	highp float so = floor((CUSTOM2.w + 0.5) / 128.0), yo = CUSTOM2.w - so * 128.0;
	so *= 16.0;
	v_o = vec4((vec2(CUSTOM2.z, yo) * 16.0 + so * 0.5) * one, one * (0.5 * (so - 1.0)));
	v_r = vec4(CUSTOM2.xy, one.x, p + CUSTOM1.w * 8.0);
	v_l = CUSTOM1.xyz;
	v_n = n;
	w += (CAMERA_POSITION_WORLD.xzy - w) * 0.00012;        // what has a skin lies a hair above a plain thing in the same place
	v_w = w;
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

// what the eye sees of so many times the light: y + y * (1 - 0.92 y) * this
mediump float seen(mediump float t) { return t * (0.9183 - 0.6884 * t); }

void fragment() {
	int k = int(v_r.w + 0.5), p = k & 7;
	mediump vec3 N = normalize(v_n), T = vec3(0.0);
	mediump float low = v_low, other = 0.0;          // (how much of the second paint there is)
	if (p == 1 || p == 6) {
		mediump vec4 h;
		if (k > 7) {
			h = p == 6 ? texture(fall, v_l) : texture(green, v_l);
			h.xyz = h.xyz * 3.2 - 1.6;
		} else {
			mediump vec3 w = abs(N);
			w *= w; w *= w; w /= w.x + w.y + w.z;
			h = leaf(v_l * (p == 6 ? 0.47 : 0.24), w);
		}
		mediump vec3 G = vec3(h.x * v_r.x - h.y * v_r.y, h.x * v_r.y + h.y * v_r.x, h.z * length(v_r.xy)) * 0.4424, M = N - G + N * dot(G, N);
		M *= inversesqrt(dot(M, M));
		// a crease never turns away from the eye more than the leaf itself, so its walls stay green instead of mirroring the sun
		mediump float n0 = min(dot(N, TO_EYE), 0.5), n1 = dot(M, TO_EYE);
		N = n1 < n0 ? M + TO_EYE * (n0 - n1) : M;
		// darker in the creases, where less of the sky gets in
		if (p == 6) {
			T = (h.w * vec3(-0.0136, -0.0592, -0.141) + vec3(0.1426, 0.3366, 0.5873)) * h.w + vec3(-0.0679, -0.2163, -0.3852);
			low += 0.2459 - 0.2459 * h.w;
			other = 0.76 - 0.76 * h.w;
		} else {
			T = vec3((0.4242 - 0.086 * h.w) * h.w - 0.2688);
			low += 0.4471 - 0.4471 * h.w;
			other = 1.0 - h.w;
		}
	} else if (p == 2) {
		T = vec3(seen(0.2 * texture(r3_det, vec2(v_l.x * 0.35 + v_l.y * 0.35, v_l.z * 3.0)).b - 0.1));
	} else if (p == 3) {
		mediump float r = rock(v_w);
		T = vec3(seen(0.28 * r - 0.14));
		N = bump_n(v_w, N, dFdx(r), dFdy(r), 0.09);
	} else if (p == 4) {
		mediump float q = abs(fract(atan(v_l.y, v_l.x) * 0.63662) - 0.5) * 2.0 - 0.5, w = (fwidth(v_l.x) + fwidth(v_l.y)) * 0.9 / max(length(v_l.xy), 0.04);
		other = smoothstep(-w, w, q);
	} else {
		T = vec3(seen(0.12 * step(0.5, fract(v_l.z * 4.0)) - 0.06));
	}
	// the half of a ball that the camera sees, laid flat
	mediump vec3 f = vec3((N.x - N.y) * 0.70710678, dot(N, vec3(-0.44194174, -0.44194174, 0.78062475)), dot(N, TO_EYE));
	highp vec2 u = f.xy / max(1.0 + f.z, length(f.xy));
	mediump float s = dot(N, k_sun) < -0.12 ? 0.0 : v_sunlight();
	mediump vec4 c = on_chart(v_c.xy + u * v_c.zw, v_c.z * 2.0 + v_r.z, s);
	if (other > 0.03) c = mix(c, on_chart(v_o.xy + u * v_o.zw, v_o.z * 2.0 + v_r.z, s), other);
	mediump vec3 y = c.rgb - c.rgb * (c.a * low);
	ALBEDO = and_the_rest(y + y * (1.0 - 0.92 * y) * T);
}
