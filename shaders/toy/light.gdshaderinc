// The light of the toy diorama, shared by everything that stands in it.
// One warm sun with soft shadows, a sky that bounces, a clear coat of varnish, a few lamps, a breath of haze.
// All of it is worked out in the game's own axes: x to the right and down the screen, y to the left and down, z up
// (Godot's X, Z and Y). Colours are linear; film() turns them into what the eye sees.
//
// A phone paints a million dots sixty times a second, so each one is left with very few sums:
// - what changes slowly over a surface is worked out at its corners and carried to the dots (bathe.gdshaderinc);
// - places travel in full precision, colours and directions in half of it (mediump);
// - the still shadows are melted beforehand, in such a way that one look is as good as sixteen;
// - THE GLOBAL VALUES (r3_*) ARE READ ONLY AT THE CORNERS: the engine keeps them in a picture, and each one that a
//   fragment() mentions is one more look for every dot. What a dot needs comes from its material (k_*, the same in the
//   world and in the photo studios; Easel hands them out) or from its corners.
//
// Every picture a shader declares is handed to the graphics card again for every drawing, looked at or not. So each one
// says which it needs, before including this file: STILL (the shadows of what stands still), MOVES (of what moves, and of
// the clouds), SOFT (these last as they fall on flat ground), GRAIN (wood, a net of light), CELLS (heights and slopes).
// LAMPS is put there by Easel.shader, only for the places that have some: what a shader might do costs, even undone.

global uniform vec4 r3_env;              // how far away the haze begins, -, the time, -
global uniform vec4 r3_wind;             // where it blows (2), the breeze, the gusts
global uniform vec4 r3_soft;             // from the ground to the picture of the soft shadows: where it begins (2), how big it is (2)
global uniform mat4 r3_m1;               // from the world to the picture of the shadows of what moves
global uniform mat4 r3_m10;              // to the same, from the picture of the still ones

// the light of the place (ArtStage.mix_light), already mixed, with the exposure in it
uniform mediump vec3 k_sun = vec3(-0.2652, 0.5454, 0.7951);       // towards the sun, one long
uniform mediump vec4 k_all = vec4(0.3034, 0.2993, 0.328, 0.82);   // what comes from everywhere; the exposure
uniform mediump vec4 k_up = vec4(0.041, 0.0779, 0.1148, 0.0);     // how it changes from below to above
uniform mediump vec4 k_side = vec4(0.1879, 0.1899, 0.1958, 0.0);  // from the side
uniform mediump vec4 k_day = vec4(0.7052, 0.6396, 0.5248, 0.0);   // the sun
uniform mediump vec4 k_ceil = vec4(0.5151, 0.5483, 0.6165, 0.11); // the ceiling the varnish mirrors, and how much of it an edge catches
uniform mediump vec4 k_haze = vec4(0.6, 0.7, 0.8, 0.0);           // the haze, and what it is at its most
uniform highp float k_far = 0.02;                                   // how fast it grows
uniform highp mat4 k_in = mat4(1.0);     // from the world to the picture of the still shadows, and to how high (in a studio: to its only one, and to how deep)
uniform highp mat4 k_out = mat4(1.0);    // and back
uniform highp float k_melt = 100.0;      // how tall the place is, in steps so small that nobody sees a shadow in one of them
#ifdef LAMPS
uniform int k_lamps = 0;                 // how many lamps there are; where they are and how far they reach; their colours
uniform int k_hands = 0;                 // how many of them, the first ones, go about with somebody
uniform highp vec4 k_lamp[8];
uniform mediump vec4 k_glow[8];
uniform highp vec4 k_near[8];            // the same places four at a time: across, down, up, and the square of how far they reach
#endif
#ifdef STUDIO
uniform mediump float k_shade = 0.0;     // how dark the shadows are
uniform highp sampler2D k_shadow : filter_nearest, repeat_disable, hint_default_white;
#endif
#ifdef STILL
global uniform highp sampler2D r3_shadow0 : filter_linear, repeat_disable;
#endif
#ifdef MOVES
global uniform highp sampler2D r3_shadow1 : filter_nearest, repeat_disable;
#endif
#if defined(SOFT) || defined(MOVES)
global uniform mediump sampler2D r3_shadow2 : filter_linear, repeat_disable;
#endif
#ifdef GRAIN
global uniform mediump sampler2D r3_det : filter_linear_mipmap, repeat_enable;
#endif
#ifdef CELLS
global uniform mediump sampler2D r3_cel : filter_linear_mipmap, repeat_enable;
#endif

