# SPDX-License-Identifier: Apache-2.0
class_name StudioTools
extends StudioUI

var desk: Control
var tool: String
var dial: Control
var rows: Array[Dictionary] = []
var timeline: Control
var lanes: Control
var playhead: Control
var keyboard: PlayablePiano
var fretboard: Control
var gauge: Label
var count: Button
var last_draw: Array = []
var pending: float = -1
var origin: Vector2
var original: float
var drag: bool = false
var pointer_bar: int = -1
var last_tick: float = -1
var board_start: int = 0
var strings: Array[int] = []

func build(id: String) -> void:
	tool = id
	match tool:
		"dial": build_dial()
		"tracks": build_tracks()
		"mixer": build_mixer()
		"songs": build_songs()
		"keyboard": build_keyboard()
		"fretboard": build_strings()
		"tuning": build_tuning()
	update()

func scrolled() -> BoxContainer:
	var scroll: ScrollContainer = ScrollContainer.new()
	add_child(scroll)
	fill(scroll)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var column: BoxContainer = box(scroll, true, 5)
	column.alignment = BoxContainer.ALIGNMENT_BEGIN
	return column

func build_mixer() -> void:
	var col: BoxContainer = scrolled()
	for music: bool in [true, false]:
		var source: HSlider = app.instrument_slider if music else app.click_slider
		var key: String = "ST_MUSIC" if music else "ST_CLICK"
		var line: BoxContainer = box(col)
		var title: Button = action(line, tr(key), "SOUND" if music else "CLICK_ON", app.toggle_drawer.bind("SOUND" if music else "PLAYBACK_TIMING"), "strong")
		title.alignment = HORIZONTAL_ALIGNMENT_LEFT
		stretch(title)
		var value: Label = label(line, "", 14, MINT if music else LILAC, true)
		var group: BoxContainer = box(col)
		action(group, "", "NUMBER_LESS", func() -> void: source.value -= 5, "button", tr(key))
		var control: HSlider = slider(group, tr(key), MINT if music else LILAC)
		control.value_changed.connect(func(level: float) -> void: source.value = level)
		action(group, "", "NUMBER_MORE", func() -> void: source.value += 5, "button", tr(key))
		rows.append({"source": source, "control": control, "value": value})
	var footer: BoxContainer = box(col)
	count = action(footer, tr("ST_COUNT"), "", func() -> void: app.count_check.button_pressed = not app.count_check.button_pressed, "button", tr("COUNT_IN"))
	stretch(count)
	stretch(action(footer, tr("ST_PARTS"), "ST_MIXER", app.toggle_drawer.bind("PLAYBACK_PARTS"), "button"))

func build_songs() -> void:
	var column: BoxContainer = scrolled()
	action(column, tr("IMPORT_MIDI"), "IMPORT_MIDI", app.open_midi, "on")
	for i: int in app.BUILT_IN_LIBRARY.size():
		var entry: Dictionary = app.BUILT_IN_LIBRARY[i]
		var item: Button = action(column, tr(entry.title_key + "_NAME"), "PART_AUDIO" if i == app.active_library else "", app.load_library_item.bind(i), "on" if i == app.active_library else "button", tr(entry.title_key))
		item.alignment = HORIZONTAL_ALIGNMENT_LEFT
		trim(item)

func build_keyboard() -> void:
	var column: BoxContainer = box(self, true)
	fill(column)
	var row: BoxContainer = box(column)
	row.size_flags_vertical = SIZE_FILL
	action(row, "", "PREVIOUS", piano_shift.bind(-12), "button", tr("ST_LOWER"))
	action(row, tr("ST_KEYBOARD"), "INPUTS", app.toggle_drawer.bind("KEYBOARD"))
	action(row, "", "NEXT", piano_shift.bind(12), "button", tr("ST_HIGHER"))
	keyboard = PlayablePiano.new()
	column.add_child(keyboard)
	keyboard.custom_minimum_size = Vector2(100, 46)
	stretch(keyboard, true)
	keyboard.set_range(app.live.piano.first_pitch)
	keyboard.note_pressed.connect(func(id: String, pitch: int) -> void: app.live.press("studio:" + id, pitch))
	keyboard.note_released.connect(func(id: String) -> void: app.live.release("studio:" + id))

func piano_shift(delta: int) -> void:
	keyboard.set_range(clampi(keyboard.first_pitch + delta, 24, 96))

