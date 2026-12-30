# SPDX-License-Identifier: Apache-2.0
class_name StudioChrome
extends StudioUI

var desk: Control
var play: Button
var workspace: Button
var edge_button: Button
var repeat: Button
var repeat_range: Button
var mute: Button
var beat: Label
var tempo: Label
var bpm: Label
var click: Button
var seek: HSlider
var wide_play: bool
var gesture: bool = false
var last_edge: String = ""

func build(height: float, dock: Rect2, vertical: bool) -> void:
	var header: Panel = backdrop(self, BAR)
	fit(header, Rect2(0, 0, size.x, height))
	var row: BoxContainer = box(header, false, 3)
	fill(row, 4)
	var width: float = desk.size.x / unit
	var wide: bool = width >= 880
	var all_tabs: bool = width >= 710 + 105 * (desk.model.data.spaces.size() - 3)
	var brand: Button = action(row, tr("BRAND") if wide else "", "ST_BRAND", workspace_menu, "brand", tr("ST_WORKSPACES"))
	workspace = brand
	if all_tabs:
		for index: int in desk.model.data.spaces.size():
			var tab: Button = action(row, desk.space_title(index), "", desk.switch_space.bind(index), "tab" if desk.model.data.current == index else "dim")
			if index >= 3:
				trim(tab, 92)
			tab.size_flags_vertical = SIZE_EXPAND_FILL
		if desk.model.data.spaces.size() < 5: action(row, "", "NUMBER_MORE", name_space.bind(false), "dim", tr("ST_COPY"))
	else:
		workspace = action(row, desk.space_title(desk.model.data.current), "", workspace_menu, "tab", tr("ST_WORKSPACES"))
		trim(workspace, 45)
		stretch(workspace)
		if width < 450: brand.hide()
	if all_tabs: spring(row)
	var hand: String = tr("ST_HAND_LEFT" if desk.mirrored else "ST_HAND_RIGHT")
	action(row, hand if width > 970 else "", "ST_HAND", desk.choose_hand, "strong", hand)
	edge_button = action(row, tr("ST_" + desk.edge.to_upper()) if width > 920 else "", "ST_" + desk.edge.to_upper(), dock_menu, "", tr("ST_DOCK"))
	edge_button.gui_input.connect(edge_input)
	action(row, tr("ST_ARRANGE") if width > 455 else "", "INTERFACE_STUDIO", desk.arrange, "on", tr("ST_ARRANGE"))
	action(row, "", "HELP", toggle_help, "strong", tr("WELCOME"))
	action(row, "", "MENU", app.toggle_drawer.bind("MENU"))
	if desk.mirrored: reverse(row)
	var strip: Panel = backdrop(self, DOCK)
	fit(strip, dock)
	var controls: BoxContainer = box(strip, vertical, 4 if width >= 420 else 1)
	fill(controls, 5)
	var length: float = (dock.size.y if vertical else dock.size.x) / unit
	if length > 690 or (vertical and length > 475):
		var library: Button = action(controls, "", "ST_FOLDER", app.toggle_drawer.bind("SONG_MENU"), "strong", tr("SONG_MENU"))
		if not vertical:
			var title: String = app.title
			var credit: String = ""
			if app.active_library >= 0:
				var key: String = app.BUILT_IN_LIBRARY[app.active_library].title_key
				title = tr(key + "_NAME")
				credit = tr(key + "_CREDIT")
			library.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			library.custom_minimum_size.x = minf(215, length * 0.21)
			library.tooltip_text = app.title
			var titles: BoxContainer = lines(library, 32)
			trim(label(titles, title, 17, INK, true))
			if not credit.is_empty(): trim(label(titles, credit, 13, FAINT))
	if length > 610 and not vertical:
		var position_box: BoxContainer = box(controls, true, -2)
		position_box.size_flags_horizontal = SIZE_FILL
		beat = label(position_box, "", 18, INK, true)
		beat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label(position_box, tr("ST_POSITION"), 12, FAINT)
		seek = slider(controls, tr("SEEK"))
		seek.value_changed.connect(app.seek_tick)
		seek.drag_started.connect(app.begin_seek_drag)
		seek.drag_ended.connect(app.end_seek_drag)
	else: spring(controls)
	if length > 760 or (vertical and length > 570):
		action(controls, "", "INPUT_TUNER_START", app.toggle_drawer.bind("INPUTS"), "dim", tr("INPUTS"))
		action(controls, "", "TUNER", app.toggle_drawer.bind("TUNER"), "dim")
	if length > 490 or (vertical and length > 335):
		mute = action(controls, "", "SOUND", app.toggle_part_audio, "", tr("PART_AUDIO"))
	if length >= 235:
		click = action(controls, "", "CLICK_ON", func() -> void: app.set_metronome(not app.metro_check.button_pressed))
	repeat = action(controls, "", "LOOP_TOOL", toggle_loop)
	if (not vertical and length > 339) or (vertical and length > 510):
		repeat_range = action(controls, tr("LOOP_TOOL"), "", app.toggle_drawer.bind("LOOP_TOOL"), "button")
		trim(repeat_range, 0 if vertical else (90 if length >= 530 else 67))
		if vertical: repeat_range.add_theme_font_size_override("font_size", 13)
	var speed: Button = action(controls, "", "", app.toggle_drawer.bind("TEMPO"), "", tr("TEMPO"))
	var speed_width: float = 0 if vertical else maxf(74 * unit, 92 if length >= 500 else 68)
	speed.custom_minimum_size = Vector2(speed_width, 43)
	if length < 350 or vertical: speed.custom_minimum_size.y = 38
	var speed_box: BoxContainer = lines(speed)
	tempo = label(speed_box, "", 19, INK, true)
	tempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tempo.add_theme_font_size_override("font_size", (15 if dock.size.x <= 65 else 17) if vertical else roundi(18 * unit))
	bpm = label(speed_box, "", 12, FAINT)
	bpm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if length > 270: action(controls, "", "SONG_TRY", app.restart_song, "", tr("RESTART"))
	bpm.visible = not (length < 335 and unit > 1.0)
	if vertical: bpm.add_theme_font_size_override("font_size", 11)
	wide_play = length > 420 and not vertical
	play = action(controls, tr("PLAY") if wide_play else "", "PLAY", app.activate_play_control, "play", tr("PLAY"))
	play.custom_minimum_size = Vector2(110 if wide_play else 46, 44)
	if desk.mirrored and not vertical: reverse(controls)
	update()

