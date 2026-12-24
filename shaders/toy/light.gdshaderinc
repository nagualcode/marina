// The light of the toy diorama, shared by everything that stands in it.
// One warm sun with soft shadows, a sky that bounces, a clear coat of varnish, a few lamps, a breath of haze.
// All of it is worked out in the game's own axes: x to the right and down the screen, y to the left and down, z up
// (Godot's X, Z and Y). Colours are linear; tone() turns them into what the eye sees.
//
// Every picture a shader declares is handed to the graphics card again for every drawing, looked at or not. So each one
// says which it needs, before including this file: STILL (the shadows of what stands still), MOVES (of what moves),
// SOFT (these last as they fall on flat ground), GRAIN (clouds, wood, a net of light), CELLS (heights and slopes).

global uniform vec3 r3_sun;              // towards the sun, one long
global uniform vec3 r3_sunc;
global uniform vec3 r3_sky;
global uniform vec3 r3_gnd;
global uniform vec3 r3_fogc;
global uniform vec4 r3_fog;              // where the haze begins, how fast it grows, its most, the exposure
global uniform vec4 r3_env;              // drifting clouds, how much shadow there is, the time, how many lamps
global uniform vec4 r3_wind;             // where it blows (2), the breeze, the gusts
global uniform vec4 r3_view;             // from the ground towards the eye (3), 1 while the moving shadows are drawn
global uniform mat4 r3_m0;               // from the world to the picture of the still shadows
global uniform mat4 r3_m1;               // and to the one of what moves
global uniform vec4 r3_shz;              // how many dots across the still ones, the size of one
global uniform vec4 r3_shm;              // the same for those that move: across (2), one of them (2)
global uniform vec4 r3_soft;             // from the ground to the picture of the soft ones: where it begins (2), how big it is (2)
#ifdef STILL
global uniform sampler2D r3_shadow0 : filter_nearest, repeat_disable;
#endif
#ifdef MOVES
global uniform sampler2D r3_shadow1 : filter_nearest, repeat_disable;
#endif
#ifdef SOFT
global uniform sampler2D r3_shadow2 : filter_linear, repeat_disable;
#endif
#ifdef GRAIN
global uniform sampler2D r3_det : filter_linear_mipmap, repeat_enable;
#endif
#ifdef CELLS
global uniform sampler2D r3_cel : filter_linear_mipmap, repeat_enable;
#endif
global uniform vec4 r3_l0; global uniform vec4 r3_l1; global uniform vec4 r3_l2; global uniform vec4 r3_l3;
global uniform vec4 r3_l4; global uniform vec4 r3_l5; global uniform vec4 r3_l6; global uniform vec4 r3_l7;
global uniform vec4 r3_c0; global uniform vec4 r3_c1; global uniform vec4 r3_c2; global uniform vec4 r3_c3;
global uniform vec4 r3_c4; global uniform vec4 r3_c5; global uniform vec4 r3_c6; global uniform vec4 r3_c7;

#ifdef STUDIO
// a little photo studio for portraits and things in the bag; the pages of the story and the sets of the challenges
// bring their own light and up to two lamps (place and reach, colour)
uniform vec3 s_sun = vec3(-0.16243, 0.60911, 0.77627);
uniform vec3 s_sunc = vec3(0.86, 0.78, 0.64);
uniform vec3 s_sky = vec3(0.42, 0.46, 0.54);
uniform vec3 s_gnd = vec3(0.32, 0.27, 0.26);
uniform float s_exp = 0.82;
uniform vec4 s_l0 = vec4(0.0);
uniform vec4 s_c0 = vec4(0.0);
uniform vec4 s_l1 = vec4(0.0);
uniform vec4 s_c1 = vec4(0.0);
uniform highp mat4 s_m = mat4(1.0);              // from the table to the picture of its shadows
uniform highp vec4 s_shz = vec4(1.0, 1.0, 0.0, 0.0);     // dots of that picture, the size of one, how dark the shadows are
uniform highp sampler2D s_shadow : filter_nearest, repeat_disable, hint_default_white;
#define L_SUN s_sun
#define L_SUNC s_sunc
#define L_SKY s_sky
#define L_GND s_gnd
#define L_EXP s_exp
#else
#define L_SUN r3_sun
#define L_SUNC r3_sunc
#define L_SKY r3_sky
#define L_GND r3_gnd
#define L_EXP r3_fog.w
#endif

