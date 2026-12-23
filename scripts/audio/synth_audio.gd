extends Node
## 100% procedural PCM synthesizer & Chapter 1 songbook (all 7 themes + SFX).

signal sound_toggled(enabled: bool)

const SR: int = 22050
const SETTINGS_PATH: String = "user://settings.cfg"
const POOL_SIZE: int = 16
const MAX_CACHE: int = 160

var enabled: bool = true
var ducked: bool = false
var current_song: String = ""
var persistence_enabled: bool = true

var _music_bus_idx: int = -1
var _sfx_bus_idx: int = -1
var _music_players: Array[AudioStreamPlayer] = []
var _sfx_players: Array[AudioStreamPlayer] = []
var _music_cursor: int = 0
var _sfx_cursor: int = 0

var _wav_cache: Dictionary = {}
var _cache_order: Array[String] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _seq_events: Array[Dictionary] = []
var _seq_loop_len: float = 0.0
var _seq_time: float = 0.0
var _seq_idx: int = 0
var _seq_playing: bool = false
var _headless: bool = false

const NOTE_OFFSETS: Dictionary = {
	"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11,
}


func _ready() -> void:
	_rng.seed = 202612
	_headless = DisplayServer.get_name() == "headless"
	_load_prefs()
	_setup_buses()
	_setup_pools()


func _load_prefs() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		enabled = bool(cfg.get_value("audio", "enabled", true))


func set_enabled(on: bool) -> void:
	if enabled == on:
		return
	enabled = on
	if persistence_enabled:
		var cfg: ConfigFile = ConfigFile.new()
		var load_err: int = cfg.load(SETTINGS_PATH)
		if load_err == OK or load_err == ERR_FILE_NOT_FOUND:
			cfg.set_value("audio", "enabled", enabled)
			cfg.save(SETTINGS_PATH)
	if _music_bus_idx >= 0:
		AudioServer.set_bus_mute(_music_bus_idx, not enabled)
	if _sfx_bus_idx >= 0:
		AudioServer.set_bus_mute(_sfx_bus_idx, not enabled)
	sound_toggled.emit(enabled)


func toggle() -> void:
	set_enabled(not enabled)


func hush(duck: bool) -> void:
	ducked = duck
	if _music_bus_idx >= 0:
		AudioServer.set_bus_volume_db(_music_bus_idx, -15.0 if duck else -3.5)


func _setup_buses() -> void:
	_music_bus_idx = AudioServer.get_bus_index("Music")
	if _music_bus_idx < 0:
		AudioServer.add_bus()
		_music_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_music_bus_idx, "Music")
		AudioServer.set_bus_volume_db(_music_bus_idx, -3.5)
		var lpf: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
		lpf.cutoff_hz = 7600.0
		AudioServer.add_bus_effect(_music_bus_idx, lpf)
		var rev: AudioEffectReverb = AudioEffectReverb.new()
		rev.room_size = 0.44
		rev.damping = 0.55
		rev.wet = 0.22
		rev.dry = 0.85
		AudioServer.add_bus_effect(_music_bus_idx, rev)

	_sfx_bus_idx = AudioServer.get_bus_index("SFX")
	if _sfx_bus_idx < 0:
		AudioServer.add_bus()
		_sfx_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_sfx_bus_idx, "SFX")
		AudioServer.set_bus_volume_db(_sfx_bus_idx, -2.0)

	AudioServer.set_bus_mute(_music_bus_idx, not enabled)
	AudioServer.set_bus_mute(_sfx_bus_idx, not enabled)


func _setup_pools() -> void:
	for _i in POOL_SIZE:
		var mp: AudioStreamPlayer = AudioStreamPlayer.new()
		mp.bus = "Music"
		add_child(mp)
		_music_players.append(mp)
	for _i in 10:
		var sp: AudioStreamPlayer = AudioStreamPlayer.new()
		sp.bus = "SFX"
		add_child(sp)
		_sfx_players.append(sp)


func midi_to_hz(midi: float) -> float:
	return 440.0 * pow(2.0, (midi - 69.0) / 12.0)


func note_to_midi(sym: String) -> int:
	if sym.is_empty():
		return -1
	var letter: String = sym.substr(0, 1).to_upper()
	if not NOTE_OFFSETS.has(letter):
		return -1
	var base: int = int(NOTE_OFFSETS[letter])
	var pos: int = 1
	if pos < sym.length():
		var ch: String = sym.substr(pos, 1)
		if ch == "#":
			base += 1
			pos += 1
		elif ch == "b":
			base -= 1
			pos += 1
	var oct_str: String = sym.substr(pos)
	var oct: int = int(oct_str) if not oct_str.is_empty() else 4
	return (oct + 1) * 12 + base


