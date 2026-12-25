shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// A single kind of ground, and a path over it.
#define SOFT
#define GRAIN
#define CELLS
#define PLAIN
#define PATH
#include "res://shaders/toy/ground.gdshaderinc"
