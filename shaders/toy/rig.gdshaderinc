// People and animals. One mesh, twenty-odd bones; every pose is a loop of a few moments kept in a picture, and the
// graphics card itself glides from one to the next, so a character that keeps on doing the same costs the processor nothing.
//   UV: which bone; 16 x slot + version for what comes and goes (1 eyes, 2 brows, 3 mouth, 5 the lantern)
//   CUSTOM0: light of its own / 2, pattern / 15, how see-through
#include "res://shaders/toy/light.gdshaderinc"
#ifdef SKIN
#include "res://shaders/toy/pattern.gdshaderinc"
#endif

uniform highp sampler2D tracks : filter_nearest, repeat_disable;
uniform int bones = 1;
uniform highp vec4 clip_a = vec4(0.0, 1.0, 1.0, 0.0);   // where the pose begins, its moments, moments a second, when it began
uniform highp vec4 clip_b = vec4(0.0, 1.0, 1.0, 0.0);   // the pose before
uniform highp vec2 melt = vec2(-9.0, 0.18);             // when one gave way to the other, how long that takes
uniform vec4 face = vec4(0.0);                          // eyes, brows, mouth, lantern
uniform vec4 lids = vec4(0.0);                          // closed eyes, 1 when the eyes blink, 1 when talking, how far ahead of the others
uniform vec3 speech = vec3(0.0);                        // three sizes of open mouth
uniform vec4 wash : source_color = vec4(0.0);
uniform highp float clock = -1.0;                       // a time of its own (portraits), or the world's

varying highp vec3 v_w;
varying highp vec3 v_n;
#ifdef SKIN
varying highp vec3 v_l;
#endif
varying vec4 v_c;
varying flat vec4 v_m;
varying flat float v_shadow;

highp vec4 moment(int i) { return texelFetch(tracks, ivec2(i & 255, i >> 8), 0); }

void pose(highp vec4 c, highp float t, int bone, out highp vec4 r0, out highp vec4 r1, out highp vec4 r2) {
	int n = int(c.y + 0.5), o = int(c.x + 0.5) + bone * 3;
	highp float f = mod((t - c.w) * c.z, c.y);
	int i = min(int(f), n - 1), j = i + 1 >= n ? 0 : i + 1;
	highp float k = f - float(i);
	int a = o + i * bones * 3, b = o + j * bones * 3;
	r0 = mix(moment(a), moment(b), k);
	r1 = mix(moment(a + 1), moment(b + 1), k);
	r2 = mix(moment(a + 2), moment(b + 2), k);
}

bool seen(int code, highp float t) {
	if (code == 0) return true;
	int slot = code >> 4, v = code & 15, want;
	if (slot == 1) want = int((lids.y > 0.5 && mod(t * 0.9 + lids.w * 0.37, 3.6) < 0.1 ? lids.x : face.x) + 0.5);
	else if (slot == 2) want = int(face.y + 0.5);
	else if (slot == 3) {
		float k = lids.z > 0.5 ? max(0.0, sin((t + lids.w) * 24.0)) : 0.0;
		want = int((k < 0.12 ? face.z : (k < 0.45 ? speech.x : (k < 0.8 ? speech.y : speech.z))) + 0.5);
	} else return face.w > 0.5;
	return v == want;
}

void stand(highp vec3 P, vec3 A, highp vec2 uv, highp float now, out highp vec3 p, out highp vec3 n) {
	highp float t = clock < 0.0 ? now : clock;
	p = vec3(0.0); n = vec3(0.0, 0.0, 1.0);
	if (!seen(int(uv.y + 0.5), t)) return;
	highp vec4 r0, r1, r2, s0, s1, s2;
	int bone = int(uv.x + 0.5);
	pose(clip_a, t, bone, r0, r1, r2);
	highp float k = (t - melt.x) / melt.y;
	if (k < 1.0 && k >= 0.0) {
		pose(clip_b, t, bone, s0, s1, s2);
		k = k * k * (3.0 - 2.0 * k);
		r0 = mix(s0, r0, k); r1 = mix(s1, r1, k); r2 = mix(s2, r2, k);
	}
	highp vec4 q = vec4(P.xzy, 1.0);
	vec3 m = A.xzy;
	p = vec3(dot(r0, q), dot(r1, q), dot(r2, q));
	n = vec3(dot(cross(r1.xyz, r2.xyz), m), dot(cross(r2.xyz, r0.xyz), m), dot(cross(r0.xyz, r1.xyz), m));
}

void vertex() {
	highp vec3 p, n;
	stand(VERTEX, NORMAL, UV, r3_env.z, p, n);
	v_w = (MODEL_MATRIX * vec4(p.xzy, 1.0)).xzy;
	v_n = normalize((mat3(MODEL_MATRIX) * n.xzy).xzy + vec3(0.0, 0.0, 1e-7));
#ifdef SKIN
	v_l = CUSTOM2.xyz;
#endif
	v_c = vec4(COLOR.rgb * COLOR.rgb, CUSTOM0.x * 2.0);
	v_m = vec4(COLOR.a, CUSTOM0.z, floor(CUSTOM0.y * 15.0 + 0.5), 0.0);
	v_shadow = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : 0.0;
#ifdef GHOST
	v_w += normalize(CAMERA_POSITION_WORLD.xzy - v_w) * 0.75;
	if (v_shadow > 0.5) v_w = vec3(0.0);
#endif
	VERTEX = (VIEW_MATRIX * vec4(v_w.xzy, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
