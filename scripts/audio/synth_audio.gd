extends Node
## Everything one hears, played by the band of the soundfont nostalgia.sf2 (tools/musica).
## The songs are played live, from their scores, by the band of nativo/src/banda.cpp: it costs a processor about as much as unpacking
## a recording did, and a song fits in a hundredth of the room. How much of a studio it plays in (a room, an echo) goes by what
## the device can spare. The little sounds of the interface and the notes of the challenges are single notes of the same band, always
## on the five notes of the song that is on, so that nothing is ever out of tune.

signal sound_toggled(enabled: bool)

const SETTINGS_PATH: String = "user://settings.cfg"
const BAND_PATH: String = "res://audio/banda.bin"
const BANK_PATH: String = "res://audio/notas.res"

## the key of each song (0: C) and whether it is a sad one
const SONGS: Dictionary = {
	"title": [0, false], "vila": [7, false], "festa": [7, false], "bosque": [2, true], "praia": [5, false], "tunel": [4, true], "colina": [3, false],
	"cratera": [9, false], "feira0": [4, true], "feira": [4, true], "jardim": [2, true], "deserto": [4, false], "piramide0": [9, true], "piramide": [9, true], "voo": [0, false],
	"sotao": [2, false], "dauphine": [5, false], "cais": [9, false], "notredame": [2, true], "torres": [4, false], "marte": [0, false], "montmartre": [0, true], "bagatelle": [7, false], "aurora": [2, false], "voo3": [2, false],
	"barra": [2, false], "mercado": [7, false], "pelourinho": [4, true], "olodum": [9, true], "porto": [10, false], "prova": [2, false], "dunas": [9, false], "aeroporto": [0, false], "noite": [0, false], "voo4": [2, false],
	"casa": [5, false], "quarto": [10, false], "rua": [0, false], "farmacia": [7, true], "praca0": [2, true], "praca": [2, true], "balada": [3, false], "surpresa": [10, false], "ninar": [0, false],
}
const JOY: Array[int] = [0, 2, 4, 7, 9]
const BLUE: Array[int] = [0, 3, 5, 7, 10]
const STEPS: Dictionary = {1: 0, 2: 1, 3: 2, 5: 3, 6: 4}      ## the degrees of the scale the effects are written in
const VOICES: int = 14
## Songs in which something has to happen exactly on time (the strokes of the race, the dance of the statues): they play on "Stage",
## as close to the ears as the little sounds. All the others play on "Music", and our own engine (nativo/motor) takes them more
## than half a second ahead, so that no picture that takes too long can leave them without what to play.
const CLOSE: Array[String] = ["prova", "surpresa"]
const QUIET: float = -60.0
const STEPS_OF_MUSIC: Array[float] = [0.0, 0.14, 0.3, 0.5, 0.72, 1.0]     ## how loud the songs are at each mark of the menu
const CHEAP: float = 0.035                   ## the room and the echo are for whoever plays the song with less of a processor than this

var enabled: bool = true
var music_level: int = 4                         ## which mark of the menu the songs are at (a little under the others, to begin with)
var ducked: bool = false
var current_song: String = ""
var persistence_enabled: bool = true

var _music_bus: int = -1
var _stage_bus: int = -1
var _solo_bus: int = -1
var _decks: Array[AudioStreamPlayer] = []       ## two, so that a song can leave while the next one comes
var _fades: Array = [null, null]
var _dimmer: Tween = null
var _light: float = 1.0                          ## how much of the song is let through: all of it, or nothing during the challenges
var _deck: int = 0
var _song: AudioStream = null                    ## the one that is getting ready (VelvetSong, nativo/src/banda_godot.cpp)
var _task: int = -1                              ## the thread where it does
var _put_off: String = ""                        ## another one was asked for meanwhile
var _band: AudioStream = null                    ## the band itself: what is common to all songs
var _band_task: int = -1
var _studio: int = 0
var _weighed: float = 0.0
var _pool: Array[AudioStreamPlayer] = []
var _cursor: int = 0
var _bank: NoteBank = null
var _bank_asked: bool = false
var _last: Dictionary = {}
var _headless: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_headless = DisplayServer.get_name() == "headless"
	_load_prefs()
	_music_bus = _bus("Music", 0.0)
	_stage_bus = _bus("Stage", 0.0)
	var sfx: int = _bus("SFX", -5.0)
	_solo_bus = _bus("Solo", -4.0)
	AudioServer.add_bus_effect(_solo_bus, _room())
	for b: int in [_music_bus, _stage_bus, sfx, _solo_bus]:
		AudioServer.set_bus_mute(b, not enabled)
	for k in 2:
		var d: AudioStreamPlayer = AudioStreamPlayer.new()
		d.bus = &"Music"
		add_child(d)
		_decks.append(d)
	for _i in VOICES:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_pool.append(p)
	set_process(false)
	if not _headless:
		_bank_asked = ResourceLoader.load_threaded_request(BANK_PATH) == OK
		_seat_band()
		_let_through(1.0)
		var clock: Timer = Timer.new()
		clock.wait_time = 1.0
		clock.timeout.connect(_weigh)
		add_child(clock)
		clock.start()