func _octave_base_midi(midi: int) -> int:
	var m: int = clampi(midi, 28, 102)
	return clampi(int(round(float(m) / 12.0)) * 12, 36, 96)


func get_instrument_stream(kind: String, midi: int) -> AudioStreamWAV:
	var base_m: int = _octave_base_midi(midi)
	var key: String = "%s_%d" % [kind, base_m]
	if _wav_cache.has(key):
		return _wav_cache[key] as AudioStreamWAV
	var stream: AudioStreamWAV = synthesize_note(kind, base_m)
	_wav_cache[key] = stream
	_cache_order.append(key)
	while _cache_order.size() > MAX_CACHE:
		var old_k: String = _cache_order.pop_front()
		_wav_cache.erase(old_k)
	return stream


func synthesize_note(kind: String, midi: int) -> AudioStreamWAV:
	var f: float = midi_to_hz(float(midi))
	var parts: Array = []
	var dur: float = 1.0
	var att: float = 0.004
	var knock: float = 0.08
	var kcut: float = 2000.0
	var lpc: float = 5500.0
	var tremolo_hz: float = 0.0

	match kind:
		"bell":
			parts = [[f, 1.0, 1.25], [f * 2.76, 0.42, 0.45], [f * 5.4, 0.2, 0.22], [f * 8.93, 0.09, 0.12]]
			dur = 1.9
			att = 0.003
			knock = 0.04
			kcut = 3000.0
			lpc = 8200.0
		"pan":
			# Steel pan: strong fundamental, bright octave and twelfth (index.html L1434)
			parts = [[f, 1.0, 0.68], [f * 2.0, 0.55, 0.38], [f * 3.01, 0.24, 0.22], [f * 4.02, 0.10, 0.12], [f * 1.5, 0.04, 0.18]]
			dur = 1.35
			att = 0.002
			knock = 0.10
			kcut = 3000.0
			lpc = 8000.0
		"kal":
			parts = [[f, 1.0, 0.72], [f * 5.9, 0.16, 0.06], [f * 2.01, 0.07, 0.28]]
			dur = 1.1
			att = 0.003
			knock = 0.06
			kcut = 2000.0
			lpc = 6500.0
		"pno":
			var tau_p: float = clampf(1.85 - float(midi - 40) * 0.025, 0.42, 1.8)
			var q: float = 0.5 if midi > 70 else 0.62
			parts = [
				[f, 1.0, tau_p],
				[f * 1.0012, 0.45, tau_p * 0.94],
				[f * 2.002, 0.42 * q, tau_p * 0.55],
				[f * 3.005, 0.22 * q * q, tau_p * 0.36],
				[f * 4.01, 0.1 * q * q, tau_p * 0.22],
			]
			dur = minf(1.8, tau_p * 1.6)
			att = 0.006
			knock = 0.09
			kcut = 1400.0
			lpc = 3800.0
		"vibe":
			parts = [[f, 1.0, 1.35], [f * 4.0, 0.2, 0.35], [f * 10.1, 0.03, 0.06]]
			dur = 1.85
			att = 0.004
			knock = 0.05
			kcut = 1200.0
			lpc = 5600.0
			tremolo_hz = 4.9
		"bass":
			parts = [[f, 0.7, 0.55], [f * 2.003, 1.0, 0.38], [f * 3.01, 0.62, 0.24], [f * 4.02, 0.36, 0.15]]
			dur = 1.15
			att = 0.006
			knock = 0.18
			kcut = 520.0
			lpc = 2800.0
		"ep":
			var tau_e: float = clampf(1.5 - float(midi - 48) * 0.025, 0.45, 1.5)
			parts = [[f, 1.0, tau_e], [f * 2.0, 0.3, tau_e * 0.36], [f * 3.0, 0.09, tau_e * 0.18], [f * 14.2, 0.05, 0.02]]
			dur = minf(1.75, tau_e * 1.7)
			att = 0.004
			knock = 0.03
			kcut = 2000.0
			lpc = 6200.0
		"rub":
			var tau_r: float = clampf(1.05 - float(midi - 45) * 0.02, 0.25, 1.05)
			parts = [[f, 1.0, tau_r], [f * 4.0, 0.26, tau_r * 0.22], [f * 9.2, 0.04, 0.04]]
			dur = minf(1.15, tau_r * 1.55)
			att = 0.005
			knock = 0.07
			kcut = 1400.0
			lpc = 4200.0
		_: # wood
			parts = [[f, 1.0, 0.16], [f * 3.0, 0.32, 0.06], [f * 6.3, 0.1, 0.025]]
			dur = 0.46
			att = 0.002
			knock = 0.14
			kcut = 1200.0
			lpc = 3400.0

	return _render_partials(parts, dur, att, knock, kcut, lpc, tremolo_hz)


