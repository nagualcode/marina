#include "base.hpp"
#include <cstdio>
#include <vector>
#include <sys/mman.h>

// ---------- memory ----------
// What a frame makes is laid down in a row and, when the frame is over, the row is simply used again. The few things that something older
// took hold of are first moved to where the kept things live. Nothing is counted and nothing is searched: a frame costs what it keeps.
struct Bloco { char* p; size_t n; };
static const size_t BL = 1 << 18; static std::vector<Bloco> young, kept; static size_t youngi = 0, keptUsed = 0; static char *k_at = nullptr, *k_end = nullptr; static uint8_t gen = 2;
char *y_at = nullptr, *y_end = nullptr; static Raiz* raizes = nullptr; static std::vector<Hd*> old2young, bigs, grey;
static Bloco bloco(size_t n) { n = (n + 65535) & ~size_t(65535); void* p = mmap(nullptr, n, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0); if (p == MAP_FAILED) { fprintf(stderr, "no memory\n"); abort(); } return {(char*)p, n}; }
Raiz::Raiz(Val* q) : p(q), next(raizes) { raizes = this; }
void* y_more(size_t n) { if (young.empty()) { young.push_back(bloco(BL)); youngi = 0; y_at = young[0].p; y_end = y_at + young[0].n; return ynew(n); }
  while (youngi + 1 < young.size()) { youngi++; y_at = young[youngi].p; y_end = y_at + young[youngi].n; if (size_t(y_end - y_at) >= n) return ynew(n); }
  young.push_back(bloco(n > BL ? n : BL)); youngi = young.size() - 1; y_at = young[youngi].p; y_end = y_at + young[youngi].n; return ynew(n); }
static void* knew(size_t n) { n = (n + 7) & ~size_t(7); keptUsed += n; if (size_t(k_end - k_at) < n) { Bloco b = bloco(n > BL * 4 ? n : BL * 4); kept.push_back(b); k_at = b.p; k_end = b.p + b.n; } char* p = k_at; k_at += n; return p; }
static inline void* gnew(uint8_t g, size_t n) { return g ? knew(n) : ynew(n); }
void remember(Hd* h) { if (!h->seen && h->gen != 1) { h->seen = 1; old2young.push_back(h); } }
// long lists live apart, so that growing them does not leave a trail
static const size_t BIG = 4096; static void* bigdup(const void* p, size_t n) { void* q = malloc(n); if (p) memcpy(q, p, n); return q; }
static bool todas = false;       // everything moves (a new place), not only what is young
static inline bool goes(const Hd* h) { return h->gen != 1 && (todas ? h->gen != gen : h->gen == 0); }
static Hd* moved(Hd* h) { if (h->kind == KMOVED) return *(Hd**)(h + 1); Hd* q = nullptr; switch (h->kind) {
    case KARR: { Arr* a = (Arr*)h; Arr* r = (Arr*)knew(sizeof(Arr)); *r = *a; if (!h->big) { r->cap = a->n; r->d = a->n ? (Val*)knew(a->n * 8) : nullptr; if (a->n) memcpy(r->d, a->d, a->n * 8); } q = &r->h; break; }
    case KOBJ: { Obj* a = (Obj*)h; Obj* r = (Obj*)knew(sizeof(Obj)); *r = *a; r->ix = nullptr; r->ixn = 0; r->cap = a->n; if (a->n) { r->v = (Val*)knew(a->n * 8); memcpy(r->v, a->v, a->n * 8); if (!a->shared) { r->k = (Str**)knew(a->n * sizeof(Str*)); memcpy(r->k, a->k, a->n * sizeof(Str*)); } } q = &r->h; break; }
    case KFN: { Fn* a = (Fn*)h; size_t n = sizeof(Fn) + (a->nc ? a->nc - 1 : 0) * 8; Fn* r = (Fn*)knew(n); memcpy((void*)r, (void*)a, n); q = &r->h; break; }
    case KCELL: { Cell* r = (Cell*)knew(sizeof(Cell)); *r = *(Cell*)h; q = &r->h; break; }
    case KTARR: { TArr* a = (TArr*)h; static const uint8_t W[] = {4, 8, 1, 2, 4}; TArr* r = (TArr*)knew(sizeof(TArr)); *r = *a; if (!h->big && a->n) { r->d = knew(size_t(a->n) * W[a->t]); memcpy(r->d, a->d, size_t(a->n) * W[a->t]); } q = &r->h; break; }
    case KMAPA: { Mapa* a = (Mapa*)h; Mapa* r = (Mapa*)knew(sizeof(Mapa)); *r = *a; r->kv = (Val*)knew(a->cap * 16); memcpy(r->kv, a->kv, a->n * 16); r->ix = nullptr; r->ixn = 0; q = &r->h; break; }
    default: fprintf(stderr, "memory: what is this? %d\n", h->kind); abort(); }
  q->gen = gen; q->seen = 0; h->kind = KMOVED; *(Hd**)(h + 1) = q; grey.push_back(q); return q; }
