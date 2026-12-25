shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Where there is a single kind of ground, and no border near: most of the screen.
#define SOFT
#define GRAIN
#if defined(K3) || defined(K4)
#define CELLS
#endif
#define PLAIN
#include "res://shaders/toy/ground.gdshaderinc"
