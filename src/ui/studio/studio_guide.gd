# SPDX-License-Identifier: Apache-2.0
class_name StudioGuide
extends StudioUI

const GUITAR: Texture2D = preload("res://assets/ui/guitar.svg")
const BASS: Texture2D = preload("res://assets/ui/bass.svg")
const FRETS: Array[float] = [54, 140, 218, 292, 362]
var desk: Control
var audition: Dictionary = {}
var restore: Dictionary = {}
var illustration: Control
var neck: TextureRect
var keys: PlayablePiano
var title: Label
var detail: Label
var counter: Label
var previous: Button
var next: Button
var hear: Button
var single: Button
var slow: Button
var strip: Button
var compact_actions: bool
var startup: Button
var note: Dictionary = {}
var placement: Dictionary = {}
var bar: int = -1
var group: Array[Dictionary] = []
var piano: bool = false
var short: bool
var last_key: Array = []

func reset_session() -> void:
	restore.clear()
	audition.clear()
	bar = -1
	last_key.clear()

func build() -> void:
	erase_children(self)
	clip_contents = true
	bar = -1
	last_key.clear()
	piano = not app.notation_rows.any(func(row: Dictionary) -> bool: return NotationRows.is_tab(row.type))
	var panel: Panel = backdrop(self, DOCK, 10, Color("557186"))
	fill(panel)
	short = size.x < 685 * unit
	compact_actions = size.x < 360 * unit
	if desk.guide_mode == 1:
		var line: BoxContainer = box(self)
		fill(line, 1)
		strip = action(line, "", "ADD_PIANO_ROW" if piano else "ST_STRINGS", desk.show_guide.bind(2), "strong", tr("ST_PICTURE"))
		strip.alignment = HORIZONTAL_ALIGNMENT_LEFT
		strip.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		trim(strip)
		stretch(strip)
		action(line, "", "SETTINGS_CANCEL", desk.show_guide.bind(0), "dim", tr("CLOSE"))
		update()
		return
	var head: BoxContainer = box(self, false, 2)
	fit(head, Rect2(7, 4, size.x - 14, 38))
	var heading: Label = label(head, tr("WELCOME"), 18, INK, true)
	trim(heading)
	stretch(heading)
	startup = action(head, "" if short else tr("ST_STARTUP"), "", toggle_startup, "dim", tr("WELCOME_STARTUP"))
	if not piano: action(head, "" if short else tr("ST_FLIP"), "ST_FLIP", flip, "dim", tr("ST_FLIP"))
	action(head, "" if short else tr("ST_ONE_LINE"), "NUMBER_LESS", desk.show_guide.bind(1), "dim", tr("ST_ONE_LINE"))
	action(head, "", "SETTINGS_CANCEL", desk.show_guide.bind(0), "dim", tr("CLOSE"))
	var body: ScrollContainer = ScrollContainer.new()
	add_child(body)
	fill(body, 9)
	body.offset_top = 45
	body.follow_focus = true
	body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var blocks: BoxContainer = box(body, short, 4 if short else 20)
	blocks.alignment = BoxContainer.ALIGNMENT_CENTER
	var art: Control = Control.new()
	blocks.add_child(art)
	stretch(art)
	stretch(art, true)
	art.size_flags_stretch_ratio = 1.05
	art.custom_minimum_size.y = (64 if size.y < 270 else 78) if short else 105
	if piano:
		keys = PlayablePiano.new()
		art.add_child(keys)
		keys.custom_minimum_size = Vector2(0, 74)
		fill(keys)
		keys.note_pressed.connect(func(id: String, pitch: int) -> void: app.live.press("guide:" + id, pitch))
		keys.note_released.connect(func(id: String) -> void: app.live.release("guide:" + id))
	else:
		neck = TextureRect.new()
		neck.texture = BASS if app.projection.bass else GUITAR
		neck.flip_h = desk.model.data.flip
		neck.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		neck.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.add_child(neck)
		fill(neck)
		illustration = Control.new()
		art.add_child(illustration)
		fill(illustration)
		illustration.draw.connect(draw_instrument)
		illustration.resized.connect(illustration.queue_redraw)
	var actions: BoxContainer = box(blocks, true, 4 if short else 8)
	actions.size_flags_vertical = SIZE_SHRINK_CENTER
	counter = label(actions, "", 14, MINT, true)
	title = label(actions, "", 17 if short else 23, INK, true)
	detail = label(actions, "", 14 if short else 16, INK)
	for text: Label in [title, detail]:
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var buttons: BoxContainer = box(actions, unit > 1 and short, 6)
	hear = action(buttons, tr("ST_HEAR"), "SOUND", hear_group, "play")
	slow = action(buttons, tr("ST_SLOW"), "LOOP_TOOL", repeat_slowly, "button")
	for item: Button in [hear, slow]:
		stretch(item)
		trim(item)
		item.custom_minimum_size.y = 35 if short else 48
		if compact_actions and unit == 1: item.add_theme_font_size_override("font_size", 14)
	var navigation: BoxContainer = box(actions)
	previous = action(navigation, "", "PREVIOUS", step.bind(-1), "button", tr("ST_PREV_NOTE"))
	single = action(navigation, tr("ST_NOTE"), "SOUND", hear_note)
	stretch(single)
	next = action(navigation, "", "NEXT", step.bind(1), "button", tr("ST_NEXT_NOTE"))
	update()