static inline void keep(Val& v) { if (v.b >= (uint64_t(TARR) << 48)) { Hd* h = (Hd*)v.ptr(); if (goes(h)) v = tagged(v.tag(), moved(h)); } else if (todas && v.tag() == TSTR) v.str()->mark = 1; }
static void look(Hd* h) { switch (h->kind) { case KARR: { Arr* a = (Arr*)h; for (uint32_t i = 0; i < a->n; i++) keep(a->d[i]); break; } case KOBJ: { Obj* o = (Obj*)h; for (uint32_t i = 0; i < o->n; i++) { keep(o->v[i]); if (todas) o->k[i]->mark = 1; } break; } case KFN: { Fn* f = (Fn*)h; for (uint32_t i = 0; i < f->nc; i++) keep(f->c[i]); break; } case KCELL: keep(((Cell*)h)->v); break; case KMAPA: { Mapa* m = (Mapa*)h; for (uint32_t i = 0; i < m->n * 2; i++) keep(m->kv[i]); break; } default: break; } }
static void freebig(Hd* h) { free(h->kind == KARR ? (void*)((Arr*)h)->d : ((TArr*)h)->d); }
static void settle() { for (Raiz* r = raizes; r; r = r->next) keep(*r->p); if (!todas) for (Hd* h : old2young) { h->seen = 0; look(h); } old2young.clear(); while (!grey.empty()) { Hd* h = grey.back(); grey.pop_back(); look(h); }
  size_t j = 0; for (size_t i = 0; i < bigs.size(); i++) { Hd* h = bigs[i]; if (h->kind == KMOVED) bigs[j++] = *(Hd**)(h + 1); else if (goes(h)) freebig(h); else bigs[j++] = h; } bigs.resize(j); }
void memory_frame() { settle(); while (young.size() > 24) { munmap(young.back().p, young.back().n); young.pop_back(); } if (!young.empty()) { youngi = 0; y_at = young[0].p; y_end = y_at + young[0].n; } }
static Str* TAB[1 << 14];
void memory_all() { std::vector<Bloco> old; old.swap(kept); k_at = k_end = nullptr; keptUsed = 0; gen = 5 - gen; todas = true; settle(); todas = false; for (Bloco& b : old) munmap(b.p, b.n); memory_frame();
  for (Str*& head : TAB) for (Str** p = &head; *p;) { Str* s = *p; if (!s->fixed && !s->mark) { *p = s->next; free(s); } else { s->mark = 0; p = &s->next; } } }
size_t memory_held() { return keptUsed; }
static void nothing(const char*, Val) {} void (*nota_f)(const char*, Val) = nothing; void nota(const char* w, Val v) { nota_f(w, v); }

// ---------- texts ----------
static uint32_t hashof(const char* s, size_t n) { uint32_t h = 2166136261u; for (size_t i = 0; i < n; i++) h = (h ^ uint8_t(s[i])) * 16777619u; return h ? h : 1; }
void Str::enter() { hash = hashof(s, len); Str*& h = TAB[hash & 16383]; next = h; h = this; }
static int hexd(char c) { return c >= '0' && c <= '9' ? c - '0' : c >= 'a' && c <= 'f' ? c - 'a' + 10 : -1; }
Val strv(const char* s, size_t n) { if (n == 7 && s[0] == '#') { uint32_t c = 0; int i = 1; for (; i < 7; i++) { int d = hexd(s[i]); if (d < 0) break; c = c << 4 | uint32_t(d); } if (i == 7) return cor(c); }
  uint32_t h = hashof(s, n); for (Str* q = TAB[h & 16383]; q; q = q->next) if (q->hash == h && q->len == n && !memcmp(q->s, s, n)) return q->v(); Str* q = (Str*)malloc(sizeof(Str) + n + 1); char* t = (char*)(q + 1); memcpy(t, s, n); t[n] = 0; *q = Str{uint32_t(n), h, t, TAB[h & 16383], -1, 0, 0}; TAB[h & 16383] = q; return q->v(); }
static uint32_t numtext(double x, char* q) { if (x != x) { strcpy(q, "NaN"); return 3; } if (std::isinf(x)) { strcpy(q, x > 0 ? "Infinity" : "-Infinity"); return uint32_t(strlen(q)); } if (x == std::floor(x) && std::fabs(x) < 1e15) return uint32_t(snprintf(q, 40, "%lld", (long long)x)); for (int p = 1; p <= 17; p++) { snprintf(q, 40, "%.*g", p, x); if (strtod(q, nullptr) == x) break; }
  if (char* e = strchr(q, 'e')) { double a = std::fabs(x); if (a >= 1e-6 && a < 1e21) { int dg = 0; for (char* c = q; c < e; c++) if (*c >= '0' && *c <= '9') dg++; int ex = atoi(e + 1); snprintf(q, 40, "%.*f", dg - 1 - ex > 0 ? dg - 1 - ex : 0, x); } } return uint32_t(strlen(q)); }