## the room where the notes of the challenges sound: our own (nativo/src/sala.hpp), made of prime numbers and very light; the one of
## the engine where the library is missing. Neither costs anything while nobody plays there
func _room() -> AudioEffect:
	if ClassDB.class_exists(&"VelvetRoom"):
		return ClassDB.instantiate(&"VelvetRoom") as AudioEffect
	var r: AudioEffectReverb = AudioEffectReverb.new()
	r.room_size = 0.55
	r.damping = 0.6
	r.wet = 0.24
	return r


func _bus(bus_name: String, db: float) -> int:
	var i: int = AudioServer.get_bus_index(bus_name)
	if i < 0:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, bus_name)
		AudioServer.set_bus_volume_db(i, db)
	return i


func _load_prefs() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		enabled = bool(cfg.get_value("audio", "enabled", true))
		music_level = clampi(int(cfg.get_value("audio", "music", music_level)), 0, STEPS_OF_MUSIC.size() - 1)


func set_enabled(on: bool) -> void:
	enabled = on
	for b: String in ["Music", "Stage", "SFX", "Solo"]:
		AudioServer.set_bus_mute(AudioServer.get_bus_index(b), not enabled)
	_decks[_deck].stream_paused = _silent() or ducked       # a song nobody hears is not worth playing
	_save("enabled", enabled)
	sound_toggled.emit(enabled)


func toggle() -> void:
	set_enabled(not enabled)


# ---------- the songs ----------
func has_song(song_name: String) -> bool:
	return SONGS.has(song_name)


func play_song(song_name: String) -> void:
	if current_song == song_name:
		return
	if not SONGS.has(song_name):
		stop_song()
		return
	current_song = song_name
	if _headless:
		return
	_leave(_deck, 0.5)
	_deck = 1 - _deck
	_put_off = song_name
	set_process(true)


func stop_song() -> void:
	current_song = ""
	_put_off = ""
	for k in 2:
		_leave(k, 0.3)


## how many seconds into the song the ears are (counted from its first beat); -1 while there is nothing to hear
func song_clock() -> float:
	var d: AudioStreamPlayer = _decks[_deck] if not _headless else null
	if d == null or _waiting() or not d.playing or d.stream_paused or AudioServer.get_driver_name() == "Dummy":
		return -1.0
	return d.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()


func _waiting() -> bool:
	return _put_off != "" or _task >= 0


## the band sits down once, for all songs: the samples and the scores are a megabyte and a half, read away from the picture
func _seat_band() -> void:
	if ClassDB.class_exists(&"VelvetSong"):
		_band = ClassDB.instantiate(&"VelvetSong") as AudioStream
		_band_task = WorkerThreadPool.add_task(func() -> void: _band.call("open_band", FileAccess.get_file_as_bytes(BAND_PATH)))


