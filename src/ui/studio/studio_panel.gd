# SPDX-License-Identifier: Apache-2.0
class_name StudioPanel
extends StudioUI

var desk: Control
var tool: String
var header: BoxContainer
var contents: Control
var frame: ScoreFrame
var page: Label
var cue: Label
var seek: HSlider
var clock: Label
var tools: StudioTools
var top: float
var bottom: float = 0
var zoom_key: String
var zoom_display: Button
var tabs: Dictionary
var last_width: float
var last_height: float
var last_tick: float = -1

func build(group: Dictionary) -> void:
	tabs = group
	tool = group.active
	clip_contents = true
	var music: bool = tool in ["score", "linked"]
	var base: Panel = backdrop(self, PAPER if music else BASE)
	fill(base)
	if desk.editing and desk.diagram: return
	# A linked score needs its part and zoom even when tabs replace its header.
	if music: zoom_key = "zoom" if tool == "score" else "linked_zoom"
	if tool == "linked": choose_second()
	last_width = size.x
	last_height = size.y
	top = (40 if size.y < 255 else 46) + roundf((unit - 1) * 14)
	var strip: Panel = backdrop(self, HEAD)
	strip.anchor_right = 1
	strip.offset_bottom = top
	header = box(strip, false, 1)
	fill(header, 2)
	var width: float = size.x / unit
	if group.tabs.size() > 1:
		var scroll: ScrollContainer = ScrollContainer.new()
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		scroll.follow_focus = true
		stretch(scroll)
		stretch(scroll, true)
		header.add_child(scroll)
		var row: BoxContainer = box(scroll, false, 2)
		for id: String in group.tabs:
			var item: Button = action(row, tool_name(id), "", desk.activate_tab.bind(group, id), "tab" if id == tool else "dim")
			stretch(item)
			stretch(item, true)
			if id == tool: scroll.ensure_control_visible.call_deferred(item)
		if tool == "linked":
			var title: String = app.part_display_name(desk.second)
			var part: Button = action(header, title if width > 335 else "", "PART_AUDIO", linked_menu, "strong", title)
			trim(part, 96 if width > 335 else 36)
	elif music: music_header(width)
	else:
		var title: Button = action(header, tool_name(tool), ICONS[tool], show_tool_menu, "strong")
		trim(title)
		stretch(title)
		title.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if tool in ["mixer", "tracks", "keyboard", "tuning", "songs"] and width > 218:
			var key: String = {"mixer": "SOUND", "tracks": "PLAYBACK_PARTS", "keyboard": "INPUTS", "tuning": "TUNER", "songs": "SONG_MENU"}[tool]
			action(header, tr("ST_PART_SOUND") if width > 420 and tool == "tracks" else "", "ST_MIXER" if tool == "tracks" else key, app.toggle_drawer.bind(key), "dim", tr(key))
	if desk.guide_mode == 2 and width > 610:
		action(header, tr("ST_READ_HELP" if not app.projection.bass and app.active_preset in ["guitar", "pick", "finger"] else "ST_GUIDE"), "HELP", app.toggle_drawer.bind("HELP"), "dim")
	if tool == "score": action(header, "", "EXIT_FULLSCREEN" if desk.focused else "FULLSCREEN", desk.toggle_focus, "dim", tr("ST_RESTORE" if desk.focused else "ST_FOCUS"))
	action(header, "", "ST_MORE", show_tool_menu, "dim")
	contents = Control.new()
	add_child(contents)
	contents.clip_contents = true
	fill(contents)
	contents.offset_top = top + 1
	if music:
		if size.y > 235 and desk.guide_mode != 2 and (unit < 1.4 or width > 360): music_footer(width)
		build_score()
	else:
		tools = StudioTools.new()
		tools.unit = unit
		tools.app = app
		tools.desk = desk
		contents.add_child(tools)
		fill(tools, 5)
		tools.build(tool)
	resized.connect(fit_panel)

func fit_panel() -> void:
	if absf(size.x - last_width) > 48 or absf(size.y - last_height) > 42:
		desk.saving.start()
		if not desk.saving.timeout.is_connected(desk.request_build): desk.saving.timeout.connect(desk.request_build, CONNECT_ONE_SHOT)

func show_tool_menu() -> void:
	desk.tool_menu(header.get_child(-1), tool)