const mediump vec3 TO_EYE = vec3(0.55198, 0.55198, 0.625);         // from the ground, whatever the zoom
const mediump vec3 CEILING = vec3(-0.2774, 0.3566, 0.8916);        // where the bright ceiling is

// ---------- shadows ----------
// how deep or how high travels in ordinary pictures: two bytes for each measure (what lies between two dots is still right: it is a sum)
const highp vec2 BYTES = vec2(1.0, 0.00392156863);
highp vec3 pack_depth(highp float z) {
	highp float v = clamp(z, 0.0, 0.99998) * 255.0, a = floor(v);
	return vec3(a / 255.0, v - a, 0.0);
}

#ifdef STILL
// The picture of the still shadows keeps, for each ray of the sun, how high the first thing it meets is, how much of the sun
// gets past its edge, and down to what height (melt_still.gdshader): one look is as good as sixteen.
// q: where in it (2), how high (at_still)
mediump float still_at(highp vec3 q) {
	highp vec3 t = textureLod(r3_shadow0, q.xy, 0.0).rgb;
	highp float h = q.z * k_melt + 0.5;
	mediump vec2 up = clamp(vec2(h, h + 0.5) - t.xz * k_melt, 0.0, 1.0);
	return max(up.x, up.y * t.y);
}
#endif

#ifdef MOVES
// what moves: four looks, a soft edge one dot wide
mediump float move_edge(highp vec3 q) {
	highp vec2 e = abs(q.xy - 0.5);
	if (max(e.x, e.y) > 0.49 || q.z > 1.0) return 1.0;
	highp vec2 n = vec2(textureSize(r3_shadow1, 0)), d = 1.0 / n, p = q.xy * n - 0.5, b = floor(p);
	mediump vec2 f = p - b, k;
	p = (b + 0.5) * d;
	k.x = step(q.z, dot(textureLod(r3_shadow1, p, 0.0).rg, BYTES)) * (1.0 - f.x) + step(q.z, dot(textureLod(r3_shadow1, vec2(p.x + d.x, p.y), 0.0).rg, BYTES)) * f.x;
	p.y += d.y;
	k.y = step(q.z, dot(textureLod(r3_shadow1, p, 0.0).rg, BYTES)) * (1.0 - f.x) + step(q.z, dot(textureLod(r3_shadow1, vec2(p.x + d.x, p.y), 0.0).rg, BYTES)) * f.x;
	return mix(k.x, k.y, f.y);
}
#endif

#ifdef STUDIO
// the photographer's sun: sixteen looks, a soft edge three dots wide
mediump float studio_sun(highp vec3 q) {
	highp vec2 e = abs(q.xy - 0.5);
	if (k_shade < 0.01 || max(e.x, e.y) > 0.49 || q.z > 1.0) return 1.0;
	highp float n = float(textureSize(k_shadow, 0).x), d = 1.0 / n;
	highp vec2 x = q.xy * n - 1.5, k = floor(x), p = (k + 0.5) * d;
	mediump vec2 f = x - k;
	mediump float s = 0.0;
	for (int j = 0; j < 4; j++) {
		highp float y = p.y + float(j) * d;
		mediump vec4 t = step(vec4(q.z), vec4(dot(textureLod(k_shadow, vec2(p.x, y), 0.0).rg, BYTES), dot(textureLod(k_shadow, vec2(p.x + d, y), 0.0).rg, BYTES),
			dot(textureLod(k_shadow, vec2(p.x + 2.0 * d, y), 0.0).rg, BYTES), dot(textureLod(k_shadow, vec2(p.x + 3.0 * d, y), 0.0).rg, BYTES)));
		s += (t.x * (1.0 - f.x) + t.y + t.z + t.w * f.x) * (j == 0 ? 1.0 - f.y : (j == 3 ? f.y : 1.0));
	}
	return 1.0 - k_shade * (1.0 - s * 0.1111111);
}
#endif

