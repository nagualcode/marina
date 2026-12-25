shader_type canvas_item;
render_mode blend_disabled, unshaded;
// What moves all over the water, for every picture, once for each few dots of the screen: the net of light in the shallows (red),
// sparks of sun (green), what makes the foam waver (blue), slow stains (alpha).
global uniform highp vec4 r3_env;
global uniform mediump sampler2D r3_det : filter_linear_mipmap, repeat_enable;
uniform mediump sampler2D f0 : filter_linear, repeat_disable;  // land, wide land, water, path
uniform highp vec4 frame;
uniform highp vec4 ground;       // from the water to this picture: where it begins, one over how big it is
uniform highp vec2 dots;         // of this one
uniform mediump vec3 halfway;    // between the eye and the sun
uniform mediump float glint = 1.0;

varying highp vec2 v_w;
varying highp vec4 v_net;
varying highp vec4 v_slow;

void vertex() {
	highp vec2 g = ground.xy + UV / ground.zw;
	highp float t = r3_env.z;
	v_w = vec2(g.x + g.y, g.y - g.x) * 0.5;
	v_net = vec4(v_w * 0.062 + fract(t * vec2(0.0085, 0.005)), v_w * 0.071 + fract(t * vec2(-0.006, 0.0095)) + 0.43);
	v_slow = vec4(v_w * 0.19 + vec2(fract(t * 0.01), 0.0), v_w * 0.05 + fract(t * vec2(0.004, -0.003)));
	VERTEX = UV * dots;
}

void fragment() {
	mediump vec4 f = textureLod(f0, (v_w - frame.xy) * frame.zw, 0.0);
	if (f.r > 0.9 && f.b < 0.25) COLOR = vec4(0.0, 0.0, 0.5, 0.5);          // (dry land)
	else {
		mediump float a = textureLod(r3_det, v_net.xy, 0.0).a, b = textureLod(r3_det, v_net.zw, 0.0).a;
		mediump vec3 N = vec3((a - 0.5) * 0.16, (b - 0.5) * 0.16, 1.0);
		highp float x = max(dot(N, halfway), 0.0) * inversesqrt(dot(N, N));
		x *= x; x *= x; x *= x; x *= x; x *= x; x *= x; x *= x; x *= x;          // 256 times itself
		x *= glint;
		COLOR = vec4((1.0 - smoothstep(0.0, 0.13, a)) * 0.55 + (1.0 - smoothstep(0.0, 0.1, b)) * 0.45, x / (1.0 + x), textureLod(r3_det, v_slow.xy, 0.0).r, textureLod(r3_det, v_slow.zw, 0.0).r);
	}
}
