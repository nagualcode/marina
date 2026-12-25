shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Whoever stands in the sun of the place: next to nothing left to work out for each dot (LIT).
#define STILL
#define MOVES
#define LIT
#include "res://shaders/toy/live.gdshaderinc"

mediump vec4 look(highp vec2 u) { return textureLod(paints, vec3(u, v_page), 0.0); }

void fragment() {
	mediump float s = v_f.z < -0.12 ? 0.0 : v_sunlight();
	highp vec2 u = v_c.xy + v_f.xy * v_c.z, in_sun = vec2(u.x + v_c.w, u.y);
	mediump vec4 c;
	if (s > 0.996) c = look(in_sun);
	else {
		c = look(u);
		if (s > 0.004) c += (look(in_sun) - c) * (s * (1.33 - 0.33 * s));       // (the eye sees half of the sun as more than half)
	}
	mediump vec3 y = c.rgb - c.rgb * (c.a * v_f.w);
#ifdef LAMPS
	if (v_lamp.r + v_lamp.g + v_lamp.b > 0.004) y = film(unfilm(y) + v_lamp);
#endif
	if (v_a.w > 0.0) y = film(mix(unfilm(y), k_haze.rgb, v_a.w));
	ALBEDO = y;
}
