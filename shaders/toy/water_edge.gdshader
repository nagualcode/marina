shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The water of a river where it comes to the edge of the land: cut out along it.
#define CUT
#include "res://shaders/toy/water.gdshaderinc"
