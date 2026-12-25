#include "celas.hpp"
#include <algorithm>
#include <map>
#include <tuple>
// the camera's own axes, in the engine's (x, up, z): to the right, up, towards the eye (ArtStage.EYE)
static const float LADO[3] = {.70710678f, 0, -.70710678f}, CIMA[3] = {-.44194174f, .78062475f, -.44194174f}, OLHO[3] = {.55198005f, .625f, .55198005f};
static const float BEIRA = .186f, BEIRA_VENTO = .5f;        // how far aside the camera sees at the edge of the widest screen (1 / 5.6: ArtStage.aim) and a little more; the same for what the wind bends
static const float LARGURA = 4, ALTURA = 5;                 // of a cell, in tiles of the screen
static const long LEVE = 700;                               // triangles under which a cell joins a neighbour
static const float LADRILHO = 3;                            // no side of a triangle is longer than this, in tiles: the light is worked out at the corners and carried to the dots in between
static const uint64_t F_VERTEX = 1, F_NORMAL = 2, F_TANGENT = 4, F_COLOR = 8, F_CUSTOM0 = 1 << 6, F_CUSTOM1 = 1 << 7, F_CUSTOM2 = 1 << 8, F_INDEX = 1 << 12, F_VERSAO = 1ull << 35, C_UNORM8 = 0, C_HALF4 = 3, C_FLOAT4 = 7;
static inline float com(const float* a, const float* b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }
template <class T> static inline void poe(std::vector<uint8_t>& o, T v) { size_t n = o.size(); o.resize(n + sizeof(T)); memcpy(o.data() + n, &v, sizeof(T)); }

struct Peca { const Linha* L; float c[3], r; };             // one thing: where its middle is on the camera's axes, how far it goes
struct Monte { std::vector<int> I; long peso = 0; int mat = 0; float de[2] = {1e9f, 1e9f}, ate[2] = {-1e9f, -1e9f}; };        // the things of a cell

// The points of a cell in three heaps: those that its lightest cut needs come first, those only the finest one has come last (some cards work out
// every point between the first and the last that a cut asks for)
struct Balde { std::vector<float> p; std::vector<uint32_t> n; std::vector<uint8_t> a; void limpa() { p.clear(); n.clear(); a.clear(); } uint32_t quantos() const { return uint32_t(n.size()); } };

// cuts in two every side that is too long (both triangles that share it cut it at the same place), until there is none
struct Corte { std::map<std::pair<uint32_t, uint32_t>, uint32_t> meio; };
static void reparte(std::vector<uint32_t>& T, std::vector<float>& w, std::vector<float>& p, std::vector<float>& n, Corte& C) {
	auto longo = [&](uint32_t a, uint32_t b) { float d = 0; for (int e = 0; e < 3; e++) { const float x = w[size_t(a) * 3 + size_t(e)] - w[size_t(b) * 3 + size_t(e)]; d += x * x; } return d > LADRILHO * LADRILHO; };
	auto entre = [&](uint32_t a, uint32_t b) { auto k = std::make_pair(std::min(a, b), std::max(a, b)); auto it = C.meio.find(k); if (it != C.meio.end()) return it->second; const uint32_t m = uint32_t(w.size() / 3); float l = 0, q[3]; for (size_t e = 0; e < 3; e++) { w.push_back((w[a * 3 + e] + w[b * 3 + e]) / 2); p.push_back((p[a * 3 + e] + p[b * 3 + e]) / 2); q[e] = n[a * 3 + e] + n[b * 3 + e]; l += q[e] * q[e]; } l = l > 1e-12f ? 1 / std::sqrt(l) : 0; for (float x : q) n.push_back(x * l); C.meio[k] = m; return m; };
	for (bool mais = true; mais;) { mais = false; std::vector<uint32_t> O; O.reserve(T.size()); auto tri = [&](uint32_t a, uint32_t b, uint32_t c) { O.push_back(a); O.push_back(b); O.push_back(c); };
		for (size_t t = 0; t < T.size(); t += 3) { uint32_t a = T[t], b = T[t + 1], c = T[t + 2]; bool x = longo(a, b), y = longo(b, c), z = longo(c, a); const int k = x + y + z; if (!k) { tri(a, b, c); continue; } mais = true;
			if (k == 3) { const uint32_t ab = entre(a, b), bc = entre(b, c), ca = entre(c, a); tri(a, ab, ca); tri(ab, b, bc); tri(ca, bc, c); tri(ab, bc, ca); continue; }
			if (k == 1) { while (!x) { const uint32_t o = a; a = b; b = c; c = o; const bool u = x; x = y; y = z; z = u; } const uint32_t ab = entre(a, b); tri(a, ab, c); tri(ab, b, c); continue; }
			while (z) { const uint32_t o = a; a = b; b = c; c = o; const bool u = x; x = y; y = z; z = u; } const uint32_t ab = entre(a, b), bc = entre(b, c); tri(ab, b, bc); tri(a, ab, c); tri(ab, bc, c); }
		T.swap(O); } }