// ---------- shadows ----------
// depth travels in ordinary pictures: two bytes for each measure
vec3 pack_depth(float z) {
	float v = clamp(z, 0.0, 0.99998) * 255.0;
	float a = floor(v);
	return vec3(a / 255.0, fract(v), 0.0);
}
float unpack_depth(vec2 q) { return q.x + q.y / 255.0; }

#ifdef STILL
// the picture of the still shadows keeps two neighbours in every dot, so six looks make a soft edge three dots wide
float shadow_still(highp vec3 q) {
	highp vec2 e = abs(q.xy - 0.5);
	if (max(e.x, e.y) > 0.494 || q.z > 1.0) return 1.0;
	highp vec2 x = q.xy * r3_shz.x - vec2(1.5, 1.0);
	highp vec2 k = floor(x);
	vec2 f = x - k;
	highp vec2 p = (k + 0.5) * r3_shz.y;
	highp float d = r3_shz.y, z = q.z;
	float s = 0.0;
	for (int j = 0; j < 3; j++) {
		highp float y = p.y + float(j) * d;
		highp vec4 a = textureLod(r3_shadow0, vec2(p.x, y), 0.0), b = textureLod(r3_shadow0, vec2(p.x + 2.0 * d, y), 0.0);
		vec4 t = step(vec4(z), vec4(a.x + a.y / 255.0, a.z + a.w / 255.0, b.x + b.y / 255.0, b.z + b.w / 255.0));
		s += (t.x * (1.0 - f.x) + t.y + t.z + t.w * f.x) * (j == 0 ? 1.0 - f.y : (j == 1 ? 1.0 : f.y));
	}
	return s / 6.0;
}
#endif

#ifdef MOVES
// what moves: four looks, a soft edge one dot wide
float shadow_move(highp vec3 q) {
	highp vec2 e = abs(q.xy - 0.5);
	if (max(e.x, e.y) > 0.49 || q.z > 1.0) return 1.0;
	highp vec2 u = q.xy * r3_shm.xy - 0.5;
	highp vec2 b = floor(u);
	vec2 f = u - b;
	highp vec2 d = r3_shm.zw, p = (b + 0.5) * d;
	vec4 k;
	k.x = step(q.z, unpack_depth(textureLod(r3_shadow1, p, 0.0).rg));
	k.y = step(q.z, unpack_depth(textureLod(r3_shadow1, p + vec2(d.x, 0.0), 0.0).rg));
	k.z = step(q.z, unpack_depth(textureLod(r3_shadow1, p + vec2(0.0, d.y), 0.0).rg));
	k.w = step(q.z, unpack_depth(textureLod(r3_shadow1, p + d, 0.0).rg));
	return mix(mix(k.x, k.y, f.x), mix(k.z, k.w, f.x), f.y);
}
#endif

#ifdef STUDIO
// the photographer's sun: sixteen looks, a soft edge three dots wide
float studio_sun(highp vec3 w, vec3 n) {
	if (s_shz.z < 0.01) return 1.0;
	highp vec3 q = (s_m * vec4(w + n * 0.02, 1.0)).xyz;
	highp vec2 e = abs(q.xy - 0.5);
	if (max(e.x, e.y) > 0.49 || q.z > 1.0) return 1.0;
	q.z -= 0.0022;
	highp vec2 x = q.xy * s_shz.x - vec2(1.5);
	highp vec2 k = floor(x);
	vec2 f = x - k;
	highp vec2 p = (k + 0.5) * s_shz.y;
	float s = 0.0;
	for (int j = 0; j < 4; j++) {
		float v = j == 0 ? 1.0 - f.y : (j == 3 ? f.y : 1.0);
		highp float y = p.y + float(j) * s_shz.y;
		s += v * ((1.0 - f.x) * step(q.z, unpack_depth(textureLod(s_shadow, vec2(p.x, y), 0.0).rg))
			+ step(q.z, unpack_depth(textureLod(s_shadow, vec2(p.x + s_shz.y, y), 0.0).rg))
			+ step(q.z, unpack_depth(textureLod(s_shadow, vec2(p.x + 2.0 * s_shz.y, y), 0.0).rg))
			+ f.x * step(q.z, unpack_depth(textureLod(s_shadow, vec2(p.x + 3.0 * s_shz.y, y), 0.0).rg)));
	}
	return 1.0 - s_shz.z * (1.0 - s / 9.0);
}
#endif