Texto::Texto(Val v) { if (v.isn()) { s = q; n = numtext(v.d(), q); return; } switch (v.tag()) { case TSTR: s = v.str()->s; n = v.str()->len; return; case TCOR: n = uint32_t(snprintf(q, 40, "#%06x", uint32_t(v.b & 0xffffff))); s = q; return; case TMISC: s = v.b == U.b ? "undefined" : v.b == NIL.b ? "null" : v.b == VERO.b ? "true" : v.b == FALSO.b ? "false" : "pen"; n = uint32_t(strlen(s)); return; } if (v.tag() == TARR) { Val j = m_join(v, U); s = j.tag() == TSTR ? j.str()->s : ""; n = j.tag() == TSTR ? j.str()->len : 0; return; } s = "[object Object]"; n = 15; }
Val j_text(std::initializer_list<Val> L) { char q[512]; std::vector<char> big; size_t n = 0; for (Val v : L) { Texto t(v); if (big.empty() && n + t.n <= sizeof q) { memcpy(q + n, t.s, t.n); n += t.n; } else { if (big.empty()) big.assign(q, q + n); big.insert(big.end(), t.s, t.s + t.n); n = big.size(); } } return strv(big.empty() ? q : big.data(), n); }
Val j_str(Val v) { return v.tag() == TSTR || v.tag() == TCOR ? v : j_text({v}); }
Val j_typeof(Val v) { return strv(v.isn() ? "number" : v.tag() == TSTR || v.tag() == TCOR ? "string" : v.tag() == TFN ? "function" : v.b == U.b ? "undefined" : v.b == VERO.b || v.b == FALSO.b ? "boolean" : "object"); }

// ---------- numbers ----------
double num_(Val v) { if (v.tag() == TMISC) return v.b == VERO.b ? 1 : v.b == FALSO.b ? 0 : v.d(); if (v.tag() == TSTR) { Str* s = v.str(); if (!s->len) return 0; char* e; double x = strtod(s->s, &e); return *e ? NAN : x; } nota("not a number", v); return NAN; }
int32_t i32_(double x) { if (!(x == x) || std::isinf(x)) return 0; double m = std::fmod(std::trunc(x), 4294967296.0); if (m < 0) m += 4294967296.0; return int32_t(uint32_t(m)); }
double j_random() { static uint32_t s = 0x9E3779B9u; s ^= s << 13; s ^= s >> 17; s ^= s << 5; return s / 4294967296.0; }
Val add_(Val a, Val b) { uint32_t p = a.tag(), q = b.tag(); if ((p >= TCOR && p <= TETC) || (q >= TCOR && q <= TETC)) return j_text({a, b}); if (isnull(a)) a = nv(0); if (isnull(b)) b = nv(0); return nv(num(a) + num(b)); }

// ---------- lists ----------
static Arr* newarr(uint32_t n) { Arr* a = (Arr*)ynew(sizeof(Arr)); *a = Arr{{KARR, 0, 0, 0}, n, n, nullptr}; if (n) { if (size_t(n) * 8 > BIG) { a->d = (Val*)malloc(size_t(n) * 8); a->h.big = 1; bigs.push_back(&a->h); } else a->d = (Val*)ynew(n * 8); } return a; }
Val arr(std::initializer_list<Val> L) { uint32_t n = uint32_t(L.size()); Arr* a = (Arr*)ynew(sizeof(Arr) + n * 8); *a = Arr{{KARR, 0, 0, 0}, n, n, (Val*)(a + 1)}; memcpy((void*)a->d, L.begin(), n * 8); return tagged(TARR, a); }
Val arrn(double x) { uint32_t n = uint32_t(x); Arr* a = newarr(n); for (uint32_t i = 0; i < n; i++) a->d[i] = U; return tagged(TARR, a); }
Val arrcopy(const Val* p, uint32_t n) { Arr* a = newarr(n); memcpy((void*)a->d, p, n * 8); return tagged(TARR, a); }
void grow(Arr* a, uint32_t need) { uint32_t c = a->cap * 2 < 4 ? 4 : a->cap * 2; if (c < need) c = need; if (a->h.big) a->d = (Val*)realloc((void*)a->d, size_t(c) * 8); else if (size_t(c) * 8 > BIG) { Val* d = (Val*)malloc(size_t(c) * 8); if (a->n) memcpy((void*)d, a->d, a->n * 8); a->d = d; a->h.big = 1; bigs.push_back(&a->h); } else { Val* d = (Val*)gnew(a->h.gen, c * 8); if (a->n) memcpy((void*)d, a->d, a->n * 8); a->d = d; } a->cap = c; }
Val push_(Val a, Val v) { nota("push on what is not a list", a); (void)v; return U; }
void spread(Val a, Val from) { from = items(from); Arr *q = a.arr(), *r = from.arr(); uint32_t n = r->n; if (q->n + n > q->cap) grow(q, q->n + n); for (uint32_t i = 0; i < n; i++) { q->d[q->n++] = r->d[i]; barrier(q->h, r->d[i]); } }
Val idx_(Val a, double i) { switch (a.tag()) { case TARR: return idx(a, i); case TSTR: { Str* s = a.str(); uint32_t k = uint32_t(i); if (!(i >= 0) || double(k) != i) return U; uint32_t at = 0; for (uint32_t p = 0; p < s->len;) { uint32_t w = uint8_t(s->s[p]) < 0x80 ? 1 : uint8_t(s->s[p]) < 0xE0 ? 2 : uint8_t(s->s[p]) < 0xF0 ? 3 : 4; if (at == k) return strv(s->s + p, w); p += w; at++; } return U; }
    case TCOR: { Texto t(a); return i >= 0 && i < 7 ? strv(t.s + int(i), 1) : U; } case TOBJ: { uint8_t h = 255; Texto t(nv(i)); Val k = strv(t.s, t.n); return get_(a, k.str(), h); }
    case TETC: if (((Hd*)a.ptr())->kind == KTARR) { TArr* q = a.tarr(); uint32_t k = uint32_t(i); if (!(i >= 0) || double(k) != i || k >= q->n) return U; switch (q->t) { case F32: return nv(((float*)q->d)[k]); case F64: return nv(((double*)q->d)[k]); case U8: return nv(((uint8_t*)q->d)[k]); case U16: return nv(((uint16_t*)q->d)[k]); default: return nv(((uint32_t*)q->d)[k]); } } } if (a.tag() == TMISC) nota("reading inside nothing", a); return U; }
