# SPDX-License-Identifier: Apache-2.0
class_name SongShelf
extends PanelContainer

# A bounded, independently scrolling browser. Song switches update badges in
# place, preserving scroll and focus. The full catalog keeps filters/previews.
var search: LineEdit
var empty: Label
var grid: GridContainer
var scroller: TouchScrollContainer
var songs: Dictionary = {}
var song_rows: Dictionary = {}
var details: Dictionary = {}
var app: Control

func configure(application: Control) -> void:
	app = application
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = VBoxContainer.new()
	add_child(column)
	var actions: HBoxContainer = HBoxContainer.new()
	column.add_child(actions)
	search = SongSearchField.new()
	search.tooltip_text = tr("SONG_CATALOG_SEARCH_PLACEHOLDER")
	search.add_theme_constant_override("minimum_character_width", 1)
	search.custom_minimum_size.y = 48
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(search)
	var unpin: Button = app.button("SONGS_UNPIN", func() -> void: app.set_songs_pinned(false); app.songs_button.grab_focus())
	unpin.text = ""
	unpin.icon = UIIcons.get_icon("CLOSE")
	unpin.custom_minimum_size = Vector2(48, 48)
	actions.add_child(unpin)
	scroller = TouchScrollContainer.new()
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.follow_focus = true
	scroller.input_allowed = func() -> bool: return not app.menu_overlay.visible and (app.picker_overlay == null or not app.picker_overlay.visible) and not app.capture_active
	column.add_child(scroller)
	grid = GridContainer.new()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	scroller.add_child(grid)
	for index: int in range(app.BUILT_IN_LIBRARY.size()):
		var entry: Dictionary = app.BUILT_IN_LIBRARY[index]
		var item: Button = app.button(str(entry.title_key) + "_NAME", func() -> void: app.load_library_item(index))
		item.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item.custom_minimum_size.y = 48
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item.tooltip_text = tr("SONG_TRY_HELP") % tr(str(entry.title_key))
		var row: HBoxContainer = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.set_meta("input_actions", true)
		row.resized.connect(fit_scroller)
		row.add_theme_constant_override("separation", 2)
		grid.add_child(row)
		row.add_child(item)
		var about: Button = app.button("SONG_ABOUT", func() -> void: app.show_song_details(index))
		about.text = ""
		about.icon = UIIcons.get_icon("ABOUT")
		about.custom_minimum_size = Vector2(48, 48)
		about.tooltip_text = tr("SONG_DETAILS_HELP") % tr(str(entry.title_key))
		about.set_meta("hover_caption", about.tooltip_text)
		row.add_child(about)
		details[index] = about
		song_rows[index] = row
		songs[index] = item
	search.text_changed.connect(func(_text: String) -> void: filter_songs())
	search.text_submitted.connect(func(_text: String) -> void:
		for index: int in songs:
			if songs[index].visible:
				app.load_library_item(index)
				break)
	empty = app.label("SONG_CATALOG_EMPTY", 16)
	column.add_child(empty)
	resized.connect(arrange)
	filter_songs()

func arrange() -> void:
	if app == null: return
	var factor: float = app.theme.default_font_size / 20.0
	grid.columns = maxi(1, floori(minf(size.x, app.size.x - 32) / (320 * factor)))
	# A wrapped name needs height that a short screen owes to the music.
	var wrap: bool = app.size.y >= 600
	for item: Button in songs.values():
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
		item.clip_text = not wrap
		item.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if wrap else TextServer.OVERRUN_TRIM_ELLIPSIS
	fit_scroller()
	search.add_theme_color_override("font_placeholder_color", UIAppearance.color("muted", app.dark_mode, app.appearance_mode == "midnight"))
	add_theme_stylebox_override("panel", UIAppearance.panel_style(app.dark_mode, 4, app.appearance_mode == "midnight"))

# Short screens keep one row. Taller ones keep two at ordinary text sizes.
# Neither cuts the current song's row.
func fit_scroller() -> void:
	if app == null: return
	var tall: bool = app.size.y >= 600
	var height: float = 104 if tall else 52
	var shown: Array = song_rows.values().filter(func(row: Control) -> bool: return row.visible)
	if tall and shown.size() > grid.columns:
		var pair: float = shown[0].size.y + shown[grid.columns].size.y + grid.get_theme_constant("v_separation")
		if pair <= 120: height = maxf(height, pair)
	var current: Control = song_rows.get(app.active_library)
	if current != null and current.visible: height = maxf(height, current.size.y)
	scroller.custom_minimum_size.y = height

func filter_songs() -> void:
	var query: String = search.text.strip_edges().to_lower()
	for index: int in songs:
		var entry: Dictionary = app.BUILT_IN_LIBRARY[index]
		songs[index].visible = query.is_empty() or app.library_search_text(entry).contains(query)
		song_rows[index].visible = songs[index].visible
	empty.visible = not songs.values().any(func(item: Button) -> bool: return item.visible)
	update_current()

func update_current() -> void:
	for index: int in songs:
		var item: Button = songs[index]
		var name_text: String = tr(str(app.BUILT_IN_LIBRARY[index].title_key) + "_NAME")
		item.text = tr("SONG_PINNED_CURRENT") % name_text if index == app.active_library else name_text
		item.disabled = app.importer != null
		details[index].disabled = app.importer != null
		item.set_meta("hover_caption", tr("SONG_TRY_HELP") % name_text)
	fit_scroller()
