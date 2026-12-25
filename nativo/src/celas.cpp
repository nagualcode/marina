#include "celas.hpp"
#include <algorithm>
#include <atomic>
#include <map>
#include <memory>
#include <thread>
#include <tuple>
// the camera's own axes, in the engine's (x, up, z): to the right, up, towards the eye (ArtStage.EYE)
static const float LADO[3] = {.70710678f, 0, -.70710678f}, CIMA[3] = {-.44194174f, .78062475f, -.44194174f}, OLHO[3] = {.55198005f, .625f, .55198005f};
static const float BEIRA = .186f, BEIRA_VENTO = .5f;        // how far aside the camera sees at the edge of the widest screen (1 / 5.6: ArtStage.aim) and a little more; the same for what the wind bends
static const int ORDEM[3] = {0, 8, 4};                       // the rows of a line's matrix in the engine's order
static const float LARGURA = 4, ALTURA = 5;                 // of a cell, in tiles of the screen
static const float LADRILHO_DE_LUZ = .6f;                   // nor longer than this near a lamp
static const float LADRILHO = 3;                            // no side of a triangle is longer than this, in tiles: the light is worked out at the corners and carried to the dots in between
static const uint64_t F_VERTEX = 1, F_NORMAL = 2, F_TANGENT = 4, F_COLOR = 8, F_CUSTOM0 = 1 << 6, F_CUSTOM1 = 1 << 7, F_CUSTOM2 = 1 << 8, F_CUSTOM3 = 1 << 9, F_INDEX = 1 << 12, F_VERSAO = 1ull << 35, C_UNORM8 = 0, C_HALF4 = 3, C_FLOAT4 = 7;
static inline float com(const float* a, const float* b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }

int celas_maos = 0;
struct Peca { const Linha* L; float c[3], r; double raio; float onde[3], topo, pe; };             // one thing: where its middle is on the camera's axes, how far it goes; the radius its facets follow; where its middle is in the place, how high it reaches and how low
struct Monte { std::vector<int> I; long peso = 0; int mat = 0; bool funda = false; float de[2] = {1e9f, 1e9f}, ate[2] = {-1e9f, -1e9f}; };        // the things of a cell

// The triangles of a cut, and which way each of them faces on a mould that does not bend: all the x, all the y, all the z (each as long as twice the size of its triangle)
struct Cortada { std::vector<float> lado; };
static std::vector<std::vector<std::unique_ptr<Cortada>>> cortes;            // by mould and by the cut it lends its points to
static const std::vector<uint16_t>& triangulos(int fina, int k) { return k == fina ? formas[size_t(fina)].I : no_mesmo_molde(fina, k); }
void celas_esquece(size_t desde) { if (cortes.size() > desde) cortes.resize(desde); duas_esquece(desde); }
static const Cortada& corte_de(int fina, int k) { if (cortes.size() < formas.size()) cortes.resize(formas.size()); auto& v = cortes[size_t(fina)]; if (v.size() <= size_t(k)) v.resize(size_t(k) + 1); std::unique_ptr<Cortada>& c = v[size_t(k)]; const Forma& f = formas[size_t(fina)];
	if (!c) { c.reset(new Cortada()); const std::vector<uint16_t>& I = triangulos(fina, k); if (f.tipo == 0) { const size_t n = I.size() / 3; c->lado.resize(n * 3); for (size_t t = 0; t < I.size(); t += 3) { const float *x = &f.P[size_t(I[t]) * 4], *y = &f.P[size_t(I[t + 1]) * 4], *z = &f.P[size_t(I[t + 2]) * 4], u[3] = {y[0] - x[0], y[1] - x[1], y[2] - x[2]}, w[3] = {z[0] - x[0], z[1] - x[1], z[2] - x[2]}; c->lado[t / 3] = u[1] * w[2] - u[2] * w[1]; c->lado[n + t / 3] = u[2] * w[0] - u[0] * w[2]; c->lado[n * 2 + t / 3] = u[0] * w[1] - u[1] * w[0]; } } }
	return *c; }