highp vec3 at_still(highp vec3 w) { return (k_in * vec4(w, 1.0)).xyz; }
// what throws a still shadow is said to be a little lower than it is, so that nothing shades itself
highp vec3 throws_still(highp vec3 w) { return pack_depth(at_still(w).z - 1.1667 / k_melt); }
#ifdef SOFT
// What else is on the sun's way to flat ground: one look at a picture made anew every time (ArtStage), that keeps how much of it
// is taken by what moves (red), and how much by the clouds (green)
mediump float veiled(mediump float s, highp vec2 u) {
	mediump vec2 v = textureLod(r3_shadow2, u, 0.0).rg;
	return min(s, 1.0 - v.x) * (1.0 - v.y);
}
#endif

// ---------- soft plastic ----------
// how a surface shines, from its gloss: what it mirrors, how tight its highlight is, how strong, how much of its edge shows
mediump vec4 gloss(mediump float g) {
	mediump float q = 8.0 + 182.0 * g * g, k = 0.25 + 0.75 * g;
	return vec4(0.05 * g * k, q * 1.442695, (q + 6.0) * 0.01736 * g * k, k);
}

#ifdef LAMPS
// lamps add up like light on film: many of them together glow, they never burn
// (few dots have a lamp near, and all it takes to know is to measure four of them at once)
bool lamp_near(highp vec3 W) {
	highp vec4 q = k_near[0] - W.x, d = q * q;
	q = k_near[1] - W.y; d += q * q;
	q = k_near[2] - W.z; d += q * q;
	bool on = any(lessThan(d, k_near[3]));
	if (k_lamps > 4) {
		q = k_near[4] - W.x; d = q * q;
		q = k_near[5] - W.y; d += q * q;
		q = k_near[6] - W.z; d += q * q;
		on = on || any(lessThan(d, k_near[7]));
	}
	return on;
}
// some of them together, on what does not shine; and what they come to once they are on film
mediump vec3 lamp_sum(int from, int to, mediump vec3 N, highp vec3 W) {
	mediump vec3 s = vec3(0.0);
	for (int i = from; i < to; i++) {
		highp vec4 l = k_lamp[i];
		highp vec3 L = l.xyz - W;
		highp float d2 = dot(L, L);
		if (d2 >= l.w * l.w) continue;
		mediump float d = sqrt(d2), t = d / l.w, k = 1.0 - t * t * (3.0 - 2.0 * t);
		s += k_glow[i].rgb * (k * k * clamp(dot(N, vec3(L)) / max(d, 0.001) * 0.75 + 0.25, 0.0, 1.0));
	}
	return s;
}
mediump vec3 lamp_film(mediump vec3 s) { return s * (1.32 * k_all.w / (1.0 + 0.62 * max(s.r, max(s.g, s.b)))); }
mediump vec3 lamplight(mediump vec3 a, mediump vec3 N, mediump vec3 V, mediump vec4 G, highp vec3 W) {
	if (!lamp_near(W)) return vec3(0.0);
	mediump vec3 lD = vec3(0.0), lS = vec3(0.0);
	for (int i = 0; i < k_lamps; i++) {
		highp vec4 l = k_lamp[i];
		highp vec3 L = l.xyz - W;
		highp float d2 = dot(L, L);
		if (d2 >= l.w * l.w) continue;
		mediump float d = sqrt(d2), t = clamp(d / l.w, 0.0, 1.0), k = 1.0 - t * t * (3.0 - 2.0 * t);
		k *= k;
		mediump vec3 q = vec3(L) / max(d, 0.001);
		lD += k_glow[i].rgb * (k * clamp(dot(N, q) * 0.75 + 0.25, 0.0, 1.0));
		if (G.x > 0.0012) {
			mediump float lh = max(dot(N, normalize(q + V)), 0.0), x2 = lh * lh, x4 = x2 * x2, x8 = x4 * x4, x16 = x8 * x8;
			lS += k_glow[i].rgb * (k * (x16 * x16 * x8));
		}
	}
	return (a * lD * 1.32 / (1.0 + 0.62 * max(lD.r, max(lD.g, lD.b))) + (G.w - 0.25) * 0.4 * lS / (1.0 + 0.5 * max(lS.r, lS.g))) * k_all.w;
}
#endif

