extends Node
## Evolved PACE heuristic: adaptive 3D quality tiers + safe-area responsive layout manager.

signal quality_changed(tier: int, settings: Dictionary)
signal layout_changed(info: Dictionary)
signal telemetry_toggled(enabled: bool)

enum Mode { AUTO = 0, HIGH = 1, MEDIUM = 2, LOW = 3 }

const TIERS: Array[Dictionary] = [
	{"name": "ULTRA", "scale": 1.08, "msaa": Viewport.MSAA_4X, "shadow_size": 2048, "shadows": true, "lod": 2, "particles": 1.0, "scatter": 1.0, "postfx": true, "sv_msaa": Viewport.MSAA_2X, "sv_fps": 60, "fps": 60},
	{"name": "HIGH", "scale": 1.00, "msaa": Viewport.MSAA_2X, "shadow_size": 2048, "shadows": true, "lod": 2, "particles": 1.0, "scatter": 1.0, "postfx": true, "sv_msaa": Viewport.MSAA_2X, "sv_fps": 60, "fps": 60},
	{"name": "BALANCED", "scale": 0.90, "msaa": Viewport.MSAA_2X, "shadow_size": 1024, "shadows": true, "lod": 1, "particles": 0.78, "scatter": 0.75, "postfx": true, "sv_msaa": Viewport.MSAA_2X, "sv_fps": 30, "fps": 60},
	{"name": "SMOOTH", "scale": 0.80, "msaa": Viewport.MSAA_DISABLED, "shadow_size": 1024, "shadows": true, "lod": 1, "particles": 0.55, "scatter": 0.50, "postfx": true, "sv_msaa": Viewport.MSAA_DISABLED, "sv_fps": 20, "fps": 60},
	{"name": "LIGHT", "scale": 0.68, "msaa": Viewport.MSAA_DISABLED, "shadow_size": 512, "shadows": true, "lod": 0, "particles": 0.35, "scatter": 0.25, "postfx": false, "sv_msaa": Viewport.MSAA_DISABLED, "sv_fps": 15, "fps": 60},
	{"name": "BATTERY", "scale": 0.56, "msaa": Viewport.MSAA_DISABLED, "shadow_size": 0, "shadows": false, "lod": 0, "particles": 0.20, "scatter": 0.0, "postfx": false, "sv_msaa": Viewport.MSAA_DISABLED, "sv_fps": 12, "fps": 30},
]

const PREFS_PATH: String = "user://gfx_pace.cfg"
const WINDOW_FRAMES: int = 30

var mode: int = Mode.AUTO
var tier: int = 1
var show_telemetry: bool = false
var enabled_adaptive: bool = true
var persistence_enabled: bool = true

var _frame_times: PackedFloat32Array = PackedFloat32Array()
var _frame_idx: int = 0
var _frame_count: int = 0
var _quiet_timer: float = 1.0
var _good_streak: float = 0.0
var _fail_counts: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0, 0])
var _current_fps: float = 60.0
var _avg_frame_ms: float = 16.7
var _hang_count: int = 0
var _low_fps_streak: int = 0
var _probing_up: bool = false
var _probe_windows: int = 0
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
	_frame_times.resize(WINDOW_FRAMES)
	var adapter: String = RenderingServer.get_video_adapter_name().to_lower()
	var soft: bool = adapter.contains("llvmpipe") or adapter.contains("swiftshader") or adapter.contains("software")
	_is_soft_phone = soft and OS.has_feature("android")
	_is_software_or_headless = DisplayServer.get_name() == "headless" or soft and not _is_soft_phone
	_load_prefs()
	_seed_initial_tier()
	_apply_tier(tier, false)
	print("Marina: %s, qualidade %s%s" % [RenderingServer.get_video_adapter_name(), get_tier_settings()["name"], ", televisão" if on_tv() else ""])
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_resized):
		vp.size_changed.connect(_on_viewport_resized)
	_update_layout()