static void cela(const std::vector<Peca>& P, Monte& M, const std::string& quando, const double* fino, std::vector<Cela>& out) {
	const int mat = M.mat; const bool pele = mat != 0, longo = mat == 2;
	std::stable_sort(M.I.begin(), M.I.end(), [&](int a, int b) { return mat == 3 ? P[size_t(a)].c[2] < P[size_t(b)].c[2] : P[size_t(a)].c[2] > P[size_t(b)].c[2]; });        // near ones first; glass from far to near
	static thread_local Balde B[3]; static thread_local std::vector<uint32_t> T[3], onde; static thread_local std::vector<float> p, n, w; static thread_local std::vector<uint32_t> frente; for (int e = 0; e < 3; e++) { B[e].limpa(); T[e].clear(); }
	Cela C; C.quando = quando; C.material = mat;
	for (int i : M.I) {
		const Linha& L = *P[size_t(i)].L; const Forma& f = formas[size_t(L.k)]; const size_t nv = size_t(f.nv); const float* m = L.m; const bool avesso = volume(m) < 0, vento = L.balanco != 0 && !L.vidro; const double r = raio(L); dobra(f, L.t, p, n);
		w.resize(nv * 3); for (size_t v = 0; v < nv; v++) { const float* a = &p[v * 3]; w[v * 3] = m[0] * a[0] + m[1] * a[1] + m[2] * a[2] + m[3]; w[v * 3 + 1] = m[8] * a[0] + m[9] * a[1] + m[10] * a[2] + m[11]; w[v * 3 + 2] = m[4] * a[0] + m[5] * a[1] + m[6] * a[2] + m[7]; }
		// its colours and the like, the same at all of its points
		const float vira = avesso ? -1.f : 1.f, co[9] = {(m[5] * m[10] - m[6] * m[9]) * vira, (m[6] * m[8] - m[4] * m[10]) * vira, (m[4] * m[9] - m[5] * m[8]) * vira, (m[9] * m[2] - m[10] * m[1]) * vira, (m[10] * m[0] - m[8] * m[2]) * vira, (m[8] * m[1] - m[9] * m[0]) * vira, (m[1] * m[6] - m[2] * m[5]) * vira, (m[2] * m[4] - m[0] * m[6]) * vira, (m[0] * m[5] - m[1] * m[4]) * vira};
		auto tinta = [](float x) { return byte1(std::sqrt(x > 0 ? x : 0)); }; const uint8_t cor[4] = {tinta(L.cor[0]), tinta(L.cor[1]), tinta(L.cor[2]), byte1(L.brilho)}, duas[4] = {tinta(L.t[0]), tinta(L.t[1]), tinta(L.t[2]), cor[3]};
		const float em = L.em < 0 ? 0 : L.em > 4 ? 4 : L.em, forca = vento ? std::min(std::fabs(L.balanco), 4.f) : 0; uint8_t K[4] = {byte1(std::sqrt(em) / 2), byte1(int(L.pat + .5f) / 15.), byte1(L.vidro ? L.alfa : 1.), 0};
		const float a2 = std::max(m[0] * m[0] + m[4] * m[4] + m[8] * m[8], 1e-6f), r0 = m[0] / a2, r1 = m[4] / a2, ang = std::atan2(r1, r0), rl = std::sqrt(r0 * r0 + r1 * r1);
		if (vento) C.vento = std::max(C.vento, forca);
		// the triangles that may be seen, of each cut, the lightest first: a point belongs to the first one that asks for it
		const float beira = vento ? BEIRA_VENTO : BEIRA; int antes = -1; frente.clear(); onde.assign(nv, ~0u); Corte corte; const bool grande = P[size_t(i)].r > LADRILHO / 2;
		for (int e = 2; e >= 0; e--) {
			const int k = e && !(f.tipo == 0 && r < .08) ? cortada(L.k, r, fino[e]) : L.k;        // (small balls stay as they are: eyes come out of a head by a hair)
			if (k != antes) { antes = k; frente.clear(); const std::vector<uint16_t>& Q = k == L.k ? f.I : no_mesmo_molde(L.k, k); for (size_t t = 0; t < Q.size(); t += 3) {
				const uint16_t ia = Q[t], ib = Q[t + (avesso ? 2 : 1)], ic = Q[t + (avesso ? 1 : 2)]; const float *a = &w[size_t(ia) * 3], *b = &w[size_t(ib) * 3], *c = &w[size_t(ic) * 3], u[3] = {b[0] - a[0], b[1] - a[1], b[2] - a[2]}, v[3] = {c[0] - a[0], c[1] - a[1], c[2] - a[2]}, N[3] = {u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]};
				if (beira * (std::fabs(com(N, LADO)) + std::fabs(com(N, CIMA))) - com(N, OLHO) <= 0) continue; frente.push_back(ia); frente.push_back(ib); frente.push_back(ic); }
				if (grande) { reparte(frente, w, p, n, corte); onde.resize(w.size() / 3, ~0u); } }
			for (uint32_t v : frente) { uint32_t& o = onde[v]; if (o == ~0u) { Balde& b = B[e]; o = uint32_t(e) << 30 | b.quantos(); const float *x = &w[size_t(v) * 3], *a = &p[size_t(v) * 3], *q = &n[size_t(v) * 3]; b.p.insert(b.p.end(), x, x + 3); for (int j = 0; j < 3; j++) { C.lo[j] = std::min(C.lo[j], x[j]); C.hi[j] = std::max(C.hi[j], x[j]); }
					const float s[3] = {com(x, LADO), com(x, CIMA), com(x, OLHO)}; for (int j = 0; j < 3; j++) { C.de[j] = std::min(C.de[j], s[j]); C.ate[j] = std::max(C.ate[j], s[j]); }
					b.n.push_back(octa(com(co, q), com(co + 6, q), com(co + 3, q))); const uint8_t* c = f.tipo == 0 && v < nv && f.P[size_t(v) * 4 + 3] > .5f ? duas : cor; b.a.insert(b.a.end(), c, c + 4); K[3] = forca == 0 ? 0 : byte1(std::sqrt((L.balanco > 0 ? forca : forca * a[2] * a[2]) / 4)); b.a.insert(b.a.end(), K, K + 4);
					if (pele) { if (longo) { poe<float>(b.a, a[0]); poe<float>(b.a, a[1]); poe<float>(b.a, a[2]); poe<float>(b.a, ang); } else { poe(b.a, meio(a[0])); poe(b.a, meio(a[1])); poe(b.a, meio(a[2])); poe(b.a, meio(ang)); } poe(b.a, meio(L.t[0])); poe(b.a, meio(L.t[1])); poe(b.a, meio(L.t[2])); poe(b.a, meio(rl)); } }
				T[e].push_back(o); } } }
	if (T[0].empty()) return;
	// the heaps one after the other, and the triangles told where each point ended up
	C.nv = B[0].quantos() + B[1].quantos() + B[2].quantos(); C.ni = uint32_t(T[0].size()); C.formato = F_VERSAO | F_VERTEX | F_NORMAL | F_TANGENT | F_COLOR | F_CUSTOM0 | F_INDEX | (C_UNORM8 << 13); if (pele) C.formato |= F_CUSTOM1 | F_CUSTOM2 | ((longo ? C_FLOAT4 : C_HALF4) << 16) | (C_HALF4 << 19);
	const uint32_t base[3] = {B[2].quantos() + B[1].quantos(), B[2].quantos(), 0}; C.v.resize(size_t(C.nv) * 20); C.a.reserve(size_t(C.nv) * (8 + (pele ? (longo ? 24u : 16u) : 0u))); uint8_t *V = C.v.data(), *N = V + size_t(C.nv) * 12;
	for (int e = 2; e >= 0; e--) { const Balde& b = B[e]; if (!b.quantos()) continue; memcpy(V + size_t(base[e]) * 12, b.p.data(), b.p.size() * 4); for (uint32_t j = 0; j < b.quantos(); j++) { const uint32_t q[2] = {b.n[j], 0xFFFF7FFFu}; memcpy(N + size_t(base[e] + j) * 8, q, 8); } C.a.insert(C.a.end(), b.a.begin(), b.a.end()); }
	for (int e = 0; e < 3; e++) for (uint32_t& o : T[e]) o = base[o >> 30] + (o & 0x3FFFFFFFu);
	junta(C.i, T[0], C.nv); size_t ultimo = T[0].size(); for (int e = 1; e < 3; e++) if (T[e].size() * 5 < ultimo * 4) { C.menos.emplace_back(float(fino[e]), std::vector<uint8_t>()); junta(C.menos.back().second, T[e], C.nv); ultimo = T[e].size(); }
	out.push_back(std::move(C)); }

