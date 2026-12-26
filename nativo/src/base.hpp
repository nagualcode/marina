// What the converted drawing code stands on: values of any kind in eight bytes, texts, lists, objects and functions,
// and a memory that forgets by itself what each frame made (see "memory" in base.cpp). No exceptions, no RTTI, no library.
#pragma once
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <initializer_list>
#define LIKELY(x) __builtin_expect(!!(x), 1)
#define UNLIKELY(x) __builtin_expect(!!(x), 0)
#define NOINLINE __attribute__((noinline))

struct Str; struct Arr; struct Obj; struct Fn; struct Cell; struct TArr; struct Mapa;
// A number is itself; everything else hides in the numbers that are not numbers (the upper sixteen bits tell what it is).
// A colour written "#rrggbb" is a text for the drawings, but here it is only its three bytes.
enum : uint32_t { TMISC = 0xFFF9, TCOR = 0xFFFA, TSTR = 0xFFFB, TARR = 0xFFFC, TOBJ = 0xFFFD, TFN = 0xFFFE, TETC = 0xFFFF };
struct Val { uint64_t b;
  double d() const { double x; memcpy(&x, &b, 8); return x; }
  bool isn() const { return b < (uint64_t(TMISC) << 48); }
  uint32_t tag() const { return uint32_t(b >> 48); }
  void* ptr() const { return (void*)(uintptr_t)(b & 0xFFFFFFFFFFFFull); }
  Arr* arr() const { return (Arr*)ptr(); } Obj* obj() const { return (Obj*)ptr(); } Str* str() const { return (Str*)ptr(); } Fn* fn() const { return (Fn*)ptr(); }
  Cell* cell() const { return (Cell*)ptr(); } TArr* tarr() const { return (TArr*)ptr(); } Mapa* mapa() const { return (Mapa*)ptr(); } };
static inline Val tagged(uint32_t t, const void* p) { return Val{(uint64_t(t) << 48) | uint64_t(uintptr_t(p))}; }
static constexpr Val U{0xFFF9000000000001ull}, NIL{0xFFF9000000000002ull}, FALSO{0xFFF9000000000003ull}, VERO{0xFFF9000000000004ull}, PENV{0xFFF9000000000005ull};
static inline uint64_t bits(double x) { uint64_t b; memcpy(&b, &x, 8); return b; }
static inline double fromb(uint64_t b) { double x; memcpy(&x, &b, 8); return x; }
#define UN fromb(U.b)
#define NN fromb(NIL.b)
static inline Val nv(double x) { return Val{bits(x)}; }
static inline Val iv(int32_t x) { return nv(double(x)); }
static inline Val bv(bool x) { return x ? VERO : FALSO; }
static inline Val cor(uint32_t c) { return Val{(uint64_t(TCOR) << 48) | c}; }

// ---------- texts: each one exists only once, so that comparing two of them is comparing where they are ----------
struct Str { uint32_t len, hash; const char* s; Str* next; int32_t mould; uint8_t fixed, mark; Val v() const { return tagged(TSTR, this); } void enter(); };
constexpr uint32_t clen(const char* s) { return *s ? 1 + clen(s + 1) : 0; }
constexpr Str txt(const char* s) { return Str{uint32_t(__builtin_strlen(s)), 0, s, nullptr, -1, 1, 0}; }
Val strv(const char* s, size_t n); static inline Val strv(const char* s) { return strv(s, strlen(s)); }
struct Texto { char q[40]; const char* s; uint32_t n; Texto(Val v); }; // any value as text, to look at

// ---------- things kept in memory ----------
enum : uint8_t { KARR = 1, KOBJ, KFN, KCELL, KTARR, KMAPA, KMOVED = 99 };
struct Hd { uint8_t kind, gen, seen, big; };      // gen: 0 made in this frame, 1 never moves, 2 and 3 kept
struct Arr { Hd h; uint32_t n, cap; Val* d; };
struct Obj { Hd h; uint32_t n, cap; Str** k; Val* v; uint16_t* ix; uint32_t ixn; uint32_t shared; };
typedef Val (*Code)(Fn*, const Val*, int);
struct Fn { Hd h; uint32_t nc; Code f; Val c[1]; };
struct Cell { Hd h; Val v; };
enum : uint8_t { F32, F64, U8, U16, U32 };
struct TArr { Hd h; uint32_t n; uint8_t t; void* d; };
struct Mapa { Hd h; uint32_t n, cap, live; uint8_t set; Val* kv; uint32_t* ix; uint32_t ixn; };
constexpr Fn fixo(Code f) { return Fn{{KFN, 1, 0, 0}, 0, f, {U}}; }
struct Raiz { Val* p; Raiz* next; Raiz(Val* q); };     // a place outside from which things are held
extern char *y_at, *y_end; void* y_more(size_t n);
static inline void* ynew(size_t n) { n = (n + 7) & ~size_t(7); char* p = y_at; if (LIKELY(size_t(y_end - p) >= n)) { y_at = p + n; return p; } return y_more(n); }
void remember(Hd* h);
static inline void barrier(Hd& h, Val v) { if (UNLIKELY(h.gen != 0) && v.b >= (uint64_t(TARR) << 48) && ((Hd*)v.ptr())->gen == 0) remember(&h); }
void memory_frame(); void memory_all(); size_t memory_held();   // only between one call and another: nothing of the drawings may be running
void nota(const char* what, Val v = U);                         // something the page would have complained about

