# SPDX-License-Identifier: Apache-2.0
class_name HostAdapter
extends Node

signal picked(name: String, bytes: PackedByteArray, error: String)
signal hidden
signal appearance_changed
signal focus_lost
signal touch_cancelled(index: int)
signal motion_changed
signal exported(success: bool)
signal export_cancelled
signal fullscreen_changed
signal fullscreen_failed
var fullscreen_callback: JavaScriptObject
var fullscreen_error_callback: JavaScriptObject
var motion_callback: JavaScriptObject
var export_dialog: FileDialog
var pending_export: String = ""
var settings_path: String = "user://practice-v1.json"
var settings_writable: bool = true
var progress_path: String = "user://learning-v1.json"
var progress_writable: bool = true
var progress_snapshot: String = ""
var focus_callback: JavaScriptObject
var touch_cancel_callback: JavaScriptObject
var display_path: String = "user://display.cfg"
var dialog: FileDialog
var callback: JavaScriptObject
var hidden_callback: JavaScriptObject
var web: JavaScriptObject
var appearance_callback: JavaScriptObject
var resize_callback: JavaScriptObject
const DISPLAY_SCALES: Array[float] = [1.0, 1.5, 2.0]

func _ready() -> void:
	if OS.has_feature("web"):
		web = JavaScriptBridge.get_interface("libretabsHost")
		fullscreen_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: fullscreen_changed.emit())
		fullscreen_error_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: fullscreen_failed.emit())
		web.onFullscreen(fullscreen_callback)
		web.onFullscreenError(fullscreen_error_callback)
		callback = JavaScriptBridge.create_callback(_web_file)
		hidden_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: hidden.emit())
		web.onHidden(hidden_callback)
		focus_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: focus_lost.emit())
		web.onBlur(focus_callback)
		touch_cancel_callback = JavaScriptBridge.create_callback(func(args: Array) -> void: touch_cancelled.emit(int(args[0])))
		web.onTouchCancel(touch_cancel_callback)
		appearance_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: appearance_changed.emit())
		web.onAppearance(appearance_callback)
		motion_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: motion_changed.emit())
		web.onMotion(motion_callback)
		resize_callback = JavaScriptBridge.create_callback(func(_args: Array) -> void: sync_display())
		web.onResize(resize_callback)
		get_window().size_changed.connect(sync_display)
		sync_display()
	else:
		get_window().size_changed.connect(func() -> void: fullscreen_changed.emit())
		get_window().focus_exited.connect(func() -> void: focus_lost.emit())
		if DisplayServer.is_dark_mode_supported(): DisplayServer.set_system_theme_change_callback(func() -> void: appearance_changed.emit())
		dialog = FileDialog.new()
		dialog.use_native_dialog = true
		dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		dialog.access = FileDialog.ACCESS_FILESYSTEM
		dialog.filters = PackedStringArray(["*.mid,*.midi ; MIDI"])
		dialog.file_selected.connect(_desktop_file)
		dialog.canceled.connect(func() -> void: picked.emit("", PackedByteArray(), "CANCELLED"))
		add_child(dialog)
		fit_window_to_screen()

# The project window is taller than a small laptop screen, which would open the
# practice controls out of reach. A window that already fits stays where it is.
func fit_window_to_screen() -> void:
	var window: Window = get_window()
	if window.mode != Window.MODE_WINDOWED: return
	var usable: Rect2i = DisplayServer.screen_get_usable_rect(window.current_screen)
	var fitted: Rect2i = fitted_window(window.size, usable, window.get_size_with_decorations() - window.size)
	if fitted.size == window.size: return
	window.size = fitted.size
	window.position = fitted.position

# Returns the client area to use. Allow for a title bar even before the window
# manager has reported one.
static func fitted_window(size: Vector2i, usable: Rect2i, decorations: Vector2i) -> Rect2i:
	var frame: Vector2i = Vector2i(maxi(0, decorations.x), maxi(40, decorations.y))
	var room: Vector2i = usable.size - frame
	if room.x <= 0 or room.y <= 0: return Rect2i(usable.position, size)
	var fitted: Vector2i = size.min(room)
	var spare: Vector2i = room - fitted
	return Rect2i(usable.position + Vector2i(spare.x / 2, spare.y / 2 + frame.y), fitted)

func is_fullscreen() -> bool:
	if web != null: return bool(web.isFullscreen())
	return get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]

func set_fullscreen(enabled: bool) -> void:
	if web != null:
		if not bool(web.setFullscreen(enabled)): fullscreen_failed.emit()
	else:
		get_window().mode = Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED
		fullscreen_changed.emit()

func pick() -> void:
	if web != null:
		web.pick(callback, MidiImport.MAX_BYTES)
	else:
		dialog.popup_centered_ratio(0.8)

func cancel_pick() -> void:
	if web != null:
		web.cancelPick()
	elif dialog.visible:
		dialog.hide()

func _web_file(args: Array) -> void:
	var error: String = String(args[2])
	if not error.is_empty():
		picked.emit("", PackedByteArray(), error)
		return
	var bytes: PackedByteArray = JavaScriptBridge.js_buffer_to_packed_byte_array(args[1])
	picked.emit(MidiImport.clean_text(String(args[0])), bytes, "")