func toggle_startup() -> void:
	app.set_startup_help(not app.startup_help_enabled)
	app.startup_help_check.set_pressed_no_signal(app.startup_help_enabled)
	if app.welcome_storage.visible: app.set_status("STORAGE_SESSION")
	update()

func flip() -> void:
	desk.model.data.flip = not desk.model.data.flip
	neck.flip_h = desk.model.data.flip
	illustration.queue_redraw()
	desk.save()

func draw_instrument() -> void:
	var extent: Vector2 = illustration.size
	var factor: float = minf(extent.x / 568, extent.y / 188)
	if factor <= 0: return
	var offset: Vector2 = (extent - Vector2(568, 188) * factor) / 2
	illustration.draw_set_transform(offset, 0, Vector2.ONE * factor)
	var fret: int = placement.get("fret", 0)
	var first: int = maxi(0, fret - 4)
	for i: int in range(1, 5):
		draw_caption(Vector2(FRETS[i] - 6, 25), str(i + first), FAINT, 17)
	if placement.is_empty(): return
	var y: float = 132 - 76.0 * (placement.string - 1) / (app.projection.string_count() - 1)
	var x: float = 93 if fret == 0 else FRETS[fret - first] - 19
	var tint: Color = MINT if fret == 0 else GOLD
	illustration.draw_line(reflect(Vector2(53, y)), reflect(Vector2(568, y)), MINT, 3, true)
	illustration.draw_circle(reflect(Vector2(x, y)), 16, tint, true, -1, true)
	draw_caption(Vector2(x, y + 7), str(fret), BAR, 20)
	illustration.draw_circle(reflect(Vector2(491, y)), 14, BAR, true, -1, true)
	illustration.draw_circle(reflect(Vector2(491, y)), 14, MINT, false, 3, true)
	illustration.draw_circle(reflect(Vector2(491, y)), 4, MINT, true, -1, true)
	var sign_y: float = 26 if y > 90 else 167
	var sign: float = signf(y - sign_y)
	var target: Vector2 = reflect(Vector2(491, y - sign * 24))
	illustration.draw_line(reflect(Vector2(491, sign_y + sign * 16)), target, MINT, 3, true)
	for d: int in [-1, 1]:
		illustration.draw_line(target + Vector2(d * 8, -sign * 8), target, MINT, 3, true)
	var tag: Vector2 = reflect(Vector2(491, sign_y))
	illustration.draw_style_box(flat(BAR, 7), Rect2(tag - Vector2(39, 13), Vector2(78, 26)))
	draw_caption(Vector2(491, sign_y + 6), tr("ST_PLUCK"), MINT, 18)

func reflect(point: Vector2) -> Vector2:
	return Vector2(568 - point.x, point.y) if desk.model.data.flip else point