func _seed_initial_tier() -> void:
	if mode != Mode.AUTO:
		tier = _mode_to_tier(mode)
		return
	var cores: int = OS.get_processor_count()
	var adapter: String = RenderingServer.get_video_adapter_name().to_lower()
	var is_mobile: bool = OS.has_feature("android") or OS.has_feature("ios")
	var is_legacy_gpu: bool = (
		adapter.contains("mali-400")
		or adapter.contains("mali-450")
		or adapter.contains("mali-t")
		or adapter.contains("mali-g31")
		or adapter.contains("mali-g51")
		or adapter.contains("mali-g52")
		or adapter.contains("adreno (tm) 3")
		or adapter.contains("adreno (tm) 4")
		or adapter.contains("adreno (tm) 50")
		or adapter.contains("adreno (tm) 51")
		or adapter.contains("adreno (tm) 610")
		or adapter.contains("powervr sgx")
		or adapter.contains("powervr ge")
		or adapter.contains("powervr rogue")
		or adapter.contains("virgl")
		or adapter.contains("goldfish")
	)
	var win_sz: Vector2i = DisplayServer.window_get_size()
	var pixels: int = maxi(1, win_sz.x * win_sz.y)

	if _is_software_or_headless:
		# Keep sharp crisp rendering during desktop/VM software preview without auto-dropping prematurely
		tier = 1
	elif _is_soft_phone:
		tier = 4                      # one step lower would save a sixth of the time and lose every shadow
	elif is_legacy_gpu or cores <= 2:
		tier = 4
	elif is_mobile:
		if pixels > 2800000 or cores <= 4:
			tier = 3
		else:
			tier = 2
	else:
		tier = 1


func _mode_to_tier(m: int) -> int:
	match m:
		Mode.HIGH:
			return 1
		Mode.MEDIUM:
			return 2
		Mode.LOW:
			return 4
		_:
			return tier


func set_mode(new_mode: int) -> void:
	mode = clampi(new_mode, Mode.AUTO, Mode.LOW)
	if mode == Mode.AUTO:
		_fail_counts.fill(0)
		_probing_up = false
		_probe_windows = 0
		_good_streak = 0.0
		_seed_initial_tier()
		rest(0.8)
	else:
		tier = _mode_to_tier(mode)
	_apply_tier(tier, true)
	_save_prefs()


func set_show_telemetry(on: bool) -> void:
	show_telemetry = on
	_save_prefs()
	telemetry_toggled.emit(show_telemetry)


func set_tier(new_tier: int, save_pref: bool = false) -> void:
	var clamped: int = clampi(new_tier, 0, TIERS.size() - 1)
	if clamped == tier:
		return
	tier = clamped
	rest(0.55)
	_apply_tier(tier, save_pref)


func rest(seconds: float = 0.8) -> void:
	_quiet_timer = maxf(_quiet_timer, seconds)
	_frame_count = 0
	_frame_idx = 0
	_hang_count = 0
	_low_fps_streak = 0


func get_tier_settings() -> Dictionary:
	return TIERS[clampi(tier, 0, TIERS.size() - 1)]


func get_lod_level() -> int:
	return int(get_tier_settings().get("lod", 1))


func get_particle_scale() -> float:
	return float(get_tier_settings().get("particles", 1.0))


func get_scatter_ratio() -> float:
	return float(get_tier_settings().get("scatter", 1.0))


func is_postfx_enabled() -> bool:
	return bool(get_tier_settings().get("postfx", true))


func get_subviewport_msaa() -> Viewport.MSAA:
	return _smooth(int(get_tier_settings().get("sv_msaa", Viewport.MSAA_DISABLED)))


## smooth edges cost a phone next to nothing (it draws in little squares), and twice the time to a processor that draws
func _smooth(asked: int) -> Viewport.MSAA:
	return (asked if _is_software_or_headless or _is_soft_phone else maxi(asked, Viewport.MSAA_2X)) as Viewport.MSAA


## as low as it goes by itself
func _lowest() -> int:
	return 4 if _is_soft_phone else TIERS.size() - 1


func get_subviewport_interval() -> float:
	var fps: int = int(get_tier_settings().get("sv_fps", 60))
	return 0.0 if fps >= 60 else (1.0 / float(maxi(10, fps)))


func is_low_power() -> bool:
	return tier >= 4


func get_telemetry_text() -> String:
	var cfg: Dictionary = get_tier_settings()
	var tname: String = str(cfg.get("name", "HIGH"))
	var sc: int = int(round(float(cfg.get("scale", 1.0)) * 100.0))
	return "FPS %d | %d%% | %s" % [int(round(_current_fps)), sc, tname]


func get_current_fps() -> float:
	return _current_fps


func get_avg_frame_ms() -> float:
	return _avg_frame_ms