// ---------- numbers ----------
NOINLINE double num_(Val v); static inline double num(Val v) { return LIKELY(v.isn()) ? v.d() : num_(v); }
static inline bool tru(double x) { return x < 0 || x > 0; } static inline bool tru(bool b) { return b; }
static inline bool tru(Val v) { if (v.isn()) return tru(v.d()); if (v.tag() == TMISC) return v.b == VERO.b || v.b == PENV.b; if (v.tag() == TSTR) return v.str()->len != 0; return true; }
static inline bool undef(Val v) { return v.b == U.b; } static inline bool undef(double x) { return bits(x) == U.b; }
static inline bool isnull(Val v) { return v.b == NIL.b; } static inline bool isnull(double x) { return bits(x) == NIL.b; }
static inline bool nil(Val v) { return v.b - U.b <= 1; } static inline bool nil(double x) { return bits(x) - U.b <= 1; }
static inline bool is(Val a, Val b) { return a.b == b.b; } static inline bool isn(Val a, double x) { return a.isn() && a.d() == x; }
static inline bool eq(Val a, Val b) { return a.isn() && b.isn() ? a.d() == b.d() : a.b == b.b; }
static inline double jmax(double a, double b) { return a > b ? a : b >= a ? b : a != a ? a : b; }
static inline double jmin(double a, double b) { return a < b ? a : b <= a ? b : a != a ? a : b; }
static inline int32_t imax(int32_t a, int32_t b) { return a > b ? a : b; } static inline int32_t imin(int32_t a, int32_t b) { return a < b ? a : b; }
static inline double jround(double x) { return std::floor(x + .5); } static inline double jsign(double x) { return x > 0 ? 1 : x < 0 ? -1 : x; }
static inline double hyp(double a, double b) { return std::sqrt(a * a + b * b); } static inline double hyp(double a, double b, double c) { return std::sqrt(a * a + b * b + c * c); }
static inline int32_t imod(int32_t a, int32_t b) { return a % b; }
static inline double mod(double a, double b) { if (LIKELY(a >= 0 && b > 0 && a < 9e15 && b < 9e15)) { if (a < 2147483648.0 && b < 2147483648.0) { int32_t i = int32_t(a), j = int32_t(b); if (double(j) == b && double(i) == a) return double(i % j); } else { int64_t i = int64_t(a), j = int64_t(b); if (double(j) == b && double(i) == a) return double(i % j); } } return std::fmod(a, b); }
NOINLINE int32_t i32_(double x); static inline int32_t i32(double x) { return LIKELY(x > -2147483648.0 && x < 2147483648.0) ? int32_t(x) : i32_(x); }
double j_random();
NOINLINE Val add_(Val a, Val b); static inline Val add(Val a, Val b) { return LIKELY(a.isn() && b.isn()) ? nv(a.d() + b.d()) : add_(a, b); }
Val j_text(std::initializer_list<Val> L); Val j_str(Val v); Val j_typeof(Val v);

