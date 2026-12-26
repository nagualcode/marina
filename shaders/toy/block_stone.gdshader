shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Roofs of slate and of zinc, walls and quays built with blocks: one colour, a little darker here and lighter there, as painted
// once on a picture (tools/paredes.gd). How the wall looks in the shade and in the sun is worked out at its corners, haze, film and all.
//   VERTEX, NORMAL: where they are; COLOR: colour (square root of its light), shine
//   CUSTOM0: what the lamps add to white (square root of half of it), 2 x (0 slates, 1 zinc, 2 blocks) + whether its courses run away from us
#define STILL
#define MOVES
#define LIT
#include "res://shaders/toy/light.gdshaderinc"
#include "res://shaders/toy/bathe.gdshaderinc"
global uniform mediump sampler2D r3_wall : filter_linear_mipmap, repeat_enable;

varying highp vec4 v_w;              // where it is; how much it faces the sun
varying mediump vec4 v_shade;        // how it looks in the shade; how much of the pattern shows
varying mediump vec3 v_sun;          // and in the sun
varying flat highp vec4 v_k;         // from where it is to where on the picture: across, by the first two; down, by the last two
varying flat mediump vec4 v_which;   // which of the patterns
varying mediump vec3 v_h;            // how far it faces from halfway between the eye and the sun
varying flat mediump vec2 v_g;       // how tight its highlight is, and how strong (nothing: it is so wide that the corners know it)

void vertex() {
	highp vec3 w = VERTEX.xzy;
	mediump vec3 n = NORMAL.xzy, a = COLOR.rgb * COLOR.rgb, l = CUSTOM0.rgb * CUSTOM0.rgb * 2.0;
	highp vec3 e = CAMERA_POSITION_WORLD.xzy - w, u = e * inversesqrt(dot(e, e));
	v_a = vec4(at_still(w + n * 0.035), 0.0);
	v_b = vec4(at_soft(w), 0.0, 0.0);
	// as lit() does it
	mediump float low = clamp(w.z * 2.272727 + 0.045455, 0.0, 1.0), ao = (0.86 + 0.14 * smoothstep(-1.0, 0.1, n.z)) * (0.66 + 0.34 * (low * low * (3.0 - 2.0 * low)));
	mediump vec4 V = vec4(u, dot(u, CEILING)), G = gloss(COLOR.a);
	mediump vec3 H = normalize(k_sun + u);
	highp float haze = clamp((dot(e, TO_EYE) - r3_env.x) * k_far, 0.0, k_haze.w);
	v_shade.rgb = film(mix(lit(a, n, V, H, G, 0.0, ao, 0.0) + a * l, k_haze.rgb, haze));
	int k = int(CUSTOM0.a * 255.0 + 0.5);
	v_h = n - H;
	v_g = k < 4 ? vec2(G.y, G.z * (1.0 - haze)) : vec2(0.0);
	v_sun = film(mix(lit(a, n, V, H, k < 4 ? vec4(G.xy, 0.0, G.w) : G, 0.0, ao, 1.0) + a * l, k_haze.rgb, haze));
	bool top = k > 3 && n.z > 0.8, away = (k & 1) == 1;
	highp vec2 by = k < 2 ? vec2(0.2875, 0.5) : (k < 4 ? vec2(0.24375, 0.5) : vec2(0.3289474, 0.3125));
	v_k = top ? vec4(by.x, 0.0, by.y, 0.0) : vec4(away ? vec2(0.0, by.x) : vec2(by.x, 0.0), 0.0, by.y);
	v_which = k < 2 ? vec4(0.0, 1.0, 0.0, 0.0) : (k < 4 ? vec4(0.0, 0.0, 1.0, 0.0) : (top ? vec4(0.0, 0.0, 0.0, 1.0) : vec4(1.0, 0.0, 0.0, 0.0)));
	v_shade.a = (k < 2 ? 1.0 - smoothstep(0.6, 0.92, n.z) : (k < 4 || top ? 1.0 : 1.0 - smoothstep(0.7, 0.95, n.z))) * (1.0 - haze);
	w += e * 0.00012;        // what has a skin lies a hair above a plain thing in the same place
	v_w = vec4(w, dot(n, k_sun));
	VERTEX = (VIEW_MATRIX * vec4(w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	mediump float s = v_w.w < -0.12 ? 0.0 : v_sunlight();
	mediump vec3 y = v_shade.rgb + (v_sun - v_shade.rgb) * (s * (1.33 - 0.33 * s));       // (the eye sees half of the sun as more than half)
	y += y * (1.0 - 0.92 * y) * ((dot(texture(r3_wall, vec2(dot(v_w.xy, v_k.xy), dot(v_w.yz, v_k.zw)), -0.6), v_which) * 1.125 - 0.875) * v_shade.a);
	if (v_g.y * s > 0.0) {
		mediump float x = 0.5 * dot(v_h, v_h), z = exp2(-v_g.x * x * (1.0 + 0.5 * x)) * v_g.y * s;
		if (z > 0.004) y = film(unfilm(y) + k_day.rgb * z);
	}
	ALBEDO = y;
}
