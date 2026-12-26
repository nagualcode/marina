extends Node
## Keeps the game smooth on its own: it watches how long each picture takes and gives the device as much detail as it can
## carry. Nobody is asked anything; what worked here last time is where the next game starts.
## It also measures the screen, so that the interface is as easy to touch on any of them.
##
## A picture may take long for two reasons, and what helps in one case is useless in the other: too many dots to paint
## (the graphics card), or too many things to ask for (the processor and its driver, as in an emulator). So there are two
## things to give up, `tier` (dots) and `spare` (work), and it looks at how long the asking takes to know which.
##
## On the other side there is `finish`, for a device with time left over: the shade where two things touch, rounder moulds and
## finer shadows (1), and then smoother edges still, with more dots than the screen has where the card is a big one (2).
## Everything stands on one ladder, in the order in which each thing was worth what it costs (tools/html/multiplicadores.py
## measures it): what gives the least for its time is the first to go and the last to come back.
##
## And it knows its own device: a step that has held for a good while is what this one can do (`_held`). Below it, a passing
## effort is waited for instead of obeyed, and the way back is quick; above it, each no makes the next try wait longer. Only
## what has held is remembered for the next game, never a bad moment.

signal quality_changed(tier: int, settings: Dictionary)
signal layout_changed(info: Dictionary)

## dots: with how many million dots the place is painted at the most (the interface always has all those of the screen);
## msaa: how smooth its edges are; portraits: the same for the little studios; moving: dots across the picture of the
## shadows that move, at the most (their edges are soft: a coarser picture does not need more)
const TIERS: Array[Dictionary] = [
	{"name": "ULTRA", "dots": 8.3, "msaa": Viewport.MSAA_4X, "portraits": Viewport.MSAA_4X, "moving": 768},
	{"name": "HIGH", "dots": 2.6, "msaa": Viewport.MSAA_2X, "portraits": Viewport.MSAA_2X, "moving": 768},
	{"name": "BALANCED", "dots": 1.85, "msaa": Viewport.MSAA_2X, "portraits": Viewport.MSAA_2X, "moving": 768},
	{"name": "SMOOTH", "dots": 1.3, "msaa": Viewport.MSAA_2X, "portraits": Viewport.MSAA_2X, "moving": 640},
	{"name": "LIGHT", "dots": 0.85, "msaa": Viewport.MSAA_DISABLED, "portraits": Viewport.MSAA_DISABLED, "moving": 512},
	{"name": "BATTERY", "dots": 0.55, "msaa": Viewport.MSAA_DISABLED, "portraits": Viewport.MSAA_DISABLED, "moving": 448},
]
## moving: dots across the picture of the shadows that move; every: how many pictures go by between one and the next;
## particles: how many little stars and puffs; studio: pictures a second of portraits and challenges
const WORK: Array[Dictionary] = [
	{"moving": 768, "every": 1, "particles": 1.0, "studio": 60},
	{"moving": 512, "every": 2, "particles": 0.7, "studio": 30},
	{"moving": 0, "every": 2, "particles": 0.4, "studio": 20},
]

## where on the ladder a device stops giving up its finish: from the finest to the lightest, [tier, finish]
const LADDER: Array[Vector2i] = [Vector2i(0, 2), Vector2i(0, 1), Vector2i(1, 2), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0)]
const PREFS_PATH: String = "user://gfx_pace2.cfg"
const WINDOW: int = 30             ## pictures that are weighed together
const FULL: float = 60.0           ## pictures a second
const HALF: float = 30.0           ## when nothing helps: thirty even ones are better than forty uneven ones

var tier: int = 1
var spare: int = 0
var finish: int = 0
var half_pace: bool = false
var enabled_adaptive: bool = true
var persistence_enabled: bool = true

var _sum: float = 0.0
var _late: int = 0                              ## pictures that came after their time
var _lost: int = 0                              ## and those that took the time of two
var _seen: int = 0
var _slow: int = 0                              ## how many far too long ones, lately
var _quiet: float = 1.0
var _good: float = 0.0                          ## seconds in which every picture was on time
var _failed: Dictionary = {}                    ## "step1": how many times that much turned out to be too much
var _step: int = 5                              ## where on the ladder
var _held: int = 99                             ## the finest step that has held here for a good while
var _still: float = 0.0                         ## seconds on this step without a complaint
var _bad: int = 0                               ## how many bad windows in a row
var _trying: int = 0                            ## windows left of a step just climbed: there, one complaint is enough
var _calm_for: float = 0.0                      ## seconds since the last one, whatever the step
var _watched: Array[Viewport] = []              ## the views whose asking is timed
var _asked: float = 0.0                         ## milliseconds of asking, all these pictures together
var _is_software_or_headless: bool = false      ## a computer without graphics card: previews and tests, never slowed down
var _is_soft_phone: bool = false                ## an Android emulator that draws with the processor