static Str* keyof(Val k) { if (k.tag() == TSTR) return k.str(); Texto t(k); Val s = strv(t.s, t.n); if (s.tag() == TSTR) return s.str(); static Str c[4096]; Str* q = &c[(k.b * 2654435761u >> 12) & 4095]; if (!q->s) { char* z = (char*)malloc(8); memcpy(z, t.s, 7); z[7] = 0; *q = Str{7, 0, z, nullptr, -1, 1, 0}; } return q; }
Val idx(Val a, Val i) { if (i.isn()) return idx(a, i.d()); if (a.tag() == TOBJ) { uint8_t h = 255; return get_(a, keyof(i), h); } if (a.tag() == TMISC) nota("reading inside nothing", i); return U; }
Val seti(Val a, double i, Val v) { if (a.tag() == TARR) { Arr* q = a.arr(); if (!(i >= 0)) return v; uint32_t k = uint32_t(i); if (k >= q->n) { if (k >= q->cap) grow(q, k + 1); while (q->n <= k) q->d[q->n++] = U; } q->d[k] = v; barrier(q->h, v); return v; }
  if (a.tag() == TETC && ((Hd*)a.ptr())->kind == KTARR) { TArr* q = a.tarr(); uint32_t k = uint32_t(i); if (!(i >= 0) || k >= q->n) return v; double x = num(v); switch (q->t) { case F32: ((float*)q->d)[k] = float(x); break; case F64: ((double*)q->d)[k] = x; break; case U8: ((uint8_t*)q->d)[k] = uint8_t(i32(x)); break; case U16: ((uint16_t*)q->d)[k] = uint16_t(i32(x)); break; default: ((uint32_t*)q->d)[k] = uint32_t(i32(x)); } return v; }
  if (a.tag() == TOBJ) { uint8_t h = 255; return set_(a, keyof(nv(i)), h, v); } nota("writing inside nothing", a); return v; }
Val seti(Val a, Val i, Val v) { if (i.isn()) return seti(a, i.d(), v); if (a.tag() == TOBJ) { uint8_t h = 255; return set_(a, keyof(i), h, v); } nota("writing inside nothing", a); return v; }
int32_t len_(Val v) { switch (v.tag()) { case TSTR: { Str* s = v.str(); int32_t n = 0; for (uint32_t i = 0; i < s->len; i++) n += (uint8_t(s->s[i]) & 0xC0) != 0x80; return n; } case TCOR: return 7; case TETC: if (((Hd*)v.ptr())->kind == KTARR) return int32_t(v.tarr()->n); } nota("how long is this?", v); return 0; }
Val items(Val v) { if (v.tag() == TARR) return v; Val r = arr0(); if (v.tag() == TSTR || v.tag() == TCOR) { for (int32_t i = 0, n = len(v); i < n; i++) push(r, idx_(v, i)); return r; } if (v.tag() == TETC) { Hd* h = (Hd*)v.ptr(); if (h->kind == KTARR) { for (uint32_t i = 0; i < v.tarr()->n; i++) push(r, idx_(v, i)); return r; } if (h->kind == KMAPA) { Mapa* m = v.mapa(); for (uint32_t i = 0; i < m->n; i++) if (m->kv[i * 2].b != ~0ull) push(r, m->set ? m->kv[i * 2] : arr({m->kv[i * 2], m->kv[i * 2 + 1]})); return r; } } nota("this cannot be walked over", v); return r; }