// wrapped light, warmth inside the shade, a clear coat that mirrors a bright ceiling.
// a: its colour, V: towards the eye and how much of the ceiling is behind it, H: halfway to the sun, G: gloss(), sh: how much sun gets here
mediump vec3 lit(mediump vec3 a, mediump vec3 N, mediump vec4 V, mediump vec3 H, mediump vec4 G, mediump float em, mediump float ao, mediump float sh) {
	mediump float nl = dot(N, k_sun), nw = dot(N, V.xyz), fl = max(dot(N, vec3(0.8442, 0.3089, 0.4324)), 0.0);
	mediump vec4 w = clamp(vec4(nl * 0.884956 + 0.159292, nl * 4.166667 + 0.5, nl * 1.25 + 0.875, (2.0 * nw * dot(N, CEILING) - V.w) * 1.333333 - 0.266667), 0.0, 1.0);
	w *= w * (3.0 - 2.0 * w);
	mediump float d = w.x + w.x * w.y * (sh - 1.0), e = 1.0 - d, m = 0.2925 * e;
	mediump float f1 = 1.0 - max(nw, 0.0), f2 = f1 * f1, f3 = f2 * f1;
	mediump vec3 h = N - H;
	mediump float x = 0.5 * dot(h, h);
	mediump vec3 c = a * (((k_all.rgb + k_up.rgb * N.z + k_side.rgb * (fl * fl)) * ao + k_day.rgb * d) * (1.0 - m + m * a) + k_day.rgb * a * (w.z * e * ao * 0.16));
	c += k_day.rgb * (exp2(-G.y * x * (1.0 + 0.5 * x)) * G.z * sh);
	c += k_ceil.rgb * (((0.035 + 0.965 * f3 * f2) * (0.35 + 0.9 * w.w) * G.w + G.x * w.w + k_ceil.w * f3 * (N.z * 0.4 + 0.6)) * ao);
	// the toy as it stands on a shelf under a wide lamp: it mirrors the sky above, the table below and, softly, the edges of that lamp; and light
	// that goes in at a thin rim comes out warm (what stands still, and nearly all that lives, has this in its paint chart, for nothing: nativo/src/tintas.cpp)
	mediump vec3 r = 2.0 * nw * N - V.xyz;
	mediump float wet = (G.w - 0.25) * 2.1333;          // (what is not varnished mirrors nothing)
	mediump vec2 l = vec2(dot(r, vec3(0.8442, -0.5361, 0.0)), dot(r, vec3(-0.3, -0.44, 0.846)));
	mediump vec4 q = clamp(vec4((r.z + 0.35) * 0.909091, (0.62 - abs(l.x - 0.18)) * 2.380952, (l.y - 0.28) * 2.941176, (1.02 - l.y) * 4.545455), 0.0, 1.0);
	q *= q * (3.0 - 2.0 * q);
	c += (mix(k_all.rgb - k_up.rgb, k_all.rgb + k_up.rgb * 1.25, q.x) * ((0.024 + 0.36 * f3 * f2) * wet) + k_day.rgb * (q.y * q.z * q.w * (0.075 + 0.2 * f2) * wet * (0.35 + 0.65 * sh)) + a * k_day.rgb * (0.1 * f2 * e * max(nl + 0.55, 0.0))) * ao;
	return em > 0.0 ? mix(c, a * ((1.15 + em * 0.8) * k_all.w), min(em, 1.0)) : c;
}