var safe_insets: Dictionary = {"left": 0.0, "right": 0.0, "top": 0.0, "bottom": 0.0}
var layout_info: Dictionary = {
	"size": Vector2(720.0, 1280.0),
	"is_portrait": true,
	"is_compact": false,
	"is_tablet": false,
	"ui_scale": 1.0,
	"safe_insets": {"left": 0.0, "right": 0.0, "top": 0.0, "bottom": 0.0},
}


func _ready() -> void:
	var adapter: String = RenderingServer.get_video_adapter_name().to_lower()
	var soft: bool = adapter.contains("llvmpipe") or adapter.contains("swiftshader") or adapter.contains("software")
	_is_soft_phone = soft and OS.has_feature("android")
	_is_software_or_headless = DisplayServer.get_name() == "headless" or soft and not _is_soft_phone
	if not _remember():
		_first_guess()
	_apply()
	print("Marina: %s, qualidade %s%s%s" % [RenderingServer.get_video_adapter_name(), TIERS[tier]["name"], ["", " com capricho", " com todo o capricho"][finish], ", televisão" if on_tv() else ""])
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_resized):
		vp.size_changed.connect(_on_viewport_resized)
	_update_layout()


const OLD_CARDS: PackedStringArray = ["mali-400", "mali-450", "mali-t", "mali-g31", "mali-g51", "mali-g52", "adreno (tm) 3", "adreno (tm) 4", "adreno (tm) 50", "adreno (tm) 51", "adreno (tm) 610", "powervr sgx", "powervr ge", "powervr rogue"]

func _first_guess() -> void:
	var adapter: String = RenderingServer.get_video_adapter_name().to_lower()
	spare = 0
	if _is_software_or_headless:
		_stand(Vector2i(1, 0))
	elif not _is_phone():
		_stand(Vector2i(1, 1))
	elif _is_soft_phone:
		_stand(Vector2i(4, 0))
	else:
		_stand(Vector2i(2 if OS.get_processor_count() > 4 else 3, 0))
		for c: String in OLD_CARDS:
			if adapter.contains(c):
				_stand(Vector2i(3, 0))


static func _is_phone() -> bool:
	return OS.has_feature("android") or OS.has_feature("ios")


# ---------- what the others ask ----------
## times how long it takes to ask for what is in this view. On a telephone it costs nothing.
func watch(v: Viewport) -> void:
	if _is_phone():
		RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(), true)
		_watched.append(v)


func unwatch(v: Viewport) -> void:
	_watched.erase(v)


func get_tier_settings() -> Dictionary:
	var d: Dictionary = TIERS[tier].duplicate()
	d.merge(WORK[spare], true)
	d["moving"] = 1024 if finish > 0 and spare == 0 else mini(int(TIERS[tier]["moving"]), int(WORK[spare]["moving"]))
	d["still"] = 2048 if finish > 0 else 1536 if tier <= 3 else 1024
	d["finish"] = finish
	return d


## how much smaller than the window the picture of the place is
func world_scale(win: Vector2) -> float:
	var most: float = float(TIERS[tier]["dots"]) * (1.35 if finish > 0 and tier == 1 else 1.0)
	return clampf(sqrt(most * 1000000.0 / maxf(1.0, win.x * win.y)), 0.36, 1.25 if finish > 1 and not _is_phone() else 1.0)


func world_msaa() -> Viewport.MSAA:
	return _smooth(Viewport.MSAA_4X if finish > 0 and tier < 2 or finish > 1 else int(TIERS[tier]["msaa"]))


func get_subviewport_msaa() -> Viewport.MSAA:
	return _smooth(int(TIERS[tier]["portraits"]))


## smooth edges cost a phone next to nothing (it draws in little squares), and twice the time to a processor that draws
func _smooth(asked: int) -> Viewport.MSAA:
	return (asked if _is_software_or_headless or _is_soft_phone else maxi(asked, Viewport.MSAA_2X)) as Viewport.MSAA


func get_particle_scale() -> float:
	return float(WORK[spare]["particles"])


## seconds between two pictures of the little studios (0: as many as the screen shows)
func get_subviewport_interval() -> float:
	var fps: int = mini(int(WORK[spare]["studio"]), [60, 60, 60, 30, 20, 15][tier])
	return 0.0 if fps >= 60 else 1.0 / float(fps)


