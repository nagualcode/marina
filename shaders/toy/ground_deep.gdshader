shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The sides of the land, under the lip: soil, the stones of a quay, the rock of a cave.
#define STILL
#define SOFT
#define GRAIN
#define DEEP
#include "res://shaders/toy/ground.gdshaderinc"
