// What changes slowly over a surface, worked out at its corners and carried to the dots.
varying highp vec4 v_a;         // where it lies in the picture of the still shadows (a step out along the way it faces); in the clouds, across
varying highp vec4 v_b;         // in the picture of the soft ones (2); in the clouds, down; how far into the haze
#ifndef LIT                     // (what was lit beforehand only asks how much sun gets here)
varying mediump vec4 v_v;       // towards the eye; how much of the bright ceiling is behind it
varying mediump vec4 v_h;       // halfway between the eye and the sun; how high above the ground
varying mediump vec4 v_n;       // which way it faces; what comes from below is a little darker

// W: where it is, N: which way it faces (one long)
#ifdef STUDIO
#define BATHE(W, N) { \
	highp vec3 e_ = CAMERA_POSITION_WORLD.xzy - (W), u_ = e_ * inversesqrt(dot(e_, e_)); \
	v_a = vec4(at_still((W) + (N) * 0.02) - vec3(0.0, 0.0, 0.0022), 0.0); \
	v_v = vec4(u_, dot(u_, CEILING)); \
	v_h = vec4(normalize(k_sun + u_), (W).z); \
	v_n = vec4(N, 0.86 + 0.14 * smoothstep(-1.0, 0.1, (N).z)); }
#elif defined(ALIVE)
// (whoever moves is small beside a cloud: v_a.w is how much sun the clouds let through; v_b, where it lies in the picture of what moves, and the haze)
#define BATHE(W, N) { \
	highp vec3 e_ = CAMERA_POSITION_WORLD.xzy - (W), u_ = e_ * inversesqrt(dot(e_, e_)), o_ = (W) + (N) * 0.035; \
	highp vec4 t_ = r3_env; \
	v_a = vec4(at_still(o_) - vec3(0.0, 0.0, 0.0012), clouds(1.0, (W).xy * 0.021 + t_.z * vec2(0.006, 0.0025))); \
	v_b = vec4((r3_m1 * vec4(o_, 1.0)).xyz - vec3(0.0, 0.0, 0.0015), (dot(e_, TO_EYE) - t_.x) * k_far); \
	v_v = vec4(u_, dot(u_, CEILING)); \
	v_h = vec4(normalize(k_sun + u_), (W).z); \
	v_n = vec4(N, 0.86 + 0.14 * smoothstep(-1.0, 0.1, (N).z)); }
#else
#define BATHE(W, N) { \
	highp vec3 e_ = CAMERA_POSITION_WORLD.xzy - (W), u_ = e_ * inversesqrt(dot(e_, e_)); \
	highp vec4 t_ = r3_env; \
	v_a = vec4(at_still((W) + (N) * 0.035) - vec3(0.0, 0.0, 0.0012), (W).x * 0.021 + t_.z * 0.006); \
	v_b = vec4(at_soft(W), (W).y * 0.021 + t_.z * 0.0025, (dot(e_, TO_EYE) - t_.x) * k_far); \
	v_v = vec4(u_, dot(u_, CEILING)); \
	v_h = vec4(normalize(k_sun + u_), (W).z); \
	v_n = vec4(N, 0.86 + 0.14 * smoothstep(-1.0, 0.1, (N).z)); }
#endif

#ifdef LAMPS
// where it is, back from where it lies in the shadows
highp vec3 v_where() {
#ifdef STUDIO
	return (k_out * vec4(v_a.xy, v_a.z + 0.0022, 1.0)).xyz;
#else
	return (k_out * vec4(v_a.xy, v_a.z + 0.0012, 1.0)).xyz;
#endif
}
#endif

// shade gathers near the ground
mediump float v_low() {
	mediump float t = clamp(v_h.w * 2.272727 + 0.045455, 0.0, 1.0);
	return v_n.w * (0.66 + 0.34 * (t * t * (3.0 - 2.0 * t)));
}
#endif

// how much sun gets here
mediump float v_sunlight() {
#ifdef STUDIO
	return studio_sun(v_a.xyz);
#else
#ifdef STILL
	mediump float s = still_at(v_a.xyz);
#else
	mediump float s = 1.0;
#endif
#ifdef ALIVE
#ifdef MOVES
	if (s > 0.0) s = min(s, move_edge(v_b.xyz));
#endif
	return s * v_a.w;
#else
#ifdef MOVES
	// if nothing that moves stands between the sun and the ground this ray would touch, nothing stands before this point either
	if (s > 0.0) {
		mediump vec2 e = abs(v_b.xy - 0.5);
		if (max(e.x, e.y) > 0.495 || textureLod(r3_shadow2, v_b.xy, 0.0).r > 0.01) s = min(s, move_edge((r3_m10 * vec4(v_a.xyz, 1.0)).xyz));
	}
#endif
#ifdef GRAIN
	s = clouds(s, vec2(v_a.w, v_b.z));
#endif
	return s;
#endif
#endif
}

#ifndef LIT
mediump float v_sunny(mediump vec3 N) { return dot(N, k_sun) < -0.12 ? 0.0 : v_sunlight(); }

// the whole of it: a: its colour, G: gloss(), em: a light of its own, ao: what the shapes around it take, sh: how much sun gets here
mediump vec3 v_lit(mediump vec3 a, mediump vec3 N, mediump vec4 G, mediump float em, mediump float ao, mediump float sh) {
	mediump vec3 c = lit(a, N, v_v, v_h.xyz, G, em, ao, sh);
#ifdef LAMPS
	c += lamplight(a, N, v_v.xyz, G, v_where()) * (1.0 - min(em, 1.0));
#endif
#ifndef STUDIO
	c = mix(c, k_haze.rgb, clamp(v_b.w, 0.0, k_haze.w));
#endif
	return c;
}
#endif