func _render_partials(parts: Array, dur: float, att: float, knock: float, kcut: float, lpc: float, tremolo_hz: float) -> AudioStreamWAV:
	var n: int = maxi(64, int(float(SR) * dur))
	var buf: PackedFloat32Array = PackedFloat32Array()
	buf.resize(n)
	var tau_inv: float = 1.0 / float(SR)

	for p in parts:
		var pa: Array = p as Array
		var pf: float = float(pa[0])
		if pf > float(SR) * 0.46:
			continue
		var amp: float = float(pa[1])
		var decay: float = maxf(0.01, float(pa[2]))
		var omega: float = TAU * pf * tau_inv
		var dec_k: float = exp(-tau_inv / decay)
		var env: float = amp
		var phase: float = 0.0
		for i in n:
			if env < 0.00015:
				break
			buf[i] += sin(phase) * env
			phase += omega
			env *= dec_k

	if knock > 0.001:
		var lp: float = 0.0
		var seed_v: int = 17
		var ka: float = 1.0 - exp(-TAU * kcut * tau_inv)
		var k_len: int = mini(n, int(float(SR) * 0.025))
		var k_dec: float = float(SR) * 0.00635
		var k_amp: float = knock * 0.5
		for i in k_len:
			seed_v = (seed_v * 16807) % 2147483647
			var noise: float = (float(seed_v) / 1073741823.5) - 1.0
			lp += (noise - lp) * ka
			buf[i] += lp * k_amp * exp(-float(i) / k_dec)

	var sm: float = 1.0 - exp(-TAU * lpc * tau_inv)
	var z: float = 0.0
	var att_n: int = maxi(1, int(float(SR) * maxf(0.001, att)))
	var fade_n: int = maxi(1, int(float(SR) * 0.045))
	var peak: float = 0.0001
	for i in n:
		z += (buf[i] - z) * sm
		var env_a: float = float(i) / float(att_n) if i < att_n else 1.0
		var rem: int = n - 1 - i
		var env_f: float = float(rem) / float(fade_n) if rem < fade_n else 1.0
		var tr: float = 1.0
		if tremolo_hz > 0.0:
			tr = 1.0 - 0.22 * (0.5 - 0.5 * cos(TAU * tremolo_hz * float(i) * tau_inv))
		var v: float = z * env_a * env_f * tr
		buf[i] = v
		var av: float = absf(v)
		if av > peak:
			peak = av

	var norm: float = 0.85 / peak
	var pcm: PackedByteArray = PackedByteArray()
	pcm.resize(n * 2)
	for i in n:
		var s: int = clampi(int(round(buf[i] * norm * 32767.0)), -32767, 32767)
		pcm.encode_s16(i * 2, s)

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SR
	wav.stereo = false
	wav.data = pcm
	return wav


func _acquire_player(pool: Array[AudioStreamPlayer], is_music: bool) -> AudioStreamPlayer:
	for p in pool:
		if not p.playing:
			return p
	if is_music:
		var p: AudioStreamPlayer = pool[_music_cursor]
		_music_cursor = (_music_cursor + 1) % pool.size()
		return p
	var sp: AudioStreamPlayer = pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % pool.size()
	return sp


func play_note(kind: String, midi: int, vol: float = 0.6, is_music: bool = false) -> void:
	if _headless or not enabled:
		return
	var m: int = clampi(midi, 28, 102)
	var base_m: int = _octave_base_midi(m)
	var stream: AudioStreamWAV = get_instrument_stream(kind, m)
	var player: AudioStreamPlayer = _acquire_player(_music_players if is_music else _sfx_players, is_music)
	player.stream = stream
	player.volume_db = linear_to_db(clampf(vol, 0.01, 1.5))
	player.pitch_scale = pow(2.0, float(m - base_m) / 12.0)
	player.play()


