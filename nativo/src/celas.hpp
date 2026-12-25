// What the camera sees of what stands still. It never turns, so a triangle that has its back to it wherever it may be on the screen is never seen, and
// is not kept. The rest is laid in cells about as wide as an upright phone sees: one mesh for each and for each way of painting, already bent, turned and
// coloured. Only the cells that the screen touches are drawn (olha), and seen from afar each one is painted with lighter cuts.
#pragma once
#include "bandeja.hpp"
#include "tintas.hpp"
struct Cela : Pedaco { std::string quando; bool pintada = false, acesa = false, funda = false; float vento = 0, de[3] = {1e9f, 1e9f, 1e9f}, ate[3] = {-1e9f, -1e9f, -1e9f}; };      // material: 0 plain, 1 skin, 2 walls, 3 glass, PEDRA; at which moments of the story it is there; whether its dots look their colour up on the chart (0 and 1), and whether some lamp reaches it as well; whether all of it is lower than the ground; how much the wind moves it; how far it goes to the right, up and towards the eye
void celas(const Linha* L, size_t n, const std::string& quando, double ponto, std::vector<Cela>& out, const Cartela* cartela = nullptr);     // ponto: how many tiles a dot of the screen takes at the usual distance; cartela: where the plain ones find their paints (anota_tintas first)
void anota_tintas(const Linha* L, size_t n, Cartela& cartela);
extern int celas_maos;                   // how many work at it (0: as many as the device can spare)
void celas_esquece(size_t desde);        // the moulds from this one on are no longer what they were
// look: what the camera looks at (x, y), half of what it sees (across, up), how far it stands. limites: de, ate of each cell. True when the ones to be drawn are not the same any more
bool olha(const float* look, const float* limites, size_t n, int32_t* vistas);