func build_tuning() -> void:
	var column: BoxContainer = scrolled()
	gauge = label(column, "", 16, MINT, true)
	gauge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gauge.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var pitches: Array[int] = TabProjection.tuning_for(app.projection.bass)
	for i: int in pitches.size():
		var pitch: int = pitches[-i - 1]
		var pitch_name: String = LivePlaying.note_name(pitch)
		var item: Button = action(column, tr("ST_TUNE") % [i + 1, pitch_name], "SOUND", desk.sound.bind(pitch), "button", tr("ST_REFERENCE") % pitch_name)
		item.alignment = HORIZONTAL_ALIGNMENT_LEFT
	action(column, tr("TUNER"), "TUNER", app.toggle_drawer.bind("TUNER"), "on")

func build_strings() -> void:
	strings = TabProjection.tuning_for(app.projection.bass)
	fretboard = Control.new()
	add_child(fretboard)
	fill(fretboard)
	fretboard.draw.connect(draw_strings)
	fretboard.tooltip_text = tr("ST_STRING_HELP")
	fretboard.focus_mode = FOCUS_ALL
	fretboard.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	fretboard.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			var point: Vector2 = event.position
			var pos: int = clampi(roundi((point.y - 19) / maxf(1, size.y - 47) * (strings.size() - 1)), 0, strings.size() - 1)
			var fret: int = clampi(ceili((point.x - 48) / (size.x - 56) * 6), 0, 6)
			desk.sound(strings[-pos - 1] + (board_start + fret if fret > 0 else 0))
		elif event.is_action_pressed("ui_accept"):
			var note: Dictionary = desk.note_at(app.part, app.source_tick)
			if not note.is_empty(): desk.sound(note.pitch))

func draw_strings() -> void:
	var positions: Array[Dictionary] = []
	board_start = 0
	for note: Dictionary in app.song.notes:
		if note.start > app.source_tick: break
		if note.part != app.part or note.end <= app.source_tick or not app.projection.placements.has(note.id): continue
		var placement: Dictionary = app.projection.placements[note.id]
		positions.append(placement)
		board_start = maxi(board_start, placement.fret - 6)
	var step: float = (size.x - 56) / 6
	for i: int in 7:
		var x: float = 48 + i * step
		fretboard.draw_line(Vector2(x, 9), Vector2(x, size.y - 16), INK if i == 0 else FAINT, 3 if i == 0 else 1)
		if i > 0: text_at(fretboard, Vector2(x - step / 2, size.y - 4), str(i + board_start), 12, FAINT)
		if i + board_start in [3, 5, 7, 9, 12, 15, 17, 19] and i > 0: fretboard.draw_circle(Vector2(x - step / 2, size.y / 2 - 4), 5, EDGE)
	for i: int in strings.size():
		var y: float = 19 + i * (size.y - 47) / (strings.size() - 1)
		text_at(fretboard, Vector2(10, y + 4), app.projection.string_label(i + 1), 12, FAINT)
		fretboard.draw_line(Vector2(25, y), Vector2(size.x - 8, y), Color("8ba0b2"), 1 + i * 0.22, true)
		for p: Dictionary in positions:
			if p.string != i + 1 or (p.fret > 0 and p.fret <= board_start): continue
			var x: float = 34 if p.fret == 0 else 48 + (p.fret - board_start - 0.5) * step
			fretboard.draw_circle(Vector2(x, y), 13, MINT, true, -1, true)
			text_at(fretboard, Vector2(x, y + 5), str(p.fret), 14, BAR)