// ---------- objects ----------
Val obj(Str* const* k, std::initializer_list<Val> L) { uint32_t n = uint32_t(L.size()); Obj* o = (Obj*)ynew(sizeof(Obj) + n * 8); *o = Obj{{KOBJ, 0, 0, 0}, n, n, (Str**)k, (Val*)(o + 1), nullptr, 0, 1}; memcpy((void*)o->v, L.begin(), n * 8); return tagged(TOBJ, o); }
Val objn(Str* const* k, uint32_t n) { Obj* o = (Obj*)ynew(sizeof(Obj) + n * 8); *o = Obj{{KOBJ, 0, 0, 0}, n, n, (Str**)k, (Val*)(o + 1), nullptr, 0, 1}; for (uint32_t i = 0; i < n; i++) o->v[i] = U; return tagged(TOBJ, o); }
Val objcopy(Str* const* k, const Val* p, uint32_t n) { Obj* o = (Obj*)ynew(sizeof(Obj) + n * 8); *o = Obj{{KOBJ, 0, 0, 0}, n, n, (Str**)k, (Val*)(o + 1), nullptr, 0, 1}; memcpy((void*)o->v, p, n * 8); return tagged(TOBJ, o); }
static void index(Obj* o) { uint32_t m = 32; while (m < o->n * 2) m *= 2; o->ix = (uint16_t*)gnew(o->h.gen, m * 2); memset(o->ix, 0xff, m * 2); o->ixn = m; for (uint32_t i = 0; i < o->n; i++) { uint32_t h = uint32_t(uintptr_t(o->k[i]) >> 3) * 2654435761u >> 8 & (m - 1); while (o->ix[h] != 0xffff) h = (h + 1) & (m - 1); o->ix[h] = uint16_t(i); } }
static int find(Obj* o, Str* k) { if (o->n <= 12) { for (uint32_t i = 0; i < o->n; i++) if (o->k[i] == k) return int(i); return -1; } if (!o->ix) index(o); uint32_t m = o->ixn, h = uint32_t(uintptr_t(k) >> 3) * 2654435761u >> 8 & (m - 1); while (o->ix[h] != 0xffff) { if (o->k[o->ix[h]] == k) return o->ix[h]; h = (h + 1) & (m - 1); } return -1; }
Val get_(Val o, Str* k, uint8_t& h) { if (o.tag() == TOBJ) { Obj* q = o.obj(); int i = find(q, k); if (i < 0) return U; if (i < 255) h = uint8_t(i); return q->v[i]; } if (o.tag() == TMISC && o.b != FALSO.b && o.b != VERO.b) nota(k->s, o); return U; }
Val set_(Val o, Str* k, uint8_t& h, Val v) { if (o.tag() != TOBJ) { nota(k->s, o); return v; } Obj* q = o.obj(); int i = find(q, k); if (i < 0) { i = int(q->n); if (q->shared || q->n == q->cap) { uint32_t c = q->n * 2 < 6 ? 6 : q->n * 2; Str** K = (Str**)gnew(q->h.gen, c * sizeof(Str*)); Val* V = (Val*)gnew(q->h.gen, c * 8); if (q->n) { memcpy(K, q->k, q->n * sizeof(Str*)); memcpy((void*)V, q->v, q->n * 8); } q->k = K; q->v = V; q->cap = c; q->shared = 0; } q->k[q->n++] = k; if (q->ix) { if (q->n * 3 > q->ixn * 2) q->ix = nullptr; else { uint32_t m = q->ixn, z = uint32_t(uintptr_t(k) >> 3) * 2654435761u >> 8 & (m - 1); while (q->ix[z] != 0xffff) z = (z + 1) & (m - 1); q->ix[z] = uint16_t(i); } } } if (i < 255) h = uint8_t(i); q->v[i] = v; barrier(q->h, v); return v; }
Val get(Val o, const char* k) { uint8_t h = 255; Val s = strv(k); return s.tag() == TSTR ? get_(o, s.str(), h) : U; } Val set(Val o, const char* k, Val v) { uint8_t h = 255; return set_(o, strv(k).str(), h, v); }
void oput(Val o, Val from) { if (from.tag() != TOBJ) return; Obj* q = from.obj(); uint8_t h = 255; for (uint32_t i = 0; i < q->n; i++) set_(o, q->k[i], h, q->v[i]); }
Val okeys(Val o) { Val r = arr0(); if (o.tag() == TOBJ) { Obj* q = o.obj(); for (uint32_t i = 0; i < q->n; i++) push(r, q->k[i]->len == 7 && q->k[i]->s[0] == '#' ? strv(q->k[i]->s, 7) : q->k[i]->v()); } return r; }
double j_inc(Val o, Str* k, uint8_t& h, int d, bool before) { double x = num(get(o, k, h)); set(o, k, h, nv(x + d)); return before ? x + d : x; } double j_inci(Val o, Val i, int d, bool before) { double x = num(idx(o, i)); seti(o, i, nv(x + d)); return before ? x + d : x; }

// ---------- lists of plain numbers ----------
static const uint8_t W[] = {4, 8, 1, 2, 4};
Val tarr(uint8_t t, double x) { uint32_t n = uint32_t(x); TArr* a = (TArr*)ynew(sizeof(TArr)); size_t b = size_t(n) * W[t]; *a = TArr{{KTARR, 0, 0, 0}, n, t, nullptr}; if (b > BIG) { a->d = calloc(1, b); a->h.big = 1; bigs.push_back(&a->h); } else if (b) { a->d = ynew(b); memset(a->d, 0, b); } return tagged(TETC, a); }
Val tarrof(uint8_t t, Val from) { if (from.isn()) return tarr(t, from.d()); if (from.tag() == TARR) { Arr* a = from.arr(); Val r = tarr(t, a->n); if (t == F32) { float* d = (float*)r.tarr()->d; for (uint32_t i = 0; i < a->n; i++) d[i] = float(num(a->d[i])); } else for (uint32_t i = 0; i < a->n; i++) seti(r, double(i), a->d[i]); return r; } if (from.tag() == TETC && ((Hd*)from.ptr())->kind == KTARR) { TArr* a = from.tarr(); Val r = tarr(t, a->n); if (a->t == t) memcpy(r.tarr()->d, a->d, size_t(a->n) * W[t]); else for (uint32_t i = 0; i < a->n; i++) seti(r, double(i), idx_(from, i)); return r; } nota("a list of numbers from what?", from); return tarr(t, 0); }

