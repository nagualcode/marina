// The proof: draws the same as conversor/prova.mjs does with the page's code, and writes the lines down so that the two can be laid side by side.
#include "caneta.hpp"
#include <chrono>
#include <cstdio>
void pagina_init(); Val saida_MUNDO(); extern void (*nota_f)(const char*, Val);
static int notas = 0; static void fala(const char* w, Val v) { if (notas++ < 40) { Texto t(v.tag() == TARR || v.tag() == TOBJ ? strv("(thing)") : v); fprintf(stderr, "note: %s: %.*s\n", w, int(t.n), t.s); } }
static double agora() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
static void escreve(FILE* f, const Fita& F) { int32_t n[3] = {int32_t(F.p.size()), int32_t(F.s.size()), int32_t(F.l.size())}; fwrite(n, 4, 3, f); for (const Linha& L : F.p) { float q[26]; q[0] = float(L.k); q[1] = float(L.vidro); memcpy(q + 2, L.m, 96); fwrite(q, 4, 26, f); } for (const Luz& L : F.s) { float q[13]; q[0] = float(L.n); memcpy(q + 1, L.v, 48); fwrite(q, 4, 13, f); } for (const Letra& L : F.l) { float q[20]; q[0] = float(L.n); memcpy(q + 1, &L.h, 19 * 4); fwrite(q, 4, 20, f); } }
int main(int n, char** a) { nota_f = fala; double t0 = agora(); pagina_init(); double t1 = agora(); memory_all(); double t2 = agora(); Val M = saida_MUNDO(), G = get(M, "G"), A = get(M, "A"); static Raiz rm(&M), rg(&G), ra(&A); fprintf(stderr, "start %.1f ms, clean %.1f ms, kept %.2f MB\n", t1 - t0, t2 - t1, memory_held() / 1e6);
  Fita P, D; FILE* list = fopen(a[1], "r"); char ch[8], key[64], flags[256]; double t; FILE* out = fopen(a[2], "wb"); int rep = n > 3 ? atoi(a[3]) : 1;
  while (fscanf(list, "%7s %63s %lf %255s", ch, key, &t, flags) == 4) { Val F = obj0(); for (char* s = strtok(flags, ","); s; s = strtok(nullptr, ",")) if (strcmp(s, "-")) set(F, s, nv(1)); set(A, "F", F); set(G, "t", nv(t)); caneta_zoom = 1.7; double b0 = agora(); Go{get(M, "open")}({nv(atoi(ch)), strv(key)}); double b1 = agora(); P.clear(); fita = &P; P_reset(); Go{get(M, "still")}({PENV}); double b2 = agora(); escreve(out, P);
    memory_frame(); double b3 = agora(); double c0 = agora(); for (int k = 0; k < rep; k++) { D.clear(); fita = &D; P_reset(); Go{get(M, "moving")}({PENV}); memory_frame(); } double c1 = agora(); escreve(out, D); double d0 = agora(); memory_all(); double d1 = agora(); fprintf(stderr, "%-11s open %6.1f still %5.1f tidy %4.1f moving %.4f ms (%d) all %.1f kept %.2f MB\n", key, b1 - b0, b2 - b1, b3 - b2, (c1 - c0) / rep, int(D.p.size()), d1 - d0, memory_held() / 1e6); }
  fclose(out); return 0; }
