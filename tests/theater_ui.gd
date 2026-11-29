# SPDX-License-Identifier: Apache-2.0
extends SceneTree

var checks: int = 0
var failures: int = 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func settle() -> void:
	for _frame: int in range(40): await process_frame

func _initialize() -> void: call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280, 900)
	var app: Control = load("res://src/ui/main.tscn").instantiate()
	app.set("persist_preferences", false)
	root.add_child(app)
	await settle()
	app.call("close_menu")
	app.set("motion_mode", "reduced")
	app.call("apply_motion")
	app.call("enter_tv")
	var player: PracticeAudio = app.get("audio")
	var frame: ScoreFrame = app.get("score_frame")
	var header: Control = app.get("header_margin")
	var dock: Control = app.get("dock_margin")
	var edge: Control = app.get("tv_edge")
	var edge_pause: Button = app.get("tv_edge_pause")
	var play: Button = app.get("play_button")
	app.get("count_check").set_pressed_no_signal(true)
	app.get("count_length").set_value_no_signal(4)
	var reveal: InputEventKey = InputEventKey.new()
	reveal.keycode = KEY_F10
	reveal.pressed = true
	for config: Array in [
		[1280, 900, 1.0, "bottom"], [1280, 900, 1.0, "top"],
		[1280, 900, 1.0, "left"], [1280, 900, 1.0, "right"],
		[1280, 720, 1.0, "bottom"],
		[390, 844, 1.0, "bottom"], [320, 568, 1.0, "bottom"],
		[320, 568, 2.0, "bottom"], [844, 390, 1.0, "bottom"],
		[480, 280, 2.0, "bottom"],
	]:
		root.size = Vector2i(config[0], config[1])
		app.set("control_position", config[3])
		app.call("apply_scale", config[2])
		await settle()
		var viewport: Rect2 = Rect2(Vector2.ZERO, root.size)
		var music: Rect2 = frame.get_global_rect()
		var context: String = str(config)
		check(viewport.encloses(header.get_global_rect()) and viewport.encloses(dock.get_global_rect()), "Theater controls fit " + context)
		check(viewport.encloses(edge.get_global_rect()), "edge controls fit " + context)
		check(viewport.encloses(music), "music fits " + context)
		check(not music.intersects(header.get_global_rect()) and not music.intersects(dock.get_global_rect()) and not music.intersects(edge.get_global_rect()), "reserved margins protect music " + context)
		check(not app.get("brand_label").visible and app.get("songs_button").visible and not app.get("import_button").visible, "Theater keeps Songs directly reachable " + context)
		if config[0] == 1280 and config[1] == 720:
			check(app.get("theater_context").visible and frame.system_count >= 2, "wide Theater shares context row and fits two music lines")
			check(app.get("song_title").get_global_rect().end.x <= app.get("reading_tools").get_global_rect().position.x, "wide Theater title leaves room for reading controls")
		if config[0] == 390:
			check(app.get("dock_panel").size.y <= 100, "phone transport stays on one compact row")
		app.call("start", true)
		check(app.get("tv_tucked") and player.playing_practice, "Play tucks during count-in " + context)
		app.call("update_play_control", 0)
		check(edge_pause.text == app.get("count_badge").text and not edge_pause.text.is_empty() and edge_pause.icon == null, "edge count-in matches transport beat " + context)
		check(header.modulate.a == 0.0 and header.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED, "hidden controls cannot take focus " + context)
		var hidden_speed_press: InputEventMouseButton = InputEventMouseButton.new()
		hidden_speed_press.button_index = MOUSE_BUTTON_LEFT
		hidden_speed_press.pressed = true
		hidden_speed_press.position = app.get("main_speed").get_global_rect().get_center()
		app.call("_input", hidden_speed_press)
		check(not app.get("main_speed").pointer_active, "hidden speed control ignores pointer input " + context)
		app.call("_input", reveal)
		check(not app.get("tv_tucked") and player.playing_practice and root.gui_get_focus_owner() == play, "F10 reveals and focuses Play without pausing " + context)
		app.get("tv_tuck_timer").timeout.emit()
		check(app.get("tv_tucked"), "revealed controls tuck again " + context)
		app.call("pause")
		check(not app.get("tv_tucked") and root.gui_get_focus_owner() == play, "Pause restores usable keyboard focus " + context)
		await settle()
		check(frame.get_global_rect() == music, "count-in, reveal and pause preserve score geometry " + context)
	# Reversing a fade must continue from its current opacity without a flash.
	app.set("motion_mode", "full")
	app.call("apply_motion")
	await settle()
	var music: Rect2 = frame.get_global_rect()
	app.call("start", true)
	await create_timer(0.06).timeout
	var alpha: float = header.modulate.a
	check(alpha > 0.0 and alpha < 1.0, "full motion fades controls")
	app.call("_input", reveal)
	check(is_equal_approx(header.modulate.a, alpha), "reveal reverses the fade without jumping opacity")
	await create_timer(0.3).timeout
	check(header.modulate.a == 1.0 and frame.get_global_rect() == music, "reversed fade completes with stable music")
	app.call("set_tv_tucked", true)
	await create_timer(0.06).timeout
	app.set("motion_mode", "reduced")
	app.call("apply_motion")
	check(header.modulate.a == 0.0 and (app.get("tv_controls_tween") == null or not app.get("tv_controls_tween").is_running()), "enabling reduced motion finishes an active Theater fade immediately")
	app.call("set_tv_tucked", false)
	check(header.modulate.a == 1.0, "reduced motion reveals Theater controls without a fade")
	app.call("pause")
	app.set("motion_mode", "full")
	app.call("apply_motion")
	root.size = Vector2i(1280, 720)
	app.set("control_position", "bottom")
	app.call("apply_scale", 1.0)
	var long_title: String = "A very long imported song title ".repeat(20)
	app.get("song_title").text = long_title
	app.call("responsive")
	await settle()
	check(Rect2(Vector2.ZERO, root.size).encloses(app.get("reading_tools").get_global_rect()), "long titles leave Theater reading controls on screen")
	check(app.get("song_title").tooltip_text == long_title, "trimmed Theater title keeps its full text in a tooltip")
	app.call("enter_tv")
	await settle()
	check(app.get("songs_button").visible and header.get_parent() == app.get("root_box") and app.get("song_title").get_parent() == app.get("panel"), "leaving Theater restores regular controls and title layout")
	# On compact layouts the regular header can hide the Theater toggle.
	root.size = Vector2i(390, 844)
	app.call("change_interface", "touch")
	await settle()
	var theater_shortcut: InputEventKey = InputEventKey.new()
	theater_shortcut.keycode = KEY_F9
	theater_shortcut.pressed = true
	app.call("_input", theater_shortcut)
	await settle()
	check(app.get("tv_active") and app.get("tv_button").has_focus(), "entering paused Theater focuses its visible toggle")
	app.call("_input", theater_shortcut)
	await settle()
	check(not app.get("tv_active") and play.has_focus(), "leaving compact Theater focuses Play when its toggle is hidden")

	app.call("start", true)
	app.call("_input", theater_shortcut)
	await settle()
	check(app.get("tv_tucked") and edge_pause.has_focus(), "entering Theater during playback focuses edge Pause")
	var capture_shortcut: InputEventKey = InputEventKey.new()
	capture_shortcut.keycode = KEY_F8
	capture_shortcut.pressed = true
	app.call("_input", capture_shortcut)
	root.size = Vector2i(844, 360)
	await settle()
	check(app.get("capture_active") and app.get("capture_play").has_focus() and not edge.visible, "Capture retains its own focus and toolbar during rotation")
	app.call("_input", reveal)
	await settle()
	check(not app.get("capture_toolbar").visible and not edge.visible, "clean Capture hides both toolbars")
	var escape: InputEventKey = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	app.call("_input", escape)
	await settle()
	check(not app.get("capture_active") and app.get("tv_active") and player.playing_practice and edge_pause.has_focus(), "returning from Capture keeps playing Theater and focuses edge Pause")
	app.call("pause")

	app.queue_free()
	await process_frame
	TranslationServer.pseudolocalization_enabled = true
	root.size = Vector2i(320, 568)
	app = load("res://src/ui/main.tscn").instantiate()
	app.set("persist_preferences", false)
	root.add_child(app)
	await settle()
	app.call("close_menu")
	app.call("enter_tv")
	app.call("apply_scale", 2.0)
	await settle()
	var viewport: Rect2 = Rect2(Vector2.ZERO, root.size)
	check(viewport.encloses(app.get("header_margin").get_global_rect()) and viewport.encloses(app.get("dock_margin").get_global_rect()), "pseudolocalized Theater controls fit at 200 percent on a narrow phone")
	check(viewport.encloses(app.get("score_frame").get_global_rect()), "pseudolocalized Theater music remains on screen")
	root.size = Vector2i(1280, 720)
	app.call("apply_scale", 1.0)
	await settle()
	viewport = Rect2(Vector2.ZERO, root.size)
	check(viewport.encloses(app.get("reading_tools").get_global_rect()), "wide pseudolocalized Theater reading controls fit")
	check(viewport.encloses(app.get("song_title").get_global_rect()), "wide pseudolocalized Theater title fits")
	app.queue_free()
	await process_frame
	TranslationServer.pseudolocalization_enabled = false
	print("Theater UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