// three box blurs, one after the other (boxBlur in land3.js): rows with a running sum, columns with a whole row of running sums at a time
Val j_borra(Val av, double nxd, double nyd, double rd, Val tv) { const int nx = int(nxd), ny = int(nyd), r = int(rd); const double w = 1 / (2 * rd + 1); float* a = (float*)av.tarr()->d; float* tmp = (float*)tv.tarr()->d; std::vector<double> sum((size_t(nx)));
  for (int p = 0; p < 3; p++) { for (int j = 0; j < ny; j++) { const float* o = a + size_t(j) * nx; float* q = tmp + size_t(j) * nx; const double L = o[0], R = o[nx - 1]; double s = L * (r + 1); for (int i = 1; i <= r; i++) s += o[i]; const int m = nx - 1 - r; int i = 0; for (; i <= r; i++) { q[i] = float(s * w); s += o[i + r + 1] - L; } for (; i < m; i++) { q[i] = float(s * w); s += double(o[i + r + 1]) - double(o[i - r]); } for (; i < nx; i++) { q[i] = float(s * w); s += R - o[i - r]; } }
    const float* last = tmp + size_t(ny - 1) * nx; (void)last; for (int i = 0; i < nx; i++) sum[size_t(i)] = double(tmp[i]) * (r + 1); for (int j = 1; j <= r; j++) for (int i = 0; i < nx; i++) sum[size_t(i)] += tmp[size_t(j) * nx + i];
    for (int j = 0; j < ny; j++) { float* o = a + size_t(j) * nx; const float* add = tmp + size_t(j + r + 1 < ny - 1 ? j + r + 1 : ny - 1) * nx; const float* sub = tmp + size_t(j - r > 0 ? j - r : 0) * nx; double* q = sum.data(); for (int i = 0; i < nx; i++) { const double s = q[i]; o[i] = float(s * w); q[i] = s + double(add[i]) - double(sub[i]); } } } return av; }

// ---------- maps: they walk in the order in which things came in ----------
Val newmap() { Mapa* m = (Mapa*)ynew(sizeof(Mapa)); *m = Mapa{{KMAPA, 0, 0, 0}, 0, 0, 0, 0, nullptr, nullptr, 0}; return tagged(TETC, m); } Val newset() { Val v = newmap(); v.mapa()->set = 1; return v; }
static uint32_t mh(Val k) { if (k.isn() && k.d() == 0) k = nv(0); uint64_t x = k.b * 0x9E3779B97F4A7C15ull; return uint32_t(x >> 32); }
static void mindex(Mapa* m) { uint32_t c = 16; while (c < m->n * 2 + 2) c *= 2; m->ix = (uint32_t*)gnew(m->h.gen, c * 4); m->ixn = c; memset(m->ix, 0xff, c * 4); for (uint32_t i = 0; i < m->n; i++) { if (m->kv[i * 2].b == ~0ull) continue; uint32_t h = mh(m->kv[i * 2]) & (c - 1); while (m->ix[h] != ~0u) h = (h + 1) & (c - 1); m->ix[h] = i; } }
static int64_t mfind(Mapa* m, Val k) { if (!m->n) return -1; if (!m->ix) mindex(m); uint32_t c = m->ixn, h = mh(k) & (c - 1); while (m->ix[h] != ~0u) { uint32_t i = m->ix[h]; if (eq(m->kv[i * 2], k)) return i; h = (h + 1) & (c - 1); } return -1; }
static Mapa* mapof(Val m) { if (m.tag() == TETC && ((Hd*)m.ptr())->kind == KMAPA) return m.mapa(); return nullptr; }
Val m_get(Val m, Val k) { Mapa* q = mapof(m); if (!q) { nota("get from what?", m); return U; } int64_t i = mfind(q, k); return i < 0 ? U : q->kv[i * 2 + 1]; }
bool m_has(Val m, Val k) { Mapa* q = mapof(m); if (!q) { nota("has?", m); return false; } return mfind(q, k) >= 0; }
Val m_set(Val m, Val k, Val v) { if (m.tag() == TETC && ((Hd*)m.ptr())->kind == KTARR) { TArr *a = m.tarr(), *b = k.tag() == TETC ? k.tarr() : nullptr; if (b && ((Hd*)b)->kind == KTARR && a->t == b->t) memcpy(a->d, b->d, size_t(b->n < a->n ? b->n : a->n) * W[a->t]); else { Val L = items(k); for (uint32_t i = 0; i < L.arr()->n; i++) seti(m, double(i), L.arr()->d[i]); } return m; }
  Mapa* q = mapof(m); if (!q) { nota("set in what?", m); return m; } int64_t i = mfind(q, k); if (i < 0) { if (q->n == q->cap) { uint32_t c = q->cap ? q->cap * 2 : 8; Val* d = (Val*)gnew(q->h.gen, size_t(c) * 16); if (q->n) memcpy((void*)d, q->kv, size_t(q->n) * 16); q->kv = d; q->cap = c; } i = q->n++; q->live++; q->kv[i * 2] = k; if (q->ix && q->n * 2 <= q->ixn) { uint32_t c = q->ixn, h = mh(k) & (c - 1); while (q->ix[h] != ~0u) h = (h + 1) & (c - 1); q->ix[h] = uint32_t(i); } else q->ix = nullptr; } q->kv[i * 2 + 1] = v; barrier(q->h, k); barrier(q->h, v); return m; }
