// The room where the notes of the challenges sound: the warm wooden one in which the songs were recorded (tools/musica/gravar.py), made light.
// A web of eight echoes whose lengths are prime numbers, so that no two of them ever fall in step: the answer is a smooth velvet, with no ring and
// no flutter. Everything in it is a sum over a run of samples, which any processor does four at a time; the treble is lost by a mean of neighbours
// instead of a filter that waits for itself; and it works at half the rate, for a room of wood gives nothing back up there. It costs a seventh of
// the engine's own reverb and rings less; and when nobody plays and the tail has gone, it does nothing at all.
#pragma once
#include <cmath>
#include <cstdint>
#include <cstring>
struct Sala {
	static constexpr int RUN = 128, ECHOES = 8, ROUND = 4096, SOFTS = 4;                          // RUN: shorter than any echo, so that a whole run can be summed at once
	static constexpr int LONG[ECHOES] = {1009, 1259, 1531, 1823, 2141, 2477, 2857, 3271};         // 46 to 148 thousandths of a second, at 22050 a second
	static constexpr int SOFT[SOFTS] = {67, 109, 167, 233};                                       // small ones that blur what comes in, one after the other
	static constexpr int WALL[ECHOES] = {131, 251, 397, 563, 751, 967, 1213, 1481};               // the first walls: 6 to 67 thousandths
	// the same echoes for a room that works at 16000 a second: the one of the songs
	static constexpr int LONG16[ECHOES] = {733, 911, 1109, 1321, 1553, 1801, 2069, 2377}, SOFT16[SOFTS] = {67, 79, 127, 167}, WALL16[ECHOES] = {97, 181, 293, 409, 547, 701, 881, 1069};
	const int *lon = LONG, *sof = SOFT, *wal = WALL; float rate = 22050.0f;
	float wet = 1.0f, sec = 1.9f, dark = 0.16f, near = 0.5f;
	float echo[ECHOES][ROUND], blur[SOFTS][ROUND], door[ROUND], keep[ECHOES], air[ECHOES];
	float last[2] = {0, 0}, low = 0; int quiet = 1 << 20; uint32_t at = 0;                        // quiet: for how long nothing has come in and nothing has come back
	Sala() { open(); }
	Sala(float seconds, float darkness) { lon = LONG16; sof = SOFT16; wal = WALL16; rate = 16000.0f; sec = seconds; dark = darkness; open(); }
	void open() {
		memset(echo, 0, sizeof echo); memset(blur, 0, sizeof blur); memset(door, 0, sizeof door); at = 0; low = last[0] = last[1] = 0; quiet = 1 << 20;
		for (int i = 0; i < ECHOES; i++) { keep[i] = powf(10.0f, -3.0f * float(lon[i]) / (rate * sec)) * 0.35355339f; air[i] = fminf(0.32f, dark * float(lon[i]) / (rate == 22050.0f ? 2046.0f : 1500.0f)); }
	}
	static void take(const float* ring, uint32_t from, float* to, int n) { from &= ROUND - 1; int a = n < int(ROUND - from) ? n : int(ROUND - from); memcpy(to, ring + from, size_t(a) * 4); if (a < n) memcpy(to + a, ring, size_t(n - a) * 4); }
	static void put(float* ring, uint32_t to, const float* from, int n) { to &= ROUND - 1; int a = n < int(ROUND - to) ? n : int(ROUND - to); memcpy(ring + to, from, size_t(a) * 4); if (a < n) memcpy(ring, from + a, size_t(n - a) * 4); }
	static void cross(float (*v)[RUN]) { for (int w = 1; w < ECHOES; w *= 2) for (int i = 0; i < ECHOES; i++) if (!(i & w)) { float *p = v[i], *q = v[i | w]; for (int j = 0; j < RUN; j++) { float s = p[j] + q[j], d = p[j] - q[j]; p[j] = s; q[j] = d; } } }       // everyone hears everyone, each in a way of their own

	// a run of the half rate: what comes in, and what each ear gets back
	void run(float* in, float* left, float* right) {
		alignas(16) float v[ECHOES][RUN], m[ECHOES][RUN], t[RUN + 2], b[RUN / 2];
		for (int h = 0; h < 2; h++) for (int k = 0; k < SOFTS; k++) {
			float* x = in + h * RUN / 2; const uint32_t now = at + uint32_t(h * RUN / 2);
			take(blur[k], now - sof[k], b, RUN / 2);
			for (int j = 0; j < RUN / 2; j++) { float w = x[j] + 0.62f * b[j]; x[j] = b[j] - 0.62f * w; b[j] = w; }
			put(blur[k], now, b, RUN / 2);
		}
		put(door, at, in, RUN);
		float strong = 0.25f;
		for (int i = 0; i < ECHOES; i++, strong *= 0.93f) { take(door, at - wal[i], m[i], RUN); for (int j = 0; j < RUN; j++) m[i][j] *= strong; }
		cross(m);
		for (int i = 0; i < ECHOES; i++) {
			take(echo[i], at - lon[i] - 1, t, RUN + 2);
			const float side = air[i] * keep[i], mid = (1.0f - 2.0f * air[i]) * keep[i];
			for (int j = 0; j < RUN; j++) v[i][j] = mid * t[j + 1] + side * (t[j] + t[j + 2]);
		}
		for (int j = 0; j < RUN; j++) left[j] = near * m[1][j] + v[0][j] - v[2][j] + v[4][j] - v[6][j];
		for (int j = 0; j < RUN; j++) right[j] = near * m[6][j] + v[1][j] + v[3][j] - v[5][j] - v[7][j];
		cross(v);
		for (int i = 0; i < ECHOES; i++) { float *p = v[i], *q = m[i]; for (int j = 0; j < RUN; j++) p[j] += q[j]; put(echo[i], at, p, RUN); }
		at += RUN;
	}

	// both ears side by side, n a multiple of 2 * RUN
	void play(const float* in, float* out, int n) {
		float loud = 0; for (int j = 0; j < n * 2; j++) { float q = fabsf(in[j]); if (q > loud) loud = q; }
		if (loud > 1e-6f) quiet = 0;
		if (quiet > 2 * ROUND) { if (out != in) memcpy(out, in, size_t(n) * 8); return; }
		alignas(16) float half[RUN], l[RUN], r[RUN];
		for (int from = 0; from + 2 * RUN <= n; from += 2 * RUN) {
			const float* a = in + from * 2; float* o = out + from * 2;
			for (int j = 0; j < RUN; j++) half[j] = 0.25f * (a[j * 4] + a[j * 4 + 1] + a[j * 4 + 2] + a[j * 4 + 3]);
			for (int j = 0; j < RUN; j++) { low += 0.0473f * (half[j] - low); half[j] -= low; }       // what rumbles (under 170) stays out
			run(half, l, r);
			float peak = 0; for (int j = 0; j < RUN; j++) { float q = fabsf(l[j]) + fabsf(r[j]); if (q > peak) peak = q; } quiet = peak * wet > 2e-5f ? 0 : quiet + RUN;
			float pl = last[0], pr = last[1];
			for (int j = 0; j < RUN; j++) { const float cl = l[j] * wet, cr = r[j] * wet; o[j * 4] = a[j * 4] + 0.5f * (pl + cl); o[j * 4 + 1] = a[j * 4 + 1] + 0.5f * (pr + cr); o[j * 4 + 2] = a[j * 4 + 2] + cl; o[j * 4 + 3] = a[j * 4 + 3] + cr; pl = cl; pr = cr; }
			last[0] = pl; last[1] = pr;
		}
	}
};