func play_sfx(sfx_name: String) -> void:
	if _headless or not enabled:
		return
	match sfx_name:
		"tap":
			play_note("wood", 76, 0.28)
		"tick":
			play_note("wood", 84, 0.14)
		"pop":
			play_note("kal", 79, 0.34)
		"step":
			play_note("wood", 50 + _rng.randi_range(0, 4), 0.1)
		"item":
			play_note("bell", 72, 0.50)
			play_note("bell", 76, 0.42)
			play_note("bell", 79, 0.48)
		"ok":
			play_note("bell", 76, 0.42)
			play_note("kal", 84, 0.45)
		"bad":
			play_note("wood", 52, 0.48)
		"shake":
			play_note("rub", 62, 0.32)
			play_note("wood", 69, 0.24)
		"chop":
			play_note("wood", 50, 0.58)
			play_note("bass", 42, 0.34)
		"hammer":
			play_note("wood", 60, 0.48)
			play_note("wood", 72, 0.30)
		"build":
			play_note("wood", 55, 0.45)
			play_note("rub", 67, 0.36)
		"sneeze":
			play_note("wood", 48, 0.62)
			play_note("kal", 81, 0.40)
			play_note("rub", 74, 0.38)
		"splash":
			play_note("vibe", 64, 0.30)
			play_note("kal", 76, 0.26)
			play_note("wood", 56, 0.28)
		"clank":
			play_note("pan", 57, 0.52)
			play_note("wood", 48, 0.40)
		"bonk":
			play_note("bass", 40, 0.65)
			play_note("wood", 55, 0.55)
		"bats":
			play_note("kal", 88, 0.24)
			play_note("kal", 91, 0.22)
		"cluck":
			play_note("wood", 72 + _rng.randi_range(-2, 3), 0.32)
		"croak":
			play_note("rub", 55 + _rng.randi_range(0, 7), 0.42)
		"baa":
			play_note("ep", 69 + _rng.randi_range(-2, 5), 0.38)
		"woof":
			play_note("wood", 48, 0.44)
			play_note("bass", 52, 0.28)
		"oink":
			play_note("rub", 58, 0.38)
			play_note("wood", 62, 0.30)
		"crystal":
			var notes: Array[int] = [76, 79, 83, 86, 88, 91]
			play_note("bell", notes[_rng.randi_range(0, notes.size() - 1)], 0.44)
		"hop":
			play_note("kal", 72, 0.32)
			play_note("kal", 79, 0.26)
		"land":
			play_note("bass", 43, 0.40)
			play_note("rub", 55, 0.32)
		"catch":
			play_note("bell", 84, 0.45)
			play_note("kal", 88, 0.36)
		"wind":
			play_note("vibe", 81, 0.26)
			play_note("bell", 88, 0.18)
		"meow":
			play_note("ep", 79, 0.35)
			play_note("bell", 86, 0.22)
		_:
			play_note("wood", 74, 0.22)


func get_song_event_count() -> int:
	return _seq_events.size()


func _stop_music_players() -> void:
	for p in _music_players:
		if p.playing:
			p.stop()


func play_song(song_name: String) -> void:
	if current_song == song_name and _seq_playing:
		return
	_stop_music_players()
	current_song = song_name
	_seq_events.clear()
	_seq_time = 0.0
	_seq_idx = 0
	match song_name:
		"title":
			_build_title_song()
		"vila":
			_build_vila_song()
		"festa":
			_build_festa_song()
		"bosque":
			_build_bosque_song()
		"praia":
			_build_praia_song()
		"tunel":
			_build_tunel_song()
		"colina":
			_build_colina_song()
		"cratera":
			_build_ch2_space_song(88.0, [45, 48, 52, 50], "A5:2 C6:1 E6:1 D6:2 | B5:1 C6:1 A5:2 r:2 | E6:2 D6:1 C6:1 B5:2 | G5:1 A5:1 E5:4", "bell", "vibe")
		"feira":
			_build_ch2_funk_song(112.0, [40, 40, 43, 45, 47, 45, 43, 42])
		"jardim":
			_build_ch2_space_song(84.0, [41, 45, 48, 46], "F5:2 A5:1 C6:1 Bb5:2 | A5:1 G5:1 F5:2 r:2 | C6:2 D6:1 C6:1 A5:2 | G5:1 F5:1 C5:4", "kal", "bell")
		"deserto":
			_build_ch2_space_song(94.0, [38, 41, 45, 43], "D5:1.5 F5:0.5 A5:1 G5:1 F5:2 | E5:1.5 G5:0.5 Bb5:1 A5:1 E5:2 | A5:1.5 C6:0.5 Bb5:1 A5:1 G5:2 | F5:1 E5:1 D5:4", "kal", "vibe")
		"piramide":
			_build_ch2_funk_song(120.0, [45, 48, 50, 52, 48, 45, 43, 45])
		"sotao":
			_build_ch3_paris_song(86.0, [38, 45, 41, 43], "D6:1 A5:1 F5:1 | E5:2 G5:1 | F5:1 A5:1 D6:1 | C#6:3 | D6:1 C6:1 Bb5:1 | A5:2 G5:1 | F5:1 E5:1 D5:1 | A5:3", "bell")
		"dauphine", "cais":
			_build_ch3_paris_song(108.0, [48, 45, 41, 43], "E5:1 G5:1 C6:1 | B5:2 A5:1 | G5:1 F5:1 E5:1 | D5:3 | F5:1 A5:1 D6:1 | C6:2 B5:1 | A5:1 G5:1 F5:1 | E5:3", "pno")
		"notredame", "torres":
			_build_ch3_paris_song(92.0, [43, 47, 48, 45], "G5:1.5 B5:0.5 D6:1 | C6:2 B5:1 | A5:1 G5:1 F#5:1 | G5:3 | D6:1.5 C6:0.5 B5:1 | A5:2 G5:1 | E5:1 F#5:1 A5:1 | G5:3", "vibe")
		"marte", "bagatelle":
			_build_ch3_paris_song(116.0, [41, 45, 46, 48], "F5:1 A5:1 C6:1 | D6:2 C6:1 | Bb5:1 A5:1 G5:1 | A5:3 | C6:1 D6:1 F6:1 | E6:2 D6:1 | C6:1 Bb5:1 A5:1 | F5:3", "pno")
		"montmartre":
			_build_ch3_paris_song(100.0, [45, 41, 43, 40], "A5:1 C6:1 E6:1 | D6:2 C6:1 | B5:1 A5:1 G#5:1 | A5:3 | C6:1 E6:1 G6:1 | F6:2 E6:1 | D6:1 C6:1 B5:1 | A5:3", "vibe")
		_:
			_seq_playing = false
			return
	_seq_playing = _seq_events.size() > 0


