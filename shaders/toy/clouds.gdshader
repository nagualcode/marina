shader_type canvas_item;
render_mode blend_add, unshaded;
// What the clouds take of the sun, all over the picture of what is on its way (soft.gdshader paints what moves in it): so
// whoever looks for one of them finds the other as well. They are so wide that the corners of a net, two to a tile, are enough.
global uniform highp vec4 r3_env;
global uniform mediump sampler2D r3_det : filter_linear_mipmap, repeat_enable;
uniform highp vec4 ground;       // from the ground to this picture: where it begins, one over how big it is
uniform highp vec2 dots;         // of this one
uniform mediump float much = 0.0;

varying mediump float v_c;

void vertex() {
	highp vec2 g = ground.xy + UV / ground.zw;
	v_c = much * smoothstep(0.5, 0.66, textureLod(r3_det, vec2(g.x + g.y, g.y - g.x) * 0.0105 + r3_env.z * vec2(0.006, 0.0025), 0.0).r);
	VERTEX = UV * dots;
}

void fragment() {
	COLOR = vec4(0.0, v_c, 0.0, 1.0);
}