func lines(button: Button, left: int = 0) -> BoxContainer:
	var result: BoxContainer = box(button, true, -3)
	result.mouse_filter = MOUSE_FILTER_IGNORE
	fill(result)
	result.offset_left = left
	return result

func reverse(row: BoxContainer) -> void:
	for child: Control in row.get_children(): row.move_child(child, 0)

func toggle_loop() -> void:
	if repeat_range == null and not app.loop_check.button_pressed: app.toggle_drawer("LOOP_TOOL")
	else: app.loop_check.button_pressed = not app.loop_check.button_pressed

func toggle_help() -> void:
	desk.show_guide(0 if desk.guide_mode == 2 else 2)

func dock_menu() -> void:
	if gesture:
		gesture = false
		return
	desk.open_menu(edge_button)
	for key: String in StudioLayout.EDGES:
		if desk.profile == "portrait" and key in ["left", "right"]: continue
		desk.choice(tr("ST_" + key.to_upper()), desk.dock_at.bind(key), "ST_" + key.to_upper(), desk.edge == key)

func edge_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			gesture = false
			desk.edge_origin = get_global_mouse_position()
		elif gesture: desk.dock_at(last_edge)
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var point: Vector2 = get_global_mouse_position()
		if point.distance_to(desk.edge_origin) < 12: return
		gesture = true
		var distances: Array = [size.y - point.y, point.y]
		if desk.profile != "portrait": distances.append_array([point.x, size.x - point.x])
		last_edge = StudioLayout.EDGES[distances.find(distances.min())]
		edge_button.icon = UIIcons.get_icon("ST_" + last_edge.to_upper())
		queue_redraw()

