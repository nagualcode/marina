// The band: it reads a score and plays it live, with the samples of nostalgia.sf2. It is the workshop of the page (html/fonte/audio.js, OFICINA),
// written for a telephone: whatever a song will need is unpacked and carved when it is opened (Song), away from the thread that plays; from then on
// playing (Player) is only adding and multiplying, with no memory asked for and nothing to wait for. tools/musica/embalar.mjs packs the scores.
#pragma once
#include "sala.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <map>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>
namespace banda {
constexpr int SR = 32000, B = 32, BLOCK = 256;
constexpr double PI2 = 6.283185307179586;
inline float hz(float m) { return 440.0f * exp2f((m - 69.0f) / 12.0f); }
inline float dB(float d) { return expf(d * 0.11512925f); }

struct Sample { int n, loop, rate; float gain; uint32_t at; };
struct Zone { int lo, hi, smp; float base, slope, fall, floor, rel; };
struct Hit { int smp; float ct, slope, cut; };
struct Drum { std::string name; float tone = 0, ring = 0, key = 0, tuned = -1, skin = 0; std::vector<Hit> z; };
struct Who {        // how somebody plays (banda.py)
	std::string name; int p = 0, key = 0, strings = 0, even = 0, held = 1; float tone[3] = {0, 0, 0}, ring = 0, damp = 0, fall = 0, a = -1, r = -1, pluck = 0, brief = 0, slide = 0, glide = 0, breath = 0, hp = 0, trem[2] = {0, 0}, vib[3] = {0, 0, 0}, wah[3] = {0, 0, 0};
	std::vector<std::array<float, 3>> forms; std::vector<std::array<float, 4>> also;
};
struct Part { std::string name; int who = -1, drum = -1; float pan = 0, send = 0, echo = 0, soft = 0, fader = 1; std::vector<float> n, db; };        // a chair in the band, for one song
struct Note { double t; float d, v; int16_t part; int16_t n; };
struct Score { std::string id; int key = 0, minor = 0, pump = 0; double dur = 0, spb = 0; float tone = 3200, sec = 2.1f, dark = 4200, cal[5] = {1, 0, 0, 0, 0}; std::vector<Part> parts; uint32_t at = 0, notes = 0; };

struct Biquad { float c0 = 1, c1 = 0, c2 = 0, a1 = 0, a2 = 0, z = 0, w = 0; void run(float* x, int n) { float Z = z, W = w; const float C0 = c0, C1 = c1, C2 = c2, A1 = a1, A2 = a2; for (int i = 0; i < n; i++) { const float s = x[i], y = C0 * s + Z; Z = C1 * s - A1 * y + W; W = C2 * s - A2 * y; x[i] = y; } z = fabsf(Z) < 1e-15f ? 0 : Z; w = fabsf(W) < 1e-15f ? 0 : W; } };
inline void low(Biquad& o, float f, float q) { const float w = float(PI2) * std::min(f, SR * .46f) / SR, al = sinf(w) / (2 * q), c = cosf(w), n = 1 / (1 + al); o.c0 = o.c2 = (1 - c) * .5f * n; o.c1 = (1 - c) * n; o.a1 = -2 * c * n; o.a2 = (1 - al) * n; }
inline void band(Biquad& o, float f, float q) { const float w = float(PI2) * std::min(f, SR * .45f) / SR, al = sinf(w) / (2 * q), n = 1 / (1 + al); o.c0 = al * n; o.c1 = 0; o.c2 = -al * n; o.a1 = -2 * cosf(w) * n; o.a2 = (1 - al) * n; }
inline Biquad bell(float f, float q, float db) { const float a = powf(10, db / 40), w = float(PI2) * f / SR, al = sinf(w) / (2 * q), c = cosf(w), n = 1 + al / a; Biquad o; o.c0 = (1 + al * a) / n; o.c1 = -2 * c / n; o.c2 = (1 - al * a) / n; o.a1 = -2 * c / n; o.a2 = (1 - al / a) / n; return o; }
inline Biquad high(float f) { const float K = tanf(float(PI2) * .5f * f / SR), b = 1 / (K + 1); Biquad o; o.c0 = b; o.c1 = -b; o.c2 = 0; o.a1 = (K - 1) / (K + 1); o.a2 = 0; return o; }
inline Biquad lowOne(float f) { const float K = tanf(float(PI2) * .5f * f / SR); Biquad o; o.c0 = o.c1 = K / (K + 1); o.c2 = 0; o.a1 = (K - 1) / (K + 1); o.a2 = 0; return o; }
inline Biquad shelf(float f, float db, bool up) { const float A = powf(10, db / 40), w = float(PI2) * f / SR, c = cosf(w), al = sinf(w) * .70710678f, q = 2 * sqrtf(A) * al, g = up ? -1.f : 1.f, n = A + 1 + g * (A - 1) * c + q; Biquad o; o.c0 = A * (A + 1 - g * (A - 1) * c + q) / n; o.c1 = g * 2 * A * (A - 1 - g * (A + 1) * c) / n; o.c2 = A * (A + 1 - g * (A - 1) * c - q) / n; o.a1 = -g * 2 * (A - 1 + g * (A + 1) * c) / n; o.a2 = (A + 1 + g * (A - 1) * c - q) / n; return o; }

// a sound ready to be read for ever: one empty number before, three after; n: where it ends, L: how much it goes back there. Sixteen bits and one factor: half the memory
struct Ring { std::vector<int16_t> x; float g = 1; int n = 0, L = 0; float m = 0; std::vector<float> brief; void keep(const std::vector<float>& f, int loop); float briefly(float d) const; };

// ---------- everything there is to play with: the tables, the samples (packed) and the scores ----------
struct Book {
	std::vector<uint8_t> data; std::vector<Sample> smp; std::map<int, std::vector<Zone>> prog; std::vector<Drum> kit; std::vector<Who> who; std::vector<Score> songs; Hit scratch{}, wind{}; std::vector<float> noise;
	bool open(const uint8_t* bytes, size_t n);
	int find(const char* id) const { for (size_t i = 0; i < songs.size(); i++) if (songs[i].id == id) return int(i); return -1; }
	const Zone& zone(int p, int n) const { const auto& Z = prog.at(p); for (const Zone& z : Z) if (n <= z.hi) return z; return Z.back(); }
	std::vector<float> unpack(int i) const;
	std::vector<float> read(int i, float ct, float secs) const;
};

// ---------- one song, with all it needs ----------
struct Layer { const Ring* o; double r; float g; };
struct Tone { int n = 0; Layer q[4]; const Zone* z = nullptr; };        // how one player plays one note
struct Song {
	const Book* book; const Score* sc; std::vector<Note> notes; std::unordered_map<uint64_t, std::unique_ptr<Ring>> shelf; std::unordered_map<uint32_t, Tone> tones; size_t bytes = 0;
	Song(const Book& b, int which);
	const Ring* ring(int smp, int bend, bool even);
	const Ring* drum(const Drum& k, int kind, int n, int len, int level);
	const Ring* harp(int m);
	static uint32_t name(int part, int n, int extra) { return uint32_t(part) << 20 | uint32_t(n) << 8 | uint32_t(extra); }
};

// ---------- somebody playing it ----------
struct Voice {
	int part = 0, at = 0, i = 0, end = 0, nq = 0; bool raw = false, on = false; const Who* w = nullptr;
	struct { const Ring* o; int64_t p, r; float g; } q[4];
	float G = 1, a = 0, life = 0, fall = 0, floor = 100, out = 1e9f, slope = 0, fade = .012f, e = 0, trem = 0, deep = 0, vib = 0, vhz = 0, vin = 0, come = 0, ct = .05f, ft = 0, hzz = 0, air = 0, ae = 0; bool pluck = false, wah = false; Biquad f, g, bp;
};
struct Player {
	std::shared_ptr<Song> song; int studio = 1;          // 0: the band alone; 1: the room; 2: the room, the echo that crosses and the wide pads
	explicit Player(std::shared_ptr<Song> s);
	void block(float* L, float* R);                      // BLOCK numbers for each ear, at SR
	void mix(float* out, int n, double step);            // both ears side by side, at the pace of whoever asks (step: how many of ours for each of his)
	void rewind();
	double where() const { return clock; }               // seconds of song already handed over
	double clock = 0;
private:
	static constexpr int MOST = 96;
	struct Seat { float l, r, s, e, g; bool soft; std::vector<Biquad> fx; bool used = false; float last[3] = {-9, 0, 0}; };
	std::vector<Seat> seats; std::vector<float> buf; Voice v[MOST]; int nv = 0; size_t next = 0; double zero = 0; int64_t pos = 0; int ni = 0;
	float duck = 1, wet = 0, wide = 0, V = 0, goal = 0, slow = .1f, env = 0, h = 1, lastL = 0, lastR = 0; int down = 0, eOn = 0, ep = 0, TE = 0, cp = 0; bool sOn = false, moves = false; std::vector<float> A, C, ch; Biquad ea, eb, eq[2][4], top[2]; std::unique_ptr<Sala> room;
	struct Turn { double t; float f, d; }; Turn turns[32]; int nt = 0;
	float tail[2][4]; float have[2][BLOCK + 4]; double phase = 0; int left = 0;
	void start(const Note& e, int at, bool& kick);
	bool sing(Voice& V, float* out, int to);
	void raise(Voice& V, const Note& e, const Part& p, float level, float G, float come);
};
}