## a song gets ready in a thread of its own (what it needs is unpacked and carved): the picture never waits for it
func _process(_delta: float) -> void:
	if _band_task >= 0:
		if not WorkerThreadPool.is_task_completed(_band_task):
			return
		WorkerThreadPool.wait_for_task_completion(_band_task)
		_band_task = -1
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		if _put_off == "" and current_song != "" and _song.get_length() > 0.0:
			_begin(_song)
		_song = null
	if _put_off != "" and _band != null:
		var who: AudioStream = ClassDB.instantiate(&"VelvetSong") as AudioStream
		var what: String = _put_off
		var rate: int = int(AudioServer.get_mix_rate())
		_song = who
		_task = WorkerThreadPool.add_task(func() -> void: who.call("tune", what, rate))
	_put_off = ""
	if _task < 0:
		set_process(false)


func _begin(s: AudioStream) -> void:
	var d: AudioStreamPlayer = _decks[_deck]
	_still(_deck)
	d.stream = s
	d.bus = &"Stage" if current_song in CLOSE else &"Music"
	d.volume_db = QUIET
	d.play()
	d.stream_paused = _silent() or ducked
	_fade(_deck, 0.0, 0.3)


func _silent() -> bool:
	return not enabled or music_level == 0


## How much of a studio there is. The picture comes first: the room and the echo are for a device that draws all it wants with
## ease and plays the song with next to nothing of a processor; at the first sign of effort the band plays alone, and nobody
## notices when it changes (the room opens and closes little by little).
func _weigh() -> void:
	if _band == null or _band_task >= 0:
		return
	var cost: float = _band.call("cost")
	var want: int = 0
	if cost > 0.0 and PaceManager.at_ease():
		want = 2 if cost < CHEAP * 0.6 else 1 if cost < CHEAP else 0
	if want > _studio and Time.get_ticks_msec() - _weighed < 8000.0:
		return
	if want != _studio:
		_studio = want
		_weighed = Time.get_ticks_msec()
		_band.call("studio", want)


# ---------- how loud ----------
## the marks of the menu, from 0 (nothing) to 5
func set_music_level(level: int) -> void:
	level = clampi(level, 0, STEPS_OF_MUSIC.size() - 1)
	if level == music_level:
		return
	music_level = level
	if not enabled and level > 0:
		set_enabled(true)
	if not _headless:
		if not ducked:
			_decks[_deck].stream_paused = _silent()       # a song nobody hears is not worth playing
		_let_through(_light)
	_save("music", music_level)
	sound_toggled.emit(enabled)


func _save(key: String, value: Variant) -> void:
	if not persistence_enabled:
		return
	var cfg: ConfigFile = ConfigFile.new()
	var load_err: int = cfg.load(SETTINGS_PATH)
	if load_err == OK or load_err == ERR_FILE_NOT_FOUND:
		cfg.set_value("audio", key, value)
		var save_err: int = cfg.save(SETTINGS_PATH)
		if save_err != OK:
			push_warning("SynthAudio failed to save settings: %d" % save_err)


func _still(k: int) -> void:
	if _fades[k] != null and (_fades[k] as Tween).is_valid():
		(_fades[k] as Tween).kill()
	_fades[k] = null


func _fade(k: int, to: float, sec: float) -> Tween:
	_still(k)
	var d: AudioStreamPlayer = _decks[k]
	var tw: Tween = create_tween()
	tw.tween_method(func(v: float) -> void: d.volume_db = linear_to_db(maxf(v, 0.001)), db_to_linear(d.volume_db), db_to_linear(to), sec)
	_fades[k] = tw
	return tw


func _leave(k: int, sec: float) -> void:
	var d: AudioStreamPlayer = _decks[k]
	if not d.playing:
		return
	var end: Callable = func() -> void:
		d.stop()
		d.stream = null                  # its sounds leave the memory with it
	if d.stream_paused:
		end.call()
		return
	_fade(k, QUIET, sec).tween_callback(end)


## silence for the ears: the song fades out, waits, and later goes on from the very same bar. (It is the bus that fades, and not
## the one who plays: what was already mixed ahead has to fall silent too)
func hush(duck: bool) -> void:
	ducked = duck
	if _headless:
		return
	if duck:
		_dim(0.0, 0.45).tween_callback(func() -> void: _decks[_deck].stream_paused = true)
	else:
		_decks[_deck].stream_paused = _silent()
		_dim(1.0, 1.6)


func _dim(to: float, sec: float) -> Tween:
	if _dimmer != null and _dimmer.is_valid():
		_dimmer.kill()
	_dimmer = create_tween()
	_dimmer.tween_method(_let_through, _light, to, sec)
	return _dimmer


