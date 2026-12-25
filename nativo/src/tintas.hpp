// The paint chart. The camera never turns, and the sun of a place stays where it is: how something plain looks depends on nothing but which way it
// faces. So every paint of a place (a colour, how much it shines, a light of its own) is lit beforehand for each way there is, once in the shade and
// once in the sun, and a dot of the screen only has to look it up (shaders/toy/block_paint).
#pragma once
#include "formas.hpp"
#include <map>
#include <array>
#include <unordered_map>
// The light of the place as the shaders take it (ArtStage.mix_light): the sun, what comes from everywhere, how that changes from below to above, from the
// side, the ceiling that the varnish mirrors
struct Luzeiro { float sol[3] = {0, 0, 1}, tudo[4] = {}, cima[3] = {}, lado[3] = {}, dia[3] = {}, teto[4] = {}; bool aceso = false, cru = false, solta = false; std::vector<float> lampadas; };      // aceso: there is one; cru: the engine takes our colours as they are; solta: some of its lamps go about (the lantern in a cave), so the shaders work all of them out; lampadas: where each is (3), how far it reaches, its colour (3)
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
// The paints of whoever is alive. They come and go, so their pictures lie on pages that fill up as somebody asks for them (shaders/toy/live). When there is no
// room left, a new one takes the place of the one that nobody has worn for the longest time
struct Tinteiro { static const int LARGO = 512, ALTO = 256, FOLHAS = 8;
	int de(float cor24, float brilho, float em, bool muda, uint64_t& chave);      // the number of a paint, and what to know it by: its colour as the table has it, its shine, a light of its own; muda: it is another one every time, and one that is nearly the same will do
	bool dela(int i, uint64_t chave) const { return frascos[size_t(i)].chave == chave; }      // is that one still there?
	void usa(int i) { frascos[size_t(i)].vista = vez; }                    // somebody still wears it
	float onde(int i) const;                                                // where it is, in a single number
	void comeca() { vez++; }                                                // everybody is about to be drawn
	void pinta();                                                           // the new ones
	void limpa();                                                           // nobody is here any more
	void esquece() { for (Frasco& f : frascos) f.fresca = true; }          // another light
	uint32_t epoca = 1; uint32_t sujas = 0; std::vector<uint8_t> folhas[FOLHAS];      // it grows with limpa; the pages that changed; their dots
	private: struct Frasco { Tinta t; int folha = 0; uint32_t vista = 0; uint64_t chave = 0; bool fresca = true; }; struct Prateleira { int folha, y, s, x; }; std::vector<Frasco> frascos; std::vector<Prateleira> prateleiras; int cheia[FOLHAS] = {}; std::unordered_map<uint64_t, int> tem; uint32_t vez = 8; int abre(int s); };
extern Tinteiro tinteiro;
