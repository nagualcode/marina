// The trays: whatever moves is drawn afresh for each picture and laid here. A tray is one mesh (somebody, the moving things of a
// place, a page of the story) with room for so many copies of each mould; the lines themselves go to a table that the graphics card reads
// (shaders/toy/live.gdshaderinc). While the same parts are drawn only the table changes; when more of something turn up, the mesh grows.
#pragma once
#include "formas.hpp"
struct Pedaco { int32_t material; uint64_t formato; uint32_t nv = 0, ni = 0; std::vector<uint8_t> v, a, i; std::vector<std::pair<float, std::vector<uint8_t>>> menos; float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f}; };     // a surface as the engine keeps it: points, attributes, triangles, and the triangles of its lighter cuts
struct Cesto { int k = 0, vagas = 0, base = 0, n = 0, antes = 0; uint8_t classe = 0, avesso = 0; float r = 0; };                    // so many copies of one mould
struct Bandeja { std::vector<Cesto> cestos; std::vector<int16_t> onde; int vagas = 0, primeira = -1, dita = -1, olho = -1; bool mudou = false, nova = false; std::vector<Pedaco> malha;                       // where its lines begin in the table, and where the engine was told they do; the mould of the smallest balls, when they are eyes (the next one has as many facets, and comes out of a head a little more); whether the mesh has to be made again, whether there is one the engine has not got yet
  float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f}; bool cresceu = false; std::vector<float> linhas;                 // how far it reaches; its lines, twenty numbers each
  struct Veste { float cor = 0, brilho = 0, em = 0; int tinta = -1; uint32_t epoca = 0; uint64_t chave = 0; bool quase = false; }; std::vector<Veste> veste;          // the paint that each line wears, and its second one
  std::vector<Linha> antes; double derrete = 0, desde = -9; };                                                                       // what it was before its pose changed
static const int LARGA = 64, NUMEROS = 20;                  // lines to a row of the table, numbers to a line
void enche(Bandeja& b, const Linha* L, size_t n, bool mundo);        // lays the lines in the tray; mundo: it stands in the sun of the place, where plain things look their colours up (tinteiro)
bool desbota(Bandeja& b);                                // it was not drawn again, but still wears its paints: true when some of them are gone, and it has to be laid again
void refaz(const Bandeja& b, std::vector<Pedaco>& out, bool sombra);     // its mesh: up to four surfaces, and one more for the shadow it throws
static const int SOMBRA = 4, PEDRA = 5;                      // the way of painting of what only throws a shadow; of slates, zinc and blocks of stone that stand still (celas)
void linha20(const Linha& L, float* q);                     // one line, as the table wants it
// numbers as the engine packs them: half a float; triangles over few points and over many; which way of painting a line takes
static inline uint16_t meio(float x) { uint32_t f; memcpy(&f, &x, 4); uint32_t s = (f >> 16) & 0x8000; int e = int((f >> 23) & 255) - 112; uint32_t m = f & 0x7FFFFF; if (e <= 0) { if (e < -10) return uint16_t(s); m |= 0x800000; uint32_t d = uint32_t(14 - e), r = m >> d; if ((m >> (d - 1)) & 1) r++; return uint16_t(s | r); } if (e >= 31) return uint16_t(s | 0x7C00); uint32_t r = s | uint32_t(e) << 10 | m >> 13; if (m & 0x1000) r++; return uint16_t(r); }
static inline void junta(std::vector<uint8_t>& o, const std::vector<uint32_t>& I, uint32_t nv) { if (nv <= 65536) { o.resize(I.size() * 2); uint16_t* w = (uint16_t*)o.data(); for (size_t i = 0; i < I.size(); i++) w[i] = uint16_t(I[i]); } else { o.resize(I.size() * 4); memcpy(o.data(), I.data(), o.size()); } }
static inline int mat_de(const Linha& L, bool paredes) { int c = classe(L); return c == 3 ? 3 : c == 0 ? 0 : paredes ? 2 : 1; }