func _let_through(v: float) -> void:
	_light = v
	for b: int in [_music_bus, _stage_bus]:
		AudioServer.set_bus_volume_db(b, linear_to_db(maxf(v * STEPS_OF_MUSIC[music_level], 0.001)))


## the needle lifted from the record, and put back in the same groove (the dance of the statues)
func freeze_song(on: bool) -> void:
	if _headless or _waiting():
		return
	var d: AudioStreamPlayer = _decks[_deck]
	if on:
		_fade(_deck, QUIET, 0.07).tween_callback(func() -> void: d.stream_paused = true)
	else:
		d.stream_paused = _silent()
		_fade(_deck, 0.0, 0.12)


# ---------- single notes ----------
func _notes() -> NoteBank:
	if _bank == null:
		_bank = (ResourceLoader.load_threaded_get(BANK_PATH) if _bank_asked else load(BANK_PATH)) as NoteBank
	return _bank


## one note of the band: who plays it, which note (60: middle C), how strong. During a challenge it has a room of its own
func play_note(kind: String, midi: int, vol: float = 0.6) -> void:
	if _headless or not enabled:
		return
	var b: NoteBank = _notes()
	var n: Array = b.nearest(kind, midi) if b != null else []
	if n.is_empty():
		return
	var p: AudioStreamPlayer = null
	for q: AudioStreamPlayer in _pool:
		if not q.playing:
			p = q
			break
	if p == null:                      # everybody is busy: the one who has been playing for the longest time stops
		p = _pool[_cursor]
		_cursor = (_cursor + 1) % _pool.size()
	p.stream = n[0]
	p.pitch_scale = n[1]
	p.bus = &"Solo" if ducked else &"SFX"
	p.volume_db = linear_to_db(clampf(vol * float(b.levels.get(kind, 1.0)), 0.0005, 4.0))
	p.play()


## a degree of the scale of the song that is on (1 2 3 5 6), in the octave where a small speaker is comfortable
func degree(d: int, octave: int = 0) -> int:
	var key: int = int((SONGS.get(current_song, SONGS["title"]) as Array)[0])
	var sad: bool = bool((SONGS.get(current_song, SONGS["title"]) as Array)[1])
	var b: int = 60 + key - (12 if key > 8 else 0)
	return (b + 12 if b < 67 else b) + (BLUE if sad else JOY)[int(STEPS.get(d, 0))] + 12 * (octave - 1)


func _mallet(d: int, o: int, v: float) -> void:
	play_note("rub", degree(d, o), v * 0.78)


func _wood(d: int, o: int, v: float) -> void:
	play_note("wood", degree(d, o), v * 0.86)


## several notes one after the other: [degree, octave, strength]
func _run(who: Callable, list: Array, gap: float, wait: float = 0.0) -> void:
	for k in list.size():
		var t: float = wait + gap * k
		var q: Array = list[k]
		if t <= 0.0:
			who.call(q[0], q[1], q[2])
		else:
			get_tree().create_timer(t).timeout.connect(who.bind(q[0], q[1], q[2]))