Val m_add(Val m, Val k) { return m_set(m, k, U); }
Val m_delete(Val m, Val k) { Mapa* q = mapof(m); int64_t i = q ? mfind(q, k) : -1; if (i < 0) return FALSO; q->live--; uint32_t c = q->ixn, h = mh(k) & (c - 1); while (q->ix[h] != uint32_t(i)) h = (h + 1) & (c - 1); q->kv[i * 2] = Val{~0ull}; q->kv[i * 2 + 1] = U; return VERO; }
Val m_keys(Val m) { Mapa* q = mapof(m); Val r = arr0(); if (q) for (uint32_t i = 0; i < q->n; i++) if (q->kv[i * 2].b != ~0ull) push(r, q->kv[i * 2]); return r; }

// ---------- functions ----------
Val clo(Code f, std::initializer_list<Val> C) { uint32_t n = uint32_t(C.size()); Fn* q = (Fn*)ynew(sizeof(Fn) + n * 8); q->h = Hd{KFN, 0, 0, 0}; q->nc = n; q->f = f; memcpy((void*)q->c, C.begin(), n * 8); return tagged(TFN, q); }
Val nofn(Val f) { nota("this is not a function", f); return U; }
void Buf::more(uint32_t need) { uint32_t k = cap * 2 < need ? need * 2 : cap * 2; Val* e = (Val*)ynew(k * 8); memcpy((void*)e, d, c * 8); d = e; cap = k; }
void Buf::all(Val v) { v = items(v); Arr* a = v.arr(); if (c + a->n > cap) more(c + a->n); memcpy((void*)(d + c), a->d, a->n * 8); c += a->n; }
Val callb(Val f, const Buf& b) { if (f.tag() != TFN) return nofn(f); return f.fn()->f(f.fn(), b.d, int(b.c)); }
double bm_max(const Buf& b) { double m = -INFINITY; for (uint32_t i = 0; i < b.c; i++) m = jmax(m, num(b.d[i])); return m; } double bm_min(const Buf& b) { double m = INFINITY; for (uint32_t i = 0; i < b.c; i++) m = jmin(m, num(b.d[i])); return m; } double bm_hypot(const Buf& b) { double s = 0; for (uint32_t i = 0; i < b.c; i++) { double x = num(b.d[i]); s += x * x; } return std::sqrt(s); }
void pushall(Val a, const Buf& b) { for (uint32_t i = 0; i < b.c; i++) push(a, b.d[i]); }

// ---------- what texts and lists know how to do ----------
static uint32_t at0(double i, uint32_t n, double def) { if (undef(i)) i = def; if (i < 0) i += n; if (i < 0) i = 0; if (i > n) i = n; return uint32_t(i); }
Val m_slice(Val a, double i, double j) { if (a.tag() == TARR) { uint32_t n = a.arr()->n, p = at0(i, n, 0), q = at0(j, n, n); return arrcopy(a.arr()->d + p, q > p ? q - p : 0); } if (a.tag() == TSTR || a.tag() == TCOR) { Texto t(a); uint32_t p = at0(i, t.n, 0), q = at0(j, t.n, t.n); return strv(t.s + p, q > p ? q - p : 0); } if (a.tag() == TETC && ((Hd*)a.ptr())->kind == KTARR) { TArr* s = a.tarr(); uint32_t p = at0(i, s->n, 0), q = at0(j, s->n, s->n), n = q > p ? q - p : 0; Val r = tarr(s->t, n); if (n) memcpy(r.tarr()->d, (char*)s->d + size_t(p) * W[s->t], size_t(n) * W[s->t]); return r; } nota("slice of what?", a); return U; }
int32_t m_indexOf(Val a, Val x) { if (a.tag() == TARR) { for (uint32_t i = 0; i < a.arr()->n; i++) if (eq(a.arr()->d[i], x)) return int32_t(i); return -1; } Texto s(a), t(x); for (uint32_t i = 0; i + t.n <= s.n; i++) if (!memcmp(s.s + i, t.s, t.n)) return int32_t(i); return -1; }
bool m_includes(Val a, Val x) { return m_indexOf(a, x) >= 0; }
Val m_reverse(Val a) { Arr* q = a.arr(); for (uint32_t i = 0, j = q->n; i + 1 < j; i++) { j--; Val t = q->d[i]; q->d[i] = q->d[j]; q->d[j] = t; } return a; }
Val m_padStart(Val a, double n, Val c) { Texto t(a), z(undef(c) ? strv(" ") : c); if (t.n >= n || !z.n) return j_str(a); std::vector<char> q; uint32_t k = uint32_t(n) - t.n; for (uint32_t i = 0; i < k; i++) q.push_back(z.s[i % z.n]); q.insert(q.end(), t.s, t.s + t.n); return strv(q.data(), q.size()); }
static Val cased(Val a, bool up) { Texto t(a); std::vector<char> q(t.s, t.s + t.n); for (char& c : q) { if (up && c >= 'a' && c <= 'z') c = char(c - 32); if (!up && c >= 'A' && c <= 'Z') c = char(c + 32); } return strv(q.data(), q.size()); }
Val m_toUpperCase(Val a) { return cased(a, true); } Val m_toLowerCase(Val a) { return cased(a, false); }
Val m_toString(Val a, double base) { if (a.isn() && base == 16) { char q[24]; double x = a.d(); int n = snprintf(q, 24, x < 0 ? "-%llx" : "%llx", (unsigned long long)std::fabs(x)); return strv(q, size_t(n)); } return j_str(a); }
Val m_join(Val a, Val by) { Texto z(undef(by) ? strv(",") : by); std::vector<char> q; Arr* s = a.arr(); for (uint32_t i = 0; i < s->n; i++) { if (i) q.insert(q.end(), z.s, z.s + z.n); if (nil(s->d[i])) continue; Texto t(s->d[i]); q.insert(q.end(), t.s, t.s + t.n); } return strv(q.data(), q.size()); }
Val m_unshift(Val a, Val v) { Arr* q = a.arr(); push(a, v); memmove((void*)(q->d + 1), q->d, (q->n - 1) * 8); q->d[0] = v; return U; }
Val m_fill(Val a, Val v) { if (a.tag() == TARR) { Arr* q = a.arr(); for (uint32_t i = 0; i < q->n; i++) q->d[i] = v; barrier(q->h, v); } else if (a.tag() == TETC) { TArr* q = a.tarr(); double x = num(v); if (x == 0) memset(q->d, 0, size_t(q->n) * W[q->t]); else for (uint32_t i = 0; i < q->n; i++) seti(a, double(i), v); } return a; }
Val m_concat(Val a, const Buf& b) { Val r = arr0(); spread(r, a); for (uint32_t i = 0; i < b.c; i++) if (b.d[i].tag() == TARR) spread(r, b.d[i]); else push(r, b.d[i]); return r; }
Val m_pop(Val a) { if (a.tag() != TARR || !a.arr()->n) return U; return a.arr()->d[--a.arr()->n]; }

