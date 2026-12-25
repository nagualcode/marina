// The ground as it lies on its sheet (ground_sheet, scripts/art/carpet.gd), just as the eye sees it; what is missing is what
// moves: the shadows of whoever walks, the clouds, and the haze that gathers far from the camera.
#define SOFT
#ifdef HAND
#define CELLS
#endif
#include "res://shaders/toy/light.gdshaderinc"
uniform mediump sampler2D sheet : filter_linear, repeat_enable;     // its colour; how much sun gets there
uniform highp vec2 roll = vec2(0.1);     // how many sheets to a tile, across and towards the camera
uniform mediump vec3 dim[6];             // how much a colour loses in the shade: by how light it is (0, 1, 2), and more when there is more of it (3, 4, 5)
varying highp vec4 v_a;                  // where it lies in the sheet, and in the picture of what moves and of the clouds
varying highp float v_far;               // how far into the haze
#if defined(GLOW) || defined(HAND)
uniform mediump sampler2D f1 : filter_linear, repeat_disable;   // the kinds of ground that lie over the first
#endif
#ifdef GLOW                              // (some of its tiles have a line of light around them, that beats)
uniform mediump vec4 glow_of;            // which of them it is
uniform mediump vec3 glow;               // how the line looks at its brightest
uniform highp float fine = 1.0;          // how wide a dot of the screen is there (v_g.w in ground)
varying highp vec2 v_g;
varying flat highp float v_beat;
#endif
#ifdef HAND                              // (a cave: the lamp that somebody carries is not on the sheet)
global uniform vec4 r3_lod;
uniform mediump vec3 top[3];             // what light flat ground gets in the shade; how much more in the sun; what it mirrors
uniform mediump vec4 rock;               // which of the kinds of ground is rock: each of its stones leans its own way
varying highp vec2 v_at;
varying flat highp float v_lod;
varying mediump vec3 v_still;            // what the lamps that stay where they are add up to
#endif
#if defined(CUT) || defined(GLOW) || defined(HAND)
uniform highp vec4 frame;
varying highp vec2 v_u;
uniform mediump sampler2D f0 : filter_linear, repeat_disable;   // land, wide land, water, path
#endif

void vertex() {
	highp vec3 w = VERTEX.xzy;
	v_a = vec4(vec2(w.x - w.y, w.x + w.y) * 0.70710678 * roll, at_soft(w));
	v_far = min((dot(CAMERA_POSITION_WORLD.xzy - w, TO_EYE) - r3_env.x) * k_far, k_haze.w);
#if defined(CUT) || defined(GLOW) || defined(HAND)
	v_u = (w.xy - frame.xy) * frame.zw;
#endif
#ifdef GLOW
	v_g = w.xy;
	v_beat = mod(r3_env.z * 1.6, TAU);
#endif
#ifdef HAND
	v_at = w.xy;
	v_lod = r3_lod.x;
	v_still = lamp_sum(k_hands, k_lamps, vec3(0.0, 0.0, 1.0), w);
#endif
}

void fragment() {
#ifdef CUT
	mediump vec4 f = textureLod(f0, v_u, 0.0);
	if (f.r < 0.6 || f.b > 0.42) discard;
#endif
	mediump vec4 c = textureLod(sheet, v_a.xy, 0.0);
	mediump vec3 y = c.rgb;
#ifdef GLOW
	highp vec2 id = floor(v_g), e = abs(v_g - id - 0.5);
	mediump float l = max(e.x, e.y), w = 0.0045 * fine + 0.004;
	if (l > 0.47 - w) {
		mediump float k = smoothstep(0.47 - w, 0.47 + w, l) * smoothstep(0.44, 0.56, dot(textureLod(f1, v_u, 0.0), glow_of)) * (1.0 - smoothstep(0.36, 0.41, textureLod(f0, v_u, 0.0).a));
		y += (glow - y) * (k * (0.5 + 0.5 * sin(v_beat - (id.x + id.y) * 0.55)));
	}
#endif
#ifdef HAND
	mediump vec2 lean = (0.5 - textureLod(r3_cel, v_at * 0.27 + 0.13, v_lod - 1.89).yz) * (0.461 * smoothstep(0.44, 0.56, dot(textureLod(f1, v_u, 0.0), rock)));
	mediump vec3 l = lamp_sum(0, k_hands, normalize(vec3(lean, 1.0)), vec3(v_at, 0.0));
	if (l.r + l.g + l.b > 0.004) {
		mediump vec3 L = top[0] + top[1] * c.a;
		y = film((unfilm(y) - top[2]) * ((L + lamp_film(v_still + l)) / (L + lamp_film(v_still))) + top[2]);
	}
#endif
	mediump float d = c.a - veiled(c.a, v_a.zw);
	if (d > 0.002) y -= y * (((dim[2] + dim[5] * d) * y + dim[1] + dim[4] * d) * y + dim[0] + dim[3] * d) * d;
	if (v_far > 0.0) y = film(mix(unfilm(y), k_haze.rgb, v_far));
	ALBEDO = y;
}