// which of them the camera may see: o, l, a: its axes, turned back to those of the mould (four at a time, on any processor)
static void vistos(const float* __restrict N, size_t n, const float* o, const float* l, const float* a, float beira, float* __restrict v) { const float *x = N, *y = N + n, *z = N + n * 2, o0 = o[0], o1 = o[1], o2 = o[2], l0 = l[0], l1 = l[1], l2 = l[2], a0 = a[0], a1 = a[1], a2 = a[2]; for (size_t t = 0; t < n; t++) v[t] = x[t] * o0 + y[t] * o1 + z[t] * o2 + beira * (std::fabs(x[t] * l0 + y[t] * l1 + z[t] * l2) + std::fabs(x[t] * a0 + y[t] * a1 + z[t] * a2)); }

static const float CREME[3] = {.98f, .95f, .9f};           // between the stripes of a parasol
// what a leaf looks like in its creases, where it hardly shines; what is between the stripes of a parasol
struct Outra { const float* cor; float brilho; }; static Outra outra_tinta(const Linha& L) { const int p = int(L.pat + .5f); return p == 1 || p == 6 ? Outra{L.cor, L.brilho * .5f} : p == 4 ? Outra{CREME, L.brilho} : Outra{nullptr, 0}; }
void anota_tintas(const Linha* L, size_t n, Cartela& cartela) { for (size_t i = 0; i < n; i++) { const int c = classe(L[i]); if (c > 1) continue; cartela.anota(L[i].cor, L[i].brilho, L[i].em); if (c == 0 && duas_cores(L[i].k)) cartela.anota(L[i].t, L[i].brilho, L[i].em); const Outra o = outra_tinta(L[i]); if (o.cor) cartela.anota(o.cor, o.brilho, L[i].em); } }
// is this mould a ball, whatever its cut?
static bool bola(int k) { const Forma& f = formas[size_t(k)]; if (f.tipo != 0) return false; for (int v = 0; v < f.nv; v++) { const float* p = &f.P[size_t(v) * 4]; const float r = com(p, p); if (r < .92f || r > 1.12f) return false; } return f.nv > 10; }

// cuts in two every side that is too long (both triangles that share it cut it at the same place), until there is none. p, n: points and directions on the mould; w: where the points are
// (longe: how long is too long; faixa: the shade that gathers near the ground needs points where it begins and halfway down as well; alto: how high the thing itself stands)
struct Medida { float longe = LADRILHO, alto = 0; bool faixa = false; };
static void reparte(std::vector<uint32_t>& T, std::vector<float>& w, std::vector<float>& p, std::vector<float>& n, std::map<std::pair<uint32_t, uint32_t>, uint32_t>& meio, const Medida& M) {
	// how far from the one with the lower number to the other; 0: it stays whole
	auto onde = [&](uint32_t a, uint32_t b) { if (a > b) std::swap(a, b); const float *u = &w[a * 3], *v = &w[b * 3]; float d = 0; for (int e = 0; e < 3; e++) d += (u[e] - v[e]) * (u[e] - v[e]); if (d > M.longe * M.longe) return .5f; if (M.faixa) for (float h : {.42f, .19f}) { const float x = u[1] + M.alto - h, y = v[1] + M.alto - h; if (x * y < 0 && std::fabs(x) > .05f && std::fabs(y) > .05f && std::fabs(x - y) > .2f) return x / (x - y); } return 0.f; };
	auto entre = [&](uint32_t a, uint32_t b) { const auto k = std::make_pair(std::min(a, b), std::max(a, b)); auto it = meio.find(k); if (it != meio.end()) return it->second; const float t = onde(a, b); const uint32_t m = uint32_t(w.size() / 3); float l = 0, q[3]; for (size_t e = 0; e < 3; e++) { const size_t u = size_t(k.first) * 3 + e, v = size_t(k.second) * 3 + e; w.push_back(w[u] + (w[v] - w[u]) * t); p.push_back(p[u] + (p[v] - p[u]) * t); q[e] = n[u] + (n[v] - n[u]) * t; l += q[e] * q[e]; } l = l > 1e-12f ? 1 / std::sqrt(l) : 0; for (float x : q) n.push_back(x * l); meio[k] = m; return m; };
	for (bool mais = true; mais;) { mais = false; std::vector<uint32_t> O; O.reserve(T.size()); auto tri = [&](uint32_t a, uint32_t b, uint32_t c) { O.push_back(a); O.push_back(b); O.push_back(c); };
		for (size_t t = 0; t < T.size(); t += 3) { uint32_t a = T[t], b = T[t + 1], c = T[t + 2]; bool x = onde(a, b) > 0, y = onde(b, c) > 0, z = onde(c, a) > 0; auto gira = [&] { const uint32_t o = a; a = b; b = c; c = o; const bool u = x; x = y; y = z; z = u; }; const int k = x + y + z; if (!k) { tri(a, b, c); continue; } mais = true;
			if (k == 3) { const uint32_t ab = entre(a, b), bc = entre(b, c), ca = entre(c, a); tri(a, ab, ca); tri(ab, b, bc); tri(ca, bc, c); tri(ab, bc, ca); }
			else if (k == 1) { while (!x) gira(); const uint32_t ab = entre(a, b); tri(a, ab, c); tri(ab, b, c); }
			else { while (z) gira(); const uint32_t ab = entre(a, b), bc = entre(b, c); tri(ab, b, bc); tri(a, ab, c); tri(ab, bc, c); } }
		T.swap(O); } }