func is_low_power() -> bool:
	return tier >= 4


## can this device afford what only pleases: the pictures of the book alive, letters that hop, the wind in a tree?
func can_play() -> bool:
	return tier <= 2 and spare == 0 and not on_tv() and not _is_soft_phone


## nothing is missing and nothing is late: there may be room for something more (SynthAudio asks, for the studio of the songs)
func at_ease() -> bool:
	return spare == 0 and not half_pace and _bad == 0 and tier <= 2


# ---------- giving up and getting back ----------
## (the tools and the tests ask for one level or another; a level asked for like this comes without the extra finish)
func set_tier(new_tier: int) -> void:
	set_look(new_tier, 0)


func set_look(new_tier: int, new_finish: int) -> void:
	_go(Vector2i(clampi(new_tier, 0, TIERS.size() - 1), clampi(new_finish, 0, 2)), spare)


func set_spare(new_spare: int) -> void:
	_go(Vector2i(tier, finish), clampi(new_spare, 0, WORK.size() - 1))


## the step of the ladder that is nearest to a look
func _stand(q: Vector2i) -> void:
	tier = q.x
	finish = q.y
	var best: int = 0
	for k in LADDER.size():
		if absi(LADDER[k].x - q.x) * 4 + absi(LADDER[k].y - q.y) < absi(LADDER[best].x - q.x) * 4 + absi(LADDER[best].y - q.y):
			best = k
	_step = best


func _climb(to: int, s: int = -1) -> void:
	_go(LADDER[clampi(to, 0, LADDER.size() - 1)], spare if s < 0 else s)


func _go(q: Vector2i, s: int) -> void:
	if q.x == tier and q.y == finish and s == spare:
		return
	_stand(q)
	spare = s
	_good = 0.0
	_still = 0.0
	rest(0.55)
	_apply()


## nobody looks at the clock for a while: a new place, a new level
func rest(seconds: float = 0.8) -> void:
	_quiet = maxf(_quiet, seconds)
	_forget()


var _calm: Array[Node] = []
var _again: float = 0.0                         ## seconds left of painting everything all the same

## nothing on this screen moves by itself (the pause card, the map): until everybody lets go, it is painted again only when
## something on it changes, and the device rests
func calm(who: Node, on: bool) -> void:
	_calm.erase(who)
	if on:
		_calm.append(who)
	_settle_down()


func _settle_down() -> void:
	var still: bool = not _calm.is_empty() and _again <= 0.0
	if OS.low_processor_usage_mode != still:
		OS.low_processor_usage_mode = still
		rest(0.6)


## back from another app: the system may have lost what was on the screen, so everything is painted again for a moment
func _notification(what: int) -> void:
	if not _calm.is_empty() and (what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN):
		_again = 1.0
		_settle_down()


func _forget() -> void:
	_sum = 0.0
	_asked = 0.0
	_late = 0
	_lost = 0
	_seen = 0
	_slow = 0


func _apply() -> void:
	Engine.max_fps = _cap(int(HALF if half_pace else FULL))
	quality_changed.emit(tier, get_tier_settings())


## A screen of sixty pictures a second keeps the time by itself, and better than a clock beside it; only faster ones (and
## those that have to go at half the pace) need to be held.
func _cap(fps: int) -> int:
	if not _is_phone():
		return 0
	return 0 if fps >= 60 and DisplayServer.screen_get_refresh_rate() < 62.0 else fps


## as much, and as little, as it may choose by itself (steps of the ladder)
func _best() -> int:
	return 6 if _is_soft_phone else 2 if _is_phone() else 0


func _least() -> int:
	return 7 if _is_soft_phone else LADDER.size() - 1


func _process(delta: float) -> void:
	if _again > 0.0:
		_again -= delta
		_settle_down()
	if delta <= 0.0001 or delta > 3.0 or not enabled_adaptive or _is_software_or_headless or OS.low_processor_usage_mode:
		return
	if _quiet > 0.0:
		_quiet -= delta
		return
	var asked: float = Easel.took
	for v in _watched:
		if not v is SubViewport or (v as SubViewport).render_target_update_mode != SubViewport.UPDATE_DISABLED:
			asked += RenderingServer.viewport_get_measured_render_time_cpu(v.get_viewport_rid())
	_look(delta * 1000.0, asked)