func build_dial() -> void:
	var horizontal: bool = size.x > size.y * 1.65 and size.x > 278
	var row: BoxContainer = box(self, not horizontal, 4)
	fill(row)
	dial = Control.new()
	row.add_child(dial)
	dial.focus_mode = FOCUS_ALL
	dial.mouse_default_cursor_shape = CURSOR_DRAG
	dial.tooltip_text = tr("ST_DIAL_HELP")
	dial.accessibility_name = dial.tooltip_text
	dial.draw.connect(draw_dial)
	dial.gui_input.connect(dial_input)
	for event: Signal in [dial.focus_entered, dial.focus_exited, dial.resized]: event.connect(dial.queue_redraw)
	stretch(dial)
	stretch(dial, true)
	var controls: BoxContainer = box(row, true, 4)
	controls.size_flags_vertical = SIZE_SHRINK_CENTER
	var modes: BoxContainer = box(controls, horizontal and size.y > 160, 2)
	for i: int in 3:
		var item: Button = action(modes, tr(["ST_TEMPO", "ST_SEEK", "ST_LOOP"][i]), "", set_mode.bind(i), "on" if i == desk.dial_mode else "button")
		trim(item, 45)
		if horizontal or size.x < 300: item.add_theme_font_size_override("font_size", 13)
		stretch(item)
	var fine: BoxContainer = box(controls)
	action(fine, "", "NUMBER_LESS", nudge.bind(-1), "button")
	var reset: Button = action(fine, tr(["ST_ORIGINAL", "RESTART", "LOOP_TOOL"][desk.dial_mode]), "", dial_reset, "dim")
	trim(reset)
	stretch(reset)
	action(fine, "", "NUMBER_MORE", nudge.bind(1), "button")

func dial_reset() -> void:
	match desk.dial_mode:
		0: app.restore_song_bpm()
		1: app.seek_tick(0)
		2: app.toggle_drawer("LOOP_TOOL")

func set_mode(value: int) -> void:
	desk.dial_mode = value
	desk.request_build()

func dial_value() -> float:
	if pending >= 0: return pending
	if desk.dial_mode == 0: return app.speed * 100.0
	if desk.dial_mode == 1: return app.source_tick
	return app.loop_from.value

func dial_limit() -> float:
	return maxf(200, app.speed * 100) if desk.dial_mode == 0 else (app.song.end_tick if desk.dial_mode == 1 else app.song.measures.size())

func apply_value(value: float) -> void:
	match desk.dial_mode:
		0: app.set_speed(clampf(value, 10, 999) / 100)
		1: app.seek_tick(value)
		2:
			var length: int = int(app.loop_to.value - app.loop_from.value)
			var first: int = clampi(roundi(value), 1, app.song.measures.size() - length)
			app.loop_from.set_value_no_signal(first)
			app.loop_to.set_value_no_signal(first + length)
			app.loop_check.set_pressed_no_signal(true)
			app.loop_changed()

func nudge(direction: int) -> void:
	if desk.dial_mode == 0: app.step_speed(direction)
	elif desk.dial_mode == 1: app.seek_measure(clampi(app.practice_measure() + direction, 1, app.song.measures.size()))
	else: apply_value(app.loop_from.value + direction)