// The points of a cell in three heaps: those that its lightest cut needs come first, those only the finest one has come last (some cards work out
// every point between the first and the last that a cut asks for)
struct Balde { std::vector<float> p; std::vector<uint32_t> n; std::vector<uint8_t> a; uint32_t quantos = 0; void cabem(size_t mais, size_t passo) { const size_t q = quantos + mais; if (n.size() < q) { const size_t t = q + q / 2; p.resize(t * 3); n.resize(t); a.resize(t * passo); } } };
struct Mesa { Balde B[3]; std::vector<uint32_t> T[3], onde, frente; std::vector<float> p, n, w, lado, visto; };          // what one worker needs, kept from one cell to the next

static void cela(const std::vector<Peca>& P, Monte& M, const double* fino, Mesa& O, Cela& C, const Cartela* cartela) {
	const int mat = M.mat; const bool pedra = mat == PEDRA, pele = mat != 0 && !pedra, longo = mat == 2; const bool folha = mat == 1 && cartela; const size_t passo = 8 + (pele ? (longo ? 28u : 16u) : 0u);
	std::stable_sort(M.I.begin(), M.I.end(), [&](int a, int b) { return mat == 3 ? P[size_t(a)].c[2] < P[size_t(b)].c[2] : P[size_t(a)].c[2] > P[size_t(b)].c[2]; });        // near ones first; glass from far to near
	std::vector<uint32_t>* T = O.T; for (int e = 0; e < 3; e++) { O.B[e].quantos = 0; O.B[e].a.resize(O.B[e].n.size() * passo); T[e].clear(); } C.material = mat; C.pintada = mat < 2 && cartela; C.funda = M.funda; std::vector<const float*> perto;
	for (int i : M.I) {
		const Peca& peca = P[size_t(i)]; const Linha& L = *peca.L; const Forma& f = formas[size_t(L.k)]; const size_t nv = size_t(f.nv); const float* m = L.m; const bool avesso = volume(m) < 0, vento = L.balanco != 0 && !L.vidro, dobrado = f.tipo != 0; if (dobrado) dobra(f, L.t, O.p, O.n);
		// how the directions turn, the same at all of its points: columns x, up, z
		const float vira = avesso ? -1.f : 1.f, co[9] = {(m[5] * m[10] - m[6] * m[9]) * vira, (m[6] * m[8] - m[4] * m[10]) * vira, (m[4] * m[9] - m[5] * m[8]) * vira, (m[1] * m[6] - m[2] * m[5]) * vira, (m[2] * m[4] - m[0] * m[6]) * vira, (m[0] * m[5] - m[1] * m[4]) * vira, (m[9] * m[2] - m[10] * m[1]) * vira, (m[10] * m[0] - m[8] * m[2]) * vira, (m[8] * m[1] - m[9] * m[0]) * vira};
		// the camera's axes, turned back to those of the mould
		float olho[3], ao_lado[3], acima[3]; for (int e = 0; e < 3; e++) { olho[e] = co[e] * OLHO[0] + co[3 + e] * OLHO[1] + co[6 + e] * OLHO[2]; ao_lado[e] = co[e] * LADO[0] + co[3 + e] * LADO[1] + co[6 + e] * LADO[2]; acima[e] = co[e] * CIMA[0] + co[3 + e] * CIMA[1] + co[6 + e] * CIMA[2]; }
		// its colours and the like
		auto tinta = [](float x) { return byte1(std::sqrt(x > 0 ? x : 0)); }; const uint8_t cor[4] = {tinta(L.cor[0]), tinta(L.cor[1]), tinta(L.cor[2]), byte1(L.brilho)}, duas[4] = {tinta(L.t[0]), tinta(L.t[1]), tinta(L.t[2]), cor[3]};
		const float em = L.em < 0 ? 0 : L.em > 4 ? 4 : L.em, forca = vento ? std::min(std::fabs(L.balanco), 4.f) : 0; uint8_t K[4] = {byte1(std::sqrt(em) / 2), byte1(int(L.pat + .5f) / 15.), byte1(L.vidro ? L.alfa : 1.), L.balanco > 0 ? byte1(std::sqrt(forca / 4)) : uint8_t(0)}; const bool na_ponta = vento && L.balanco < 0; if (vento) C.vento = std::max(C.vento, forca);
		uint8_t onde[2][3] = {}; if (C.pintada) for (int e = 0; e < 2; e++) { const int q = cartela->qual(e ? L.t : L.cor, L.brilho, L.em); if (q < 0) { memcpy(onde[1], onde[0], 3); break; } const Tinta& t = cartela->tintas[size_t(q)]; onde[e][0] = uint8_t(t.x / CASA); onde[e][1] = uint8_t(t.y / CASA); onde[e][2] = uint8_t(t.s / CASA); }
		const int pat = int(L.pat + .5f); const uint8_t liso[4] = {cor[0], cor[1], cor[2], byte1(pat == 12 ? .55f : pat == 13 ? .6f : L.brilho)}; const float gira = 1 / std::max(std::sqrt(m[0] * m[0] + m[4] * m[4]), 1e-9f), eixo[2] = {m[0] * gira, m[4] * gira};           // (of a wall of stone: its colour and its shine; which way its box is turned)
		uint16_t H[8]; float ang = 0; if (pele) { const float a2 = std::max(m[0] * m[0] + m[4] * m[4] + m[8] * m[8], 1e-6f), r0 = m[0] / a2, r1 = m[4] / a2; ang = std::atan2(r1, r0); H[3] = meio(ang); for (int e = 0; e < 3; e++) H[4 + e] = meio(L.t[e]); H[7] = meio(std::sqrt(r0 * r0 + r1 * r1)); if (folha) { onde[0][2] = uint8_t(onde[0][2] | pat << 4); H[3] = meio(bola(L.k) ? 1.f : 0.f); H[4] = meio(r0); H[5] = meio(r1); const Outra o = outra_tinta(L); const int q = o.cor ? cartela->qual(o.cor, o.brilho, L.em) : -1; const Tinta& t = cartela->tintas[size_t(std::max(q, 0))]; H[6] = meio(float(t.x / CASA)); H[7] = meio(float((t.y / CASA) + (t.s / CASA) * 128)); } }
		// the triangles that may be seen, of each cut, the lightest first: a point belongs to the first one that asks for it
		O.onde.assign(nv, ~0u); const float beira = vento ? BEIRA_VENTO : BEIRA; Medida medida; if (C.pintada && luzeiro.solta) { medida.longe = LADRILHO_DE_LUZ; C.acesa = true; } else if (C.pintada || longo || pedra) { perto.clear(); const std::vector<float>& J = luzeiro.lampadas; for (size_t j = 0; j + 7 <= J.size(); j += 7) { const float x = J[j] - peca.onde[0], y = J[j + 1] - peca.onde[1], z = J[j + 2] - peca.onde[2], q = J[j + 3] + peca.r; if (x * x + y * y + z * z < q * q) perto.push_back(&J[j]); } if (!perto.empty()) { medida.longe = LADRILHO_DE_LUZ; C.acesa = true; } } if (C.pintada || longo || pedra) { medida.faixa = peca.r > .3f && peca.pe < .37f && peca.topo > .47f; medida.alto = m[11]; }
		const bool grande = peca.r > medida.longe / 2 || medida.faixa; int antes = -1; std::map<std::pair<uint32_t, uint32_t>, uint32_t> meios;
		// a triangle is of one colour, that of its last point: on a lighter cut, a point between two colours is there twice
		const bool dupla = C.pintada && !folha && duas_cores(L.k); std::map<uint32_t, uint32_t> outros; auto segunda = [&](uint32_t v) { return f.tipo == 0 && v < nv && f.P[size_t(v) * 4 + 3] > .5f; };
		if (grande) { if (!dobrado) { O.p.resize(nv * 3); O.n.assign(f.A.begin(), f.A.end()); for (size_t v = 0; v < nv; v++) memcpy(&O.p[v * 3], &f.P[v * 4], 12); } O.w.resize(nv * 3); for (size_t v = 0; v < nv; v++) { const float* a = &O.p[v * 3]; for (int e = 0; e < 3; e++) O.w[v * 3 + size_t(e)] = m[ORDEM[e]] * a[0] + m[ORDEM[e] + 1] * a[1] + m[ORDEM[e] + 2] * a[2]; } }
		for (int e = 2; e >= 0; e--) {
			const int k = e && !(f.tipo == 0 && peca.raio < .08) ? cortada(L.k, peca.raio, fino[e]) : L.k;        // (small balls stay as they are: eyes come out of a head by a hair)
			if (k != antes) { antes = k; O.frente.clear(); const Cortada& corte = *cortes[size_t(L.k)][size_t(k)]; const std::vector<uint16_t>& Q = triangulos(L.k, k); const size_t nq = Q.size(); O.frente.resize(nq); uint32_t* o = O.frente.data(); const int um = avesso ? 2 : 1, dois = avesso ? 1 : 2;
				const size_t nt = nq / 3; const float* lados = corte.lado.data(); if (dobrado) { O.lado.resize(nq); float *X = O.lado.data(), *Y = X + nt, *Z = Y + nt; const float* pp = O.p.data(); for (size_t t = 0; t < nt; t++) { const float *a = pp + size_t(Q[t * 3]) * 3, *b = pp + size_t(Q[t * 3 + 1]) * 3, *c = pp + size_t(Q[t * 3 + 2]) * 3, u0 = b[0] - a[0], u1 = b[1] - a[1], u2 = b[2] - a[2], v0 = c[0] - a[0], v1 = c[1] - a[1], v2 = c[2] - a[2]; X[t] = u1 * v2 - u2 * v1; Y[t] = u2 * v0 - u0 * v2; Z[t] = u0 * v1 - u1 * v0; } lados = X; }
				O.visto.resize(nt); vistos(lados, nt, olho, ao_lado, acima, beira, O.visto.data()); for (size_t t = 0; t < nt; t++) if (O.visto[t] > 0) { const uint16_t* q = &Q[t * 3]; o[0] = q[0]; o[1] = q[um]; o[2] = q[dois]; o += 3; }
				O.frente.resize(size_t(o - O.frente.data())); if (grande) { reparte(O.frente, O.w, O.p, O.n, meios, medida); O.onde.resize(O.w.size() / 3, ~0u); } }
			// those that nobody had asked for yet are worked out now
			Balde& b = O.B[e]; const bool tira = dobrado || grande; b.cabem(dupla ? O.frente.size() : std::min(O.frente.size(), O.onde.size()), passo); const size_t desde = T[e].size(); T[e].resize(desde + O.frente.size()); uint32_t* saida = T[e].data() + desde; const float* A = tira ? O.n.data() : f.A.data();
			for (size_t t = 0; t < O.frente.size(); t++) { const uint32_t v = O.frente[t]; const bool outra = segunda(O.frente[dupla ? t - t % 3 + 2 : t]); uint32_t& o = !dupla || outra == segunda(v) ? O.onde[v] : outros.emplace(v, ~0u).first->second; if (o == ~0u) { const uint32_t q = b.quantos++; o = uint32_t(e) << 30 | q; const float *a = tira ? &O.p[size_t(v) * 3] : &f.P[size_t(v) * 4], *d = A + size_t(v) * 3; float* x = &b.p[size_t(q) * 3]; for (int j = 0; j < 3; j++) x[j] = m[ORDEM[j]] * a[0] + m[ORDEM[j] + 1] * a[1] + m[ORDEM[j] + 2] * a[2] + m[ORDEM[j] + 3];
					float pra[3] = {com(co, d), com(co + 3, d), com(co + 6, d)}; b.n[q] = octa(pra[0], pra[1], pra[2]); uint8_t* c = &b.a[size_t(q) * passo]; if (na_ponta) K[3] = byte1(std::sqrt(forca * a[2] * a[2] / 4));
					if (C.pintada) { float soma[3] = {0, 0, 0}; if (luzeiro.solta) { const float resta = (1 - std::min(em, 1.f)) * 2; const float* q = outra ? L.t : L.cor; for (int j = 0; j < 3; j++) soma[j] = q[j] * resta; } else if (!perto.empty()) { const float l = 1 / std::sqrt(std::max(com(pra, pra), 1e-20f)); for (float& r : pra) r *= l; das_lampadas(x, pra, outra ? L.t : L.cor, L.brilho, em, perto, soma); } for (int j = 0; j < 3; j++) c[j] = tinta(soma[j] / 2); const float u = std::min(std::max(x[1] * 2.272727f + .045455f, 0.f), 1.f); c[3] = byte1(1 - u * u * (3 - 2 * u)); memcpy(c + 4, onde[outra], 3); c[7] = luzeiro.solta ? byte1(L.brilho * (1 - std::min(em, 1.f))) : K[3]; }
					else if (pedra) { memcpy(c, liso, 4); float soma[3] = {0, 0, 0}; const float a0 = std::fabs(pra[0] * eixo[0] + pra[2] * eixo[1]), a1 = std::fabs(pra[2] * eixo[0] - pra[0] * eixo[1]); if (!perto.empty()) { static const float BRANCO[3] = {1, 1, 1}; const float r = 1 / std::sqrt(std::max(com(pra, pra), 1e-20f)); for (float& q : pra) q *= r; das_lampadas(x, pra, BRANCO, 0, 0, perto, soma); } for (int j = 0; j < 3; j++) c[4 + j] = tinta(soma[j] / 2); c[7] = uint8_t((pat - 12) * 2 + ((a0 > a1) == (std::fabs(eixo[0]) > .7f) ? 1 : 0)); } else { memcpy(c, outra ? duas : cor, 4); memcpy(c + 4, K, 4); }
					if (pele) { if (longo) { const float l[4] = {a[0], a[1], a[2], ang}; memcpy(c + 8, l, 16); memcpy(c + 24, H + 4, 8); float soma[3] = {0, 0, 0}; if (!perto.empty()) { static const float BRANCO[3] = {1, 1, 1}; const float r = 1 / std::sqrt(std::max(com(pra, pra), 1e-20f)); for (float& q : pra) q *= r; das_lampadas(x, pra, BRANCO, 0, 0, perto, soma); } for (int j = 0; j < 3; j++) c[32 + j] = tinta(soma[j] / 2); c[35] = 0; } else { H[0] = meio(a[0]); H[1] = meio(a[1]); H[2] = meio(a[2]); memcpy(c + 8, H, 16); } } }
				*saida++ = o; } } }
	if (T[0].empty()) return;
	// the heaps one after the other, and the triangles told where each point ended up
	Balde* B = O.B; C.nv = B[0].quantos + B[1].quantos + B[2].quantos; C.ni = uint32_t(T[0].size()); C.formato = F_VERSAO | F_VERTEX | F_NORMAL | F_TANGENT | F_COLOR | F_CUSTOM0 | F_INDEX | (C_UNORM8 << 13); if (pele) C.formato |= F_CUSTOM1 | F_CUSTOM2 | ((longo ? C_FLOAT4 : C_HALF4) << 16) | (C_HALF4 << 19); if (longo) C.formato |= F_CUSTOM3 | (C_UNORM8 << 22);
	const uint32_t base[3] = {B[2].quantos + B[1].quantos, B[2].quantos, 0}; C.v.resize(size_t(C.nv) * 20); C.a.resize(size_t(C.nv) * passo); float* V = (float*)C.v.data(); uint32_t* N = (uint32_t*)(C.v.data() + size_t(C.nv) * 12);
	for (int e = 0; e < 3; e++) { const Balde& b = B[e]; if (!b.quantos) continue; memcpy(V + size_t(base[e]) * 3, b.p.data(), size_t(b.quantos) * 12); for (uint32_t j = 0; j < b.quantos; j++) { N[(base[e] + j) * 2] = b.n[j]; N[(base[e] + j) * 2 + 1] = 0xFFFF7FFFu; } memcpy(C.a.data() + size_t(base[e]) * passo, b.a.data(), size_t(b.quantos) * passo); }
	for (size_t v = 0; v < C.nv; v++) { const float *x = V + v * 3, s[3] = {com(x, LADO), com(x, CIMA), com(x, OLHO)}; for (int j = 0; j < 3; j++) { C.lo[j] = std::min(C.lo[j], x[j]); C.hi[j] = std::max(C.hi[j], x[j]); C.de[j] = std::min(C.de[j], s[j]); C.ate[j] = std::max(C.ate[j], s[j]); } }
	for (int e = 0; e < 3; e++) for (uint32_t& o : T[e]) o = base[o >> 30] + (o & 0x3FFFFFFFu);
	junta(C.i, T[0], C.nv); size_t ultimo = T[0].size(); for (int e = 1; e < 3; e++) if (T[e].size() * 5 < ultimo * 4) { C.menos.emplace_back(float(fino[e]), std::vector<uint8_t>()); junta(C.menos.back().second, T[e], C.nv); ultimo = T[e].size(); } }