void celas(const Linha* L, size_t n, const std::string& quando, bool paredes, double ponto, std::vector<Cela>& out) {
	std::vector<Peca> P; P.reserve(n); std::map<std::tuple<int, int, int>, Monte> G;
	for (size_t i = 0; i < n; i++) { const double det = volume(L[i].m), r = raio(L[i]); if (!(det > 1e-15 || det < -1e-15) || !(r < 1e6)) continue;
		Bola b[2]; bolas(L[i], b); const float c[3] = {(b[0].x + b[1].x) / 2, (b[0].z + b[1].z) / 2, (b[0].y + b[1].y) / 2}, d[3] = {b[1].x - b[0].x, b[1].z - b[0].z, b[1].y - b[0].y}; Peca p{&L[i], {com(c, LADO), com(c, CIMA), com(c, OLHO)}, std::max(b[0].r, b[1].r) + std::sqrt(com(d, d)) / 2};
		const int mat = mat_de(L[i], paredes); Monte& m = G[std::make_tuple(mat, int(std::floor(p.c[0] / LARGURA)), int(std::floor(p.c[1] / ALTURA)))]; m.mat = mat; m.I.push_back(int(P.size())); m.peso += formas[size_t(L[i].k)].ni / 3; for (int a = 0; a < 2; a++) { m.de[a] = std::min(m.de[a], p.c[a] - p.r); m.ate[a] = std::max(m.ate[a], p.c[a] + p.r); } P.push_back(p); }
	std::vector<Monte> M; for (auto& g : G) M.push_back(std::move(g.second));
	// a cell with next to nothing in it is not worth a drawing of its own: it goes with the neighbour that grows the least
	for (size_t i = 0; i < M.size();) { if (M[i].peso >= LEVE) { i++; continue; } size_t com_quem = M.size(); float menor = 1e9f; for (size_t j = 0; j < M.size(); j++) { if (j == i || M[j].mat != M[i].mat) continue; float t[2]; for (int a = 0; a < 2; a++) t[a] = std::max(M[i].ate[a], M[j].ate[a]) - std::min(M[i].de[a], M[j].de[a]); if (t[0] > LARGURA * 2.2f || t[1] > ALTURA * 2.2f) continue; const float a = t[0] * t[1]; if (a < menor) { menor = a; com_quem = j; } }
		if (com_quem == M.size()) { i++; continue; } Monte &a = M[com_quem], &b = M[i]; a.I.insert(a.I.end(), b.I.begin(), b.I.end()); a.peso += b.peso; for (int e = 0; e < 2; e++) { a.de[e] = std::min(a.de[e], b.de[e]); a.ate[e] = std::max(a.ate[e], b.ate[e]); } M.erase(M.begin() + long(i)); if (com_quem < i) i = com_quem; }
	const double fino[3] = {0, ponto / .6, ponto / .36};          // seen from as far as one can go everything is a third of its usual size
	for (Monte& m : M) cela(P, m, quando, fino, out); }

bool olha(const float* look, const float* limites, size_t n, int32_t* vistas) {
	const float alvo[3] = {look[0], 0, look[1]}, t[3] = {com(alvo, LADO), com(alvo, CIMA), com(alvo, OLHO)}, sx = look[2], sy = look[3], D = look[4]; bool muda = false;
	for (size_t i = 0; i < n; i++) { const float* q = limites + i * 6, longe = 1 - (q[2] - t[2]) / D, x = sx * longe, y = sy * longe; const int32_t v = q[0] - t[0] < x && t[0] - q[3] < x && q[1] - t[1] < y && t[1] - q[4] < y; muda = muda || v != vistas[i]; vistas[i] = v; }
	return muda; }
