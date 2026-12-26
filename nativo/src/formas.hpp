// The moulds as plain numbers, and what each line of the pen asks of them: how fine to cut it, how it bends, where its points land.
#pragma once
#include "caneta.hpp"
#include <string>
#include <vector>
struct Forma { int tipo = 0, nv = 0, ni = 0, grossa = -1; double erro = 0; float longe = 1; std::vector<float> P, A; std::vector<uint16_t> I; std::vector<uint32_t> oct;      // kind, points, indices, a coarser cut of the same, how far its facets fall from the round shape one tile wide, how far its points go from its middle; P: x y z and 1 where the second colour goes; oct: which way they face, as the engine packs it (two for each)
  std::vector<uint16_t> anel; std::vector<float> aneis; };                          // the points of a round mould stand in rings that bend alike: which one each is in
extern std::vector<Forma> formas; void formas_aprende();                            // once, after pagina_init()
int forma_nova(const float* P, const float* A, int nv, const int32_t* I, int ni);   // one more, from outside (the letters of a word)
bool duas_cores(int k); void duas_esquece(size_t desde);                             // has it any point that takes the second colour? the moulds from this one on are no longer what they were
double escala(const Linha& L);                                                      // how much its matrix makes it bigger
double raio(const Linha& L);                                                        // the radius its facets have to follow
struct Bola { float x, y, z, r; }; void bolas(const Linha& L, Bola* q);             // two balls that hold it: at its beginning and at its end
static inline int classe(const Linha& L) { if (L.vidro) return 3; int p = int(L.pat + .5f); return p == 0 || p == 9 ? 0 : p > 9 ? 2 : 1; }     // 0 plain, 1 with a skin (wood, leaves...), 2 walls of Paris, 3 glass
static inline double volume(const float* m) { return double(m[0]) * (double(m[5]) * m[10] - double(m[6]) * m[9]) - double(m[1]) * (double(m[4]) * m[10] - double(m[6]) * m[8]) + double(m[2]) * (double(m[4]) * m[9] - double(m[5]) * m[8]); }
// (how fine each thing is cut was already chosen by the pen, for as many dots as a tile takes on this screen: caneta_zoom)
static inline int cortada(int k, double r, double fino) { int g; while ((g = formas[size_t(k)].grossa) >= 0 && r * formas[size_t(g)].erro <= fino) k = g; return k; }   // as light as it can be without straying further than that from the round shape
void dobra(const Forma& f, const float* S, std::vector<float>& p, std::vector<float>& n);    // every point of the mould, bent to these measures
const std::vector<uint16_t>& no_mesmo_molde(int fina, int grossa);                  // the triangles of a coarser cut, over the points of the finer one
static inline uint32_t octa(float x, float y, float z) { float s = std::fabs(x) + std::fabs(y) + std::fabs(z); if (s < 1e-20f) s = 1; x /= s; y /= s; z /= s; float u, v; if (z >= 0) { u = x; v = y; } else { u = (1 - std::fabs(y)) * (x >= 0 ? 1.f : -1.f); v = (1 - std::fabs(x)) * (y >= 0 ? 1.f : -1.f); } int a = int((u * .5f + .5f) * 65535.f), b = int((v * .5f + .5f) * 65535.f); a = a < 0 ? 0 : a > 65535 ? 65535 : a; b = b < 0 ? 0 : b > 65535 ? 65535 : b; return uint32_t(a) | uint32_t(b) << 16; }
static inline uint8_t byte1(double x) { return uint8_t(x <= 0 ? 0 : x >= 1 ? 255 : int(x * 255 + .5)); }
