// The paint chart. The camera never turns, and the sun of a place stays where it is: how something plain looks depends on nothing but which way it
// faces. So every paint of a place (a colour, how much it shines, a light of its own) is lit beforehand for each way there is, once in the shade and
// once in the sun, and a dot of the screen only has to look it up (shaders/toy/block_paint).
#pragma once
#include "formas.hpp"
#include <map>
#include <array>
// The light of the place as the shaders take it (ArtStage.mix_light): the sun, what comes from everywhere, how that changes from below to above, from the
// side, the ceiling that the varnish mirrors
struct Luzeiro { float sol[3] = {0, 0, 1}, tudo[4] = {}, cima[3] = {}, lado[3] = {}, dia[3] = {}, teto[4] = {}; bool aceso = false, cru = false; std::vector<float> lampadas; };      // aceso: there is one, and its lamps stay where they are; cru: the engine takes our colours as they are; lampadas: where each is (3), how far it reaches, its colour (3)
extern Luzeiro luzeiro;
bool clareia(Val luz);                   // the light of the hour (luz() in mundo.js); false when it is the same as before
// what the lamps add at a point: w: where it is, d: which way it faces (one long), in the engine's axes; a, g, em: its paint; perto: the lamps that may reach it
void das_lampadas(const float* w, const float* d, const float* a, float g, float em, const std::vector<const float*>& perto, float* soma);
struct Tinta { float cor[3], brilho, em; int x = 0, y = 0, s = 0; };      // where its two pictures begin, side by side (shade, sun), and how many dots across each has
struct Cartela { std::vector<Tinta> tintas; int w = 0, h = 0; std::vector<uint8_t> dots;       // four numbers a dot: what the eye sees, and how much of it gets lost near the ground (times 2.5)
	int anota(const float* cor, float brilho, float em);                  // the number of a paint, a new one if nobody asked for it before
	int qual(const float* cor, float brilho, float em) const;
	void arruma(); void pinta();                                           // gives each its place; paints them all
	private: std::map<std::array<float, 5>, int> onde; };
static const int CASA = 16;                 // everything on the chart begins at a multiple of so many dots