func music_header(width: float) -> void:
	var main: bool = tool == "score"
	var quick: bool = desk.guide_mode == 2
	var library: bool = main and (quick or desk.profile != "desktop" or desk.edge in ["left", "right"])
	if library:
		var title: String = app.title
		if app.active_library >= 0: title = tr(str(app.BUILT_IN_LIBRARY[app.active_library].title_key) + "_NAME")
		var song: Button = action(header, title if width > 345 else "", "ST_FOLDER", app.toggle_drawer.bind("SONG_MENU"), "strong", app.title)
		if width > 345: trim(song, minf(width * 0.36, 182))
	var paired: bool = "linked" in StudioLayout.tools(desk.view)
	var caption: String = app.part_display_name(app.part if main else desk.second)
	if not paired: caption = tr("ST_BASS" if app.projection.bass else ("ST_PIANO" if app.active_preset in ["piano", "piano_keys"] else "ST_GUITAR"))
	var part: Button = action(header, caption, "PART_AUDIO" if paired else "ST_STRINGS", part_menu, "strong")
	part.name = "Instrument"
	trim(part, minf(145, maxf(56, width * (0.48 if width < 345 else 0.31))))
	part.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if width > (560 if library else 370):
		var key: String = "ST_BOTH" if not main or app.active_preset in ["guitar", "electric_bass", "pick", "finger"] else ("ST_STAFF" if app.active_preset in ["piano", "piano_keys", "bass"] else "ST_CUSTOM")
		action(header, tr(key), "", app.toggle_drawer.bind("SCORE_VIEW") if main else linked_menu, "dim")
	if not quick and width > (736 if library else 522):
		action(header, "", "NUMBER_LESS", zoom.bind(-0.1), "dim", tr("ST_ZOOM"))
		zoom_display = action(header, tr("ST_PERCENT") % roundi(desk.model.current()[zoom_key] * 100), "", zoom.bind(0.0), "", tr("ST_ZOOM"))
		action(header, "", "NUMBER_MORE", zoom.bind(0.1), "dim", tr("ST_ZOOM"))
	spring(header)
	if width > (885 if library else 700) and not quick and main: pages(header)

func part_menu() -> void:
	if tool == "linked":
		linked_menu()
		return
	desk.open_menu(header.get_node("Instrument"))
	for id: String in ["guitar", "electric_bass", "piano"]:
		desk.choice(tr({"guitar": "ST_GUITAR", "electric_bass": "ST_BASS", "piano": "ST_PIANO"}[id]), app.apply_preset.bind(id), "ADD_PIANO_ROW" if id == "piano" else "ST_STRINGS", app.active_preset == id)
	desk.choice(tr("LAYOUTS"), app.toggle_drawer.bind("LAYOUTS"), "LAYOUTS")
	if app.song.parts.size() > 1:
		for i: int in app.song.parts.size():
			if not app.song.parts[i].percussion: desk.choice(app.part_display_name(i), desk.part_changed.bind(i), "PART_AUDIO", i == app.part)

func choose_second() -> void:
	if desk.second >= 0 and desk.second != app.part and desk.second < app.song.parts.size(): return
	desk.second = app.part
	for i: int in app.song.parts.size():
		if i != app.part and not app.song.parts[i].percussion:
			desk.second = i
			break

func linked_menu() -> void:
	desk.open_menu(header)
	for i: int in app.song.parts.size():
		if not app.song.parts[i].percussion: desk.choice(app.part_display_name(i), set_second.bind(i), "PART_AUDIO", i == desk.second)
	for key: String in ["guitar", "bass", "staff", "tab"]:
		desk.choice(tr("ST_" + key.to_upper()), set_linked_view.bind(key), "", desk.linked_view == key)

func set_linked_view(key: String) -> void:
	desk.linked_view = key
	desk.request_build()

func set_second(index: int) -> void:
	desk.second = index
	desk.linked_view = ""
	desk.request_build()

func music_footer(width: float) -> void:
	bottom = 38
	var foot: Panel = backdrop(self, BASE)
	foot.anchor_top = 1
	foot.anchor_bottom = 1
	foot.anchor_right = 1
	foot.offset_top = -bottom
	contents.offset_bottom = -bottom
	var row: BoxContainer = box(foot, false, 4)
	fill(row, 2)
	cue = label(row, "", 14, MINT, true)
	trim(cue, minf(202 * unit, size.x * 0.55))
	if page == null and tool == "score" and width > 315 and app.score.mode == "pages":
		stretch(cue)
		pages(row)
	else:
		seek = slider(row, tr("SEEK"))
		seek.max_value = app.song.end_tick
		seek.value_changed.connect(app.seek_tick)
		seek.drag_started.connect(app.begin_seek_drag)
		seek.drag_ended.connect(app.end_seek_drag)
		if width > 485: clock = label(row, "", 13, FAINT)
	action(row, "", "HELP", app.toggle_drawer.bind("HELP"), "dim", tr("HELP"))

func pages(row: BoxContainer) -> void:
	action(row, "", "PREVIOUS", turn_page.bind(-1), "dim", tr("ST_PREVIOUS"))
	page = label(row, "", 14, FAINT)
	action(row, "", "NEXT", turn_page.bind(1), "dim", tr("ST_NEXT"))

func turn_page(direction: int) -> void:
	if app.score.mode == "scroll": app.seek_measure(clampi(app.score.measure_index + direction + 1, 1, app.song.measures.size()))
	else: app.turn_page(direction)