func _desktop_file(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		picked.emit("", PackedByteArray(), "ERR_READ")
	elif file.get_length() > MidiImport.MAX_BYTES:
		picked.emit("", PackedByteArray(), "ERR_SIZE")
	else:
		picked.emit(MidiImport.clean_text(path.get_file()), file.get_buffer(file.get_length()), "")

func trace_enabled() -> bool:
	return web != null and bool(web.traceEnabled)

func report(data: Dictionary) -> void:
	if web != null:
		web.report(JSON.stringify(data))

func open_url(url: String) -> bool:
	if not (url.begins_with("https://") or url.begins_with("http://")):
		return false
	return OS.shell_open(url) == OK

func offline_ready() -> bool:
	return web != null and bool(web.offlineReady)

func load_scale() -> float:
	if web != null:
		return validated_scale(web.loadScale())
	var config: ConfigFile = ConfigFile.new()
	if config.load(display_path) == OK:
		return validated_scale(config.get_value("display", "scale", 1.0))
	return 1.0

func save_scale(value: float) -> bool:
	if not is_valid_scale(value): return false
	if web != null:
		return bool(web.saveScale(value))
	var config: ConfigFile = ConfigFile.new()
	config.load(display_path)
	config.set_value("display", "scale", value)
	return config.save(display_path) == OK

static func is_valid_scale(value: Variant) -> bool:
	if not (value is float or value is int): return false
	var numeric: float = float(value)
	if not is_finite(numeric): return false
	for allowed: float in DISPLAY_SCALES:
		if is_equal_approx(numeric, allowed): return true
	return false

static func validated_scale(value: Variant) -> float:
	return float(value) if is_valid_scale(value) else 1.0

func configure_activity(active: bool) -> void:
	OS.low_processor_usage_mode = true
	# Explicit main-thread sleeps/FPS caps busy-wait in the pinned Web runtime.
	# Let the browser pace frames; low-processor mode still skips unchanged draws.
	OS.low_processor_usage_mode_sleep_usec = 0 if web != null else 16000
	Engine.max_fps = 0 if web != null else (60 if active else 30)

func sync_display() -> void:
	if web == null: return
	var logical: Vector2i = Vector2i(maxi(1, int(web.viewWidth())), maxi(1, int(web.viewHeight())))
	var window: Window = get_window()
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	if window.content_scale_size != logical: window.content_scale_size = logical


func load_appearance() -> String:
	var value: String = "system"
	if web != null:
		value = String(web.loadAppearance())
	else:
		var config: ConfigFile = ConfigFile.new()
		if config.load(display_path) == OK:
			value = str(config.get_value("display", "appearance", "system"))
	return value if value in ["system", "light", "dark", "midnight"] else "system"

func save_appearance(value: String) -> bool:
	if value not in ["system", "light", "dark", "midnight"]: return false
	if web != null: return bool(web.saveAppearance(value))
	var config: ConfigFile = ConfigFile.new()
	config.load(display_path)
	config.set_value("display", "appearance", value)
	return config.save(display_path) == OK

func system_dark() -> bool:
	if web != null: return bool(web.prefersDark())
	return DisplayServer.is_dark_mode_supported() and DisplayServer.is_dark_mode()

func apply_appearance(dark: bool, background: Color) -> void:
	if web != null: web.applyAppearance(dark, "#" + background.to_html(false))

func apply_capture_background(mode: String, color: Color) -> void:
	# Window capture uses chroma key; only web surfaces promise alpha margins.
	get_viewport().transparent_bg = mode == "transparent" and web != null
	RenderingServer.set_default_clear_color(color)
	if web != null: web.applyCaptureBackground(mode, "#" + color.to_html(false))

func _exit_tree() -> void:
	if web == null and DisplayServer.is_dark_mode_supported():
		DisplayServer.set_system_theme_change_callback(Callable())

func load_practice_settings() -> Dictionary:
	var raw: String = ""
	if web != null:
		raw = String(web.loadPractice())
	else: raw = read_record(settings_path, PracticeSettings.MAX_BYTES)
	var result: Dictionary = PracticeSettings.decode(raw)
	settings_writable = result.status == "ok"
	return result

func save_practice_settings(values: Dictionary) -> bool:
	if not settings_writable: return false
	# Recheck before writing: another build may have upgraded the document.
	var current: String = str(web.loadPractice()) if web != null else read_record(settings_path, PracticeSettings.MAX_BYTES)
	if PracticeSettings.decode(current).status != "ok":
		settings_writable = false
		return false
	var raw: String = PracticeSettings.encode(values)
	if raw.is_empty(): return false
	if web != null: return bool(web.savePractice(raw))
	return write_record(settings_path, raw)

func read_record(path: String, maximum: int) -> String:
	if not FileAccess.file_exists(path): return ""
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null: return "!unavailable"
	var raw: String = "!oversize" if file.get_length() > maximum else file.get_as_text()
	file.close()
	return raw

func write_record(path: String, raw: String) -> bool:
	var file: FileAccess = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null: return false
	file.store_string(raw)
	file.flush()
	var success: bool = file.get_error() == OK
	file.close()
	if not success: return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path)) == OK