func stop_song() -> void:
	_seq_playing = false
	current_song = ""
	_stop_music_players()


func _add_mel(start_beat: float, spb: float, pattern: String, inst: String, vol: float, transpose: int = 0) -> void:
	var beat: float = start_beat
	var tokens: PackedStringArray = pattern.replace("|", " ").split(" ", false)
	for tok in tokens:
		var parts: PackedStringArray = tok.split(":")
		if parts.size() < 2:
			continue
		var sym: String = parts[0]
		var dur_b: float = float(parts[1])
		if sym != "r":
			var m: int = note_to_midi(sym)
			if m >= 0:
				_seq_events.append({"t": beat * spb, "inst": inst, "m": m + transpose, "v": vol})
		beat += dur_b


func _add_chord(beat: float, spb: float, notes: Array, inst: String, vol: float) -> void:
	for n in notes:
		_seq_events.append({"t": beat * spb, "inst": inst, "m": int(n), "v": vol})


func _sort_seq() -> void:
	_seq_events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("t", 0.0)) < float(b.get("t", 0.0))
	)


func _build_title_song() -> void:
	var spb: float = 60.0 / 92.0
	var lu1: String = "E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:2 E5:1 | C5:3"
	var lu2: String = "E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:1 E5:1 G5:1 | D5:3"
	var lub: String = "A5:1 C6:1 A5:1 | G5:2 E5:1 | F5:1 E5:1 D5:1 | E5:3"
	_add_mel(0.0, spb, "G6:0.5 E6:0.5 C6:2 | G6:0.5 E6:0.5 C6:2", "bell", 0.16)
	_add_mel(6.0, spb, lu1, "bell", 0.36, 12)
	_add_mel(6.0, spb, lu1, "kal", 0.22, 0)
	_add_mel(18.0, spb, lu2, "bell", 0.36, 12)
	_add_mel(18.0, spb, lu2, "kal", 0.22, 0)
	_add_mel(30.0, spb, lub, "vibe", 0.26, 0)
	_add_mel(30.0, spb, "C6:3 | B5:3 | A5:2 B5:1 | G5:3", "bell", 0.18, 0)
	var chords: Array = [
		[48, [60, 64, 67, 71]], [48, [60, 64, 67, 71]],
		[48, [60, 64, 67, 71]], [45, [57, 60, 64, 67]], [50, [62, 65, 69]], [48, [60, 64, 67]],
		[48, [60, 64, 67, 71]], [41, [57, 60, 64, 67]], [40, [55, 59, 62]], [43, [59, 62, 65]],
		[41, [57, 60, 64]], [40, [55, 59, 62]], [50, [62, 65, 69]], [43, [59, 62, 67]],
	]
	for i in chords.size():
		var pair: Array = chords[i] as Array
		var b: float = float(i * 3)
		_seq_events.append({"t": b * spb, "inst": "bass", "m": int(pair[0]), "v": 0.22})
		_add_chord(b + 1.0, spb, pair[1] as Array, "pno", 0.10)
		_add_chord(b + 2.0, spb, pair[1] as Array, "pno", 0.08)
	_seq_loop_len = 42.0 * spb
	_sort_seq()