// ---------- lists and objects ----------
Val arr(std::initializer_list<Val> L); Val arrn(double n); Val arrcopy(const Val* p, uint32_t n); static inline Val arr0() { Arr* a = (Arr*)ynew(sizeof(Arr)); *a = Arr{{KARR, 0, 0, 0}, 0, 0, nullptr}; return tagged(TARR, a); }
Val obj(Str* const* k, std::initializer_list<Val> L); Val objn(Str* const* k, uint32_t n); Val objcopy(Str* const* k, const Val* p, uint32_t n); static inline Val obj0() { Obj* o = (Obj*)ynew(sizeof(Obj)); *o = Obj{{KOBJ, 0, 0, 0}, 0, 0, nullptr, nullptr, nullptr, 0, 0}; return tagged(TOBJ, o); }
void grow(Arr* a, uint32_t need); Val push_(Val a, Val v);
static inline Val push(Val a, Val v) { if (LIKELY(a.tag() == TARR)) { Arr* q = a.arr(); if (UNLIKELY(q->n == q->cap)) grow(q, q->n + 1); q->d[q->n++] = v; barrier(q->h, v); return U; } return push_(a, v); }
void spread(Val a, Val from); void oput(Val o, Val from);
NOINLINE Val get_(Val o, Str* k, uint8_t& h); NOINLINE Val set_(Val o, Str* k, uint8_t& h, Val v);
static inline Val get(Val o, Str* k, uint8_t& h) { if (LIKELY(o.tag() == TOBJ)) { Obj* q = o.obj(); uint32_t i = h; if (LIKELY(i < q->n && q->k[i] == k)) return q->v[i]; } return get_(o, k, h); }
static inline Val set(Val o, Str* k, uint8_t& h, Val v) { if (LIKELY(o.tag() == TOBJ)) { Obj* q = o.obj(); uint32_t i = h; if (LIKELY(i < q->n && q->k[i] == k)) { q->v[i] = v; barrier(q->h, v); return v; } } return set_(o, k, h, v); }
Val get(Val o, const char* k); Val set(Val o, const char* k, Val v);     // by hand, from outside
NOINLINE Val idx_(Val a, double i); Val idx(Val a, Val i);
static inline Val idx(Val a, int32_t i) { if (LIKELY(a.tag() == TARR)) { Arr* q = a.arr(); return LIKELY(uint32_t(i) < q->n) ? q->d[i] : U; } return idx_(a, i); }
static inline Val idx(Val a, double i) { if (LIKELY(a.tag() == TARR)) { Arr* q = a.arr(); int32_t k = int32_t(i); if (LIKELY(double(k) == i && uint32_t(k) < q->n)) return q->d[k]; return U; } return idx_(a, i); }
Val seti(Val a, double i, Val v); static inline Val seti(Val a, int32_t i, Val v) { if (LIKELY(a.tag() == TARR && uint32_t(i) < a.arr()->n)) { Arr* q = a.arr(); q->d[i] = v; barrier(q->h, v); return v; } return seti(a, double(i), v); } Val seti(Val a, Val i, Val v);
double j_inc(Val o, Str* k, uint8_t& h, int d, bool before); double j_inci(Val o, Val i, int d, bool before); static inline double j_inci(Val o, int32_t i, int d, bool b) { return j_inci(o, iv(i), d, b); } static inline double j_inci(Val o, double i, int d, bool b) { return j_inci(o, nv(i), d, b); }
NOINLINE int32_t len_(Val v); static inline int32_t len(Val v) { return LIKELY(v.tag() == TARR) ? int32_t(v.arr()->n) : len_(v); }
Val okeys(Val o); Val items(Val v); static inline bool isarr(Val v) { return v.tag() == TARR; }
struct oas { Val t; Val operator()(std::initializer_list<Val> L) const { for (Val s : L) oput(t, s); return t; } };
#define NUMLIST(name, T) static inline double name(Val a, int32_t i) { TArr* q = a.tarr(); return LIKELY(uint32_t(i) < q->n) ? double(((T*)q->d)[i]) : UN; } static inline double name(Val a, double i) { TArr* q = a.tarr(); int32_t k = int32_t(i); return LIKELY(uint32_t(k) < q->n && double(k) == i) ? double(((T*)q->d)[k]) : UN; } \
  static inline double name##put(Val a, int32_t i, double v) { TArr* q = a.tarr(); if (LIKELY(uint32_t(i) < q->n)) ((T*)q->d)[i] = T(v); return v; } static inline double name##put(Val a, double i, double v) { return name##put(a, int32_t(i), v); }
NUMLIST(f32, float) NUMLIST(f64, double) NUMLIST(u8, uint8_t)
Val tarr(uint8_t t, double n); Val j_borra(Val a, double nx, double ny, double r, Val tmp); Val j_quarto(Val d, Val a, double c); Val j_borroes(Val L, double nx, double ny, Val tmp); Val j_lajes(Val O, Val J, Val C, Val what, Val kd, Val TR, Val Q); Val j_desembaraca(Val V, double o, double m, Val P, Val closed); Val j_cobre(Val O, Val A, double q, Val Q); Val tarrof(uint8_t t, Val from); Val newmap(); Val newset();

