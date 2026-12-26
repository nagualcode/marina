// See banda.hpp. Nothing here knows about the engine (banda_godot.cpp does): the same file runs in the tests (prova_banda.cpp).
#include "banda.hpp"
#ifdef __clang__
#pragma clang fp contract(fast) reassociate(on)
#endif
namespace banda {
typedef float V4 __attribute__((vector_size(16)));
typedef int16_t S4 __attribute__((vector_size(8)));

// ---------- the package ----------
struct Reader {
	const uint8_t *p, *end; bool bad = false;
	bool room(size_t n) { if (size_t(end - p) < n) { bad = true; return false; } return true; }
	int32_t i() { int32_t v = 0; if (room(4)) { memcpy(&v, p, 4); p += 4; } return v; }
	float f() { float v = 0; if (room(4)) { memcpy(&v, p, 4); p += 4; } return v; }
	int count(int most) { int n = i(); if (n < 0 || n > most) { bad = true; return 0; } return n; }
	std::string s() { if (!room(1)) return ""; size_t n = *p++; if (!room(n)) return ""; std::string r((const char*)p, n); p += n; return r; }
};
struct Dice { int64_t seed; explicit Dice(int s) : seed(s ? s : 11) {} double roll() { seed = (seed * 16807) % 2147483647; return double(seed) / 1073741823.5 - 1; } };
static std::vector<float> hiss(int n, int seed) { Dice d(seed); std::vector<float> o; o.resize(size_t(n)); for (float& v : o) { double a = d.roll(); a += d.roll(); a += d.roll(); v = float(a * .33); } return o; }

bool Book::open(const uint8_t* bytes, size_t n) {
	data.assign(bytes, bytes + n); Reader r{data.data(), data.data() + n};
	if (r.i() != 0x31444e42) return false;
	smp.resize(size_t(r.count(4096))); for (Sample& s : smp) { s.n = r.i(); s.loop = r.i(); s.rate = r.i(); s.gain = r.f(); s.at = uint32_t(r.i()); }
	for (int k = r.count(512); k > 0; k--) { int id = r.i(); auto& Z = prog[id]; Z.resize(size_t(r.count(512))); for (Zone& z : Z) { z.lo = r.i(); z.hi = r.i(); z.smp = r.i(); z.base = r.f(); z.slope = r.f(); z.fall = r.f(); z.floor = r.f(); z.rel = r.f(); if (z.smp < 0 || size_t(z.smp) >= smp.size()) return false; } if (Z.empty()) return false; }
	kit.resize(size_t(r.count(256))); for (Drum& d : kit) { d.name = r.s(); d.tone = r.f(); d.ring = r.f(); d.key = r.f(); d.tuned = r.f(); d.skin = r.f(); d.z.resize(size_t(r.count(16))); for (Hit& h : d.z) { h.smp = r.i(); h.ct = r.f(); h.slope = r.f(); h.cut = r.f(); } }
	scratch.smp = r.i(); scratch.ct = r.f(); wind.smp = r.i(); wind.ct = r.f();
	who.resize(size_t(r.count(512)));
	for (Who& w : who) { w.name = r.s(); w.p = r.i(); w.key = r.i(); w.strings = r.i(); w.even = r.i(); w.held = r.i(); for (float* v : {w.tone, w.tone + 1, w.tone + 2, &w.ring, &w.damp, &w.fall, &w.a, &w.r, &w.pluck, &w.brief, &w.slide, &w.glide, &w.breath, &w.hp, w.trem, w.trem + 1, w.vib, w.vib + 1, w.vib + 2, w.wah, w.wah + 1, w.wah + 2}) *v = r.f();
		w.forms.resize(size_t(r.count(8))); for (auto& f : w.forms) for (float& v : f) v = r.f(); w.also.resize(size_t(r.count(3))); for (auto& f : w.also) for (float& v : f) v = r.f(); }
	songs.resize(size_t(r.count(1024)));
	for (Score& s : songs) { s.id = r.s(); s.key = r.i(); s.minor = r.i(); s.pump = r.i(); s.dur = r.f(); s.spb = r.f(); s.tone = r.f(); s.sec = r.f(); s.dark = r.f(); for (float& v : s.cal) v = r.f(); s.parts.resize(size_t(r.count(255)));
		for (Part& p : s.parts) { p.name = r.s(); p.who = r.i(); p.drum = r.i(); p.pan = r.f(); p.send = r.f(); p.echo = r.f(); p.soft = r.f(); p.fader = r.f(); size_t k = size_t(r.count(64)); p.n.resize(k); p.db.resize(k); for (float& v : p.n) v = r.f(); for (float& v : p.db) v = r.f(); if (p.who >= int(who.size()) || p.drum >= int(kit.size())) return false; }
		s.notes = uint32_t(r.count(1 << 20)); s.at = uint32_t(r.p - data.data()); if (!r.room(size_t(s.notes) * 11)) return false; r.p += size_t(s.notes) * 11; if (r.bad) return false; }
	size_t k = size_t(r.count(1 << 28)); if (r.bad || !r.room(k)) return false;
	const uint32_t base = uint32_t(r.p - data.data()); for (Sample& s : smp) { if (s.n < 1 || s.n > 1 << 24 || size_t(s.at) + size_t((s.n + 19) / 20) * 8 > k) return false; s.at += base; }
	noise = hiss(SR * 3, 7);
	return true;
}

// the arithmetic of QOA: sixty-four bits for each twenty numbers, and a small guesser that learns as it goes
std::vector<float> Book::unpack(int which) const {
	static const int STEP[16] = {1, 7, 21, 45, 84, 138, 211, 304, 421, 562, 731, 928, 1157, 1419, 1715, 2048}; int DQ[128];
	for (int i = 0; i < 16; i++) { const float q[4] = {.75f, 2.5f, 4.5f, 7.f}; for (int j = 0; j < 4; j++) { int v = int(floorf(float(STEP[i]) * q[j] + .5f)); DQ[i * 8 + j * 2] = v; DQ[i * 8 + j * 2 + 1] = -v; } }
	const Sample& s = smp[size_t(which)]; std::vector<float> out; out.resize(size_t(s.n)); const uint8_t* p = data.data() + s.at; const float G = s.gain / 32768.f; int a = 0, b = 0, c = 0, d = 0, A = 0, Bb = 0, C = -8192, D = 16384;
	for (int k = 0; k < s.n; p += 8) { uint64_t w = 0; for (int i = 0; i < 8; i++) w = w << 8 | p[i]; const int* tab = DQ + (w >> 60) * 8;
		for (int j = 0, sh = 57; j < 20 && k < s.n; j++, sh -= 3, k++) { const int r = tab[w >> sh & 7]; int y = int((int64_t(a) * A + int64_t(b) * Bb + int64_t(c) * C + int64_t(d) * D) >> 13) + r; y = y > 32767 ? 32767 : y < -32768 ? -32768 : y; const int e = r >> 4; A += a < 0 ? -e : e; Bb += b < 0 ? -e : e; C += c < 0 ? -e : e; D += d < 0 ? -e : e; a = b; b = c; c = d; d = y; out[size_t(k)] = float(y) * G; } }
	return out;
}
static inline float curve(float u, float s, float w, float y, float f) { const float c1 = .5f * (w - u), c2 = u - 2.5f * s + 2 * w - .5f * y, c3 = .5f * (y - u) + 1.5f * (s - w); return ((c3 * f + c2) * f + c1) * f + s; }

// ---------- carving ----------
static void lp1(std::vector<float>& x, float f) { const float K = tanf(float(PI2) * .5f * std::min(f, SR * .46f) / SR), b = K / (K + 1), a = (K - 1) / (K + 1); float u = 0, y = 0; for (float& v : x) { const float s = v; y = b * (s + u) - a * y; u = s; v = y; } }
// what a faster reading would fold back is taken out first (cut: turns per sample)
static std::vector<float> thin(const std::vector<float>& x, float cut) {
	const int H = 24, n = int(x.size()); float h[2 * H + 1], sum = 0; for (int i = -H; i <= H; i++) { const float w = .42f + .5f * cosf(float(M_PI) * i / H) + .08f * cosf(float(PI2) * i / H), s = i ? sinf(float(PI2) * cut * i) / (float(M_PI) * i) : 2 * cut; sum += h[i + H] = s * w; }
	std::vector<float> o(x.size()); for (float& v : h) v /= sum;
	for (int i = 0; i < n; i++) { const int a = std::max(0, i - H), b = std::min(n - 1, i + H); float s = 0; if (b - a == 2 * H) { V4 q = {0, 0, 0, 0}; for (int j = 0; j < 48; j += 4) { V4 p, k; memcpy(&p, &x[size_t(a + j)], 16); memcpy(&k, h + j, 16); q += p * k; } s = q[0] + q[1] + q[2] + q[3] + x[size_t(b)] * h[48]; } else for (int j = a; j <= b; j++) s += x[size_t(j)] * h[j - i + H]; o[size_t(i)] = s; }
	return o;
}
// samples made of several players beat against each other: a hand on the fader keeps them even
static std::vector<float> even(const std::vector<float>& x, int sr, std::vector<float>& brief) {
	const int w = int(.025f * sr), n = int(x.size()); std::vector<double> c(x.size() + 1); for (int i = 0; i < n; i++) c[size_t(i) + 1] = c[size_t(i)] + double(x[size_t(i)]) * x[size_t(i)];
	std::vector<float> e(x.size()), o(x.size()), q; for (int i = 0; i < n; i++) { const int a = std::max(0, i - w), b = std::min(n, i + w); e[size_t(i)] = float(sqrt((c[size_t(b)] - c[size_t(a)]) / (b - a))) + 1e-6f; }
	const int st = std::min(int(.05f * sr) + 2 * w, n - 1); auto mid = [&](int to) { q.clear(); for (int i = st; i < to; i += 16) q.push_back(e[size_t(i)]); if (q.empty()) return e[size_t(st)]; std::nth_element(q.begin(), q.begin() + long(q.size() / 2), q.end()); return q[q.size() / 2]; };
	const float ref = mid(n); auto g = [&](int i) { return std::max(.35f, std::min(2.8f, powf(ref / e[size_t(i)], .75f))); }; const float g0 = g(st); float ga = g0; for (int i = 0; i < n; i++) { if (i >= st && ((i & 7) == 0 || i == st)) ga = g(i); o[size_t(i)] = x[size_t(i)] * (i < st ? g0 : ga); }
	brief.clear(); for (int d = 1000; d < n; d *= 2) brief.push_back(d <= st ? 1.f : powf(mid(d) / ref, .75f));
	return o;
}
void Ring::keep(const std::vector<float>& f, int loop) {
	n = int(f.size()); L = loop; float top = 1e-9f; for (float v : f) top = std::max(top, fabsf(v)); g = top / 32767.f; const float k = 32767.f / top; x.assign(size_t(n) + 4, 0); for (int i = 0; i < n; i++) x[size_t(i) + 1] = int16_t(lrintf(f[size_t(i)] * k));
	if (L) for (int i = 0; i < 3; i++) x[size_t(n + 1 + i)] = x[size_t(n - L + i % L + 1)];
}
float Ring::briefly(float d) const { if (brief.empty()) return 1; const float k = log2f(std::max(1000.f, d) / 1000.f); const size_t i = size_t(k); const float a = i < brief.size() ? brief[i] : 1, b = i + 1 < brief.size() ? brief[i + 1] : 1; return a + (b - a) * (k - float(i)); }

std::vector<float> Book::read(int i, float ct, float secs) const {
	const Sample& s = smp[size_t(i)]; std::vector<float> f = unpack(i); Ring o; o.keep(f, s.loop >= 0 ? s.n - s.loop : 0); const int n = int(secs * SR); std::vector<float> y(size_t(n), 0.f); double p = 0; const double r = pow(2, ct / 1200) * s.rate / SR;
	for (int k = 0; k < n; k++) { if (p >= o.n) { if (!o.L) break; while (p >= o.n) p -= o.L; } const int j = int(p); y[size_t(k)] = curve(o.x[size_t(j)], o.x[size_t(j) + 1], o.x[size_t(j) + 2], o.x[size_t(j) + 3], float(p - j)) * o.g; p += r; }
	return y;
}
const Ring* Song::ring(int which, int bend, bool ev) {
	auto& at = shelf[uint64_t(1) << 40 | uint64_t(which) << 8 | uint64_t(bend) << 1 | uint64_t(ev)]; if (at) return at.get();
	at = std::make_unique<Ring>(); Ring& o = *at; const Sample& s = book->smp[size_t(which)]; std::vector<float> x = book->unpack(which); int L = 0; float m = 0; const float cut = .45f / powf(2, bend / 2.f);
	if (s.loop < 0) { if (bend) x = thin(x, cut); }
	else { L = int(x.size()) - s.loop; if (bend || ev) { const int l = s.loop, need = ev ? int(.03f * s.rate) : 30, r = (need + L - 1) / L; std::vector<float> y(size_t(l + L * (1 + 2 * r))); std::copy(x.begin(), x.end(), y.begin()); for (int k = 1; k <= 2 * r; k++) std::copy(x.begin() + l, x.end(), y.begin() + l + L * k); if (ev) y = even(y, s.rate, o.brief); if (bend) y = thin(y, cut); y.resize(size_t(l + L * (r + 1))); x.swap(y); }
		for (size_t k = x.size() - size_t(L); k < x.size(); k++) m += fabsf(x[k]); m /= float(L); }
	o.keep(x, L); o.m = m; bytes += o.x.size() * 2; return &o;
}
enum { SWISH, SCRATCH, BOOM, COW, DRIP, WHISPER, TRI };
static int made(const std::string& n) { const char* N[] = {"swish", "scratch", "boom", "cow8", "drip", "whisper", "tri"}; for (int i = 0; i < 7; i++) if (n == N[i]) return i; return -1; }
const Ring* Song::drum(const Drum& k, int, int m, int len, int level) {
	auto& at = shelf[uint64_t(2) << 40 | uint64_t(&k - book->kit.data()) << 24 | uint64_t(m & 255) << 16 | uint64_t(len & 63) << 8 | uint64_t(level)]; if (at) return at.get();
	at = std::make_unique<Ring>(); std::vector<float> x; const std::vector<float>& N = book->noise; const float v = level == 0 ? .3f : level == 1 ? .5f : .85f; const int kind = made(k.name);
	auto mk = [&](float s, auto f) { x.resize(size_t(s * SR)); for (size_t i = 0; i < x.size(); i++) x[i] = f(float(i) / SR); };
	auto swept = [&](auto f, float q) { Biquad o; for (size_t i = 0; i < x.size(); i += 64) { band(o, f(float(i) / SR), q); o.run(&x[i], int(std::min<size_t>(64, x.size() - i))); } };
	auto fade = [&](float s) { const size_t q = std::min(x.size(), size_t(s * SR)); for (size_t i = 0; i < q; i++) x[x.size() - 1 - i] *= float(i) / float(q); };
	const float P = float(PI2); double ph = 0;
	switch (kind) {
		case SWISH: x.assign(N.begin() + 3000, N.begin() + 3000 + int(.7 * SR)); swept([](float t) { return 1900 + 1700 * std::min(1.f, t / .16f); }, .6f); for (size_t i = 0; i < x.size(); i++) { const float t = float(i) / SR; x[i] *= std::min(1.f, t / .08f) * expf(-std::max(0.f, t - .1f) / .1f); } break;
		case SCRATCH: { std::vector<float> s = book->read(book->scratch.smp, 6000 + book->scratch.ct, .6f); const float secs = m == 62 ? .34f : m == 64 ? .15f : .24f, turns = m == 62 ? 2.f : m == 64 ? .5f : 1.f; const int n = int(secs * SR); x.resize(size_t(n)); float old = .02f * SR; for (int i = 0; i < n; i++) { const float t = float(i) / float(n), p = (.02f + .11f * (.5f - .5f * cosf(P * turns * t))) * SR; const int j = int(p); x[size_t(i)] = s[size_t(j)] + (s[size_t(j) + 1] - s[size_t(j)]) * (p - float(j)) + .25f * N[size_t(j) * 2] * fabsf(p - old); old = p; } Biquad o; band(o, 1500, .55f); o.run(x.data(), n); for (int i = 0; i < n; i++) x[size_t(i)] *= powf(std::max(0.f, sinf(P * .5f * std::min(1.f, float(i) / float(n) * 1.02f))), .4f); break; }
		case BOOM: mk(.62f, [&](float t) { ph += (47 + 95 * expf(-t / .022f)) / SR; return tanhf(1.6f * sinf(P * float(ph - floor(ph)))) * std::min(1.f, t / .0015f) * expf(-t / .2f); }); break;
		case COW: { mk(.3f, [&](float t) { auto sq = [&](float f) { const float s = sinf(P * f * t); return s > 0 ? 1.f : s < 0 ? -1.f : 0.f; }; return (sq(540) + .8f * sq(800)) * (.6f * expf(-t / .018f) + .4f * expf(-t / .085f)); }); Biquad o; band(o, 1500, .8f); o.run(x.data(), int(x.size())); break; }
		case DRIP: { const float f = hz(float(m)); mk(.3f, [&](float t) { ph += f * (1 + .9f * std::min(1.f, t / .05f)) / SR; return sinf(P * float(ph - floor(ph))) * std::min(1.f, t / .003f) * expf(-t / .045f); }); break; }
		case WHISPER: { const float L = std::max(1.f, float(len) * .5f); x = book->read(book->wind.smp, 6400 + book->wind.ct, L + .4f); for (size_t i = 0; i < x.size(); i++) x[i] = x[i] * .6f + N[i % N.size()] * .5f; swept([&](float t) { return t < L * .6f ? 500 + 1300 * t / (L * .6f) : t < L ? 1800 - 900 * (t - L * .6f) / (L * .4f) : 900.f; }, 3); for (size_t i = 0; i < x.size(); i++) { const float t = float(i) / SR; x[i] *= t < L * .4f ? t / (L * .4f) : std::max(0.f, 1 - (t - L * .4f) / (L * .6f)); } break; }
		case TRI: { const bool open = m < 66; const float fall = open ? .17f : .018f; static const float Q[5][3] = {{2570, .5f, 1.3f}, {4630, .8f, 1}, {6890, 1, .8f}, {9240, .6f, .6f}, {11480, .35f, .45f}}; mk(open ? .55f : .09f, [&](float t) { float s = 0; for (int j = 0; j < 5; j++) s += Q[j][1] * float(sin(PI2 * Q[j][0] * double(t) + j)) * expf(-t / (fall * Q[j][2])); return s * std::min(1.f, t / .0008f); }); fade(.01f); break; }
		default:
			if (k.z.empty()) x.assign(64, 0.f);
			else if (k.skin > 0) { const Hit& z = k.z[0]; x = book->read(z.smp, z.ct + float(m) * z.slope, k.ring); for (size_t i = 0; i < x.size(); i++) x[i] *= expf(-float(i) / SR / k.skin); fade(.01f); lp1(x, k.tone * (.6f + .8f * std::min(v, 1.f))); }
			else { for (const Hit& z : k.z) { std::vector<float> y = book->read(z.smp, z.ct + (k.key + (k.tuned >= 0 ? float(m) - k.tuned : 0)) * z.slope, k.ring); if (z.cut > 0) for (size_t i = 0; i < y.size(); i++) { const float t = float(i) / SR; y[i] *= std::min(1.f, t / .001f) * powf(10, -std::min(4.f, 5 / z.cut * std::max(0.f, t - .001f))); } if (x.empty()) x.swap(y); else for (size_t i = 0; i < x.size(); i++) x[i] += y[i]; } fade(.01f); Biquad o; low(o, k.tone * (.7f + .5f * std::min(v, 1.f)), .70711f); o.run(x.data(), int(x.size())); }
	}
	at->keep(x, 0); bytes += at->x.size() * 2; return at.get();
}
// one string of a harp: the partials are there or not depending on where the finger pulls it, and the high ones leave first
constexpr int HR = 24000;
const Ring* Song::harp(int m) {
	auto& at = shelf[uint64_t(3) << 40 | uint64_t(m & 255)]; if (at) return at.get(); at = std::make_unique<Ring>();
	const float f = hz(float(m)), P[4][2] = {{36, 2.6f}, {60, 1.7f}, {84, .75f}, {100, .4f}}; float lng = .4f; for (int i = 0; i < 3; i++) if (m >= P[i][0] && m <= P[i + 1][0]) lng = P[i][1] + (P[i + 1][1] - P[i][1]) * (float(m) - P[i][0]) / (P[i + 1][0] - P[i][0]);
	const int n = int(std::min(4.2f, lng * 3) * HR); std::vector<float> o(size_t(n), 0.f);
	for (int k = 1; k < 25; k++) { const double fk = double(f) * k * sqrt(1 + .00006 * k * k); if (fk > 10800) break; const double a = sin(M_PI * k * .31) / pow(k, 1.375), tau = lng / (1 + .42 * (k - 1)), w = PI2 * fk / HR, q = exp(-1 / (tau * HR)); const float cw = float(cos(w) * q), sw = float(sin(w) * q); const int N = std::min(n, int(tau * HR * 7)); float re = float(cos(double(k)) * a), im = float(sin(double(k)) * a); for (int i = 0; i < N; i++) { const float r = re * cw - im * sw; im = re * sw + im * cw; re = r; o[size_t(i)] += im; } }
	for (int i = 0; i < 600; i++) o[size_t(i)] += .05f * book->noise[size_t(i)] * expf(-float(i) / HR / .004f); const int F = int(.4f * HR); for (int i = 0; i < 36; i++) o[size_t(i)] *= float(i) / 36; for (int i = 0; i < F; i++) o[size_t(n - 1 - i)] *= float(i) / float(F);
	at->keep(o, 0); bytes += at->x.size() * 2; return at.get();
}
static int level(float v) { return v < .24f ? 0 : v < .5f ? 1 : 2; }
static bool tuned(const std::string& n) { for (const char* k : {"conga", "bongo", "tom", "surdo", "scratch", "drip", "tri"}) if (n == k) return true; return false; }
static int pitch(const Drum& k, int n) { return !tuned(k.name) ? 0 : k.name == "tri" ? (n < 66 ? 60 : 72) : n; }
static int length(const Drum& k, float d) { return k.name == "whisper" ? std::max(2, int(floorf((d > 0 ? d : 1) * 2 + .5f))) : 0; }        // in halves of a second

Song::Song(const Book& b, int which) : book(&b), sc(&b.songs[size_t(which)]) {
	const size_t n = sc->notes; const uint8_t* p = b.data.data() + sc->at; const uint8_t *q = p + n * 4, *k = q + n, *d = k + n * 2, *v = d + n * 2; notes.resize(n); uint32_t t = 0;
	for (size_t i = 0; i < n; i++) { uint32_t a; uint16_t x, y, z; memcpy(&a, p + i * 4, 4); memcpy(&x, k + i * 2, 2); memcpy(&y, d + i * 2, 2); memcpy(&z, v + i * 2, 2); t += a; notes[i] = {double(t), float(y) / 2000.f, float(z) / 32768.f, int16_t(q[i] < sc->parts.size() ? q[i] : 0), int16_t(x)}; }
	for (const Note& e : notes) { const Part& P = sc->parts[size_t(e.part)]; if (P.who < 0 && P.drum < 0) continue;
		if (P.who < 0) { const Drum& D = b.kit[size_t(P.drum)]; const int lv = level(e.v), ln = length(D, e.d); Tone& T = tones[name(e.part, e.n, ln << 2 | lv)]; if (!T.n) { T.n = 1; T.q[0] = {drum(D, 0, pitch(D, e.n), ln, lv), 1, 1}; } continue; }
		const Who& w = b.who[size_t(P.who)]; Tone& T = tones[name(e.part, e.n, 0)]; if (T.n) continue;
		if (w.strings) { const int z = 54 + 4 * int(floor((e.n - 54) / 4.0 + .5)); T.n = 1; T.q[0] = {harp(z), pow(2, (e.n - z) / 12.0) * HR / SR, 1}; continue; }
		T.z = &b.zone(w.p, std::max(0, std::min(127, e.n + w.key))); for (size_t i = 0; i <= w.also.size() && i < 4; i++) { const float a[4] = {i ? w.also[i - 1][0] : float(w.p), i ? w.also[i - 1][1] : float(w.key), i ? w.also[i - 1][2] : 0, i ? w.also[i - 1][3] : 1}; const int m = e.n + int(a[1]); const Zone& z = b.zone(int(a[0]), std::max(0, std::min(127, m))); const double r = pow(2, double(z.base + float(m) * z.slope + a[2]) / 1200) * b.smp[size_t(z.smp)].rate / SR; T.q[T.n++] = {ring(z.smp, r <= 1.04 ? 0 : std::min(6, int(ceil(log2(r) * 2))), w.even != 0), r, a[3]}; }
	}
}

// ---------- playing ----------
Player::Player(std::shared_ptr<Song> s) : song(std::move(s)) {
	const Score& c = *song->sc; for (const Part& p : c.parts) { Seat t; const float a = (p.pan + 1) * float(M_PI) / 4; t.l = cosf(a) * 1.414f * p.fader; t.r = sinf(a) * 1.414f * p.fader; t.s = p.send * p.fader; t.e = p.echo * p.fader; t.g = p.fader; t.soft = p.soft > 0; if (p.who >= 0) { const Who& w = song->book->who[size_t(p.who)]; if (w.hp > 0) t.fx.push_back(high(w.hp)); for (const auto& f : w.forms) t.fx.push_back(bell(f[0], f[1], f[2])); } seats.push_back(t); if (p.who < 0 && p.drum < 0) moves = true; }
	buf.assign(seats.size() * BLOCK, 0.f); TE = std::max(400, int(floor(.75 * c.spb * SR + .5))); A.assign(size_t(TE), 0.f); C.assign(size_t(TE), 0.f); ch.assign(2048, 0.f); low(ea, 1500, .70711f); low(eb, 1500, .70711f); room = std::make_unique<Sala>(c.sec, .16f * std::max(1.f, 4000.f / c.dark));
	for (int e = 0; e < 2; e++) { eq[e][0] = shelf(170, c.cal[1], false); eq[e][1] = bell(480, .7f, c.cal[2]); eq[e][2] = bell(1900, .7f, c.cal[3]); eq[e][3] = shelf(5200, c.cal[4], true); }
	rewind();
}
void Player::rewind() { nv = 0; for (Voice& q : v) q.on = false; next = 0; zero = 0; pos = 0; clock = 0; duck = 1; down = 0; V = goal = song->sc->tone * 1.3f; env = 0; h = 1; wet = studio > 0; wide = studio > 1; phase = 0; left = 0; memset(have, 0, sizeof have); nt = 0; eOn = 0; for (Seat& s : seats) s.last[0] = -9; std::fill(A.begin(), A.end(), 0.f); std::fill(C.begin(), C.end(), 0.f); room->open(); lastL = lastR = 0; }

void Player::raise(Voice& V, const Note& e, const Part&, float lev, float G, float come) {
	const Who& w = *V.w; const Tone& T = song->tones.find(Song::name(e.part, e.n, 0))->second; V.nq = T.n; for (int k = 0; k < T.n; k++) { V.q[k].o = T.q[k].o; V.q[k].p = 0; V.q[k].r = int64_t(T.q[k].r * 4294967296.0); V.q[k].g = T.q[k].g * T.q[k].o->g; } V.i = 0; V.e = 0; V.ae = 0; V.G = G;
	if (w.strings) { V.raw = true; V.end = int(ceil(T.q[0].o->n / T.q[0].r)); return; }
	V.raw = false; const float d = w.held && w.brief > 0 ? std::min(e.d, w.brief) : e.d, rel = w.r >= 0 ? w.r : std::min(.6f, T.z->rel * .6f), f = hz(float(e.n)); V.a = std::max(.001f, w.a >= 0 ? w.a : w.held ? .01f : .002f); V.fall = 0; V.floor = 100; V.out = 1e9f; V.slope = 0;
	if (w.held) { V.life = d + rel * 1.3f + .02f; V.out = d; V.slope = 60 / rel; if (w.pluck > 0) V.fall = 10 / w.pluck; } else { V.life = w.damp > 0 ? std::min(w.ring, e.d + w.damp * 1.4f) : w.ring; const float dec = w.fall > 0 ? w.fall * 100 / 60 : T.z->fall; if (dec > 0) { V.fall = 100 / dec; V.floor = std::min(100.f, T.z->floor); } if (w.damp > 0) { V.out = e.d; V.slope = 60 / w.damp; } }
	if (w.even) for (int k = 0; k < V.nq; k++) V.q[k].g *= T.q[k].o->briefly(V.life * SR * float(T.q[k].r)); V.end = int(V.life * SR); V.trem = w.trem[0]; V.deep = w.trem[1]; V.vib = e.d > .3f ? w.vib[0] : 0; V.vhz = w.vib[1]; V.vin = w.vib[2]; V.come = come; V.ct = w.slide > 0 ? w.slide : .05f; V.hzz = f;
	V.ft = w.tone[0] + w.tone[1] * f + w.tone[2] * std::min(lev, 1.f); V.wah = w.wah[0] > 0; V.pluck = !V.wah && w.pluck > 0; V.f = V.g = V.bp = Biquad(); if (V.wah) { band(V.f, w.wah[0], 3.6f); V.g = lowOne(500); } else if (V.pluck) low(V.f, V.ft + 300, 2.6f); else low(V.f, V.ft, .70711f);
	V.air = 0; if (w.breath > 0) { V.air = w.breath * 6 * T.q[0].o->m * (w.forms.empty() ? 1.f : .75f); band(V.bp, std::min(8000.f, f * 2.2f), 1.6f); }
}
// adds what a voice sings until the end of this block; false when it has nothing more to say
bool Player::sing(Voice& V, float* out, int to) {
	int a = V.at; if (a >= to) { V.at -= to; return true; }
	static const V4 C0 = {0, 1, 0, 0}, C1 = {-.5f, 0, .5f, 0}, C2 = {1, -2.5f, 2, -.5f}, C3 = {-.5f, 1.5f, -1.5f, .5f}; constexpr float FRAC = 1.f / 4294967296.f;
	if (V.raw) {
		auto& q = V.q[0]; const int16_t* x = q.o->x.data(); const float G = V.G * q.g; const int b = std::min(to, a + V.end - V.i), n = b - a; int64_t p = q.p; const int64_t r = q.r;
		if (r == int64_t(1) << 32) { const int16_t* y = x + (p >> 32) + 1; const int m = std::min(n, q.o->n - int(p >> 32)); float* o = out + a; for (int i = 0; i < m; i++) o[i] += float(y[i]) * G; p += int64_t(n) << 32; }
		else { const int64_t last = int64_t(q.o->n) << 32; for (int i = a; i < b && p < last; i++, p += r) { S4 s; memcpy(&s, x + (p >> 32), 8); const float f = float(uint32_t(p)) * FRAC; const V4 y = __builtin_convertvector(s, V4) * (((C3 * f + C2) * f + C1) * f + C0); out[i] += (y[0] + y[1] + y[2] + y[3]) * G; } }
		q.p = p; V.i += n; V.at = 0; return V.i < V.end;
	}
	const float G = V.G; alignas(16) float tmp[B], aux[B];
	while (a < to) { const int m = std::min(std::min(B - (V.i & (B - 1)), to - a), V.end - V.i); if (m <= 0) return false; const float t = float(V.i + m) / SR;
		float bend = 1; if (V.vib > 0 || V.come != 0) { const float u = (float(V.i) + float(m) * .5f) / SR; float c = 0; if (V.vib > 0) c = V.vib * std::max(0.f, std::min(1.f, (u - V.vin * .5f) / V.vin)) * sinf(float(PI2) * V.vhz * u); if (V.come != 0) { const float g = 100 * V.come * expf(-u / V.ct * 3); c += g; if (fabsf(g) < .4f) V.come = 0; } bend = exp2f(c / 1200); }
		memset(tmp, 0, sizeof tmp);
		for (int k = 0; k < V.nq; k++) { auto& q = V.q[k]; const int16_t* x = q.o->x.data(); const int64_t last = int64_t(q.o->n) << 32, L = int64_t(q.o->L) << 32, r = bend == 1 ? q.r : int64_t(double(q.r) * double(bend)); const float g = q.g; int64_t p = q.p;
			for (int i = 0; i < m; i++, p += r) { if (p >= last) { if (!L) break; while (p >= last) p -= L; } S4 s; memcpy(&s, x + (p >> 32), 8); const float f = float(uint32_t(p)) * FRAC; const V4 y = __builtin_convertvector(s, V4) * (((C3 * f + C2) * f + C1) * f + C0); tmp[i] += (y[0] + y[1] + y[2] + y[3]) * g; } q.p = p; }
		float db = t > V.a ? V.fall * (t - V.a) : 0; if (db > V.floor) db = V.floor; if (t > V.out) db += V.slope * (t - V.out); if (db > 72 && t > V.a) return false; float e = t < V.a ? t / V.a : 1; if (db > 0) e *= dB(-db); if (t > V.life - V.fade) e *= std::max(0.f, (V.life - t) / V.fade); if (V.trem > 0) e *= 1 - V.deep * (.5f - .5f * cosf(float(PI2) * V.trem * t)); const float e0 = V.e, de = (e - e0) / float(m); V.e = e;
		float H = G; if (V.pluck) low(V.f, V.hzz * 1.3f + 300 + (V.ft - V.hzz * 1.3f) * expf(-t / .075f), 2.6f);
		else if (V.wah) { const float* w = V.w->wah; band(V.f, t < .06f ? w[0] + (w[1] - w[0]) * t / .06f : w[2] + (w[1] - w[2]) * expf(-(t - .06f) / .1f), 3.6f); for (int i = 0; i < m; i++) aux[i] = tmp[i] * (e0 + de * float(i)); V.g.run(aux, m); for (int i = 0; i < m; i++) out[a + i] += aux[i] * .25f * G; H = G * 2.2f; }
		for (int i = 0; i < m; i++) tmp[i] *= e0 + de * float(i); V.f.run(tmp, m); for (int i = 0; i < m; i++) out[a + i] += tmp[i] * H;
		if (V.air > 0) { const float ae = V.ae, k = V.air * G; V.ae += (e - ae) * (1 - expf(-float(m) / 360)); const auto& N = song->book->noise; if (ni + m >= int(N.size())) ni = 0; memcpy(aux, &N[size_t(ni)], size_t(m) * 4); ni += m; V.bp.run(aux, m); const float s = std::min(1.f, float(V.i) / (.03f * SR)) * k; for (int i = 0; i < m; i++) out[a + i] += aux[i] * (ae + (V.ae - ae) * float(i) / float(m)) * s; }
		V.i += m; a += m; if (V.i >= V.end) return false; }
	V.at = 0; return true;
}
static float loud(const Part& p, float n) { const auto &a = p.n, &b = p.db; if (a.empty()) return 1; if (n <= a[0]) return powf(10, b[0]) * 2; if (n >= a.back()) return powf(10, b.back()) * 2; size_t i = 0; while (n > a[i + 1]) i++; return powf(10, b[i] + (b[i + 1] - b[i]) * (n - a[i]) / (a[i + 1] - a[i])) * 2; }
void Player::start(const Note& e, int at, bool& kick) {
	const Part& p = song->sc->parts[size_t(e.part)]; const double t = (zero + e.t) / SR;
	if (p.who < 0 && p.drum < 0) { if (nt < 32) turns[nt++] = {t, float(e.n), e.d}; return; }
	const float G = e.v * loud(p, float(e.n)); const int lv = level(e.v); float come = 0; const Who* w = p.who >= 0 ? &song->book->who[size_t(p.who)] : nullptr; Seat& s = seats[size_t(e.part)];
	if (w && (w->slide > 0 || w->glide > 0)) { const float since = float(t - double(s.last[0])); const bool tied = s.last[0] >= 0 && since >= 0 && since < s.last[2] + (w->slide > 0 ? .3f : .09f); come = tied ? std::max(-12.f, std::min(12.f, s.last[1] - float(e.n))) : w->slide > 0 ? 0 : -w->glide; s.last[0] = float(t); s.last[1] = float(e.n); s.last[2] = e.d; }
	int k = 0; while (k < MOST && v[k].on) k++; if (k == MOST) { k = 0; for (int i = 1; i < MOST; i++) if (v[i].end - v[i].i < v[k].end - v[k].i) k = i; } if (k >= nv) nv = k + 1;        // everybody is busy: whoever has the least left to say
	Voice& V = v[k]; V.on = true; V.part = e.part; V.at = at; V.w = w;
	if (w) raise(V, e, p, lv == 0 ? .3f : lv == 1 ? .5f : .85f, G, come);
	else { const Drum& D = song->book->kit[size_t(p.drum)]; const Tone& T = song->tones.find(Song::name(e.part, e.n, length(D, e.d) << 2 | lv))->second; V.raw = true; V.nq = 1; V.q[0].o = T.q[0].o; V.q[0].p = 0; V.q[0].r = int64_t(1) << 32; V.q[0].g = T.q[0].o->g; V.G = G; V.i = 0; V.end = T.q[0].o->n; }
	if (p.drum >= 0 && (p.name == "kick" || p.name == "kick2")) kick = true;
}
void Player::block(float* L, float* R) {
	alignas(16) float soft[BLOCK], send[BLOCK], echo[BLOCK]; const Score& sc = *song->sc; const double dur = sc.dur * SR; memset(L, 0, BLOCK * 4); memset(R, 0, BLOCK * 4); bool anyS = false, anyE = false; int kicks[BLOCK / 64] = {0};
	const float want = studio > 0, more = studio > 1, W0 = wet, U0 = wide, dW = std::max(-.02f, std::min(.02f, want - wet)), dU = std::max(-.02f, std::min(.02f, more - wide)); wet += dW; wide += dU; const bool hasRoom = W0 > 0 || wet > 0, hasWide = U0 > 0 || wide > 0; memset(send, 0, sizeof send); memset(soft, 0, sizeof soft); memset(echo, 0, sizeof echo);
	for (int g = 0; g < 4000 && !song->notes.empty(); g++) { if (next >= song->notes.size()) { next = 0; zero += dur; } const Note& e = song->notes[next]; const double t = zero + e.t; if (t >= double(pos + BLOCK)) break; next++; const int a = std::max(0, int(floor(t - double(pos)))); bool k = false; start(e, a, k); if (k) kicks[a / 64] = 1; }
	int far = 0; for (int k = 0; k < nv; k++) { Voice& q = v[k]; if (!q.on) continue; Seat& s = seats[size_t(q.part)]; float* b = &buf[size_t(q.part) * BLOCK]; if (!s.used) { s.used = true; memset(b, 0, BLOCK * 4); } q.on = sing(q, b, BLOCK); if (q.on) far = k + 1; } nv = far;
	for (size_t k = 0; k < seats.size(); k++) { Seat& s = seats[k]; if (!s.used) continue; s.used = false; float* x = &buf[k * BLOCK]; for (Biquad& f : s.fx) f.run(x, BLOCK); if (s.soft) { anyS = true; for (int i = 0; i < BLOCK; i++) soft[i] += x[i] * s.g; continue; } const float l = s.l, r = s.r, u = s.s, e = s.e; for (int i = 0; i < BLOCK; i++) { L[i] += x[i] * l; R[i] += x[i] * r; } if (hasRoom) for (int i = 0; i < BLOCK; i++) send[i] += x[i] * u; if (e > 0 && hasWide) { anyE = true; for (int i = 0; i < BLOCK; i++) echo[i] += x[i] * e; } }
	// the pads step back for the kick, and pass through a wide, slow chorus
	if (anyS || sOn) { sOn = anyS; static const float QUICK = 1 - expf(-1.f / 500 / .012f), PUMP = 1 - expf(-1.f / 500 / .11f), REST = 1 - expf(-1.f / 500 / .17f); for (int i = 0; i < BLOCK; i += 64) { if (kicks[i / 64]) down = 40; const float v0 = duck; if (down > 0) { duck += ((sc.pump ? .42f : .62f) - duck) * QUICK; down--; } else duck += (1 - duck) * (sc.pump ? PUMP : REST); const float dv = (duck - v0) / 64; for (int j = 0; j < 64; j++) soft[i + j] *= v0 + dv * float(j);
			if (hasWide) { const float u = U0 + dU * float(i) / BLOCK, dry = .8f + .42f * (1 - u), side = .62f * u; const double t = double(pos + i) / SR; auto way = [&](double f, double m, double k, double at) { return float((m + k * sin(PI2 * f * at)) * SR); }; const float d0 = way(.29, .0113, .003, t), d1 = way(.29, .0113, .003, t + .002), e0 = way(.21, .0171, .0038, t), e1 = way(.21, .0171, .0038, t + .002); for (int j = 0; j < 64; j++) { const float y = soft[i + j]; ch[size_t(cp & 2047)] = y; const float a = float(cp & 2047) + 2048 - (d0 + (d1 - d0) * float(j) / 64), b = float(cp & 2047) + 2048 - (e0 + (e1 - e0) * float(j) / 64); const int ai = int(a), bi = int(b); const float af = a - float(ai), bf = b - float(bi); L[i + j] += y * dry + (ch[size_t(ai & 2047)] * (1 - af) + ch[size_t((ai + 1) & 2047)] * af) * side; R[i + j] += y * dry + (ch[size_t(bi & 2047)] * (1 - bf) + ch[size_t((bi + 1) & 2047)] * bf) * side; cp++; } }
			else for (int j = 0; j < 64; j++) { L[i + j] += soft[i + j] * 1.22f; R[i + j] += soft[i + j] * 1.22f; } }
		if (hasRoom) for (int i = 0; i < BLOCK; i++) send[i] += soft[i] * .42f; }
	// the echo goes from one side to the other
	if (hasWide) { if (anyE) eOn = 2500; if (eOn > 0) { eOn--; for (int i = 0; i < BLOCK; i++) { const float s = A[size_t(ep)], h2 = C[size_t(ep)], a = ea.c0 * s + ea.z, b = eb.c0 * h2 + eb.z; ea.z = ea.c1 * s - ea.a1 * a + ea.w; ea.w = ea.c2 * s - ea.a2 * a; eb.z = eb.c1 * h2 - eb.a1 * b + eb.w; eb.w = eb.c2 * h2 - eb.a2 * b; A[size_t(ep)] = echo[i] + b * .34f + 1e-20f; C[size_t(ep)] = a * .34f; if (++ep >= TE) ep = 0; const float k = U0 + dU * float(i) / BLOCK; L[i] += (a * .385f + b * .66f) * k; R[i] += (a * .66f + b * .385f) * k; send[i] += (a + b) * .3f * k; } } }
	// the room; when nobody plays and the tail has gone, it does nothing at all
	if (hasRoom) { alignas(16) float half[Sala::RUN], l[Sala::RUN], r[Sala::RUN]; float loudest = 0; for (int j = 0; j < Sala::RUN; j++) { const float y = (send[2 * j] + send[2 * j + 1]) * .5f; loudest = std::max(loudest, fabsf(y)); room->low += .065f * (y - room->low); half[j] = y - room->low; } if (loudest > 1e-6f) room->quiet = 0; else room->quiet += Sala::RUN;
		if (room->quiet < 40000) { room->run(half, l, r); for (int j = 0; j < Sala::RUN; j++) { const float k = (W0 + dW * float(j) / Sala::RUN) * .62f, a = l[j] * k, b = r[j] * k; L[2 * j] += (lastL + a) * .5f; R[2 * j] += (lastR + b) * .5f; L[2 * j + 1] += a; R[2 * j + 1] += b; lastL = a; lastR = b; } } }
	// the desk: the knobs, a filter that opens and closes where the score asks for it, a touch of warmth, and a hand on the fader for what jumps out of the whole
	for (int k = 0; k < 4; k++) if (sc.cal[k + 1] != 0) { eq[0][k].run(L, BLOCK); eq[1][k].run(R, BLOCK); }
	if (moves) { const double t = double(pos) / SR; while (nt > 0 && turns[0].t <= t) { goal = turns[0].f * 1.3f; slow = std::max(.02f, turns[0].d / 3); nt--; memmove(turns, turns + 1, sizeof(Turn) * size_t(nt)); } V += (goal - V) * (1 - expf(-float(BLOCK) / SR / slow)); low(top[0], V, .5f); low(top[1], V, .5f); top[0].run(L, BLOCK); top[1].run(R, BLOCK); }
	static const float HAND = 1 - expf(-32.f / SR / .09f); const float g = sc.cal[0]; for (int i = 0; i < BLOCK; i += 32) { float s = 0; for (int j = i; j < i + 32; j++) { float a = L[j] * g, b = R[j] * g; a = a > 2 ? 2 : a < -2 ? -2 : a; b = b > 2 ? 2 : b < -2 ? -2 : b; a -= a * a * a * (1.f / 12); b -= b * b * b * (1.f / 12); L[j] = a; R[j] = b; s += a * a + b * b; } env += (s / 64 - env) * HAND; const float h1 = env > .0501f ? sqrtf(sqrtf(.0501f / env)) : 1, dh = (h1 - h) / 32; for (int j = i; j < i + 32; j++) { const float m = h + dh * float(j - i); L[j] *= m; R[j] *= m; } h = h1; }
	pos += BLOCK;
}
void Player::mix(float* out, int n, double step) {
	clock += double(n) * step / SR; const double dur = song->sc->dur; if (dur > 0) while (clock >= dur) clock -= dur;
	for (int i = 0; i < n; i++) { while (phase >= left) { phase -= left; for (auto& q : have) memmove(q, q + BLOCK, 16); block(have[0] + 4, have[1] + 4); left = BLOCK; } const int j = int(phase); const float f = float(phase - j); out[2 * i] = curve(have[0][j], have[0][j + 1], have[0][j + 2], have[0][j + 3], f); out[2 * i + 1] = curve(have[1][j], have[1][j + 1], have[1][j + 2], have[1][j + 3], f); phase += step; }
}
}