highp vec3 at_still(highp vec3 w) { return (r3_m0 * vec4(w, 1.0)).xyz; }
highp vec3 at_move(highp vec3 w) { return (r3_m1 * vec4(w, 1.0)).xyz; }

#ifdef STILL
float sun_still(highp vec3 w, vec3 n) {
	if (r3_env.y < 0.25) return 1.0;
	highp vec3 q = at_still(w + n * 0.035);
	q.z -= 0.0012;
	return shadow_still(q);
}
#endif
#ifdef MOVES
float sun_move(highp vec3 w, vec3 n) {
	if (r3_view.w < 0.5) return 1.0;
	highp vec3 q = at_move(w + n * 0.035);
	q.z -= 0.0015;
	return shadow_move(q);
}
#endif
#ifdef SOFT
// the moving shadows on flat ground: one look (the picture is as slanted as the screen is: across, and away)
float soft_move(highp vec2 w) {
	if (r3_view.w < 0.5) return 1.0;
	highp vec2 u = (vec2(w.x - w.y, w.x + w.y) - r3_soft.xy) * r3_soft.zw;
	vec2 e = abs(u - 0.5);
	return max(e.x, e.y) < 0.495 ? textureLod(r3_shadow2, u, 0.0).r : 1.0;
}
#endif
#ifdef GRAIN
float clouds(highp vec2 w) {
	return 1.0 - r3_env.x * smoothstep(0.5, 0.66, texture(r3_det, w * 0.021 + vec2(r3_env.z * 0.006, r3_env.z * 0.0025)).r);
}
#endif

// a steady breeze with gusts rolling across the place
highp vec2 breeze(highp vec2 q) {
	highp float t = r3_env.z, a = dot(q, r3_wind.xy) * 0.42 - t * 1.3, s = max(0.0, sin(a)), s2 = s * s;
	highp float g = s2 * s2 * s2 * (0.55 + 0.45 * sin(t * 0.21));
	return r3_wind.xy * (r3_wind.z * (0.28 + 0.12 * sin(t * 0.7 + q.x * 0.3)) + g * r3_wind.w) * (1.0 + 0.25 * sin(t * 4.0 + q.x * 3.0 + q.y * 2.0));
}

// ---------- soft plastic ----------
void lamp(vec4 l, vec4 c, highp vec3 W, vec3 N, vec3 V, float g, inout vec3 lD, inout vec3 lS) {
	highp vec3 L = l.xyz - W;
	highp float d2 = dot(L, L);
	if (d2 >= l.w * l.w) return;
	highp float d = sqrt(d2);
	float a = 1.0 - smoothstep(0.0, l.w, d);
	a *= a;
	vec3 q = L / max(d, 0.001);
	lD += c.rgb * a * clamp(dot(N, q) * 0.75 + 0.25, 0.0, 1.0);
	if (g > 0.08) {
		float lh = max(dot(N, normalize(q + V)), 0.0), x2 = lh * lh, x4 = x2 * x2, x8 = x4 * x4, x16 = x8 * x8;
		lS += c.rgb * a * (x16 * x16 * x8);
	}
}

