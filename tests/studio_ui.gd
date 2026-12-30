# SPDX-License-Identifier: Apache-2.0
extends SceneTree

# Exercise the actual startup path and shared score, audio and display host.
var app: Control
var desk: StudioSurface
var checks: int = 0
var failures: int = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if ok: return
	failures += 1
	printerr("FAIL: " + message)

func settle(frames: int = 5) -> void:
	for i: int in frames: await process_frame

func click(point: Vector2) -> void:
	for down: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = point
		root.push_input(event)

func tap(control: Control) -> void:
	click(control.get_global_rect().get_center())

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	create_timer(100).timeout.connect(func() -> void: printerr("FAIL: Studio timed out"); quit(1))
	root.size = Vector2i(1100, 800)
	app = load("res://src/ui/main.tscn").instantiate()
	app.persist_preferences = false
	root.add_child(app)
	await settle(14)
	desk = app.studio
	var guide: StudioGuide = desk.guide
	var song: SongDocument = app.song
	var bytes: PackedByteArray = song.source.bytes_copy()
	var transport: PracticeTransport = app.audio.transport
	check(desk.visible and desk.guide_mode == 2 and not app.menu_overlay.visible and not app.startup_help_enabled, "first launch is immediately playable with one-time help")
	check(guide.placement.string == 1 and guide.placement.fret == 0 and guide.group.size() == 4, "opening group comes from the current projection")
	check(guide.hear.icon_alignment == HORIZONTAL_ALIGNMENT_LEFT and desk.chrome.play.icon_alignment == HORIZONTAL_ALIGNMENT_LEFT, "labeled playback icons leave their captions clear")
	tap(guide.next)
	await settle()
	check(app.source_tick == song.division and guide.note.start == song.division, "advance to the next number")
	tap(guide.next)
	await settle()
	check(guide.placement.fret == 1, "instruction follows fretted notes")
	guide.flip()
	check(guide.neck.flip_h and app.handedness == "right", "instrument direction and control hand are independent")
	app.set_speed(0.75)
	app.set_part_enabled(0, false)
	app.loop_from.set_value_no_signal(2)
	app.loop_to.set_value_no_signal(4)
	app.loop_check.set_pressed_no_signal(true)
	var before: float = app.source_tick
	tap(guide.hear)
	await settle()
	check(transport == app.audio.transport and not transport.repeat and transport.mute_parts == [1] and transport.speed == 0.5, "audition is the isolated part at half speed on the same clock")
	tap(guide.hear)
	await settle()
	check(app.source_tick == before and app.speed == 0.75 and app.loop_from.value == 2 and app.muted == [0] and not app.audio.playing_practice, "interrupted audition restores the selected position and mix")
	app.count_check.button_pressed = false
	tap(guide.slow)
	await settle()
	check(app.speed == 0.5 and transport.repeat and transport.count_beats.size() == 4 and not app.count_check.button_pressed, "four preparatory clicks without changing count-in settings")
	tap(guide.slow)
	await settle()
	check(app.source_tick == before and app.loop_to.value == 4 and app.speed == 0.75 and app.state != "STATE_PLAYING", "undo slow repeat restores range, speed and position")
	app.loop_check.button_pressed = false
	desk.show_guide(1)
	await settle()
	tap(guide.strip)
	await settle()
	check(desk.guide_mode == 2 and app.source_tick == before, "a one-line cue reopens in place")
	desk.switch_space(1)
	await settle()
	check(desk.panels.size() == 4 and desk.panels.score.frame == app.score_frame and not guide.visible, "Practice opens four tools on the original score")
	tap(desk.chrome.play)
	await settle()
	check(app.audio.playing_practice, "Studio Play button starts practice")
	desk.switch_space(2)
	await settle()
	check(app.audio.playing_practice and app.audio.transport == transport, "changing workspace keeps audio running")
	app.pause()
	desk.panels.linked.update()
	check(desk.panels.linked.frame.score.current_tick == app.source_tick and desk.panels.linked.frame.score.part == 1, "linked score follows the same tick on a second part")
	desk.solo_part(0)
	desk.solo_part(0)
	check(app.muted == [0], "solo can restore the previous mix")
	desk.part_changed(1)
	await settle()
	check(app.part == 1 and desk.second == 0 and app.song == song, "part change retains linked comparison")
	var point: float = app.source_tick
	desk.choose_hand()
	await settle()
	check(app.handedness == "left" and desk.panels.score.position.x > desk.panels.linked.position.x and desk.chrome.play.get_global_rect().position.x < 30, "switching hands mirrors the split and transport")
	desk.arrange()
	await settle()
	desk.edit.turn(false)
	await settle()
	check(desk.panels.score.position.x == desk.panels.linked.position.x, "turning a pair stacks both parts")
	desk.edit.history(false)
	await settle()
	check(desk.panels.score.position.x > desk.panels.linked.position.x, "undo restores the comparison")
	desk.edit.add("SPLIT_X", "dial")
	await settle()
	desk.finish_edit(true)
	await settle()
	check(not desk.panels.has("dial") and point == app.source_tick and song.source.bytes_copy() == bytes, "Cancel discards only presentation edits")
	desk.switch_space(1)
	await settle()
	var divider: StudioDivider = desk.dividers.back()
	var old: float = desk.model.tree().ratio
	divider.grab_focus()
	var key: InputEventKey = InputEventKey.new()
	key.keycode = KEY_LEFT
	key.pressed = true
	root.push_input(key)
	check(desk.model.tree().ratio > old and app.source_tick == point, "keyboard resize respects mirroring without navigating the score")
	for tool: String in ["fretboard", "keyboard", "tuning", "songs", "mixer"]:
		desk.replace_tool(desk.model.tree().b.b.active, tool)
		await settle()
		check(desk.panels.has(tool) and desk.panels[tool].tools != null, "live tool " + tool)
	var tree: Dictionary = desk.model.tree().duplicate(true)
	for extent: Vector2i in [Vector2i(390, 800), Vector2i(852, 406), Vector2i(320, 568), Vector2i(740, 260), Vector2i(1100, 800)]:
		root.size = extent
		await settle(8)
		if desk.profile == "portrait":
			desk.dock_at("top")
			await settle()
			check(desk.chrome.play.get_global_rect().end.y < desk.panels.score.position.y, "portrait remembers top controls")
		elif desk.profile == "landscape": check(desk.edge == "left", "landscape defaults to free hand")
		check(desk.model.tree() == tree and desk.panels.has("score"), "resize preserves original tree %s" % extent)
		check(Rect2(Vector2.ZERO, extent).grow(1).encloses(desk.chrome.play.get_global_rect()), "Play is in bounds %s" % extent)
		check(app.score_frame.is_visible_in_tree() and app.score_frame.size.y > 55, "score stays visible %s" % extent)
	check(desk.panels.size() == 4, "desktop restores split tools")
	root.size = Vector2i(390, 800)
	await settle(8)
	desk.arrange()
	await settle()
	desk.edit.show_diagram()
	await settle()
	desk.replace_tool("mixer", "keyboard")
	await settle()
	check(desk.diagram and desk.panels.keyboard.tools == null, "phone diagram uses placeholders")
	key.keycode = KEY_SPACE
	for pressed: bool in [true, false]:
		key.pressed = pressed
		root.push_input(key)
	await settle()
	check(app.audio.playing_practice and desk.editing, "Space plays through the diagram without addressing a hidden piano")
	app.pause()
	key.pressed = true
	desk.finish_edit(true)
	desk.second = -1
	desk.switch_space(2)
	await settle()
	var linked: StudioPanel = desk.panels.linked
	check(linked.tabs.tabs.size() > 1 and linked.zoom_key == "linked_zoom" and linked.frame.score.part == 0 and linked.frame.size.y > 55, "phone Parts initializes the linked music independently of its tab header")
	desk.switch_space(1)
	root.size = Vector2i(1100, 800)
	await settle(8)
	desk.chrome.dock_menu()
	await settle()
	check(desk.modal.visible and desk.choices.get_child_count() == 4, "all four playback edges available on desktop")
	tap(desk.choices.get_child(2))
	await settle()
	check(desk.edge == "left" and not desk.modal.visible, "edge menu handles pointer selection")
	desk.model.data.landscape.side = "right"
	app.handedness_picker.select(1)
	app.handedness_picker.item_selected.emit(1)
	await settle()
	check(desk.edge == "right" and desk.model.data.landscape.side == "left" and desk.model.data.portrait.edge == "top", "settings mirror side placements but keep top controls")
	var field: LineEdit = LineEdit.new()
	app.add_child(field)
	field.grab_focus()
	key.keycode = KEY_3
	check(not desk.handle_key(key) and desk.model.data.current == 1, "workspace shortcuts leave text input alone")
	field.release_focus()
	field.queue_free()
	root.push_input(key)
	await settle()
	check(desk.model.data.current == 2 and desk.panels.has("linked"), "number row selects a workspace without stealing note keys")
	desk.switch_space(1)
	await settle()
	app.apply_preset("piano")
	desk.show_guide(2)
	await settle()
	check(guide.piano and guide.keys.is_visible_in_tree(), "piano uses a playable illustration")
	app.enter_tv()
	await settle()
	check(not desk.visible and app.score_frame.get_parent() == app.paper and app.score_frame.is_visible_in_tree(), "Theater borrows the real score")
	app.enter_tv()
	await settle()
	app.enter_capture()
	await settle()
	check(not desk.visible and app.capture_active, "capture hides studio controls")
	app.leave_capture()
	await settle()
	check(desk.visible and app.score_frame.is_visible_in_tree(), "return from capture")
	app.change_interface("classic")
	await settle()
	check(app.root_box.is_visible_in_tree() and app.score_frame.theme == null and app.play_button.is_visible_in_tree(), "classic controls and colors remain available")
	app.change_interface("studio")
	await settle()
	check(desk.visible and app.score_frame.is_visible_in_tree() and app.audio.transport == transport, "Studio is restored without a second player")
	app.queue_free()
	await settle(3)
	print("Studio: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