func _build_vila_song() -> void:
	var spb: float = 60.0 / 154.0
	var va: String = "D5:1 G5:1 B5:1 A5:1 G5:1 | E5:1 G5:1 C6:1 B5:2 | A5:1 G5:0.5 F#5:0.5 G5:1 A5:1 B5:1 | B5:1.5 C6:0.5 B5:1 G#5:2 | A5:1 C6:1 E6:1 D6:1 C6:1 | B5:1 D6:1 G5:1 F#5:0.5 G5:0.5 E5:1 | A5:1 G5:1 E5:1 D5:2 | G5:3 r:2"
	var vb: String = "E6:2 D6:1 C6:1 B5:1 | D6:2 B5:1 A5:1 F#5:1 | C6:1 B5:1 A5:1 G5:1 E5:1 | F#5:3 A5:2"
	_add_mel(0.0, spb, "D6:1 B5:1 G5:1 A5:2 | B5:3 r:2", "vibe", 0.24)
	_add_mel(10.0, spb, va, "vibe", 0.30)
	_add_mel(10.0, spb, va, "kal", 0.18)
	_add_mel(50.0, spb, vb, "bell", 0.24)
	_add_mel(50.0, spb, vb, "pno", 0.20, -12)
	var prog: Array = [
		[43, [59, 62, 66, 69]], [48, [60, 64, 67, 71]],
		[43, [59, 62, 66, 69]], [48, [60, 64, 67, 71]], [45, [57, 60, 64, 67]], [47, [59, 62, 66]],
		[45, [57, 60, 64, 67]], [43, [59, 62, 66]], [45, [57, 60, 64]], [43, [59, 62, 67]],
		[48, [60, 64, 67, 71]], [47, [59, 62, 66]], [45, [57, 60, 64]], [50, [62, 66, 69]],
	]
	for i in prog.size():
		var pair: Array = prog[i] as Array
		var b: float = float(i * 5)
		_seq_events.append({"t": b * spb, "inst": "bass", "m": int(pair[0]), "v": 0.20})
		_add_chord(b + 1.0, spb, pair[1] as Array, "pno", 0.085)
		_add_chord(b + 3.0, spb, pair[1] as Array, "pno", 0.095)
	_seq_loop_len = 70.0 * spb
	_sort_seq()


func _build_festa_song() -> void:
	# Joyful upbeat 5/4 festival waltz (index.html L1093)
	var spb: float = 60.0 / 182.0
	var va: String = "D5:1 G5:1 B5:1 A5:1 G5:1 | E5:1 G5:1 C6:1 B5:2 | A5:1 G5:0.5 F#5:0.5 G5:1 A5:1 B5:1 | B5:1.5 C6:0.5 B5:1 G#5:2 | A5:1 C6:1 E6:1 D6:1 C6:1 | B5:1 D6:1 G5:1 F#5:0.5 G5:0.5 E5:1 | A5:1 G5:1 E5:1 D5:2 | G5:3 r:2"
	_add_mel(0.0, spb, "D6:1 B5:1 G5:1 A5:2 | B5:3 r:2 | D6:1 B5:1 G5:1 A5:2 | B5:3 r:2", "bell", 0.26)
	_add_mel(20.0, spb, va, "pan", 0.30)
	_add_mel(20.0, spb, va, "vibe", 0.22, 12)
	_add_mel(60.0, spb, va, "pan", 0.32, 2) # Up a whole tone for the celebration!
	var prog: Array = [43, 48, 43, 48, 45, 47, 45, 43, 45, 43, 48, 50, 45, 50, 47, 49, 47, 45, 47, 52]
	for i in prog.size():
		var b: float = float(i * 5)
		var root_m: int = int(prog[i])
		_seq_events.append({"t": b * spb, "inst": "bass", "m": root_m, "v": 0.24})
		_seq_events.append({"t": (b + 1.0) * spb, "inst": "wood", "m": 78, "v": 0.14})
		_seq_events.append({"t": (b + 3.0) * spb, "inst": "wood", "m": 81, "v": 0.14})
		_add_chord(b + 2.0, spb, [root_m + 12, root_m + 16, root_m + 19], "pno", 0.09)
	_seq_loop_len = 100.0 * spb
	_sort_seq()


func _build_bosque_song() -> void:
	# Dreamy 7/4 D minor forest lullaby (index.html L1102)
	var spb: float = 60.0 / 92.0
	var m1: String = "A5:2 C6:1 B5:1 A5:3 | G5:2 A5:1 B5:1 E5:3 | F5:2 A5:1 E6:1 D6:3 | Bb5:1 A5:1 G5:1 E5:1 A5:3"
	var m2: String = "C6:2 E6:1 D6:1 C6:3 | Bb5:2 D6:1 A5:1 G5:3 | F5:1 A5:1 C6:1 E6:1 D6:3 | D6:1 B5:1 A5:1 F5:1 A5:3"
	_add_mel(0.0, spb, m1, "kal", 0.26)
	_add_mel(0.0, spb, m1, "bell", 0.18, 12)
	_add_mel(28.0, spb, m2, "vibe", 0.26)
	_add_mel(28.0, spb, m2, "kal", 0.18, -12)
	var roots: Array[int] = [38, 43, 46, 45, 41, 39, 38, 45]
	for i in roots.size():
		var b: float = float(i * 7)
		var r: int = roots[i]
		_seq_events.append({"t": b * spb, "inst": "bass", "m": r, "v": 0.20})
		_add_chord(b + 1.5, spb, [r + 12, r + 15, r + 19], "vibe", 0.08)
		_add_chord(b + 4.5, spb, [r + 12, r + 17, r + 22], "pno", 0.07)
	_seq_loop_len = 56.0 * spb
	_sort_seq()