func dial_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				drag = true
				original = dial_value()
				origin = event.position
			else:
				drag = false
				if pending >= 0:
					apply_value(pending)
					pending = -1
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			nudge(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
	elif event is InputEventMouseMotion and drag:
		var diff: Vector2 = event.position - origin
		var scale_by: float = dial_limit() / maxf(140, dial.size.y)
		pending = clampf(roundf(original + (diff.x - diff.y) * scale_by), [10, 0, 1][desk.dial_mode], dial_limit())
	elif event is InputEventKey and event.pressed:
		if event.keycode in [KEY_UP, KEY_DOWN]: nudge(1 if event.keycode == KEY_UP else -1)
		if event.keycode == KEY_ESCAPE:
			drag = false
			pending = -1

func text_at(target: Control, point: Vector2, text: String, pixels: int, tint: Color) -> void:
	var face: Font = font(true)
	target.draw_string(face, point - Vector2(face.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, tint)

func draw_dial() -> void:
	var center: Vector2 = dial.size / 2
	var radius: float = minf(center.x, center.y) - 3
	if radius < 12: return
	var value: float = dial_value()
	var fill_amount: float = clampf(value / dial_limit(), 0, 1)
	var angle: float = PI * (0.75 + fill_amount * 1.5)
	dial.draw_circle(center, radius, BAR, true, -1, true)
	dial.draw_circle(center, radius * 0.97, GOLD if dial.has_focus() else EDGE, false, 1, true)
	dial.draw_circle(center, radius * 0.84, EDGE, false, 1, true)
	dial.draw_circle(center, radius * 0.745, Color("202e3c"), true, -1, true)
	dial.draw_circle(center, radius * 0.775, Color("526578"), false, 1, true)
	for i: int in 73:
		var dir: Vector2 = Vector2.from_angle(PI * (0.75 + i / 48.0))
		var color: Color = MINT if i <= fill_amount * 72 else Color("51677c")
		dial.draw_line(center + dir * radius * (0.86 if i % 6 == 0 else 0.92), center + dir * radius, color, 2 if i % 6 == 0 else 1, true)
	var pointer: Vector2 = Vector2.from_angle(angle)
	dial.draw_line(center + pointer * radius * 0.68, center + pointer * radius * 0.9, GOLD, 5, true)
	var title: String = tr("ST_PERCENT") % roundi(value)
	var subtitle: String = tr("ST_BPM") % roundi(app.reference_bpm() * value / 100)
	if desk.dial_mode == 1:
		title = str(app.song.measure_at(value) + 1)
		subtitle = tr("ST_SEEK")
	elif desk.dial_mode == 2:
		title = tr("ST_RANGE") % [value, mini(app.song.measures.size(), roundi(value + app.loop_to.value - app.loop_from.value))]
		subtitle = tr("LOOP_TOOL")
	var pixels: int = clampi(roundi(radius * (0.24 if title.length() > 5 else 0.36)), 13, 44)
	text_at(dial, center + Vector2(0, pixels * 0.17), title, pixels, INK)
	if radius > 36: text_at(dial, center + Vector2(0, pixels * 0.92), subtitle, clampi(roundi(radius * 0.16), 11, 17), FAINT)

func build_tracks() -> void:
	var scroll: ScrollContainer = ScrollContainer.new()
	add_child(scroll)
	fill(scroll)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var grid: BoxContainer = box(scroll, false, 5)
	var titles: BoxContainer = box(grid, true, 3)
	titles.size_flags_horizontal = SIZE_FILL
	# Measure the part names alongside the mute and solo controls. Keep
	# room for scrubbing even with long track names from an import.
	var title_width: float = 105
	var spacer: Control = Control.new()
	spacer.custom_minimum_size.y = 24
	titles.add_child(spacer)
	lanes = Control.new()
	grid.add_child(lanes)
	stretch(lanes)
	stretch(lanes, true)
	timeline = Control.new()
	lanes.add_child(timeline)
	fill(timeline)
	timeline.draw.connect(draw_tracks)
	timeline.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	timeline.gui_input.connect(track_input)
	timeline.tooltip_text = tr("ST_TRACK_HELP")
	playhead = Control.new()
	playhead.mouse_filter = MOUSE_FILTER_IGNORE
	lanes.add_child(playhead)
	fill(playhead)
	playhead.draw.connect(draw_playhead)
	var by_part: Dictionary = {}
	for i: int in app.song.parts.size():
		if app.song.parts[i].percussion: continue
		var row: BoxContainer = box(titles, false, 0)
		row.custom_minimum_size.y = 43
		var item: Button = action(row, app.part_display_name(i), "", desk.part_changed.bind(i), "on" if i == app.part else "")
		item.alignment = HORIZONTAL_ALIGNMENT_LEFT
		stretch(item)
		stretch(item, true)
		var muted: Button = action(row, "", "SOUND", mute.bind(i))
		var solo: Button = action(row, tr("ST_SOLO_MARK"), "", desk.solo_part.bind(i), "button", tr("ST_SOLO"))
		solo.custom_minimum_size.x = 29
		title_width = maxf(title_width, row.get_combined_minimum_size().x)
		trim(item, 36)
		var entry: Dictionary = {"index": i, "row": row, "mute": muted, "solo": solo, "notes": [], "low": 128, "high": 0}
		rows.append(entry)
		by_part[i] = entry
		row.resized.connect(timeline.queue_redraw)
	titles.custom_minimum_size.x = minf(180, title_width)
	for note: Dictionary in app.song.notes:
		if not by_part.has(note.part): continue
		var entry: Dictionary = by_part[note.part]
		entry.notes.append(note)
		entry.low = mini(entry.low, note.pitch)
		entry.high = maxi(entry.high, note.pitch)

func mute(index: int) -> void:
	if desk.solo != -1: desk.solo_part(desk.solo)
	app.set_part_enabled(index, index in app.muted)

func track_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton and not event is InputEventMouseMotion: return
	var tick: float = clampf(event.position.x / maxf(1, timeline.size.x), 0, 1) * app.song.end_tick
	var bar: int = app.song.measure_at(tick) + 1
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if event.position.y <= 25: pointer_bar = bar
			else:
				drag = true
				app.begin_seek_drag()
				app.seek_tick(tick)
		elif pointer_bar > 0:
			app.loop_from.set_value_no_signal(mini(pointer_bar, bar))
			app.loop_to.set_value_no_signal(maxi(pointer_bar, bar))
			app.loop_check.set_pressed_no_signal(true)
			app.loop_changed()
			pointer_bar = -1
		elif drag:
			drag = false
			app.end_seek_drag(true)
	elif drag: app.seek_tick(tick)

func draw_tracks() -> void:
	var width: float = timeline.size.x
	var ratio: float = width / app.song.end_tick
	var height: float = timeline.size.y
	timeline.draw_rect(Rect2(0, 26, width, height - 26), HEAD)
	if app.loop_check.button_pressed:
		var a: float = app.song.measures[int(app.loop_from.value) - 1].start * ratio
		var b: float = app.song.measures[int(app.loop_to.value) - 1].end * ratio
		timeline.draw_rect(Rect2(a, 0, b - a, height), Color(MINT, 0.08))
		timeline.draw_line(Vector2(a, 21), Vector2(b, 21), MINT, 3)
	var previous: float = -100
	for i: int in app.song.measures.size():
		var bar: Dictionary = app.song.measures[i]
		var x: float = bar.start * ratio
		if x < previous + 20: continue
		previous = x
		text_at(timeline, Vector2(x + 9, 15), str(i + 1), 12, FAINT)
		timeline.draw_line(Vector2(x, 25), Vector2(x, height), EDGE)
	for i: int in rows.size():
		var entry: Dictionary = rows[i]
		var y: float = entry.row.position.y
		var tint: Color = [MINT, LILAC, GOLD, INK][i % 4]
		if entry.index in app.muted: tint.a = 0.4
		var range_y: float = maxf(8, entry.high - entry.low)
		timeline.draw_line(Vector2(0, y), Vector2(width, y), BAR, 3)
		for note: Dictionary in entry.notes:
			var pos: float = y + 8 + (0.5 - (note.pitch - (entry.low + entry.high) * 0.5) / range_y) * (entry.row.size.y - 17)
			timeline.draw_rect(Rect2(note.start * ratio, pos, maxf(2, (note.end - note.start) * ratio - 1), 4), tint)

func draw_playhead() -> void:
	var x: float = playhead.size.x * app.source_tick / app.song.end_tick
	playhead.draw_line(Vector2(x, 20), Vector2(x, playhead.size.y), GOLD, 2)
	playhead.draw_colored_polygon(PackedVector2Array([Vector2(x - 5, 18), Vector2(x + 5, 18), Vector2(x, 26)]), GOLD)

func update() -> void:
	match tool:
		"dial":
			var state: Array = [dial_value(), app.bpm_override, app.loop_to.value, app.loop_from.value]
			if state != last_draw:
				dial.queue_redraw()
				last_draw = state
		"tracks":
			var state: Array = [app.loop_check.button_pressed, app.loop_from.value, app.loop_to.value, str(app.muted), desk.solo, size]
			if state != last_draw:
				for entry: Dictionary in rows:
					var disabled: bool = entry.index in app.muted
					entry.mute.icon = UIIcons.get_icon("ST_MUTED" if disabled else "SOUND")
					entry.mute.tooltip_text = tr("ST_UNMUTE" if disabled else "ST_MUTE")
					entry.mute.accessibility_name = entry.mute.tooltip_text
					paint(entry.solo, "on" if desk.solo == entry.index else "button")
				timeline.queue_redraw()
				last_draw = state
			if last_tick != app.source_tick:
				last_tick = app.source_tick
				playhead.queue_redraw()
		"fretboard":
			if last_tick != app.source_tick:
				last_tick = app.source_tick
				fretboard.queue_redraw()
		"mixer":
			for entry: Dictionary in rows:
				entry.value.text = tr("ST_PERCENT") % entry.source.value
				entry.control.set_value_no_signal(entry.source.value)
			paint(count, "on" if app.count_check.button_pressed else "button")
			count.icon = UIIcons.get_icon("INTERFACE_SELECTED") if app.count_check.button_pressed else null
		"tuning":
			var source: TunerGauge = app.listening.gauge
			gauge.text = source.note_label.text if source.active else tr("ST_TUNING")
		"keyboard":
			var pitches: Array[int] = app.score.active_pitches()
			if pitches != keyboard.expected:
				keyboard.expected = pitches
				keyboard.queue_redraw()