// wrapped light, warmth inside the shade, a clear coat that mirrors a bright ceiling. sh: how much sun gets here
vec3 lit(vec3 alb, highp vec3 N, highp vec3 W, highp vec3 V, float g, float em, float ao, float sh) {
	float nl = dot(N, L_SUN), nv = max(dot(N, V), 0.0);
	float d = smoothstep(-0.18, 0.95, nl) * mix(1.0, sh, smoothstep(-0.12, 0.12, nl));
	vec3 amb = mix(L_GND, L_SKY, N.z * 0.5 + 0.5) * ao;
	vec3 deep = alb * (0.55 + 0.45 * alb);
	float fl = max(dot(N, vec3(0.8442, 0.3089, 0.4324)), 0.0);
	vec3 c = mix(deep, alb, 0.35 + 0.65 * d) * (amb + L_SUNC * d + (L_SKY * 0.3 + L_SUNC * 0.12) * fl * fl * ao);
	c += alb * alb * L_SUNC * 0.16 * smoothstep(-0.7, 0.1, nl) * (1.0 - d) * ao;
	vec3 R = reflect(-V, N);
	float f1 = 1.0 - nv, f2 = f1 * f1, f3 = f2 * f1, f = 0.035 + 0.965 * f3 * f2;
	float up = smoothstep(0.2, 0.95, dot(R, vec3(-0.2774, 0.3566, 0.8916)));
	if (sh > 0.01 && nl > -0.1) {
		highp float nh = max(dot(N, normalize(L_SUN + V)), 0.0);
		if (nh > 0.15) {
			highp float pw = mix(8.0, 190.0, g * g), sp = pow(nh, pw) * (pw + 6.0) * 0.028;
			c += L_SUNC * sp * g * (0.25 + 0.75 * g) * sh * 0.62;
		}
	}
	c += (L_SKY * 1.25 + L_SUNC * 0.12) * (f * (0.35 + 0.9 * up) + 0.05 * up * g) * (0.25 + 0.75 * g) * ao;
	c += L_SKY * f3 * 0.16 * (N.z * 0.4 + 0.6) * ao;
#ifndef STUDIO
	// lamps add up like light on film: many of them together glow, they never burn
	if (r3_env.w > 0.5) {
		vec3 lD = vec3(0.0), lS = vec3(0.0), n = N;
		lamp(r3_l0, r3_c0, W, n, V, g, lD, lS);
		if (r3_env.w > 1.5) { lamp(r3_l1, r3_c1, W, n, V, g, lD, lS);
		if (r3_env.w > 2.5) { lamp(r3_l2, r3_c2, W, n, V, g, lD, lS);
		if (r3_env.w > 3.5) { lamp(r3_l3, r3_c3, W, n, V, g, lD, lS);
		if (r3_env.w > 4.5) { lamp(r3_l4, r3_c4, W, n, V, g, lD, lS);
		if (r3_env.w > 5.5) { lamp(r3_l5, r3_c5, W, n, V, g, lD, lS);
		if (r3_env.w > 6.5) { lamp(r3_l6, r3_c6, W, n, V, g, lD, lS);
		if (r3_env.w > 7.5) { lamp(r3_l7, r3_c7, W, n, V, g, lD, lS); } } } } } } }
		c += alb * lD * 1.32 / (1.0 + 0.62 * max(lD.r, max(lD.g, lD.b))) + g * 0.3 * lS / (1.0 + 0.5 * max(lS.r, lS.g));
	}
#else
	if (s_l0.w > 0.0) {
		vec3 lD = vec3(0.0), lS = vec3(0.0);
		lamp(s_l0, s_c0, W, N, V, g, lD, lS);
		if (s_l1.w > 0.0) lamp(s_l1, s_c1, W, N, V, g, lD, lS);
		c += alb * lD * 1.32 / (1.0 + 0.62 * max(lD.r, max(lD.g, lD.b))) + g * 0.3 * lS / (1.0 + 0.5 * max(lS.r, lS.g));
	}
#endif
	return mix(c, alb * (1.15 + em * 0.8), min(em, 1.0));
}

vec3 haze(vec3 c, highp float zd) { return mix(c, r3_fogc, clamp((zd - r3_fog.x) * r3_fog.y, 0.0, r3_fog.z)); }

// film: from light to what the eye sees
vec3 film(vec3 c) {
	c *= L_EXP;
	float l = dot(c, vec3(0.25, 0.6, 0.15));
	c = max(mix(vec3(l), c, 1.08), 0.0);
	c = (c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14);
	c = clamp(c, 0.0, 1.0);
	vec3 s = sqrt(c);
	return s * (1.2053 - 0.3524 * s + 0.1471 * c);
}
// The Compatibility renderer takes a picture's colours to linear and back with a quick formula that swallows the
// darkest tones; this gives them what they are about to lose (within half a step of 255).
vec3 to_screen(vec3 c) {
	vec3 t = max(1.0 - 3.5533 * c, 0.0);
	return c + 0.02516 * t * t;
}
// the same way back, exact: for numbers that travel as colours
highp vec3 to_bytes(highp vec3 y) {
	highp vec3 L = pow((y + 0.055) / 1.055, vec3(2.4)), x = to_screen(y);
	for (int i = 0; i < 3; i++) x -= (x * (x * (x * 0.305306011 + 0.682171111) + 0.012522878) - L) / (x * (x * 0.915918033 + 1.364342222) + 0.012522878);
	return x;
}