func load_learning_progress() -> Dictionary:
	var raw: String = str(web.loadProgress()) if web != null else read_record(progress_path, LearningProgress.MAX_BYTES)
	var result: Dictionary = LearningProgress.decode(raw)
	progress_snapshot = raw
	progress_writable = result.status == "ok"
	return result

func save_learning_progress(progress: LearningProgress) -> bool:
	if not progress_writable: return false
	var raw: String = LearningProgress.encode(progress.ids())
	if raw.is_empty(): return false
	var success: bool = false
	if web != null: success = bool(web.saveProgress(raw, progress_snapshot))
	elif read_record(progress_path, LearningProgress.MAX_BYTES) == progress_snapshot:
		success = write_record(progress_path, raw)
	if success: progress_snapshot = raw
	return success

func reset_learning_progress() -> bool:
	if web != null:
		if not bool(web.resetProgress()): return false
	elif FileAccess.file_exists(progress_path):
		if DirAccess.remove_absolute(ProjectSettings.globalize_path(progress_path)) != OK: return false
	progress_writable = true
	progress_snapshot = ""
	return true

func reset_all_settings() -> bool:
	if web != null:
		var success: bool = bool(web.resetSettings())
		if success: settings_writable = true
		return success
	var success: bool = reset_practice_settings()
	if FileAccess.file_exists(display_path):
		if DirAccess.remove_absolute(ProjectSettings.globalize_path(display_path)) != OK: success = false
	return success

func reset_practice_settings() -> bool:
	if web != null:
		if not bool(web.resetPractice()): return false
	elif FileAccess.file_exists(settings_path):
		if DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path)) != OK: return false
	settings_writable = true
	return true

func prefers_touch_controls() -> bool:
	if web != null: return bool(web.prefersTouchControls())
	return OS.has_feature("mobile")

func load_display_choice(key: String, allowed: Array[String], fallback: String) -> String:
	var value: String = fallback
	if web != null: value = str(web.loadDisplayChoice(key, fallback))
	else:
		var config: ConfigFile = ConfigFile.new()
		if config.load(display_path) == OK: value = str(config.get_value("display", key, fallback))
	return value if value in allowed else fallback

func save_display_choice(key: String, value: String) -> bool:
	if web != null: return bool(web.saveDisplayChoice(key, value))
	var config: ConfigFile = ConfigFile.new()
	config.load(display_path)
	config.set_value("display", key, value)
	return config.save(display_path) == OK

func load_studio(layout: StudioLayout) -> bool:
	if web != null: return layout.decode(str(web.loadDisplayChoice("studio", "")))
	var config: ConfigFile = ConfigFile.new()
	var result: Error = config.load(display_path)
	if result == ERR_FILE_NOT_FOUND: return true
	return result == OK and layout.decode(str(config.get_value("display", "studio", "")))

func save_studio(layout: StudioLayout) -> bool:
	var raw: String = layout.encode()
	return not raw.is_empty() and save_display_choice("studio", raw)

func load_notation_rows() -> Dictionary:
	var raw: String = ""
	if web != null:
		raw = str(web.loadDisplayChoice("notation_rows", ""))
	else:
		var config: ConfigFile = ConfigFile.new()
		if config.load(display_path) == OK: raw = str(config.get_value("display", "notation_rows", ""))
	return NotationRows.decode(raw)

func save_notation_rows(rows: Array) -> bool:
	var raw: String = NotationRows.encode(rows)
	if raw.is_empty() or raw.length() > NotationRows.MAX_BYTES: return false
	if web != null: return bool(web.saveDisplayChoice("notation_rows", raw))
	var config: ConfigFile = ConfigFile.new()
	config.load(display_path)
	config.set_value("display", "notation_rows", raw)
	return config.save(display_path) == OK

func system_reduced_motion() -> bool:
	return web != null and bool(web.prefersReducedMotion())

func export_print(html: String, title: String = "") -> void:
	if html.is_empty() or html.length() > 24000000:
		exported.emit(false)
		return
	if web != null:
		exported.emit(bool(web.downloadPrint(html, PrintLayout.filename(title))))
		return
	pending_export = html
	if export_dialog == null:
		export_dialog = FileDialog.new()
		export_dialog.use_native_dialog = true
		export_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
		export_dialog.access = FileDialog.ACCESS_FILESYSTEM
		export_dialog.filters = PackedStringArray(["*.html ; HTML"])
		export_dialog.file_selected.connect(func(path: String) -> void:
			var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
			var success: bool = false
			if file != null:
				file.store_string(pending_export)
				file.flush()
				success = file.get_error() == OK
			pending_export = ""
			exported.emit(success))
		export_dialog.canceled.connect(func() -> void:
			pending_export = ""
			export_cancelled.emit())
		add_child(export_dialog)
	export_dialog.current_file = PrintLayout.filename(title)
	export_dialog.popup_centered_ratio(0.8)