// ---------- functions as values ----------
static inline Val fnv(const Fn* f) { return tagged(TFN, f); }
Val clo(Code f, std::initializer_list<Val> C); Val nofn(Val f);
static inline Cell* cell(Val v) { Cell* c = (Cell*)ynew(sizeof(Cell)); *c = Cell{{KCELL, 0, 0, 0}, v}; return c; } static inline Val cellv(Cell* c) { return tagged(TETC, c); } static inline Val cset(Cell* c, Val v) { c->v = v; barrier(c->h, v); return v; }
struct Go { Val f; Val operator()(std::initializer_list<Val> a) const { if (LIKELY(f.tag() == TFN)) { Fn* q = f.fn(); return q->f(q, a.begin(), int(a.size())); } return nofn(f); } };
struct Buf { Val s[24]; Val* d = s; uint32_t c = 0, cap = 24; void more(uint32_t n); void one(Val v) { if (c == cap) more(c + 1); d[c++] = v; } void all(Val v); double n(uint32_t i) const { return i < c ? num(d[i]) : UN; } Val at(uint32_t i) const { return i < c ? d[i] : U; } };
Val callb(Val f, const Buf& b); double bm_max(const Buf& b); double bm_min(const Buf& b); double bm_hypot(const Buf& b); void pushall(Val a, const Buf& b);
struct dynf { Val f; Val operator()(Val a, int32_t i, Val L) const { return Go{f}({a, iv(i), L}); } double operator()(Val a, Val b) const { return num(Go{f}({a, b})); } };

// ---------- what texts, lists and maps know how to do ----------
Val m_slice(Val a, double i, double j); int32_t m_indexOf(Val a, Val x); bool m_includes(Val a, Val x); Val m_reverse(Val a); Val m_padStart(Val a, double n, Val c); Val m_toUpperCase(Val a); Val m_toLowerCase(Val a); Val m_toString(Val a, double base); Val m_join(Val a, Val by); bool m_has(Val m, Val k); Val m_unshift(Val a, Val v); Val m_fill(Val a, Val v); Val m_delete(Val m, Val k); Val m_add(Val m, Val k); Val m_keys(Val m); Val m_concat(Val a, const Buf& b); Val m_get(Val m, Val k); Val m_set(Val m, Val k, Val v); Val m_pop(Val a);
template <class F> Val h_map(Val a, F f) { a = items(a); uint32_t n = a.arr()->n; Val r = arrn(n); for (uint32_t i = 0; i < n; i++) r.arr()->d[i] = f(a.arr()->d[i], int32_t(i), a); return r; }
template <class F> Val h_forEach(Val a, F f) { a = items(a); for (uint32_t i = 0; i < a.arr()->n; i++) f(a.arr()->d[i], int32_t(i), a); return U; }
template <class F> Val h_filter(Val a, F f) { a = items(a); Val r = arr0(); for (uint32_t i = 0; i < a.arr()->n; i++) { Val v = a.arr()->d[i]; if (tru(f(v, int32_t(i), a))) push(r, v); } return r; }
template <class F> bool h_some(Val a, F f) { a = items(a); for (uint32_t i = 0; i < a.arr()->n; i++) if (tru(f(a.arr()->d[i], int32_t(i), a))) return true; return false; }
template <class F> bool h_every(Val a, F f) { a = items(a); for (uint32_t i = 0; i < a.arr()->n; i++) if (!tru(f(a.arr()->d[i], int32_t(i), a))) return false; return true; }
template <class F> Val h_find(Val a, F f) { a = items(a); for (uint32_t i = 0; i < a.arr()->n; i++) { Val v = a.arr()->d[i]; if (tru(f(v, int32_t(i), a))) return v; } return U; }
template <class F> int32_t h_findIndex(Val a, F f) { a = items(a); for (uint32_t i = 0; i < a.arr()->n; i++) if (tru(f(a.arr()->d[i], int32_t(i), a))) return int32_t(i); return -1; }
template <class F> Val h_flatMap(Val a, F f) { a = items(a); Val r = arr0(); for (uint32_t i = 0; i < a.arr()->n; i++) { Val v = f(a.arr()->d[i], int32_t(i), a); if (v.tag() == TARR) spread(r, v); else push(r, v); } return r; }
// in order, and the ones that tie stay as they were
template <class F> Val h_sort(Val a, F f) { Arr* q = a.arr(); uint32_t n = q->n; if (n < 2) return a; Val* A = q->d; Val* B = (Val*)malloc(n * sizeof(Val)); for (uint32_t w = 1; w < n; w *= 2) { for (uint32_t i = 0; i < n; i += 2 * w) { uint32_t m = i + w < n ? i + w : n, e = i + 2 * w < n ? i + 2 * w : n, x = i, y = m, k = i; while (x < m && y < e) B[k++] = f(A[y], A[x]) < 0 ? A[y++] : A[x++]; while (x < m) B[k++] = A[x++]; while (y < e) B[k++] = A[y++]; } memcpy(A, B, n * sizeof(Val)); } free(B); return a; }

// ---------- colours ----------
Val j_rgb(Val c); Val j_hex(Val a); Val j_blend(Val a, Val b, double t); Val j_mix(Val a, Val b, double t); Val j_shade(Val c, double k); Val j_rgba(Val c, double a); Val j_col(Val c); void corlin(Val c, float* out);
