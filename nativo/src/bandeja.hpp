// The trays: whatever moves is drawn afresh for each picture and laid here. A tray is one mesh (somebody, the moving things of a
// place, a page of the story) with room for so many copies of each mould; the lines themselves go to a table that the graphics card reads
// (shaders/toy/live.gdshaderinc). While the same parts are drawn only the table changes; when more of something turn up, the mesh grows.
#pragma once
#include "formas.hpp"
struct Pedaco { int32_t material; uint64_t formato; uint32_t nv = 0, ni = 0; std::vector<uint8_t> v, a, i; std::vector<std::pair<float, std::vector<uint8_t>>> menos; float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f}; };     // a surface as the engine keeps it: points, attributes, triangles, and the triangles of its lighter cuts
struct Cesto { int k = 0, vagas = 0, base = 0, n = 0, antes = 0; uint8_t classe = 0, avesso = 0; float r = 0; };                    // so many copies of one mould
struct Bandeja { std::vector<Cesto> cestos; std::vector<int16_t> onde; int vagas = 0, primeira = -1, dita = -1, olho = -1; bool mudou = false, nova = false; std::vector<Pedaco> malha;                       // where its lines begin in the table, and where the engine was told they do; the mould of the smallest balls, when they are eyes (the next one has as many facets, and comes out of a head a little more); whether the mesh has to be made again, whether there is one the engine has not got yet
  float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f}; bool cresceu = false; std::vector<float> linhas;                 // how far it reaches; its lines, twenty numbers each
  std::vector<Linha> antes; double derrete = 0, desde = -9; };                                                                       // what it was before its pose changed
static const int LARGA = 64, NUMEROS = 20;                  // lines to a row of the table, numbers to a line
void enche(Bandeja& b, const Linha* L, size_t n);        // lays the lines in the tray
void refaz(const Bandeja& b, std::vector<Pedaco>& out);     // its mesh: up to four surfaces
void linha20(const Linha& L, float* q);                     // one line, as the table wants it