func _build_praia_song() -> void:
	# Sunny F major calypso with steel pans (index.html L1113)
	var spb: float = 60.0 / 118.0
	var a1: String = "F5:0.5 A5:0.5 C6:0.75 A5:0.25 C6:0.5 D6:1 C6:0.5 | Bb5:0.5 D6:0.5 F6:0.75 D6:0.25 C6:1.5 r:0.5 | Bb5:0.5 A5:0.5 G5:0.75 A5:0.25 Bb5:0.5 C6:1 E5:0.5 | F5:3 r:1"
	var a2: String = "F5:0.5 A5:0.5 C6:0.75 A5:0.25 C6:0.5 D6:1 C6:0.5 | Bb5:0.5 D6:0.5 F6:0.75 D6:0.25 C6:1 A5:1 | G5:0.5 A5:0.5 Bb5:0.5 G5:0.5 E5:0.75 G5:0.25 C6:1 | F5:3 r:1"
	_add_mel(0.0, spb, "C6:0.5 A5:0.5 F5:0.5 A5:0.5 C6:2 | A5:1.5 G5:0.5 F5:2", "vibe", 0.24)
	_add_mel(8.0, spb, a1, "pan", 0.30)
	_add_mel(24.0, spb, a2, "pan", 0.30)
	_add_mel(24.0, spb, a2, "vibe", 0.14, 12)
	var prog: Array = [41, 46, 41, 46, 43, 48, 41, 41, 43, 48]
	for i in prog.size():
		var b: float = float(i * 4)
		var r: int = int(prog[i])
		_seq_events.append({"t": b * spb, "inst": "bass", "m": r, "v": 0.22})
		_seq_events.append({"t": (b + 2.0) * spb, "inst": "bass", "m": r + 7, "v": 0.16})
		_add_chord(b + 1.5, spb, [r + 16, r + 19, r + 24], "rub", 0.08)
		_add_chord(b + 3.5, spb, [r + 16, r + 19, r + 24], "rub", 0.07)
	_seq_loop_len = 40.0 * spb
	_sort_seq()


func _build_tunel_song() -> void:
	# Mysterious E minor 5/4 bass + water drops (index.html L1128)
	var spb: float = 60.0 / 124.0
	var mel: String = "E4:1.5 F4:1.5 G4:1 F4:1 | E4:5 | B4:1.5 C5:1.5 Bb4:1 G4:1 | B4:5 | E5:1.5 D5:1.5 C5:1 B4:1 | Bb4:3 G4:2 | F4:1.5 G4:1.5 F4:1 D#4:1 | E4:5"
	_add_mel(10.0, spb, mel, "vibe", 0.22)
	var p1: Array[int] = [40, 41, 40, 43, 41]
	var drips: Array[int] = [76, 79, 81, 83, 84, 86, 88]
	for bar in 10:
		var b: float = float(bar * 5)
		_seq_events.append({"t": b * spb, "inst": "bass", "m": p1[bar % p1.size()], "v": 0.26})
		_seq_events.append({"t": (b + 1.5) * spb, "inst": "bass", "m": 40, "v": 0.18})
		_seq_events.append({"t": (b + 3.0) * spb, "inst": "bass", "m": 43 if bar % 2 == 0 else 39, "v": 0.20})
		_seq_events.append({"t": (b + 2.5) * spb, "inst": "bell", "m": drips[(bar * 3) % drips.size()], "v": 0.14})
		if bar % 2 == 1:
			_seq_events.append({"t": (b + 4.0) * spb, "inst": "bell", "m": drips[(bar * 5 + 1) % drips.size()], "v": 0.12})
	_seq_loop_len = 50.0 * spb
	_sort_seq()


func _build_colina_song() -> void:
	# Soaring Eb major 9/8 (4.5 beat) sky piano & chimes (index.html L1138)
	var spb: float = 60.0 / 138.0
	var ma: String = "G5:1 Bb5:1 C6:1 Bb5:1.5 | G5:1 F5:1 Eb5:1 F5:1.5 | Eb5:1 G5:1 Bb5:1 C6:1.5 | Bb5:3 F5:1.5 | G5:1 Bb5:1 D6:1 Eb6:1.5 | D6:1 C6:1 Bb5:1 G5:1.5 | Ab5:1 C6:1 Bb5:1 G5:0.5 F5:1 | Eb5:4.5"
	_add_mel(0.0, spb, ma, "vibe", 0.26)
	_add_mel(0.0, spb, ma, "bell", 0.14, 12)
	var roots: Array[int] = [39, 36, 44, 46, 39, 36, 41, 39]
	for i in roots.size():
		var b: float = float(i) * 4.5
		var r: int = roots[i]
		_seq_events.append({"t": b * spb, "inst": "bass", "m": r, "v": 0.20})
		_add_chord(b + 0.5, spb, [r + 12, r + 15, r + 19], "pno", 0.08)
		_add_chord(b + 2.0, spb, [r + 19, r + 22], "pno", 0.07)
		_add_chord(b + 3.5, spb, [r + 12, r + 19], "pno", 0.07)
	_seq_loop_len = 36.0 * spb
	_sort_seq()