func build_score() -> void:
	if tool == "score":
		frame = app.score_frame
		frame.reparent(contents, false)
	else:
		frame = ScoreFrame.new()
		contents.add_child(frame)
		frame.score = ScoreView.new()
		frame.add_child(frame.score)
		frame.score.studio = true
		var projection: TabProjection = TabProjection.new()
		var bass: bool = desk.linked_view == "bass" or (desk.linked_view == "" and app.song.staff_pair().size() == 2 and app.song.staff_pair()[1] == desk.second)
		projection.build(app.song, desk.second, TabProjection.BASIC, bass)
		frame.score.set_document(app.song, desk.second, projection)
		if desk.linked_view in ["tab", "staff"]:
			frame.score.set_notation_rows([{"type": desk.linked_view, "height": 176}])
		frame.score.follow_pages = app.score.mode == "pages"
		frame.score.set_view(app.score.mode, "both")
		frame.score.seek_requested.connect(app.seek_tick)
		frame.score.page_turn_requested.connect(turn_linked)
		frame.score.set_shape_cues(app.shape_cues)
		frame.score.reduced_motion = app.reduced_motion
		frame.score.copy_note_styles(app.score)
		frame.score.update_tick(app.source_tick)
	frame.theme = score_theme()
	frame.score.ui_font = font(true)
	frame.custom_minimum_size = Vector2.ZERO
	frame.dense = true
	frame.music_lines = app.music_layout.lines if tool == "score" else 1
	if tool == "score" and app.reading_view == "auto" and frame.music_lines == 1 and not frame.score.manual_pan:
		var overview: bool = desk.guide_mode != 2 and size.y >= 560 and size.x >= 680
		frame.music_lines = 2 if overview else 1
		if overview != (frame.score.mode == "pages"):
			frame.score.follow_pages = overview
			frame.score.set_view("pages" if overview else "scroll", frame.score.notation)
			app.view_picker.select(2 if overview else 0)
	frame.zoom = desk.model.current()[zoom_key]
	frame.staff_height = float(app.music_layout.staff) / 150
	var spacing: float = 0.71 if size.x > 500 else 0.91
	if desk.guide_mode == 2: spacing = maxf(0.85, (size.x - 76) / 672)
	frame.note_spacing = app.music_layout.spacing / 100.0 * spacing
	frame.score.guide = desk.guide_mode == 2
	frame.score.cursor.queue_redraw()
	fill(frame, 6)
	frame.arrange()
	update()

func turn_linked(direction: int) -> void:
	frame.score.turn_page(direction)
	frame.update_overview()

func score_theme() -> Theme:
	var palette: Theme = Theme.new()
	var values: Dictionary = {"paper": PAPER, "ink": INK, "accent": MINT, "line": EDGE, "muted": FAINT, "rest": FAINT, "warning": GOLD, "live": LILAC, "note_move": INK, "note_open": INK, "note_first": INK}
	if app.appearance_mode == "light": values = UIAppearance.LIGHT.duplicate()
	if app.appearance_mode == "midnight": values.paper = Color.BLACK
	for key: String in values: palette.set_color(key, "LibreTabs", Color(values[key]))
	if app.appearance_mode in ["light", "midnight"]:
		get_child(0).add_theme_stylebox_override("panel", flat(app.theme.get_color("paper", "LibreTabs")))
	return palette

func zoom(delta: float) -> void:
	var value: float = clampf(frame.zoom + delta, 0.5, 2.0) if delta != 0 else 1.0
	desk.model.current()[zoom_key] = value
	frame.zoom = value
	zoom_display.text = tr("ST_PERCENT") % roundi(value * 100)
	frame.arrange()
	desk.save()

func update() -> void:
	if tools != null:
		tools.update()
		return
	if frame == null: return
	var score: ScoreView = frame.score
	if tool == "linked" and (score.current_tick != app.source_tick or score.effects_playing != app.score.effects_playing):
		score.effects_playing = app.score.effects_playing
		score.effects_speed = app.playback_speed()
		score.update_tick(app.source_tick)
		frame.update_overview(true)
	if page != null:
		page.text = tr("ST_PAGE") % ([score.page_index + 1, score.pages()] if score.mode == "pages" else [score.measure_index + 1, app.song.measures.size()])
	if app.source_tick == last_tick: return
	last_tick = app.source_tick
	if seek != null: seek.set_value_no_signal(app.source_tick)
	if clock != null: clock.text = tr("ST_TIME") % [time_text(app.source_tick), time_text(app.song.end_tick)]
	if cue != null:
		cue.text = app.cue.text if tool == "score" else ""
		var current: Dictionary = desk.note_at(score.part, app.source_tick)
		if not current.is_empty():
			var pitch: String = score.pitch_name(current.pitch)
			var placement: Dictionary = score.projection.placements.get(current.id, {})
			if not placement.is_empty() and (tool == "linked" or app.cue.text == tr("CUE_NOTE") % [placement.string, placement.fret]):
				cue.text = tr("ST_CUE") % [pitch, placement.string, placement.fret]
			elif cue.text.is_empty(): cue.text = pitch
		cue.tooltip_text = cue.text

func time_text(tick: float) -> String:
	var seconds: int = floori(app.song.seconds_at(tick))
	return "%d:%02d" % [seconds / 60, seconds % 60]