## one more picture: how long it took, and how much of that went in asking (milliseconds)
func _look(ms: float, asked: float) -> void:
	var goal: float = 1000.0 / (HALF if half_pace else FULL)
	_sum += ms
	_asked += asked
	_seen += 1
	if ms > goal * 1.18:
		_late += 1
	if ms > goal * 1.9:
		_lost += 1
	# far too slow: there is no need to wait for all of them
	_slow = _slow + 1 if ms > goal * 2.5 else maxi(0, _slow - 1)
	if _seen < WINDOW and _slow < 10:
		return
	var mean: float = _sum / float(_seen)
	var asking: float = _asked / float(_seen)
	var bad: bool = _slow >= 10 or (float(_late) > 0.12 * float(_seen) and mean > goal * 1.08)
	var fine: bool = _lost <= 1 and mean < goal * 1.05
	var span: float = _sum / 1000.0
	_forget()
	if bad:
		_good = 0.0
		_still = 0.0
		_calm_for = 0.0
		_bad += 1
		# this step, or a finer one, has held before: something is passing by, and gets a moment (a second and a half)
		if _trying <= 0 and _bad < (4 if _step >= _held else 2) and mean < goal * (2.6 if _step >= _held else 1.9):
			return
		_give_up(mean, asking, goal)
	elif fine:
		_bad = 0
		_trying -= 1
		_good += span
		_still += span
		_calm_for += span
		if _still > 10.0 and _step < _held:
			_held = _step
			_keep()
		if _calm_for > 90.0:                   # what went wrong long ago is forgiven, one time at a time
			_calm_for = 0.0
			for k: String in _failed:
				_failed[k] = maxi(0, int(_failed[k]) - 1)
		_get_back(asking, goal)
	else:
		_good = 0.0


func _too_much(what: String) -> void:
	_failed[what] = int(_failed.get(what, 0)) + 1


## the longer a level was too much, the longer it takes to try it again
func _wait(what: String) -> float:
	return minf(300.0, 5.0 * pow(3.0, float(_failed.get(what, 0))))


func _give_up(mean: float, asking: float, goal: float) -> void:
	var by_dots: bool = _step < _least()
	var by_work: bool = spare < WORK.size() - 1
	if not by_dots and not by_work:
		if not half_pace and mean > goal * 1.25:
			_too_much("pace")
			_pace(true)
		return
	# whichever is in the way; the shadows of those who walk are the last to go
	if by_work and (asking > goal * 0.5 and (spare == 0 or asking > goal * 0.8) or not by_dots):
		_too_much("spare%d" % spare)
		_climb(_step, spare + 1)
	else:
		_too_much("step%d" % _step)
		# (from far too slow there is no need to go through every step)
		_climb(mini(_step + (3 if mean > goal * 2.0 else 1), _least()))


func _get_back(asking: float, goal: float) -> void:
	if half_pace:
		if _good >= 6.0 * _wait("pace"):
			_pace(false)
			_trying = 3
	elif spare > 0 and asking < goal * 0.62:
		if _good >= _wait("spare%d" % (spare - 1)):
			_climb(_step, spare - 1)
			_trying = 3
	elif _step > _best():
		var known: bool = _step > _held and int(_failed.get("step%d" % (_step - 1), 0)) < 3
		if _good >= (1.2 if known else _wait("step%d" % (_step - 1))):
			_climb(_step - 1)
			_trying = 3


func _pace(half: bool) -> void:
	half_pace = half
	_good = 0.0
	rest(0.55)
	_apply()
	if half:
		_keep()


# ---------- the screen ----------
func _on_viewport_resized() -> void:
	_update_layout()


func refresh_layout() -> void:
	_update_layout()


## screen dots to a point: about 160 points to an inch, as every phone counts
static var _tv: int = -1

## an Android television: nobody touches it, and its edges may be hidden by the frame
static func on_tv() -> bool:
	if _tv < 0:
		_tv = 0
		if OS.has_feature("android") and Engine.has_singleton("AndroidRuntime"):
			var app: Variant = Engine.get_singleton("AndroidRuntime").call("getApplicationContext")
			if app != null:
				var pm: Variant = app.getPackageManager()
				if pm != null and (bool(pm.hasSystemFeature("android.software.leanback")) or bool(pm.hasSystemFeature("android.hardware.type.television"))):
					_tv = 1
	return _tv == 1


static var forced_dots: float = 0.0       ## the art viewers pretend to be another screen with this

static func dots_to_point(win: Vector2) -> float:
	if forced_dots > 0.0:
		return forced_dots
	if OS.has_feature("android") or OS.has_feature("ios"):
		return clampf(float(DisplayServer.screen_get_dpi()) / 160.0, 1.0, 4.5)
	return maxf(1.0, minf(win.x, win.y) / 780.0) if win.x > 0.0 else 1.0


const LEAST_POINTS: float = 396.0