func _draw() -> void:
	if not gesture: return
	var slot: Rect2 = Rect2(0, 0, size.x, 8)
	if last_edge in ["right", "left"]: slot.size = Vector2(8, size.y)
	if last_edge == "bottom": slot.position.y = size.y - 8
	if last_edge == "right": slot.position.x = size.x - 8
	draw_rect(slot, MINT)

func workspace_menu() -> void:
	desk.open_menu(workspace)
	for index: int in desk.model.data.spaces.size():
		desk.choice(desk.space_title(index), desk.switch_space.bind(index), "INTERFACE_STUDIO", index == desk.model.data.current)
	if desk.model.data.spaces.size() < 5: desk.choice(tr("ST_COPY"), name_space.bind(false), "NUMBER_MORE")
	if desk.model.data.current >= 3:
		desk.choice(tr("ST_RENAME"), name_space.bind(true))
		desk.choice(tr("ST_DELETE"), delete_copy, "ST_REMOVE")
	desk.choice(tr("INTERFACE"), app.toggle_drawer.bind("INTERFACE"), "INTERFACE")

func delete_copy() -> void:
	var previous: int = desk.model.current().base
	desk.model.data.spaces.remove_at(desk.model.data.current)
	desk.switch_space(previous)

func name_space(renaming: bool) -> void:
	desk.open_menu(workspace)
	var field: LineEdit = LineEdit.new()
	field.placeholder_text = tr("ST_SPACE_NAME")
	field.accessibility_name = field.placeholder_text
	field.max_length = 24
	field.custom_minimum_size.y = 44
	if renaming: field.text = desk.model.current().name
	desk.choices.add_child(field)
	var submit: Callable = func() -> void:
		var title: String = field.text.strip_edges()
		if title.is_empty(): return
		if renaming: desk.model.current().name = title
		else: desk.model.copy_space(title)
		desk.close_popup()
		desk.changed()
	action(desk.choices, tr("ST_DONE"), "INTERFACE_SELECTED", submit, "play")
	field.text_submitted.connect(func(_text: String) -> void: submit.call())

func update() -> void:
	var playing: bool = app.audio.playing_practice
	var key: String = "PAUSE" if playing else "PLAY"
	if app.score.manual_pan: key = "RECENTER"
	play.icon = UIIcons.get_icon(key)
	play.tooltip_text = app.play_button.tooltip_text
	play.accessibility_name = tr(key)
	play.text = tr(key) if wide_play and not app.score.manual_pan else ""
	play.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if play.text.is_empty() else HORIZONTAL_ALIGNMENT_LEFT
	tempo.text = RelativeSpeedSlider.speed_caption(app.speed * 100)
	bpm.text = tr("ST_BPM") % roundi(app.reference_bpm() * app.speed)
	if beat != null:
		var index: int = app.song.measure_at(app.source_tick)
		var measure: Dictionary = app.song.measures[index]
		var beat_ticks: float = app.song.division * (1.5 if measure.numerator == 6 and measure.denominator == 8 else 4.0 / measure.denominator)
		var count: int = 1 + floori((app.source_tick - measure.start) / beat_ticks)
		beat.text = tr("ST_POSITION_VALUE") % [index + 1, mini(count, int(measure.numerator))]
		seek.max_value = app.song.end_tick
		seek.set_value_no_signal(app.source_tick)
	if click != null:
		click.tooltip_text = app.metro_button.tooltip_text
		click.icon = UIIcons.get_icon("CLICK_ON" if app.metro_check.button_pressed else "CLICK_OFF")
		paint(click, "strong" if app.metro_check.button_pressed else "dim")
	if mute != null:
		mute.icon = UIIcons.get_icon("ST_MUTED" if app.part in app.muted else "SOUND")
		mute.tooltip_text = app.mute_check.text
	var active: bool = app.loop_check.button_pressed
	repeat.icon = UIIcons.get_icon("LOOP_ACTIVE" if active else "LOOP_TOOL")
	repeat.tooltip_text = app.loop_button.tooltip_text
	paint(repeat, "on" if active else "button")
	if repeat_range != null:
		repeat_range.text = tr("ST_RANGE") % [app.loop_from.value, app.loop_to.value] if active else tr("LOOP_TOOL")
		paint(repeat_range, "on" if active else "button")
