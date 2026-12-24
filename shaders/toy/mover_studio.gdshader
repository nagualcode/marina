shader_type spatial;
render_mode unshaded, skip_vertex_transform, cull_back, shadows_disabled, fog_disabled;
// Things in front of the photographer's lamps: icons of the bag, story cards.
#define SKIN
#define GRAIN
#define CELLS
#define STUDIO
#include "res://shaders/toy/mover.gdshaderinc"
#include "res://shaders/toy/mover_fragment.gdshaderinc"