func _build_ch2_space_song(bpm: float, roots: Array, mel: String, lead: String, pad: String) -> void:
	var spb: float = 60.0 / bpm
	_add_mel(0.0, spb, mel, lead, 0.28)
	_add_mel(0.0, spb, mel, pad, 0.14, 12)
	for i in roots.size():
		var b: float = float(i * 6)
		var r: int = int(roots[i])
		_seq_events.append({"t": b * spb, "inst": "bass", "m": r, "v": 0.22})
		_add_chord(b + 1.0, spb, [r + 12, r + 15, r + 19], pad, 0.08)
		_add_chord(b + 3.5, spb, [r + 14, r + 19, r + 24], "bell", 0.06)
	_seq_loop_len = float(roots.size() * 6) * spb
	_sort_seq()


func _build_ch2_funk_song(bpm: float, roots: Array) -> void:
	var spb: float = 60.0 / bpm
	var mel: String = "E5:0.5 G5:0.5 A5:0.5 B5:0.5 D6:1 B5:0.5 A5:0.5 | G5:0.5 E5:0.5 G5:1 A5:1 r:1 | B5:0.5 D6:0.5 E6:0.5 D6:0.5 B5:1 A5:1 | G5:0.5 A5:0.5 B5:1 E5:2"
	_add_mel(0.0, spb, mel, "pan", 0.26)
	_add_mel(16.0, spb, mel, "vibe", 0.24, 12)
	for i in roots.size():
		var b: float = float(i * 4)
		var r: int = int(roots[i])
		_seq_events.append({"t": b * spb, "inst": "bass", "m": r, "v": 0.28})
		_seq_events.append({"t": (b + 1.5) * spb, "inst": "bass", "m": r + 12, "v": 0.18})
		_seq_events.append({"t": (b + 2.5) * spb, "inst": "bass", "m": r + 7, "v": 0.20})
		_seq_events.append({"t": (b + 1.0) * spb, "inst": "wood", "m": 76, "v": 0.14})
		_seq_events.append({"t": (b + 3.0) * spb, "inst": "wood", "m": 82, "v": 0.15})
		_add_chord(b + 2.0, spb, [r + 15, r + 19, r + 22], "rub", 0.09)
	_seq_loop_len = float(roots.size() * 4) * spb
	_sort_seq()


func _build_ch3_paris_song(bpm: float, roots: Array, mel: String, lead: String) -> void:
	# 3/4 Parisian musette & impressionist waltz
	var spb: float = 60.0 / bpm
	_add_mel(0.0, spb, mel, lead, 0.28)
	_add_mel(0.0, spb, mel, "bell", 0.10, 12)
	for i in (roots.size() * 2):
		var b: float = float(i * 3)
		var r: int = int(roots[i % roots.size()])
		_seq_events.append({"t": b * spb, "inst": "bass", "m": r, "v": 0.22})
		_add_chord(b + 1.0, spb, [r + 12, r + 16, r + 19], "pno", 0.09)
		_add_chord(b + 2.0, spb, [r + 12, r + 16, r + 19], "pno", 0.08)
	_seq_loop_len = float(roots.size() * 6) * spb
	_sort_seq()


func _process(delta: float) -> void:
	if not _seq_playing or _seq_events.is_empty() or _headless or not enabled:
		return
	_seq_time += minf(delta, 0.1)
	if _seq_loop_len > 0.0 and _seq_time >= _seq_loop_len:
		while _seq_idx < _seq_events.size():
			var ev_end: Dictionary = _seq_events[_seq_idx]
			play_note(str(ev_end.get("inst", "bell")), int(ev_end.get("m", 60)), float(ev_end.get("v", 0.3)), true)
			_seq_idx += 1
		_seq_time = fmod(_seq_time, _seq_loop_len)
		_seq_idx = 0
	while _seq_idx < _seq_events.size():
		var ev: Dictionary = _seq_events[_seq_idx]
		var ev_t: float = float(ev.get("t", 0.0))
		if ev_t <= _seq_time:
			play_note(str(ev.get("inst", "bell")), int(ev.get("m", 60)), float(ev.get("v", 0.3)), true)
			_seq_idx += 1
		else:
			break
