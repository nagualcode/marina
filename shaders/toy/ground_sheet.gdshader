shader_type texture_blit;
render_mode blend_disabled;
// The ground, seen from above, painted once on a sheet of its own (scripts/art/carpet.gd).
#define SHEET
#define GRAIN
#define CELLS
#include "res://shaders/toy/ground.gdshaderinc"
