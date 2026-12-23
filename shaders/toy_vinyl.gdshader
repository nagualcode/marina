shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float gloss : hint_range(0.0, 1.0) = 0.45;
uniform float emission_strength : hint_range(0.0, 3.0) = 0.0;
uniform int pattern_id = 0; // 0: smooth, 1: foliage, 2: wood, 3: stone, 4: awning stripes, 5: plaster/roof tile
uniform float sway_amount : hint_range(0.0, 0.5) = 0.0;
uniform vec2 wind_dir = vec2(0.9, -0.4);
uniform float wind_strength = 0.14;
uniform float ao_base_y = 0.0;
uniform float ao_range = 0.45;

varying vec3 v_world_pos;
varying vec3 v_local_pos;
varying vec3 v_world_normal;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i);
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);
	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z);
}

void vertex() {
	v_local_pos = VERTEX;
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	if (sway_amount > 0.0001) {
		float phase = dot(wp.xz, wind_dir) * 0.65 - TIME * 1.65;
		float sg = max(0.0, sin(phase));
		float gust = (sg * sg * sg) * (0.65 + 0.35 * sin(TIME * 0.43 + wp.x * 0.5));
		float sway = (0.35 * sin(TIME * 1.2 + wp.x * 0.9 + wp.z * 0.7) + gust * 0.85) * wind_strength * sway_amount;
		float h_fac = clamp(VERTEX.y + 0.35, 0.0, 1.5);
		vec2 wdir = normalize(wind_dir + vec2(0.001, 0.0));
		vec3 world_off = vec3(wdir.x * sway * h_fac, 0.0, wdir.y * sway * h_fac);
		wp.xyz += world_off;
		// Fast local offset without 4x4 matrix inversion (scale-safe via column lengths)
		mat3 m3 = mat3(MODEL_MATRIX);
		vec3 inv_s2 = vec3(
			1.0 / max(dot(m3[0], m3[0]), 1e-6),
			1.0 / max(dot(m3[1], m3[1]), 1e-6),
			1.0 / max(dot(m3[2], m3[2]), 1e-6)
		);
		VERTEX += (transpose(m3) * world_off) * inv_s2;
	}
	v_world_pos = wp.xyz;
	v_world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 alb = albedo_color.rgb;
	float g = gloss;
	float pat_ao = 1.0;

	if (pattern_id == 1) {
		// Soft sculpted foliage mottling
		float n = vnoise(v_local_pos * 4.5 + v_world_pos * 0.4);
		float n2 = vnoise(v_local_pos * 10.0);
		float m = mix(n, n2, 0.35);
		alb *= mix(vec3(0.84, 0.90, 0.78), vec3(1.10, 1.08, 0.96), m);
		pat_ao = mix(0.76, 1.04, m);
		g *= mix(0.55, 1.0, m);
	} else if (pattern_id == 2) {
		// Warm painted wood grain
		float ring = sin((v_local_pos.x * 7.0 + v_local_pos.z * 7.0) + vnoise(v_local_pos * 5.0) * 3.0) * 0.5 + 0.5;
		float streak = vnoise(vec3(v_local_pos.x * 3.0, v_local_pos.y * 12.0, v_local_pos.z * 3.0));
		alb *= 0.88 + 0.22 * mix(ring, streak, 0.55);
	} else if (pattern_id == 3) {
		// Cobble / stone mottling
		float st = vnoise(v_world_pos * 3.8);
		float st2 = vnoise(v_world_pos * 9.5);
		alb *= 0.86 + 0.28 * mix(st, st2, 0.35);
		pat_ao = mix(0.86, 1.04, st);
	} else if (pattern_id == 4) {
		// Cozy striped awning / umbrella
		float s = fract((v_local_pos.x + 10.0) * 2.2);
		float mask = smoothstep(0.47, 0.51, s) * (1.0 - smoothstep(0.96, 1.0, s));
		alb = mix(alb, vec3(0.99, 0.96, 0.90), mask);
	} else if (pattern_id == 5) {
		// Subtle terracotta roof tile scallops
		float row = v_local_pos.y * 6.5;
		float col = v_local_pos.x * 5.5 + 0.5 * mod(floor(row), 2.0);
		float shade = 0.88 + 0.20 * hash31(vec3(floor(row), floor(col), 2.0));
		float groove = 1.0 - 0.16 * smoothstep(0.82, 0.98, fract(row));
		alb *= shade * groove;
	}

	float ground_ao = mix(0.74, 1.0, smoothstep(ao_base_y - 0.05, ao_base_y + ao_range, v_world_pos.y));
	float sky_ao = mix(0.85, 1.0, smoothstep(-0.8, 0.35, v_world_normal.y));
	float ao = ground_ao * sky_ao * pat_ao;

	ALBEDO = alb * ao;
	ROUGHNESS = mix(0.84, 0.18, g);
	SPECULAR = mix(0.28, 0.72, g);
	METALLIC = 0.0;
	if (emission_strength > 0.001) {
		EMISSION = albedo_color.rgb * emission_strength;
	}
}

void light() {
	vec3 lc = LIGHT_COLOR / 3.14159265;
	float nl = dot(NORMAL, LIGHT);
	float wrapped = smoothstep(-0.22, 0.88, nl);
	float att = clamp(ATTENUATION, 0.0, 1.0);
	float lit_amt = wrapped * mix(1.0, att, smoothstep(-0.14, 0.14, nl));
	// Richly saturated tint in shadow terminator, clean true albedo in sunlight
	vec3 shadow_tint = mix(0.68 + 0.32 * ALBEDO, vec3(1.0), lit_amt);
	DIFFUSE_LIGHT += shadow_tint * lc * lit_amt * 0.86;
	// Subtle warm subsurface bounce on soft plastic terminator
	float back = smoothstep(-0.65, 0.12, nl) * (1.0 - lit_amt);
	DIFFUSE_LIGHT += ALBEDO * lc * back * 0.10;
	// Crisp vinyl specular highlight + soft sky rim
	vec3 h_vec = normalize(LIGHT + VIEW);
	float nh = max(dot(NORMAL, h_vec), 1e-4);
	float nv = max(dot(NORMAL, VIEW), 0.0);
	float g_eff = clamp((0.84 - ROUGHNESS) / 0.66, 0.0, 1.0);
	float pw = mix(16.0, 160.0, g_eff * g_eff);
	float sp = pow(nh, pw) * (0.06 + 0.44 * g_eff) * att * smoothstep(0.0, 0.25, nl);
	float inv_nv = 1.0 - nv;
	float inv_nv2 = inv_nv * inv_nv;
	float fres = (inv_nv2 * inv_nv2) * (0.03 + 0.10 * g_eff) * att;
	SPECULAR_LIGHT += lc * sp * 0.45 + vec3(0.75, 0.88, 1.0) * fres * 0.09;
}
