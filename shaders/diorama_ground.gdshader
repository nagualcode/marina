shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform float gloss : hint_range(0.0, 1.0) = 0.12;
uniform float cloud_shadow_strength : hint_range(0.0, 0.4) = 0.16;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D cell_tex : filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_normal;
varying vec3 v_vcol;
varying vec2 v_zone; // x = cobble plaza mask, y = beach sand mask
varying float v_cloud_k;

void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	v_world_pos = wp.xyz;
	v_world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	v_vcol = COLOR.rgb;
	v_zone = UV;
	v_cloud_k = cloud_shadow_strength;
}

void fragment() {
	vec3 alb = v_vcol;
	float up = smoothstep(0.45, 0.85, v_world_normal.y);
	vec2 wuv = v_world_pos.xz;

	// Multi-scale smooth noise (no Voronoi grid on grass/sand!)
	vec4 d_soft = texture(detail_tex, wuv * 0.085);
	vec4 d_fine = texture(detail_tex, wuv * 0.46 + vec2(0.31, 0.17));
	float grain = mix(d_soft.r, d_fine.g, 0.42);

	// 1. Velvety grass / meadow / packed-earth top surface (silky, never hexagonal)
	vec3 meadow_mod = mix(vec3(0.91, 0.95, 0.88), vec3(1.08, 1.06, 0.96), grain);
	vec2 bump_slope = vec2(d_fine.g - 0.5, d_soft.g - 0.5) * 0.10;

	// 2. Silky beach sand with gentle wind-blown ripples
	float sand_w = clamp(v_zone.y, 0.0, 1.0);
	if (sand_w > 0.02) {
		float rip = sin(wuv.x * 3.8 + wuv.y * 1.4 + d_soft.r * 2.8) * 0.5 + 0.5;
		vec3 sand_mod = mix(vec3(0.95, 0.94, 0.91), vec3(1.05, 1.03, 0.98), mix(grain, rip, 0.35));
		meadow_mod = mix(meadow_mod, sand_mod, sand_w);
		bump_slope = mix(bump_slope, vec2((rip - 0.5) * 0.09, (d_fine.g - 0.5) * 0.06), sand_w);
	}

	// 3. Sculpted cobblestone plaza ONLY where plaza mask UV.x > 0 (like HTML R3 paved plazas!)
	float cobble_w = clamp(v_zone.x, 0.0, 1.0);
	if (cobble_w > 0.02) {
		vec3 cel = texture(cell_tex, wuv * 0.62).rgb;
		float stone = smoothstep(0.06, 0.24, cel.r);
		vec3 cob_mod = mix(vec3(0.80, 0.76, 0.72), vec3(1.08, 1.05, 1.00), stone) * (0.94 + 0.12 * d_fine.g);
		meadow_mod = mix(meadow_mod, cob_mod, cobble_w);
		bump_slope = mix(bump_slope, (cel.gb - vec2(0.5)) * 0.24, cobble_w);
	}

	// 4. Warm cake-layer earthy cliff sides with soft overhanging rim lip
	float strata_t = v_world_pos.y * 4.6 + (d_soft.r - 0.5) * 0.60;
	float strata = sin(strata_t * 3.14159) * 0.5 + 0.5;
	float cliff_grain = texture(detail_tex, vec2(wuv.x * 0.22 + wuv.y * 0.22, v_world_pos.y * 0.9)).g;
	vec3 side_mod = mix(vec3(0.76, 0.68, 0.62), vec3(1.08, 1.00, 0.90), strata) * (0.90 + 0.20 * cliff_grain);

	alb *= mix(side_mod, meadow_mod, up);

	// Wet glossy shoreline darkening right near WATER_Y (-0.34)
	float wet = (1.0 - smoothstep(-0.36, -0.02, v_world_pos.y)) * smoothstep(-0.95, -0.32, v_world_pos.y);
	alb = mix(alb, alb * vec3(0.76, 0.72, 0.66), wet * 0.62);

	// Clean underwater cliff AO
	float water_ao = mix(0.58, 1.0, smoothstep(-1.05, 0.04, v_world_pos.y));
	ALBEDO = alb * water_ao;

	// Subtle world-space bump perturbation
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(bump_slope.x * up, 0.0, bump_slope.y * up, 0.0)).xyz);

	float g_eff = mix(gloss, 0.74, wet * 0.72);
	ROUGHNESS = mix(0.90, 0.26, g_eff);
	SPECULAR = mix(0.14, 0.56, g_eff);
	METALLIC = 0.0;
}

void light() {
	vec3 lc = LIGHT_COLOR / 3.14159265;
	float nl = dot(NORMAL, LIGHT);
	float wrapped = smoothstep(-0.22, 0.88, nl);
	float att = clamp(ATTENUATION, 0.0, 1.0);

	// Soft drifting cloud shadows across sunlit outdoor dioramas
	if (v_cloud_k > 0.005 && att > 0.05) {
		float cl = texture(detail_tex, v_world_pos.xz * 0.022 + vec2(TIME * 0.0065, TIME * 0.0028)).r;
		att *= 1.0 - v_cloud_k * smoothstep(0.48, 0.68, cl);
	}

	float lit_amt = wrapped * mix(1.0, att, smoothstep(-0.14, 0.14, nl));
	vec3 shadow_tint = mix(0.68 + 0.32 * ALBEDO, vec3(1.0), lit_amt);
	DIFFUSE_LIGHT += shadow_tint * lc * lit_amt * 0.84;

	// Wet shoreline / sunlit cobble sheen
	vec3 h_vec = normalize(LIGHT + VIEW);
	float nh = max(dot(NORMAL, h_vec), 1e-4);
	float sp_amt = clamp((0.90 - ROUGHNESS) / 0.64, 0.0, 1.0);
	if (sp_amt > 0.08) {
		float pw = mix(14.0, 64.0, sp_amt);
		float sp = pow(nh, pw) * 0.18 * sp_amt * att * smoothstep(0.0, 0.25, nl);
		SPECULAR_LIGHT += lc * sp;
	}
}
