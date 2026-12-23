shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float gloss : hint_range(0.0, 1.0) = 0.45;
uniform float emission_strength : hint_range(0.0, 3.0) = 0.0;
uniform int pattern_id = 0; // 0: smooth, 1: velvety foliage, 2: wood, 3: stone, 4: awning stripes, 5: curved roof tiles
uniform float sway_amount : hint_range(0.0, 0.5) = 0.0;
uniform vec2 wind_dir = vec2(0.9, -0.4);
uniform float wind_strength = 0.14;
uniform float ao_base_y = 0.0;
uniform float ao_range = 0.45;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D cell_tex : filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_local_pos;
varying vec3 v_world_normal;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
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
		// Soft painterly toy-cushion foliage (velvety dapple + warm sunlit top lift, no harsh cracks)
		vec2 uv1 = v_local_pos.xz * 0.42 + vec2(v_local_pos.y * 0.32, v_world_pos.x * 0.06);
		float n_soft = texture(detail_tex, uv1).r;
		float n_fine = texture(detail_tex, uv1 * 2.1 + vec2(0.19, 0.41)).g;
		vec3 cel = texture(cell_tex, uv1 * 1.4).rgb;
		float m = mix(n_soft, n_fine, 0.42);
		float top_sun = smoothstep(-0.25, 0.78, v_world_normal.y);
		alb *= mix(vec3(0.84, 0.91, 0.80), vec3(1.13, 1.11, 0.96), mix(m, top_sun, 0.45));
		pat_ao = mix(0.82, 1.04, m);
		g *= mix(0.62, 1.0, top_sun);
		vec2 sl = (cel.gb - vec2(0.5)) * 0.09;
		NORMAL = normalize(NORMAL + vec3(sl.x, sl.y, 0.0));
	} else if (pattern_id == 2) {
		// Warm painted wood grain from detail_tex.b
		vec2 wuv = vec2(v_local_pos.x * 0.45 + v_local_pos.z * 0.45, v_local_pos.y * 1.8);
		float k = texture(detail_tex, wuv).b;
		alb *= 0.88 + 0.24 * k;
	} else if (pattern_id == 3) {
		// Sculpted stone / cobble mottling + gentle crevices
		vec2 suv = v_world_pos.xz * 0.32 + vec2(v_world_pos.y * 0.42, v_world_pos.y * 0.21);
		float st = texture(detail_tex, suv).r;
		vec3 cel = texture(cell_tex, suv * 1.25).rgb;
		alb *= (0.87 + 0.24 * st) * mix(0.88, 1.04, smoothstep(0.05, 0.24, cel.r));
		pat_ao = mix(0.86, 1.04, st);
		vec2 sl = (cel.gb - vec2(0.5)) * 0.22;
		NORMAL = normalize(NORMAL + vec3(sl.x, sl.y, 0.0));
	} else if (pattern_id == 4) {
		// Cozy striped awning / beach umbrella
		float s = fract((v_local_pos.x + 10.0) * 2.2);
		float mask = smoothstep(0.47, 0.51, s) * (1.0 - smoothstep(0.96, 1.0, s));
		alb = mix(alb, vec3(0.98, 0.95, 0.89), mask);
	} else if (pattern_id == 5) {
		// Tactile scalloped terracotta/slate roof tiles with curved ridge shading
		float row = v_local_pos.y * 6.8;
		float col = v_local_pos.x * 5.2 + 0.5 * mod(floor(row), 2.0);
		float shade = 0.90 + 0.18 * hash21(vec2(floor(row), floor(col)));
		float rf = fract(row);
		float cf = abs(fract(col) - 0.5) * 2.0;
		float groove = (1.0 - 0.22 * smoothstep(0.76, 0.98, rf)) * (1.0 - 0.10 * smoothstep(0.72, 0.98, cf));
		float crown_hi = 1.0 + 0.07 * (1.0 - cf * cf) * smoothstep(0.15, 0.65, rf);
		alb *= shade * groove * crown_hi;
	}

	// Ground contact AO + warm-sky / cool-earth hemisphere shading
	float ground_ao = mix(0.76, 1.0, smoothstep(ao_base_y - 0.05, ao_base_y + ao_range, v_world_pos.y));
	float hemi = smoothstep(-0.85, 0.75, v_world_normal.y);
	vec3 hemi_tint = mix(vec3(0.84, 0.83, 0.90), vec3(1.04, 1.02, 0.98), hemi);
	float ao = ground_ao * pat_ao;

	ALBEDO = alb * ao * hemi_tint;
	ROUGHNESS = mix(0.82, 0.16, g);
	SPECULAR = mix(0.28, 0.74, g);
	METALLIC = 0.0;
	if (emission_strength > 0.001) {
		EMISSION = albedo_color.rgb * emission_strength;
	}
}

void light() {
	vec3 lc = LIGHT_COLOR / 3.14159265;
	float nl = dot(NORMAL, LIGHT);
	float wrapped = smoothstep(-0.24, 0.86, nl);
	float att = clamp(ATTENUATION, 0.0, 1.0);
	float lit_amt = wrapped * mix(1.0, att, smoothstep(-0.14, 0.14, nl));
	// Rich saturated shadow terminator (never muddy grey!)
	vec3 shadow_tint = mix(0.64 + 0.36 * ALBEDO, vec3(1.0), lit_amt);
	DIFFUSE_LIGHT += shadow_tint * lc * lit_amt * 0.84;
	// Soft warm subsurface wrap on clay/vinyl terminator
	float back = smoothstep(-0.65, 0.14, nl) * (1.0 - lit_amt);
	DIFFUSE_LIGHT += ALBEDO * lc * back * 0.10;
	// Crisp toy-vinyl specular highlight + soft Fresnel sky rim
	vec3 h_vec = normalize(LIGHT + VIEW);
	float nh = max(dot(NORMAL, h_vec), 1e-4);
	float sp_amt = clamp((0.82 - ROUGHNESS) / 0.66, 0.0, 1.0);
	float pw = mix(10.0, 96.0, sp_amt);
	float sp = pow(nh, pw) * (0.12 + 0.34 * sp_amt) * att * smoothstep(-0.02, 0.24, nl);
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - nv, 3.0) * (0.05 + 0.14 * sp_amt) * (0.35 + 0.65 * lit_amt);
	SPECULAR_LIGHT += lc * (sp + rim);
}
