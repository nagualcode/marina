shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// The houses of Paris and of Bahia. A side of a box gets the same light all over it, and around a tower it changes slowly: it is
// worked out at the corners, for white in the shade and for white in the sun. A dot has to know what is painted there, how much
// sun gets to it, and how each of the two makes the other look.
//   VERTEX, NORMAL: where they are; COLOR: colour (square root of its light), shine
//   CUSTOM0: how many windows have the light on (square root) / 2, pattern / 15
//   CUSTOM1: where on its own box, how it is turned; CUSTOM2: its measures, one over its size; CUSTOM3: what the lamps add to white
#define STILL
#define MOVES
#define GRAIN
#define WALLS
#define LIT
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
#include "res://shaders/toy/pattern.gdshaderinc"

varying mediump vec4 v_shade;        // the light of white in the shade; what it mirrors: by how much of an edge shows (gloss().w),
varying mediump vec4 v_sun;          // the same in the sun; by gloss().x,
varying mediump vec4 v_h;            // how far it faces from halfway between the eye and the sun; and always
varying highp vec4 v_w;              // where it is; how much it faces up
varying highp vec4 v_l;              // where on its own box; how much it faces the sun
varying flat mediump vec4 v_c;       // colour, how many windows have the light on
varying flat highp vec4 v_s;         // its measures, pattern
varying flat mediump vec4 v_f;       // side_of (3), shine

void vertex() {
	highp vec3 w = VERTEX.xzy;
	mediump vec3 n = NORMAL.xzy, a = COLOR.rgb * COLOR.rgb;
	highp vec3 e = CAMERA_POSITION_WORLD.xzy - w, u = e * inversesqrt(dot(e, e));
	v_a = vec4(at_still(w + n * 0.035), min((dot(e, TO_EYE) - r3_env.x) * k_far, k_haze.w));
	// as lit() does it
	mediump float low = clamp(w.z * 2.272727 + 0.045455, 0.0, 1.0), ao = (0.86 + 0.14 * smoothstep(-1.0, 0.1, n.z)) * (0.66 + 0.34 * (low * low * (3.0 - 2.0 * low)));
	mediump float nl = dot(n, k_sun), nw = dot(n, u), fl = max(dot(n, vec3(0.8442, 0.3089, 0.4324)), 0.0);
	mediump vec4 q = clamp(vec4(nl * 0.884956 + 0.159292, nl * 4.166667 + 0.5, nl * 1.25 + 0.875, (2.0 * nw * dot(n, CEILING) - dot(u, CEILING)) * 1.333333 - 0.266667), 0.0, 1.0);
	q *= q * (3.0 - 2.0 * q);
	mediump vec2 d = vec2(q.x - q.x * q.y, q.x);
	v_b = vec4(at_soft(w), 0.2925 - 0.2925 * d);
	mediump vec3 all = (k_all.rgb + k_up.rgb * n.z + k_side.rgb * (fl * fl)) * ao;
	mediump float f1 = 1.0 - max(nw, 0.0), f2 = f1 * f1, f3 = f2 * f1;
	v_shade = vec4(all + k_day.rgb * d.x + k_day.rgb * a * (q.z * (1.0 - d.x) * ao * 0.16), (0.035 + 0.965 * f3 * f2) * (0.35 + 0.9 * q.w) * ao);
	v_sun = vec4(all + k_day.rgb * d.y + k_day.rgb * a * (q.z * (1.0 - d.y) * ao * 0.16), q.w * ao);
	v_h = vec4(n - normalize(k_sun + u), k_ceil.w * f3 * (n.z * 0.4 + 0.6) * ao);
	mediump vec3 l = CUSTOM3.rgb * CUSTOM3.rgb * 2.0;
	v_shade.rgb += l;
	v_sun.rgb += l;
	w += e * 0.00012;        // what has a skin lies a hair above a plain thing in the same place
	v_w = vec4(w, n.z);
	v_l = vec4(CUSTOM1.xyz, nl);
	v_c = vec4(a, CUSTOM0.x * CUSTOM0.x * 4.0);
	v_s = vec4(CUSTOM2.xyz, floor(CUSTOM0.y * 15.0 + 0.5));
	v_f = vec4(side_of(n, vec2(cos(CUSTOM1.w), sin(CUSTOM1.w))), COLOR.a);
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	mediump float g = v_f.w, em = v_c.a, sh = v_l.w < -0.12 ? 0.0 : v_sunlight();
	mediump vec3 a = wall(v_c.rgb, int(v_s.w + 0.5), v_f.xyz, v_w.w, v_w.xyz, v_l.xyz, vec4(v_s.xyz, 0.0), g, em);
	mediump vec4 G = gloss(g);
	mediump float x = 0.5 * dot(v_h.xyz, v_h.xyz), m = mix(v_b.z, v_b.w, sh);         // (in the shade a colour gets warmer)
	mediump vec3 c = a * mix(v_shade.rgb, v_sun.rgb, sh) * (1.0 - m + m * a) + k_ceil.rgb * (v_shade.w * G.w + v_sun.w * G.x + v_h.w) + k_day.rgb * (exp2(-G.y * x * (1.0 + 0.5 * x)) * G.z * sh);
	if (em > 0.0) c = mix(c, a * ((1.15 + em * 0.8) * k_all.w), min(em, 1.0));
	if (v_a.w > 0.0) c = mix(c, k_haze.rgb, v_a.w);
	ALBEDO = film(c);
}