func _apply_tier(target_tier: int, save_pref: bool) -> void:
	var cfg: Dictionary = TIERS[clampi(target_tier, 0, TIERS.size() - 1)]
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.scaling_3d_scale = float(cfg.get("scale", 1.0))
		vp.msaa_3d = _smooth(int(cfg.get("msaa", Viewport.MSAA_DISABLED)))
		var sh_sz: int = int(cfg.get("shadow_size", 1024))
		if sh_sz > 0:
			RenderingServer.directional_shadow_atlas_set_size(sh_sz, false)
	var target_fps: int = int(cfg.get("fps", 60))
	if OS.has_feature("android") or OS.has_feature("ios"):
		Engine.max_fps = target_fps
	else:
		Engine.max_fps = 0
	if save_pref:
		_save_prefs()
	quality_changed.emit(tier, cfg)


func _process(delta: float) -> void:
	if delta <= 0.0001 or delta > 3.0:
		return
	var ms: float = delta * 1000.0
	_avg_frame_ms = lerpf(_avg_frame_ms, ms, 0.08)
	_current_fps = clampf(1000.0 / maxf(1.0, _avg_frame_ms), 1.0, 240.0)

	# Don't auto-adjust when manual mode is selected or during headless/software preview
	if mode != Mode.AUTO or not enabled_adaptive or _is_software_or_headless:
		return

	if _quiet_timer > 0.0:
		_quiet_timer -= delta
		return

	if ms > 220.0:
		_hang_count += 1
		if _hang_count >= 4 and tier < _lowest():
			_hang_count = 0
			_fail_counts[tier] += 1
			set_tier(mini(tier + 2, _lowest()))
		return
	_hang_count = 0

	# Fast low-FPS reaction for weak devices (< 24 FPS sustained for 12 frames)
	if ms > 42.0 and tier < _lowest():
		_low_fps_streak += 1
		if _low_fps_streak >= 12:
			_low_fps_streak = 0
			_fail_counts[tier] += 1
			set_tier(mini(tier + (2 if ms > 60.0 else 1), _lowest()))
			return
	else:
		_low_fps_streak = maxi(0, _low_fps_streak - 1)

	_frame_times[_frame_idx] = ms
	_frame_idx = (_frame_idx + 1) % WINDOW_FRAMES
	_frame_count = mini(_frame_count + 1, WINDOW_FRAMES)
	if _frame_count < WINDOW_FRAMES:
		return

	var target_ms: float = 1000.0 / float(get_tier_settings().get("fps", 60))
	var sum_ms: float = 0.0
	var late: int = 0
	for i in WINDOW_FRAMES:
		var t: float = _frame_times[i]
		sum_ms += t
		if t > target_ms * 1.28:
			late += 1
	var mean_ms: float = sum_ms / float(WINDOW_FRAMES)
	var late_ratio: float = float(late) / float(WINDOW_FRAMES)
	_frame_count = 0
	_frame_idx = 0

	if late_ratio > (0.08 if _probing_up else 0.12) and mean_ms > target_ms * 1.08:
		_good_streak = 0.0
		if tier < _lowest():
			_fail_counts[tier] += 1
			if _probing_up:
				_probing_up = false
				set_tier(tier + 1)
				return
			var jump: int = 2 if mean_ms > target_ms * 1.65 else 1
			set_tier(mini(tier + jump, _lowest()))
		return

	if _probing_up:
		_probe_windows += 1
		if _probe_windows >= 3:
			_probing_up = false
			_probe_windows = 0

	# the screen gives out frames at its own pace: arriving always on time is all the good news there will ever be
	if late_ratio < 0.05 and mean_ms < target_ms * 1.04:
		_good_streak += target_ms * float(WINDOW_FRAMES) / 1000.0
		if tier > 1 and not _probing_up:
			var backoff: float = 5.0 * minf(27.0, pow(3.0, float(_fail_counts[tier - 1])))
			if _good_streak >= backoff:
				_good_streak = 0.0
				_probing_up = true
				_probe_windows = 0
				set_tier(tier - 1)
	else:
		_good_streak = 0.0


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


func _save_prefs() -> void:
	if not persistence_enabled:
		return
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("pace", "mode", mode)
	cfg.set_value("pace", "show_telemetry", show_telemetry)
	var err: int = cfg.save(PREFS_PATH)
	if err != OK:
		push_warning("PaceManager: failed to save prefs (%d)" % err)


func _load_prefs() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(PREFS_PATH) == OK:
		mode = clampi(int(cfg.get_value("pace", "mode", Mode.AUTO)), Mode.AUTO, Mode.LOW)
		show_telemetry = bool(cfg.get_value("pace", "show_telemetry", false))