void celas(const Linha* L, size_t n, const std::string& quando, double ponto, std::vector<Cela>& out, const Cartela* cartela) {
	const double fino[3] = {0, ponto / .6, ponto / .36};          // seen from as far as one can go everything is a third of its usual size
	std::vector<Peca> P; P.reserve(n); std::map<std::tuple<int, int, int>, Monte> G;          // (what is lower than the ground goes apart: the ground may cover it)
	for (size_t i = 0; i < n; i++) { const double det = volume(L[i].m), r = raio(L[i]); if (!(det > 1e-15 || det < -1e-15) || !(r < 1e6)) continue;
		Bola b[2]; bolas(L[i], b); const float c[3] = {(b[0].x + b[1].x) / 2, (b[0].z + b[1].z) / 2, (b[0].y + b[1].y) / 2}, d[3] = {b[1].x - b[0].x, b[1].z - b[0].z, b[1].y - b[0].y}; Peca p{&L[i], {com(c, LADO), com(c, CIMA), com(c, OLHO)}, std::max(b[0].r, b[1].r) + std::sqrt(com(d, d)) / 2, r, {c[0], c[2], c[1]}, std::max(b[0].z + b[0].r, b[1].z + b[1].r), std::min(b[0].z - b[0].r, b[1].z - b[1].r)};
		for (int e = 0; e < 3; e++) corte_de(L[i].k, e ? cortada(L[i].k, r, fino[e]) : L[i].k);
		const int mat = L[i].vidro || L[i].pat < 11.5f ? classe(L[i]) : PEDRA; const bool funda = p.topo < -.02f && mat != 3; Monte& m = G[std::make_tuple(mat + (funda ? 8 : 0), int(std::floor(p.c[0] / LARGURA)), int(std::floor(p.c[1] / ALTURA)))]; m.mat = mat; m.funda = funda; m.I.push_back(int(P.size())); m.peso += formas[size_t(L[i].k)].ni / 3; for (int a = 0; a < 2; a++) { m.de[a] = std::min(m.de[a], p.c[a] - p.r); m.ate[a] = std::max(m.ate[a], p.c[a] + p.r); } P.push_back(p); }
	std::vector<Monte> M; for (auto& g : G) M.push_back(std::move(g.second));
	// a cell with next to nothing in it is not worth a drawing of its own: it goes with the neighbour that grows the least. What is far around the place is seldom seen, and asks for wider ones
	static const struct { long leve; float largo; size_t demais; } VEZES[] = {{700, 2.2f, 0}, {1500, 3.2f, 90}, {3000, 5, 120}, {6000, 9, 150}};
	for (auto& vez : VEZES) for (size_t i = 0; i < M.size() && M.size() > vez.demais;) { if (M[i].peso >= vez.leve) { i++; continue; } size_t quem = M.size(); float menor = 1e9f; for (size_t j = 0; j < M.size(); j++) { if (j == i || M[j].mat != M[i].mat || M[j].funda != M[i].funda) continue; float t[2]; for (int a = 0; a < 2; a++) t[a] = std::max(M[i].ate[a], M[j].ate[a]) - std::min(M[i].de[a], M[j].de[a]); if (t[0] > LARGURA * vez.largo || t[1] > ALTURA * vez.largo) continue; const float a = t[0] * t[1]; if (a < menor) { menor = a; quem = j; } }
		if (quem == M.size()) { i++; continue; } Monte &a = M[quem], &b = M[i]; a.I.insert(a.I.end(), b.I.begin(), b.I.end()); a.peso += b.peso; for (int e = 0; e < 2; e++) { a.de[e] = std::min(a.de[e], b.de[e]); a.ate[e] = std::max(a.ate[e], b.ate[e]); } M.erase(M.begin() + long(i)); if (quem < i) i--; }
	// the heavy ones first, each to whoever is free
	std::vector<size_t> fila(M.size()); long peso = 0; for (size_t i = 0; i < M.size(); i++) { fila[i] = i; peso += M[i].peso; } std::sort(fila.begin(), fila.end(), [&](size_t a, size_t b) { return M[a].peso > M[b].peso; });
	std::vector<Cela> C(M.size()); std::atomic<size_t> vez{0}; auto trabalha = [&] { Mesa mesa; for (size_t i; (i = vez++) < fila.size();) cela(P, M[fila[i]], fino, mesa, C[fila[i]], cartela); };
	const int maos = celas_maos ? celas_maos : peso < 30000 ? 1 : std::max(1, std::min(4, int(std::thread::hardware_concurrency()) / 2)); std::vector<std::thread> ajuda; for (int i = 1; i < maos; i++) ajuda.emplace_back(trabalha); trabalha(); for (std::thread& t : ajuda) t.join();
	for (Cela& c : C) if (c.nv) { c.quando = quando; out.push_back(std::move(c)); } }

bool olha(const float* look, const float* limites, size_t n, int32_t* vistas) {
	const float alvo[3] = {look[0], 0, look[1]}, t[3] = {com(alvo, LADO), com(alvo, CIMA), com(alvo, OLHO)}, sx = look[2], sy = look[3], D = look[4]; bool muda = false;
	for (size_t i = 0; i < n; i++) { const float* q = limites + i * 6, longe = 1 - (q[2] - t[2]) / D, x = sx * longe, y = sy * longe; const int32_t v = q[0] - t[0] < x && t[0] - q[3] < x && q[1] - t[1] < y && t[1] - q[4] < y; muda = muda || v != vistas[i]; vistas[i] = v; }
	return muda; }
