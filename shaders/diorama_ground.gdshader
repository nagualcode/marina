shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform float gloss : hint_range(0.0, 1.0) = 0.14;
uniform float cloud_shadow_strength : hint_range(0.0, 0.5) = 0.16;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D cell_tex : filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_world_normal;
varying float v_cloud_k;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	v_cloud_k = cloud_shadow_strength;
}

void fragment() {
	// Fast, NaN-free sRGB-to-linear approximation for GLES3 mobile
	vec3 c = clamp(COLOR.rgb, vec3(0.0), vec3(1.0));
	vec3 alb = c * (c * (c * 0.305306 + 0.682171) + 0.012523);

	float up = smoothstep(0.45, 0.85, v_world_normal.y);
	vec2 wuv = v_world_pos.xz;

	// Multi-scale procedural detail from pre-baked tileable textures (like R3 uDet / uCell)
	vec4 d_soft = texture(detail_tex, wuv * 0.095);
	vec4 d_fine = texture(detail_tex, wuv * 0.58 + vec2(0.31, 0.17));
	vec3 cel = texture(cell_tex, wuv * 0.42).rgb;

	// Top surface: crisp tactile grass/meadow/sand micro-grain + subtle cobble/pebble relief
	float grain = mix(d_soft.r, d_fine.g, 0.48);
	float pebble = smoothstep(0.04, 0.24, cel.r);
	vec3 top_mod = mix(vec3(0.90, 0.94, 0.87), vec3(1.09, 1.06, 0.96), grain);
	top_mod *= mix(0.97, 1.02, pebble);

	// Cliff sides: warm cake-layer earthy strata with horizontal texture
	float strata_t = v_world_pos.y * 4.8 + (d_soft.r - 0.5) * 0.65;
	float strata = sin(strata_t * 3.14159) * 0.5 + 0.5;
	float cliff_grain = texture(detail_tex, vec2(wuv.x * 0.22 + wuv.y * 0.22, v_world_pos.y * 0.9)).g;
	vec3 side_mod = mix(vec3(0.76, 0.69, 0.64), vec3(1.10, 1.02, 0.92), strata);
	side_mod *= (0.90 + 0.20 * cliff_grain);

	alb *= mix(side_mod, top_mod, up);

	// Wet shoreline darkening & gloss right near the water plane (WATER_Y = -0.34)
	float wet = (1.0 - smoothstep(-0.36, -0.02, v_world_pos.y)) * smoothstep(-0.95, -0.32, v_world_pos.y);
	alb = mix(alb, alb * vec3(0.76, 0.72, 0.66), wet * 0.65);

	// Subtle height darkening deep below waterline for clean cliff contact
	float water_ao = mix(0.58, 1.0, smoothstep(-1.05, 0.04, v_world_pos.y));
	ALBEDO = alb * water_ao;

	// Subtle world-space bump perturbation into view normal
	vec2 slope = (cel.gb - vec2(0.5)) * 0.08 * up + (vec2(d_fine.g - 0.5, d_soft.g - 0.5) * 0.12 * up);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(slope.x, 0.0, slope.y, 0.0)).xyz);

	float g_eff = mix(gloss, 0.72, wet * 0.7);
	ROUGHNESS = mix(0.90, 0.28, g_eff);
	SPECULAR = mix(0.16, 0.55, g_eff);
	METALLIC = 0.0;
}

void light() {
	vec3 lc = LIGHT_COLOR / 3.14159265;
	float nl = dot(NORMAL, LIGHT);
	float wrapped = smoothstep(-0.22, 0.88, nl);
	float att = clamp(ATTENUATION, 0.0, 1.0);

	// Soft drifting cloud shadows across sunlit outdoor dioramas (like R3 uCl)
	if (v_cloud_k > 0.005 && att > 0.05) {
		float cl = texture(detail_tex, v_world_pos.xz * 0.022 + vec2(TIME * 0.0065, TIME * 0.0028)).r;
		att *= 1.0 - v_cloud_k * smoothstep(0.48, 0.68, cl);
	}

	float lit_amt = wrapped * mix(1.0, att, smoothstep(-0.14, 0.14, nl));
	vec3 shadow_tint = mix(0.68 + 0.32 * ALBEDO, vec3(1.0), lit_amt);
	DIFFUSE_LIGHT += shadow_tint * lc * lit_amt * 0.85;

	// Wet shoreline / subtle sunlit sheen
	vec3 h_vec = normalize(LIGHT + VIEW);
	float nh = max(dot(NORMAL, h_vec), 1e-4);
	float sp_amt = clamp((0.90 - ROUGHNESS) / 0.62, 0.0, 1.0);
	if (sp_amt > 0.08) {
		float pw = mix(14.0, 64.0, sp_amt);
		float sp = pow(nh, pw) * 0.18 * sp_amt * att * smoothstep(0.0, 0.25, nl);
		SPECULAR_LIGHT += lc * sp;
	}
}