func draw_caption(point: Vector2, caption: String, tint: Color, pixels: int) -> void:
	var width: float = font(true).get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
	illustration.draw_string(font(true), reflect(point) - Vector2(width / 2, 0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, tint)

func read_bar() -> void:
	group.clear()
	bar = app.song.measure_at(app.source_tick)
	var measure: Dictionary = app.song.measures[bar]
	for item: Dictionary in app.song.notes:
		if item.start >= measure.end: break
		if item.part == app.part and item.end > measure.start: group.append(item)

func update() -> void:
	if bar != app.song.measure_at(app.source_tick): read_bar()
	var current: Dictionary = {}
	var index: int = 0
	for i: int in group.size():
		var item: Dictionary = group[i]
		if item.start > app.source_tick: break
		if item.end > app.source_tick:
			current = item
			index = i
			break
	var key: Array = [bar, current.get("id", ""), app.startup_help_enabled, audition.is_empty(), restore.is_empty(), app.loop_check.button_pressed, app.speed, app.loop_from.value, app.loop_to.value]
	if key == last_key: return
	last_key = key
	note = current
	placement = app.projection.placements.get(note.get("id", ""), {})
	var caption: String = tr("ST_REST")
	var tip: String = tr("ST_WAIT")
	if not note.is_empty():
		if piano:
			caption = tr("ST_PRESS_KEY") % LivePlaying.note_name(note.pitch)
			tip = tr("ST_KEY_TIP")
		elif placement.is_empty():
			caption = tr("CUE_PICK_OMITTED" if note.id in app.projection.omitted else "CUE_UNPLACED")
			tip = tr("ST_UNPLACED")
		elif placement.fret == 0:
			caption = tr("ST_THIN") if placement.string == 1 else tr("ST_OPEN") % placement.string
			tip = tr("ST_ZERO_FIRST" if placement.string == 1 else "ST_ZERO")
		else:
			caption = tr("ST_PRESS") % [placement.string, placement.fret]
			tip = tr("ST_PRESS_TIP")
	if desk.guide_mode == 1:
		strip.text = caption
		strip.tooltip_text = caption
		return
	startup.icon = UIIcons.get_icon("INTERFACE_SELECTED" if app.startup_help_enabled else "ST_BOX")
	paint(startup, "on" if app.startup_help_enabled else "dim")
	title.text = caption
	detail.text = tip
	counter.text = tr("ST_NUMBER") % [index + 1, group.size()] if not current.is_empty() else tr("ST_BAR") % (bar + 1)
	counter.visible = not short or size.y > 350 * unit
	hear.text = tr("STOP") if not audition.is_empty() else (tr("ST_HEAR_GROUP") % group.size() if group.size() > 1 else tr("ST_HEAR"))
	hear.disabled = group.is_empty()
	slow.text = tr("ST_UNDO_REPEAT" if not restore.is_empty() else "ST_SLOW")
	if compact_actions:
		slow.icon = null
		hear.icon = null
	hear.tooltip_text = hear.text
	hear.accessibility_name = hear.text
	slow.tooltip_text = slow.text
	slow.accessibility_name = slow.text
	single.disabled = note.is_empty()
	previous.disabled = adjacent(-1).is_empty()
	next.disabled = adjacent(1).is_empty()
	if piano:
		if not note.is_empty():
			keys.set_range(clampi(floori(note.pitch / 12.0) * 12, 0, 108))
			keys.expected.assign([int(note.pitch)])
		else: keys.expected.clear()
		keys.queue_redraw()
	else: illustration.queue_redraw()

func adjacent(direction: int) -> Dictionary:
	var found: Dictionary = {}
	for item: Dictionary in app.song.notes:
		if item.part != app.part: continue
		if direction > 0 and item.start > app.source_tick: return item
		if direction < 0:
			if item.start >= note.get("start", app.source_tick): return found
			found = item
	return found

func step(direction: int) -> void:
	end_audition()
	var item: Dictionary = adjacent(direction)
	if not item.is_empty(): inspect_note(item)

func tap(tick: float) -> void:
	end_audition()
	var closest: Dictionary = {}
	var distance: float = INF
	for item: Dictionary in app.song.notes:
		if item.part != app.part: continue
		var delta: float = absf(tick - item.start)
		if delta < distance:
			closest = item
			distance = delta
	if distance < app.song.division * 0.45: inspect_note(closest)
	else: app.seek_tick(tick)

func inspect_note(item: Dictionary) -> void:
	app.pause()
	app.seek_tick(item.start)
	desk.sound(item.pitch)
	update()

func hear_note() -> void:
	if not note.is_empty():
		var pitch: int = note.pitch
		app.pause()
		desk.sound(pitch)

# A short audition configures the existing player once. It never changes any
# saved mute, repeat or speed control, even when stopped by navigation.
func hear_group() -> void:
	if not audition.is_empty():
		end_audition()
		return
	if group.is_empty() or app.importer != null: return
	app.pause()
	audition = {"tick": app.source_tick, "state": app.state}
	var measure: Dictionary = app.song.measures[bar]
	var muted: Array[int] = []
	for i: int in app.song.parts.size():
		if i != app.part: muted.append(i)
	app.source_tick = measure.start
	app.audio.transport.configure(app.song, app.source_tick, minf(app.song.end_tick, measure.end), 0.5 * app.reference_bpm() / app.base_bpm(), false, false, false, muted)
	app.audio.begin()
	app.started_msec = Time.get_ticks_msec()
	app.state = "STATE_PLAYING"
	app.set_activity(true)
	app.update_play_control()
	app.update_position()

func end_audition() -> void:
	if audition.is_empty(): return
	app.audio.stop_practice()
	app.source_tick = audition.tick
	app.state = audition.state
	audition.clear()
	app.set_activity(false)
	app.update_play_control()
	app.update_position()

func repeat_slowly() -> void:
	if app.importer != null: return
	app.pause()
	var undoing: bool = not restore.is_empty()
	if not undoing:
		restore = {"tick": app.source_tick, "speed": app.speed, "bpm": app.bpm_override, "from": app.loop_from.value, "to": app.loop_to.value, "loop": app.loop_check.button_pressed, "state": app.state}
		app.loop_from.set_value_no_signal(bar + 1)
		app.loop_to.set_value_no_signal(bar + 1)
		app.loop_check.set_pressed_no_signal(true)
		app.source_tick = app.song.measures[bar].start
		app.set_speed(0.5)
	else:
		app.loop_from.set_value_no_signal(restore.from)
		app.loop_to.set_value_no_signal(restore.to)
		app.loop_check.set_pressed_no_signal(restore.loop)
		app.source_tick = restore.tick
		app.set_tempo(restore.speed, restore.bpm)
		app.state = restore.state
		restore.clear()
	app.update_loop_controls()
	app.update_position()
	if not undoing: app.start(true, 4)
	else: app.update_play_control()
