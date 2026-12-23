shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform float gloss : hint_range(0.0, 1.0) = 0.12;
varying vec3 v_world_pos;
varying vec3 v_world_normal;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	// Fast, NaN-free sRGB-to-linear approximation for GLES3 mobile
	vec3 c = clamp(COLOR.rgb, vec3(0.0), vec3(1.0));
	vec3 alb = c * (c * (c * 0.305306 + 0.682171) + 0.012523);
	// Subtle procedural meadow/soil blotches & cake-layer cliff grain
	float up = smoothstep(0.45, 0.85, v_world_normal.y);
	float n1 = vnoise2(v_world_pos.xz * 0.85);
	float n2 = vnoise2(v_world_pos.xz * 3.1);
	float grain = mix(n1, n2, 0.35);

	// Top surface gets soft sunny grass/path dappling; cliff sides get earthy cake strata
	float strata = sin(v_world_pos.y * 10.0 + n1 * 1.4) * 0.5 + 0.5;
	vec3 top_mod = mix(vec3(0.90, 0.95, 0.88), vec3(1.08, 1.05, 0.95), grain);
	vec3 side_mod = mix(vec3(0.80, 0.74, 0.70), vec3(1.08, 1.02, 0.94), strata);
	alb *= mix(side_mod, top_mod, up);

	// Subtle height darkening below waterline for clean cliff contact
	float water_ao = mix(0.62, 1.0, smoothstep(-0.95, 0.05, v_world_pos.y));
	ALBEDO = alb * water_ao;
	ROUGHNESS = mix(0.92, 0.68, gloss);
	SPECULAR = 0.14;
	METALLIC = 0.0;
}

void light() {
	vec3 lc = LIGHT_COLOR / 3.14159265;
	float nl = dot(NORMAL, LIGHT);
	float wrapped = smoothstep(-0.22, 0.88, nl);
	float att = clamp(ATTENUATION, 0.0, 1.0);
	float lit_amt = wrapped * mix(1.0, att, smoothstep(-0.14, 0.14, nl));
	vec3 shadow_tint = mix(0.70 + 0.30 * ALBEDO, vec3(1.0), lit_amt);
	DIFFUSE_LIGHT += shadow_tint * lc * lit_amt * 0.84;
}