// film: from light to what the eye sees
mediump vec3 rich(mediump vec3 c) { return max(c * 1.08 - dot(c, vec3(0.02, 0.048, 0.012)), 0.0); }
mediump vec3 grade(mediump vec3 c) {
	c = rich(c);
	return clamp((c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
}
// The Compatibility renderer takes a picture's colours to linear and back with a quick formula that swallows the
// darkest tones. This is grade, the eye's curve and what those tones are about to lose, all in one quotient (within a
// fifth of a step of 255). RAW: an engine built for the game (nativo/motor) that leaves the colours as they are.
mediump vec3 film(mediump vec3 c) {
	c = rich(c);
#ifdef RAW
	return sqrt(c * (c + 0.01376) / (c * (0.967 * c + 0.23557) + 0.04177));
#else
	return sqrt(c * (c + 0.0076) / (c * (1.02539 * c + 0.23685) + 0.04865)) + 0.0271;
#endif
}
// and back, from what the eye sees to the light it was
mediump vec3 unfilm(highp vec3 y) {
#ifdef RAW
	highp vec3 z = y * y, a = 1.0 - 0.967 * z, b = 0.01376 - 0.23557 * z, c = 0.04177 * z;
#else
	highp vec3 z = (y - 0.0271) * (y - 0.0271), a = 1.0 - 1.02539 * z, b = 0.0076 - 0.23685 * z, c = 0.04865 * z;
#endif
	mediump vec3 q = (sqrt(b * b + 4.0 * a * c) - b) / (2.0 * a);
	return (q + dot(q, vec3(0.02, 0.048, 0.012))) * 0.925926;
}
// the same in two steps, for what lets see through it
mediump vec3 film_eye(mediump vec3 c) {
	c = grade(c);
	mediump vec3 s = sqrt(c);
	return s * (1.2053 - 0.3524 * s + 0.1471 * c);
}
#ifdef RAW
mediump vec3 to_screen(mediump vec3 c) { return c; }
highp vec3 to_bytes(highp vec3 y) { return y; }
#else
mediump vec3 to_screen(mediump vec3 c) {
	mediump vec3 t = max(1.0 - 3.5533 * c, 0.0);
	return c + 0.02516 * t * t;
}
// the same way back, exact: for numbers that travel as colours
highp vec3 to_bytes(highp vec3 y) {
	highp vec3 L = pow((y + 0.055) / 1.055, vec3(2.4)), t = max(1.0 - 3.5533 * y, 0.0), x = y + 0.02516 * t * t;
	for (int i = 0; i < 3; i++) x -= (x * (x * (x * 0.305306011 + 0.682171111) + 0.012522878) - L) / (x * (x * 0.915918033 + 1.364342222) + 0.012522878);
	return x;
}
#endif

// ---------- only at the corners ----------
// a steady breeze with gusts rolling across the place
highp vec2 breeze(highp vec2 q) {
	highp vec4 b = r3_wind;
	highp float t = r3_env.z, a = dot(q, b.xy) * 0.42 - t * 1.3, s = max(0.0, sin(a)), s2 = s * s;
	highp float g = s2 * s2 * s2 * (0.55 + 0.45 * sin(t * 0.21));
	return b.xy * (b.z * (0.28 + 0.12 * sin(t * 0.7 + q.x * 0.3)) + g * b.w) * (1.0 + 0.25 * sin(t * 4.0 + q.x * 3.0 + q.y * 2.0));
}
// where the ray of sun that touches this point would meet the ground, in the picture of the soft shadows
highp vec2 at_soft(highp vec3 w) {
	highp vec4 b = r3_soft;
	w.xy -= k_sun.xy * (w.z / k_sun.z);
	return (vec2(w.x - w.y, w.x + w.y) - b.xy) * b.zw;
}
