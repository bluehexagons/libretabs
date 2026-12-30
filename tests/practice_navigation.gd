# SPDX-License-Identifier: Apache-2.0
extends SceneTree

class DelayedPicker extends HostAdapter:
	var pending: bool = false

	func pick() -> void:
		pending = true

	func cancel_pick() -> void:
		pending = false

	func deliver(bytes: PackedByteArray, error: String = "") -> void:
		if not pending: return
		pending = false
		picked.emit("selected.mid", bytes, error)

var checks: int = 0
var failures: int = 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value: failures += 1; printerr("FAIL: " + message)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var song: SongDocument = SongDocument.new()
	song.end_tick = 2 * 1920 + 480 # The last measure is only partially filled.
	song.build_measures()
	song.notes.assign([{"id": "last", "part": 0, "channel": 0, "pitch": 64, "velocity": 80, "start": 3840, "end": 4320}])
	var original: Array[Dictionary] = song.notes.duplicate(true)
	var transport: PracticeTransport = PracticeTransport.new()
	for meter: Vector2i in [Vector2i(3,4), Vector2i(4,4), Vector2i(6,8)]:
		song.meters.assign([{"tick": 0, "numerator": meter.x, "denominator": meter.y}])
		song.build_measures()
		transport.configure(song, 0, song.end_tick, 1, false, true, true, [], -1, 2)
		check(transport.count_snapshot_at(-1).is_empty() and transport.count_snapshot_at(transport.count_frames).is_empty(), "count is half-open %s" % meter)
		for index: int in range(transport.count_beats.size()):
			var at: int = transport.count_beats[index]
			var snapshot: Dictionary = transport.count_snapshot_at(at)
			check(snapshot.beat == index % transport.count_meter + 1 and snapshot.phase == 0, "number and pulse use the scheduled click %s %d" % [meter,index])
			var end: int = transport.count_beats[index + 1] if index + 1 < transport.count_beats.size() else transport.count_frames
			check(transport.count_snapshot_at(end - 1).phase > 0.99, "phase reaches the end of each pulse")
	song.meters.clear()
	song.build_measures()
	var projection: TabProjection = TabProjection.new()
	projection.build(song, 0)
	var score: ScoreView = ScoreView.new()
	root.add_child(score)
	score.size = Vector2(600,320)
	score.set_document(song, 0, projection)
	score.update_tick(song.end_tick + 1000)
	check(score.current_tick == song.end_tick, "presentation tick cannot exceed the actual end")
	var padded_end: float = score.layout.offsets.back() + score.layout.widths.back() + 16
	check(score.tick_at_timeline_position(padded_end) == song.end_tick, "last measure padding cannot seek beyond the song")
	score.pointer_position = Vector2(padded_end - score.view_offset, 100)
	check(is_equal_approx(score.preview_position(), score.layout.timeline_x(song.end_tick) - score.view_offset), "seek preview stops at the exact end")
	check(score._get_tooltip(Vector2.ZERO).is_empty() and not score.tooltip_text.is_empty(), "score keeps explicit help without hovering over music")
	score.update_tick(1920)
	var before: float = score.view_offset
	score.update_tick(2160)
	score.animate_seek(before, score.page_index)
	check(is_equal_approx(score.view_offset, before) and score.current_tick == 2160, "small seek moves the camera smoothly while the musical tick changes immediately")
	await create_timer(0.25).timeout
	check(score.seek_shift == 0 and is_equal_approx(score.view_offset, score.layout.timeline_x(2160) - score.playhead_x()), "seek settles at the normal follow position")
	before = score.view_offset
	score.update_tick(2400)
	score.animate_seek(before, score.page_index)
	score.finish_seek_transition()
	score.update_tick(song.end_tick)
	score.animate_seek(-64, score.page_index)
	check(score.modulate.a < 1 and score.seek_shift == 0, "large seek fades without travelling through intermediate notes")
	score.finish_seek_transition()
	score.refresh()
	var page: int = score.page_index
	score.set_view("pages", "both")
	score.update_tick(0)
	score.animate_seek(before, page)
	check(score.seek_shift == 0, "paged seeking preserves stationary page geometry")
	score.finish_seek_transition()
	score.set_view("scroll", "both")
	score.reduced_motion = true
	score.update_tick(2640)
	score.animate_seek(before, score.page_index)
	check(score.seek_shift == 0 and score.modulate.a == 1, "reduced motion seeks immediately")
	score.set_count({"beat": 1, "pulses": 4, "phase": 0.0})
	score.update_tick(3840)
	check(score.count_pulse.visible and score.count_pulse.active_dot() == 0, "count-in is visible beside the starting music")
	score.set_count({"beat": 2, "pulses": 4, "phase": 0.0})
	check(score.count_pulse.active_dot() == 1, "count-in changes the filled dot as well as the number")
	score.set_count({})
	check(not score.count_pulse.visible and song.notes == original, "finished count disappears and source notes remain immutable")
	score.queue_free()
	await process_frame
	var app: Control = load("res://src/ui/main.tscn").instantiate()
	app.set("persist_preferences", false)
	app.set("interface_id", "classic")
	var picker_host: DelayedPicker = DelayedPicker.new()
	app.set("host", picker_host)
	root.add_child(app)
	for _frame: int in range(35): await process_frame
	app.call("close_menu")
	var practice_score: ScoreView = app.get("score")
	var practice_song: SongDocument = app.get("song")
	app.call("seek_measure", 1)
	practice_score.pan_offset = practice_score.layout.offsets[1] + practice_score.layout.widths[1] / 2.0 - practice_score.size.x / 2.0
	practice_score.manual_pan = true
	practice_score.refresh()
	check(practice_score.browsed_measure == 1 and app.get("source_tick") == 0, "browsing measure 2 leaves playback at measure 1")
	var position_label: String = app.get("seek_label").text
	var browse_captions: Array[String] = []
	for key: String in ["BROWSE_POSITION", "BROWSE_POSITION_COMPACT", "BROWSE_POSITION_STACKED"]:
		browse_captions.append(app.tr(key) % [2, 1])
	check(position_label in browse_captions, "the timeline distinguishes the viewed and playback measures: %s" % position_label)
	app.call("toggle_drawer", "LOOP_TOOL")
	check(app.get("repeat_current_button").text == app.tr("REPEAT_MEASURE_NUMBER") % 2, "the first repeat action names the viewed measure")
	app.get("repeat_current_button").pressed.emit()
	check(app.get("loop_check").button_pressed and app.get("loop_from").value == 2 and app.get("loop_to").value == 2, "repeat uses the viewed measure")
	check(app.get("source_tick") == practice_song.measures[1].start and not app.get("audio").playing_practice and not practice_score.manual_pan, "setting repeat seeks to that measure, restores the view and stays paused")
	app.get("loop_check").button_pressed = false
	app.call("seek_measure", 1)
	var button: FriendlyButton = app.get("menu_button")
	HoverHelp.reset()
	button.text = TranslationServer.translate("MENU")
	check(button._get_tooltip(Vector2.ZERO).is_empty() and not button.tooltip_text.is_empty(), "labeled actions stay quiet while retaining explicit help")
	var picker: CaptionOption = app.get("view_picker")
	var proxy: FriendlyButton
	for child: Node in picker.get_children():
		if child is OptionMenuFit: proxy = child.touch_target
	check(picker._get_tooltip(Vector2.ZERO).is_empty() and proxy != null and proxy._get_tooltip(Vector2.ZERO).is_empty(), "neither dropdown nor its input proxy repeats the selected value")
	check(proxy.tooltip_text == picker.tooltip_text, "dropdown explanations remain reachable through its keyboard focus target")
	proxy.grab_focus()
	var help_key: InputEventKey = InputEventKey.new()
	help_key.keycode = KEY_F1; help_key.pressed = true
	Input.parse_input_event(help_key)
	await process_frame
	check(app.get("opened_drawer") == "CONTROL_HELP" and app.get("help_text").text == picker.tooltip_text, "F1 still opens the dropdown's full explanation")
	app.call("close_menu")
	HoverHelp.reset()
	app.call("open_choice_picker", picker)
	for choice: FriendlyButton in app.get("picker_choices").get_children():
		check(choice._get_tooltip(Vector2.ZERO).is_empty(), "open choices do not repeat wrapped labels")
	app.call("close_choice_picker")
	check(app.get("seek")._get_tooltip(Vector2.ZERO).is_empty() and app.get("catalog_search").tooltip_text.is_empty(), "self-explanatory timeline and search stay quiet")
	check(app.get("live").piano._get_tooltip(Vector2.ZERO).is_empty() and not app.get("live").piano.tooltip_text.is_empty(), "piano instructions stay on explicit help instead of covering the keys")
	var title: CaptionLabel = CaptionLabel.new()
	title.text = "A long imported song title"
	title.tooltip_text = title.text
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	root.add_child(title)
	title.size.x = 40
	check(title._get_tooltip(Vector2.ZERO) == title.text, "clipped titles retain the missing text")
	title.size.x = 1000
	check(title._get_tooltip(Vector2.ZERO).is_empty(), "a title that fits does not repeat itself")
	title.size.x = 40
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	check(title._get_tooltip(Vector2.ZERO).is_empty(), "wrapped titles show their text without a hover card")
	title.queue_free()
	button.text = ""
	check(button._get_tooltip(Vector2.ZERO) == TranslationServer.translate("MENU"), "icon hover is a short caption")
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true; key.keycode = KEY_TAB
	HoverHelp.observe(key)
	check(button._get_tooltip(Vector2.ZERO).is_empty(), "keyboard use suppresses hover")
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.relative = Vector2(4,0)
	HoverHelp.observe(motion)
	check(not button._get_tooltip(Vector2.ZERO).is_empty(), "deliberate mouse movement restores hover")
	var wheel: InputEventMouseButton = InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN; wheel.pressed = true
	HoverHelp.observe(wheel)
	check(HoverHelp.allowed(), "wheel events without a release cannot leave hover permanently suppressed")
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT; press.pressed = true
	button.pointer_input(press)
	check(button.help_timer.is_stopped(), "mouse holds never summon the full help dialog")
	HoverHelp.observe(press)
	app.get("host").focus_lost.emit()
	check(not HoverHelp.pointer_down, "losing focus clears an interrupted pointer press")
	press.pressed = false; button.pointer_input(press)
	app.call("start", false)
	check(button._get_tooltip(Vector2.ZERO).is_empty(), "playback suppresses hover")
	var audio: PracticeAudio = app.get("audio")
	app.call("seek_tick", app.get("song").end_tick + 500)
	check(not audio.playing_practice and app.get("state") == "STATE_COMPLETE" and app.get("source_tick") == app.get("song").end_tick, "seeking to the end completes without a phantom playback or count-in")
	check(app.get("status_key") == "STATE_COMPLETE", "seeking to the end reports completion even when playback did not finish naturally")
	app.call("seek_tick", 0)
	check(app.get("status_key") == "START_HINT", "seeking back from the end restores the ready status")
	app.call("seek_tick", app.get("song").end_tick)
	check(app.get("state") == "STATE_COMPLETE" and app.get("play_button").get_meta("hover_caption") == TranslationServer.translate("REPLAY"), "paused seeking to the end offers Replay immediately")
	var seek: HSlider = app.get("seek")
	var seek_press: InputEventMouseButton = InputEventMouseButton.new()
	seek_press.button_index = MOUSE_BUTTON_LEFT
	seek_press.pressed = true
	var seek_release: InputEventMouseButton = seek_press.duplicate()
	seek_release.pressed = false
	for pause_on_seek: bool in [true, false]:
		app.get("pause_navigation_check").set_pressed_no_signal(pause_on_seek)
		app.call("seek_tick", 0)
		app.call("start", false)
		app.call("seek_input", seek_press)
		seek.value = app.get("song").end_tick
		app.call("seek_input", seek_release)
		check(not audio.playing_practice and app.get("play_control_key") == "REPLAY", "a timeline drag to the end offers Replay with pause-after-seeking %s" % pause_on_seek)
		check(app.get("status_key") == "STATE_COMPLETE", "scrubbing to the end reports completion with pause-after-seeking %s" % pause_on_seek)
		app.call("activate_play_control")
		check(audio.playing_practice and app.get("source_tick") == 0, "one press replays from the beginning after scrubbing to the end")
		app.call("pause")
	app.get("pause_navigation_check").set_pressed_no_signal(false)
	app.call("start", false)
	app.call("seek_input", seek_press)
	seek.value = app.get("song").division
	app.get("host").focus_lost.emit()
	app.call("seek_input", seek_release)
	check(not audio.playing_practice and not app.get("seek_dragging"), "window blur cancels a scrub without resuming on the delayed release")
	app.get("pause_navigation_check").set_pressed_no_signal(true)
	app.call("seek_tick", 0)
	app.call("start", true)
	app.set_process(false)
	app.call("update_play_control", 0)
	check(app.get("count_badge").visible and app.get("score").count_pulse.visible, "player and starting notes share the same count snapshot")
	app.call("update_play_control", audio.transport.count_frames)
	check(not app.get("count_badge").visible and not app.get("score").count_pulse.visible, "both count displays finish on the same audible boundary")
	app.call("pause")
	app.get("loop_check").set_pressed_no_signal(true)
	app.get("loop_from").set_value_no_signal(1)
	app.get("loop_to").set_value_no_signal(app.get("song").measures.size())
	app.set("source_tick", float(app.get("song").end_tick))
	app.call("start", false)
	check(audio.transport.end_seconds == app.get("song").seconds_at(app.get("song").end_tick) and app.get("source_tick") == 0, "loop playback bounds the padded final bar and displays its restart immediately")
	app.call("pause")
	var original_song: SongDocument = app.get("song")
	app.call("load_library_item", 0)
	check(app.get("importer") != null, "a library selection starts a new import job")
	app.call("open_midi")
	check(picker_host.pending and app.get("importer") == null and not app.get("cancel_button").visible, "opening the file chooser supersedes the pending library import")
	picker_host.deliver(PackedByteArray(), "CANCELLED")
	for _frame: int in range(6): await process_frame
	check(app.get("song") == original_song, "canceling the replacement chooser retains the previously committed song")
	app.call("open_midi")
	app.call("load_demo", 1)
	picker_host.deliver(original_song.source.bytes_copy())
	for _frame: int in range(6): await process_frame
	var expected_demo: String = app.get("fixtures")[1]
	var selected_song: SongDocument = app.get("song")
	check(app.get("active_demo") == 1 and selected_song.source.bytes_copy() == FileAccess.get_file_as_bytes("res://content/fixtures/%s.mid" % expected_demo), "a built-in selection wins over a late file chooser result and keeps its own MIDI")
	app.queue_free()
	for _frame: int in range(6): await process_frame
	print("Practice navigation: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