## Everything of the interface is measured in points, so that a button is as easy to touch on any screen, upright or
## lying down; on a big screen it all grows a little.
func _set_measure() -> void:
	var w: Window = get_window()
	if w == null or w.content_scale_mode != Window.CONTENT_SCALE_MODE_CANVAS_ITEMS:
		return
	var win: Vector2 = Vector2(w.size)
	if win.x < 64.0 or win.y < 64.0:
		return
	var short: float = minf(win.x, win.y) / dots_to_point(win)
	var grow: float = maxf(clampf(short / 430.0, 1.0, 1.4), short / 600.0)
	if short < LEAST_POINTS:
		grow = maxf(short / LEAST_POINTS, 0.72)       # the narrowest phones see the same page, a little smaller
	var base: float = minf(win.x / float(w.content_scale_size.x), win.y / float(w.content_scale_size.y))
	var f: float = dots_to_point(win) * grow / maxf(0.01, base)
	if absf(w.content_scale_factor - f) > 0.002:
		w.content_scale_factor = f


func _update_layout() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	_set_measure()
	var vis: Rect2 = vp.get_visible_rect()
	var sz: Vector2 = vis.size
	if sz.x < 1.0 or sz.y < 1.0:
		sz = Vector2(720.0, 1280.0)

	# Compute display safe-area insets in canvas coordinates
	var insets: Dictionary = {"left": 0.0, "right": 0.0, "top": 0.0, "bottom": 0.0}
	if OS.has_feature("android") or OS.has_feature("ios"):
		var win_sz: Vector2i = DisplayServer.window_get_size()
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		if win_sz.x > 0 and win_sz.y > 0 and safe.size.x > 0 and safe.size.y > 0:
			var sx: float = sz.x / float(win_sz.x)
			var sy: float = sz.y / float(win_sz.y)
			insets["left"] = maxf(0.0, float(safe.position.x) * sx)
			insets["top"] = maxf(0.0, float(safe.position.y) * sy)
			insets["right"] = maxf(0.0, float(win_sz.x - safe.end.x) * sx)
			insets["bottom"] = maxf(0.0, float(win_sz.y - safe.end.y) * sy)
	if on_tv():                       # the frame of a television hides a little of the edges
		for side: String in insets:
			insets[side] = maxf(float(insets[side]), (sz.x if side == "left" or side == "right" else sz.y) * 0.03)
	safe_insets = insets

	var shortest: float = minf(sz.x, sz.y)
	var is_portrait: bool = sz.y >= sz.x
	var is_compact: bool = shortest < 460.0 or sz.y < 520.0
	var is_tablet: bool = shortest >= 700.0 and (maxf(sz.x, sz.y) / maxf(1.0, shortest)) < 1.55
	var ui_scale: float = clampf(shortest / 720.0, 0.85, 1.25)

	layout_info = {
		"size": sz,
		"is_portrait": is_portrait,
		"is_compact": is_compact,
		"is_tablet": is_tablet,
		"ui_scale": ui_scale,
		"safe_insets": safe_insets,
	}
	layout_changed.emit(layout_info)


# ---------- from one day to the next ----------
## the same game on the same device: anything else has to be learnt again
func _device() -> String:
	return "%s %s" % [RenderingServer.get_video_adapter_name(), ProjectSettings.get_setting("application/config/version", "")]


func _keep() -> void:
	if not persistence_enabled or _is_software_or_headless:
		return
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("pace", "device", _device())
	cfg.set_value("pace", "step", mini(_held, LADDER.size() - 1))
	cfg.set_value("pace", "spare", spare)
	cfg.set_value("pace", "half", half_pace)
	cfg.set_value("pace", "failed", _failed)
	var err: int = cfg.save(PREFS_PATH)
	if err != OK:
		push_warning("PaceManager: failed to save prefs (%d)" % err)


func _remember() -> bool:
	var cfg: ConfigFile = ConfigFile.new()
	if _is_software_or_headless or cfg.load(PREFS_PATH) != OK or str(cfg.get_value("pace", "device", "")) != _device():
		return false
	_held = clampi(int(cfg.get_value("pace", "step", 5)), _best(), _least())
	_stand(LADDER[_held])
	spare = clampi(int(cfg.get_value("pace", "spare", 0)), 0, WORK.size() - 1)
	half_pace = bool(cfg.get_value("pace", "half", false))
	var f: Variant = cfg.get_value("pace", "failed", {})
	if f is Dictionary:
		for k: String in f:
			_failed[k] = mini(int(f[k]), 2)          # it may try again, only not at once
	return true