func play_sfx(what: String, n: int = 0) -> void:
	if _headless or not enabled:
		return
	var now: int = Time.get_ticks_msec()
	if now - int(_last.get(what, -1000)) < 55:
		return
	_last[what] = now
	var five: Array[int] = [1, 2, 3, 5, 6]
	match what:
		"tap":
			_mallet(1, 1, 0.8)
			_wood(1, 1, 0.2)
		"page":
			play_note("swish", 60, 0.5)
			_run(_wood, [[1, 0, 0.16]], 0.0, 0.42)
		"tick":
			_wood(5, 1, 0.4)
		"pop":
			_wood(6, 1, 0.45)
			_run(_mallet, [[3, 1, 0.3]], 0.0, 0.05)
		"step":
			_wood([5, 6][_rng.randi() % 2], 0, 0.1)
		"voice":
			_mallet(five[_rng.randi() % 5], clampi(n, -1, 2), 0.3)
		"item":
			_run(_mallet, [[1, 1, 0.55], [3, 1, 0.55], [5, 1, 0.6], [1, 2, 0.68]], 0.09)
			_run(_mallet, [[5, 1, 0.5], [1, 2, 0.55]], 0.0, 0.4)
			_run(_wood, [[1, 1, 0.3]], 0.0, 0.4)
		"ok":
			_run(_mallet, [[1, 0, 0.5], [5, 0, 0.5], [1, 1, 0.6]], 0.12)
		"bad":
			_run(_wood, [[1, 0, 0.6], [1, 0, 0.5]], 0.12)
		"egg":
			_run(_mallet, [[6, 1, 0.5], [5, 1, 0.5], [6, 1, 0.5], [2, 2, 0.6], [3, 2, 0.62], [5, 2, 0.66]], 0.085)
		"build":
			_run(_mallet, [[1, 1, 0.5], [3, 1, 0.55], [5, 1, 0.6]], 0.08)
		"lift":
			_run(_mallet, [[1, 0, 0.42], [3, 0, 0.42], [5, 0, 0.46], [1, 1, 0.5]], 0.1)
			play_note("whisper", 60, 0.8)
		"land":
			_wood(1, 0, 0.6)
			_run(_mallet, [[5, -1, 0.5]], 0.0, 0.06)
		"hop":
			_wood(6, 1, 0.4)
		"bonk":
			_wood(1, 0, 0.8)
			_run(_mallet, [[3, 0, 0.6]], 0.0, 0.02)
		"chop":
			_wood(1, 0, 0.55)
			_wood(5, -1, 0.35)
		"hammer":
			_wood(1, 0, 0.7)
			_wood(6, 0, 0.3)
		"clank":
			_wood(1, -1, 0.6)
			_run(_wood, [[5, 0, 0.45]], 0.0, 0.04)
			_run(_mallet, [[5, -1, 0.3]], 0.0, 0.06)
		"shake":
			play_note("shaker", 60, 1.3)
			_run(_wood, [[2, 0, 0.3], [3, 0, 0.3]], 0.1)
		"wind":
			play_note("whisper", 60, 1.5)
		"bats":
			play_note("shaker", 60, 0.9)
			_run(_mallet, [[6, 2, 0.2], [5, 2, 0.18], [6, 2, 0.16]], 0.07)
		"sneeze":
			_run(_mallet, [[3, 1, 0.4], [5, 1, 0.45]], 0.12)
			_run(_wood, [[1, 0, 0.7]], 0.0, 0.3)
			get_tree().create_timer(0.3).timeout.connect(play_note.bind("swish", 60, 2.4))
		"splash":
			play_note("swish", 60, 2.2)
			_run(_mallet, [[5, 0, 0.5], [3, 0, 0.45], [1, 0, 0.4]], 0.1, 0.05)
		"crystal":
			_mallet([3, 5, 6, 1, 2][_rng.randi() % 5], 2, 0.55)
			_run(_mallet, [[five[_rng.randi() % 5], 2, 0.3]], 0.0, 0.18)
		"catch":
			_mallet(five[n % 5], 2, 0.55)
			_run(_mallet, [[five[(n + 2) % 5], 2, 0.4]], 0.0, 0.07)
		"meow":
			_run(_mallet, [[5, 2, 0.5], [3, 2, 0.42], [2, 2, 0.3]], 0.12)
		"cluck":
			_run(_wood, [[2, 1, 0.42], [2, 1, 0.32]], 0.08)
			_run(_wood, [[3, 1, 0.26]], 0.0, 0.2)
		"baa":
			var d: int = [1, 2, 3, 5][_rng.randi() % 4]
			_run(_mallet, [[d, 0, 0.42], [d, 0, 0.36], [d, 0, 0.3], [d, 0, 0.24]], 0.06)
		"woof", "bark":
			_run(_wood, [[1, 0, 0.75], [1, 0, 0.55]], 0.14)
		"croak":
			var d: int = [1, 3, 5][_rng.randi() % 3]
			_run(_mallet, [[d, 0, 0.55], [d, 0, 0.45], [d, 0, 0.3]], 0.07)
		"oink":
			_run(_mallet, [[5, 1, 0.6], [3, 1, 0.5]], 0.07)
		_:
			_wood(5, 1, 0.4)
