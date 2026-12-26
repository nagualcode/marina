shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The same where the land ends.
#define CUT
#include "res://shaders/toy/ground_look.gdshaderinc"