// ---------- colours ----------
static uint32_t rgbof(Val c, double* q) { if (c.tag() == TCOR) { uint32_t v = uint32_t(c.b); q[0] = v >> 16 & 255; q[1] = v >> 8 & 255; q[2] = v & 255; return 1; } if (c.tag() == TARR) { for (int i = 0; i < 3; i++) q[i] = num(idx(c, int32_t(i))); return 1; } if (c.tag() == TSTR && c.str()->len) { uint32_t v = 0; for (const char* s = c.str()->s + 1; *s; s++) { int d = hexd(*s >= 'A' && *s <= 'F' ? char(*s + 32) : *s); if (d < 0) break; v = v << 4 | uint32_t(d); } q[0] = v >> 16 & 255; q[1] = v >> 8 & 255; q[2] = v & 255; return 1; } nota("a colour?", c); q[0] = q[1] = q[2] = 0; return 0; }
Val j_rgb(Val c) { if (c.tag() == TARR) return c; double q[3]; rgbof(c, q); return arr({nv(q[0]), nv(q[1]), nv(q[2])}); }
static inline uint32_t b8(double v) { v = jround(v); return v > 255 ? 255 : v > 0 ? uint32_t(v) : 0; }
Val j_hex(Val a) { return cor(b8(num(idx(a, 0))) << 16 | b8(num(idx(a, 1))) << 8 | b8(num(idx(a, 2)))); }
Val j_blend(Val a, Val b, double t) { double p[3], q[3]; rgbof(a, p); rgbof(b, q); return cor(b8(p[0] + (q[0] - p[0]) * t) << 16 | b8(p[1] + (q[1] - p[1]) * t) << 8 | b8(p[2] + (q[2] - p[2]) * t)); }
Val j_mix(Val a, Val b, double t) { return a.tag() == TARR || b.tag() == TARR ? j_blend(a, b, t) : j_blend(a, b, jround(t * 512) / 512); }
Val j_shade(Val c, double k) { return k < 1 ? j_mix(c, cor(0x3a2230), 1 - k) : j_mix(c, cor(0xffffff), k - 1); }
Val j_rgba(Val c, double a) { double q[3]; rgbof(c, q); return j_text({strv("rgba("), nv(q[0]), strv(","), nv(q[1]), strv(","), nv(q[2]), strv(","), nv(a), strv(")")}); }
static double lin(double v) { return std::pow(v / 255, 2.2); } static float LT[256]; static bool lt = false;
void corlin(Val c, float* o) { if (!lt) { for (int i = 0; i < 256; i++) LT[i] = float(lin(i)); lt = true; } if (c.tag() == TCOR) { uint32_t v = uint32_t(c.b); o[0] = LT[v >> 16 & 255]; o[1] = LT[v >> 8 & 255]; o[2] = LT[v & 255]; return; }
  if (c.tag() == TSTR) { Str* s = c.str(); if (s->s[0] == 'r') { const char* p = s->s; int i = 0; while (*p && i < 3) { if ((*p >= '0' && *p <= '9') || *p == '.') { char* e; o[i++] = float(lin(strtod(p, &e))); p = e; } else p++; } return; } if (s->len == 4) { char q[8] = {'#', s->s[1], s->s[1], s->s[2], s->s[2], s->s[3], s->s[3], 0}; double v[3]; rgbof(m_toLowerCase(strv(q, 7)), v); for (int i = 0; i < 3; i++) o[i] = LT[int(v[i])]; return; } }
  double v[3]; rgbof(c, v); for (int i = 0; i < 3; i++) o[i] = float(lin(v[i])); }
Val j_col(Val c) { if (c.tag() == TCOR) { uint32_t v = uint32_t(c.b); return arr({nv(lin(v >> 16 & 255)), nv(lin(v >> 8 & 255)), nv(lin(v & 255))}); } float o[3]; corlin(c, o); return arr({nv(o[0]), nv(o[1]), nv(o[2])}); }
