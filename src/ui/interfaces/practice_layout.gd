# SPDX-License-Identifier: Apache-2.0
class_name PracticeLayout
extends RefCounted

# Common geometry and accessibility rules shared by the interface providers.

static func fit(app: Control) -> void:
	if app.tv_controls_tween != null: app.tv_controls_tween.kill()
	app.header_margin.queue_redraw()
	app.compact = app.size.y < 780 or (app.theme.default_font_size >= 30 and app.size.y < 1000)
	var short_screen: bool = app.size.x > app.size.y and app.size.y < 500 and app.size.x >= 480
	app.landscape = short_screen
	app.fit_position_label()
	var effective_position: String = app.presentation.edge
	app.effective_control_position = effective_position
	var side_dock: bool = effective_position in ["left", "right"]
	app.controls_on_side = side_dock
	app.set_theater_context_layout(app.tv_active and not side_dock and app.size.x >= 1200 and app.theme.default_font_size < 30)
	arrange_surface(app)
	app.tight_controls = not side_dock and app.size.y < (500 if app.size.x < 480 else 440)
	app.root_box.vertical = not side_dock
	app.header.vertical = side_dock or app.presentation.stacked_toolbar
	app.header_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if side_dock else ScrollContainer.SCROLL_MODE_DISABLED
	app.header_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL if side_dock else Control.SIZE_FILL
	if not side_dock: app.header_scroll.scroll_vertical = 0
	app.apply_control_layout(effective_position)
	app.header_margin.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if side_dock or (app.tv_active and app.handedness == "left") else (Control.SIZE_SHRINK_END if app.tv_active else Control.SIZE_FILL)
	app.header_actions.custom_minimum_size.x = 0
	for side: String in ["left", "right", "top", "bottom"]:
		app.header_margin.add_theme_constant_override("margin_" + side, (4 if side in ["left", "right"] else (8 if side == "top" else 0)) if side_dock else ((16 if app.tv_active else maxi(16, int((app.size.x - 1280) / 2))) if side in ["left", "right"] else (4 if app.tight_controls else 8)))
	# Keep direct speed adjustment at every scale. Reduce auxiliary actions
	# before taking space away from the score.
	if app.menu_tween != null: app.menu_tween.kill()
	app.drawer.modulate.a = 1
	var expanded_controls: bool = app.theme.default_font_size < 30
	var phone_header: bool = not side_dock and not app.tv_active and app.size.x < 600
	var header_icons: bool = app.presentation.inline_transport or side_dock or app.size.x < 1100 or not expanded_controls
	for item: Button in [app.songs_button, app.import_button, app.tv_button, app.fullscreen_button, app.menu_button]:
		var key: String = "SONG_MENU" if item == app.songs_button else ("IMPORT_MIDI" if item == app.import_button else ("TV_VIEW" if item == app.tv_button else (("EXIT_FULLSCREEN" if app.host.is_fullscreen() else "FULLSCREEN") if item == app.fullscreen_button else "MENU")))
		item.text = "" if header_icons else app.tr(key)
		item.set_meta("hover_caption", app.tr(key))
		item.icon = UIIcons.get_icon(key) if header_icons or app.size.x >= 760 else null
		item.custom_minimum_size.x = 56 if header_icons else 0
	app.songs_button.show()
	app.import_button.visible = not side_dock and not app.tv_active
	# The same actions remain in Menu; retain Songs and Menu on short phones.
	app.tv_button.visible = not side_dock or app.size.y >= 440
	app.fullscreen_button.visible = not side_dock or app.size.y >= 440
	var short_console: bool = app.presentation.console and app.size.y < 700
	app.reading_help_button.visible = phone_header and not app.presentation.stacked_toolbar and not short_console
	if phone_header:
		app.tv_button.hide()
		app.fullscreen_button.hide()
		for action: Button in [app.songs_button, app.reading_help_button]:
			var caption: String = app.tr("SONG_MENU" if action == app.songs_button else "HELP")
			var show_caption: bool = expanded_controls and app.size.x >= 360
			action.text = caption if show_caption else ""
			action.icon = null if show_caption else UIIcons.get_icon("SONG_MENU" if action == app.songs_button else "HELP")
	if not side_dock and app.size.x >= 600 and expanded_controls:
		app.tv_button.text = app.tr("TV_VIEW")
	if not app.tv_active and not side_dock and not expanded_controls and (app.size.x < 760 or app.size.y < 620):
		for item: Button in [app.import_button, app.tv_button, app.fullscreen_button]: item.hide()
	app.theater_toggle.text = app.tr("TV_EXIT" if app.tv_active else "TV_ENTER")
	app.tv_button.set_pressed_no_signal(app.tv_active)
	app.tv_button.tooltip_text = app.tr("THEATER_EXIT_TIP" if app.tv_active else "THEATER_ENTER_TIP")
	app.header_actions.alignment = FlowContainer.ALIGNMENT_CENTER if side_dock or app.size.x < 760 else (FlowContainer.ALIGNMENT_BEGIN if app.handedness == "left" else FlowContainer.ALIGNMENT_END)
	app.tempo_button.icon = UIIcons.get_icon("TEMPO")
	if app.tight_controls: app.tempo_button.icon = null
	app.quick_row.visible = true
	app.tempo_button.visible = true
	app.metro_button.visible = expanded_controls and not app.tight_controls and (not side_dock or app.size.y >= 440)
	app.loop_button.visible = not app.tv_active and (not app.tight_controls or phone_header)
	app.stop_button.visible = not app.tight_controls and not app.landscape and (not app.tv_active or app.size.x >= 760)
	if phone_header or (not side_dock and not expanded_controls and app.size.y < 620):
		app.stop_button.hide()
	if phone_header and not app.presentation.console:
		app.metro_button.hide()
	app.stop_button.text = "" if side_dock or app.size.x < 760 or app.tv_active else app.tr("RESTART")
	app.stop_button.tooltip_text = app.tr("TIP_RESTART")
	app.update_play_control()
	app.metro_button.text = app.tr("CLICK_ON" if app.metro_check.button_pressed else "CLICK_OFF") if not side_dock and app.size.x >= 760 else ""
	app.metro_button.custom_minimum_size.x = 56
	app.update_loop_controls()
	app.dock_panel.add_theme_stylebox_override("panel", UIAppearance.panel_style(app.dark_mode, 4 if side_dock or app.tight_controls or (not expanded_controls and app.size.y < 620) else (18 if app.presentation.console else 10), app.appearance_mode == "midnight", "surface"))
	app.speed_control.add_theme_stylebox_override("panel", UIAppearance.tempo_unit_style(app.dark_mode, 2 if side_dock or app.tight_controls else 7, app.appearance_mode == "midnight"))
	# Keep score drawing (including the opaque clef gutter) inside the rounded border.
	app.paper.add_theme_stylebox_override("panel", UIAppearance.panel_style(app.dark_mode, 6 if app.tight_controls else 10, app.appearance_mode == "midnight"))
	if app.presentation.plain_score:
		var sheet: StyleBoxFlat = UIAppearance.box(UIAppearance.color("paper", app.dark_mode, app.appearance_mode == "midnight"), 4)
		sheet.set_corner_radius_all(0)
		app.paper.add_theme_stylebox_override("panel", sheet)
	app.workspace_inspector.add_theme_stylebox_override("panel", UIAppearance.panel_style(app.dark_mode, 12, app.appearance_mode == "midnight"))
	for side: String in ["left", "right", "top", "bottom"]:
		var inset: int = 8 if side_dock else (12 if side in ["left", "right", "bottom"] else 4)
		if not side_dock and side in ["left", "right"]: inset = (inset if app.tv_active else maxi(inset, int((app.size.x - 1320) / 2)))
		if app.presentation.inline_transport: inset = 4
		if app.tight_controls and side in ["top", "bottom"]: inset = 2
		app.dock_margin.add_theme_constant_override("margin_" + side, inset)
	app.dock.custom_minimum_size.x = 0
	app.dock.add_theme_constant_override("separation", 4 if side_dock else 8)
	if side_dock: app.dock.custom_minimum_size.x = 144 if expanded_controls else 152
	app.speed_unit_layout.vertical = side_dock
	app.speed_unit_layout.add_theme_constant_override("separation", 0 if side_dock else 6)
	app.speed_control.custom_minimum_size.x = (144 if expanded_controls else 152) if side_dock else (320 if app.size.x >= 760 else minf(240, app.size.x - 80))
	app.speed_control.custom_minimum_size.y = 72 if side_dock else 56
	app.main_speed.custom_minimum_size = Vector2(112 if side_dock else (200 if app.size.x >= 760 else minf(112, maxf(64, app.size.x - 220))), 24 if side_dock else 48)
	if app.tight_controls:
		app.speed_control.custom_minimum_size.x = 0
		app.main_speed.custom_minimum_size.x = 64
	app.tempo_button.custom_minimum_size.x = 0 if side_dock else 104
	app.tempo_button.custom_minimum_size.y = 44 if side_dock else 48
	if side_dock and (app.size.y < 360 or not expanded_controls):
		app.dock.custom_minimum_size.x = 144 if expanded_controls else 164
		app.speed_unit_layout.vertical = false
		app.tempo_button.icon = null
		app.tempo_button.custom_minimum_size.y = 40
		app.main_speed.custom_minimum_size = Vector2(48 if expanded_controls else 32, 40)
		app.speed_control.custom_minimum_size = Vector2(app.dock.custom_minimum_size.x, 44)
		# Long fractional percentages need their own row at enlarged text sizes.
		# Preserve the exact caption and font size rather than widening the shell.
		var speed_padding: float = app.speed_control.get_theme_stylebox("panel").get_minimum_size().x
		if app.tempo_button.get_combined_minimum_size().x + app.main_speed.custom_minimum_size.x > app.dock.custom_minimum_size.x - speed_padding:
			app.speed_unit_layout.vertical = true
			for edge: String in ["left", "right"]: app.dock_margin.add_theme_constant_override("margin_" + edge, 4)
		for edge: String in ["top", "bottom"]: app.dock_margin.add_theme_constant_override("margin_" + edge, 0)

	if not side_dock and not expanded_controls and app.size.x < 760: app.main_speed.custom_minimum_size.x = 64
	app.brand_label.visible = not app.tv_active and not side_dock and app.size.x >= (760 if expanded_controls else 1100)
	app.menu_button.size_flags_horizontal = Control.SIZE_FILL if side_dock else Control.SIZE_SHRINK_END
	app.header.alignment = BoxContainer.ALIGNMENT_BEGIN if side_dock else BoxContainer.ALIGNMENT_END
	fit_title(app)
	app.tv_inline_zoom.vertical = app.size.x < 600 and app.theme.default_font_size >= 30
	for caption: Label in app.tv_zoom_captions:
		if caption.get_parent() == app.tv_inline_zoom: caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if app.tv_inline_zoom.vertical else TextServer.AUTOWRAP_OFF
	app.tv_inline_zoom.visible = app.tv_active
	app.reading_tools.visible = app.presentation.inspector or ((not app.presentation.mobile_rail and app.presentation.context_tools or app.tv_active) and not app.landscape and (app.tv_active or not app.compact))
	for picker: OptionButton in app.quick_music_layout: picker.visible = app.presentation.inspector or (app.size.x >= (600 if picker == app.quick_music_layout[0] else (1700 if app.theater_context.visible else 1200)) and app.theme.default_font_size < 30)
	app.place_status()
	app.song_shelf.arrange()
	for side: String in ["left", "right", "top", "bottom"]:
		app.content_margin.add_theme_constant_override("margin_" + side, 8 if side_dock else ((16 if app.tv_active else maxi(16, int((app.size.x - 1280) / 2))) if side in ["left", "right"] else (4 if app.compact else 10)))
	if app.tv_active:
		for edge: String in ["top", "bottom"]: app.content_margin.add_theme_constant_override("margin_" + edge, 0)
	app.panel.add_theme_constant_override("separation", 4 if app.landscape or app.compact else 10)
	app.cue.custom_minimum_size.x = minf(app.size.x - 64, 200 * app.theme.default_font_size / 20.0)
	app.status.custom_minimum_size.y = 0
	app.dock.vertical = side_dock or (app.size.x < 900 and not app.tight_controls)
	var menu_width: float = 800 if app.opened_drawer in ["MENU", "SETTINGS"] and app.size.x >= 1000 else 560
	var menu_height: float = app.size.y
	if app.opened_drawer == "LOOP_TOOL" and expanded_controls:
		menu_width = 416
		menu_height = minf(app.size.y, 400)
	app.drawer.position = Vector2(0 if app.handedness == "left" else maxf(0, app.size.x - menu_width), app.size.y - menu_height if effective_position == "bottom" else 0)
	app.drawer.size = Vector2(minf(app.size.x, menu_width), menu_height)
	var song_columns: int = 2 if app.size.x >= 600 and app.theme.default_font_size < 30 else 1
	if app.catalog_filter_grid != null: app.catalog_filter_grid.columns = song_columns
	app.more_song_grid.columns = song_columns
	if app.layout_button != null: app.layout_button.visible = not app.tv_active and app.size.x >= 900
	if app.tuner_button != null: app.tuner_button.visible = not app.tv_active and app.size.x >= 900 and app.size.y >= 600
	app.interface_button.visible = not app.tv_active and not side_dock and app.size.x >= 1440 and expanded_controls
	app.interface_navigation.visible = app.presentation.rail
	var automatic_edge: bool = app.presentation.minimal or app.presentation.touch or app.presentation.rail
	OptionMenuFit.set_disabled(app.control_position_picker, automatic_edge)
	app.control_layout_note.visible = automatic_edge
	if app.presentation.minimal or app.presentation.touch or app.presentation.rail:
		app.import_button.hide()
		app.tv_button.hide()
		app.fullscreen_button.hide()
		app.tuner_button.visible = not app.tv_active and (not app.landscape or app.size.y >= 360)
		app.tuner_button.text = "" if header_icons else app.tr("TUNER")
		app.tuner_button.icon = UIIcons.get_icon("TUNER")
		app.brand_label.visible = app.presentation.rail
	if app.presentation.minimal:
		app.stop_button.hide()
		app.metro_button.visible = not side_dock and app.size.x >= 760 and expanded_controls
		app.reading_tools.hide()
		var quiet_dock: StyleBoxFlat = UIAppearance.panel_style(app.dark_mode, 6, app.appearance_mode == "midnight", "surface")
		quiet_dock.shadow_size = 0
		quiet_dock.set_corner_radius_all(6)
		app.dock_panel.add_theme_stylebox_override("panel", quiet_dock)
	if app.presentation.touch and not side_dock:
		app.dock.vertical = not app.tight_controls
		for item: Button in [app.songs_button, app.tuner_button, app.menu_button]:
			var key: String = "SONG_MENU" if item == app.songs_button else ("TUNER_SHORT" if item == app.tuner_button else "MENU")
			var show_caption: bool = expanded_controls and not app.tight_controls and app.size.x >= 360
			item.text = app.tr(key) if show_caption else ""
			item.icon = null if app.size.x < 600 and show_caption else UIIcons.get_icon("TUNER" if item == app.tuner_button else key)
			item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if app.presentation.single_row and not side_dock:
		app.dock.vertical = false
	if app.presentation.rail:
		app.dock.custom_minimum_size.x = app.presentation.rail_width
		app.speed_control.custom_minimum_size.x = app.presentation.rail_width
		app.main_speed.custom_minimum_size.x = app.presentation.rail_width - 32
		app.brand_label.text = app.tr("BRAND")
		app.interface_navigation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for item: Button in [app.songs_button, app.tuner_button, app.menu_button]:
			item.text = app.tr("SONG_MENU" if item == app.songs_button else ("TUNER_SHORT" if item == app.tuner_button else "SETTINGS"))
			item.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if app.presentation.mobile_rail: app.reading_tools.hide()
	if not app.presentation.context_tools and not app.tv_active:
		app.reading_tools.hide()
	if app.presentation.inline_transport:
		app.dock_margin.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		app.dock.vertical = false
		app.speed_control.custom_minimum_size.x = 240
		app.main_speed.custom_minimum_size.x = 88 if app.presentation.stacked_toolbar else 112
		app.play_button.text = ""
		app.metro_button.text = ""
	if app.presentation.mobile_rail:
		for edge: String in ["left", "right"]:
			app.dock_margin.add_theme_constant_override("margin_" + edge, 0)
			app.header_margin.add_theme_constant_override("margin_" + edge, 2)
		app.speed_control.add_theme_stylebox_override("panel", UIAppearance.tempo_unit_style(app.dark_mode, 0, app.appearance_mode == "midnight"))
		app.brand_label.hide()
		app.speed_control.custom_minimum_size = Vector2(64, 88)
		app.speed_unit_layout.vertical = true
		app.tempo_button.icon = null
		app.tempo_button.custom_minimum_size = Vector2(64, 40)
		app.main_speed.custom_minimum_size = Vector2(48, 44)
		app.stop_button.hide()
		app.metro_button.hide()
		for item: Button in [app.songs_button, app.tuner_button, app.menu_button] + app.interface_navigation.get_children():
			item.text = ""
			item.custom_minimum_size.x = 64
			item.set_meta("mobile_rail", true)
	# Keep a finger-sized track even in the side dock. Percentage and track
	# occupy separate rows so changing the caption cannot squeeze the slider.
	if side_dock and not app.presentation.mobile_rail:
		app.speed_unit_layout.vertical = true
		app.tempo_button.icon = null
		app.tempo_button.custom_minimum_size.y = 44
		app.main_speed.custom_minimum_size = Vector2(112, 44)
		app.speed_control.custom_minimum_size.y = 88
	app.main_speed.configure_range.call_deferred()
	app.panel_speed.configure_range.call_deferred()
	app.update_speed_range_caption.call_deferred()
	if app.opened_drawer == "WELCOME":
		app.drawer.size = welcome_bounds(app.size)
		app.drawer.position = (app.size - app.drawer.size) / 2
	for control: Control in [app.header_margin, app.dock_margin]:
		control.show()
		control.modulate.a = 0.0 if app.tv_tucked else 1.0
		control.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED if app.tv_tucked else Control.MOUSE_BEHAVIOR_INHERITED
		control.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED if app.tv_tucked else Control.FOCUS_BEHAVIOR_INHERITED
	if app.tv_edge != null:
		app.tv_edge.visible = app.tv_tucked and not app.menu_overlay.visible
		app.tv_edge_row.vertical = side_dock
		app.place_tv_edge.call_deferred()
	app.dock_margin.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if app.tv_active and not side_dock else Control.SIZE_FILL
	if app.tv_active and not side_dock:
		app.dock.vertical = false
		app.tempo_button.icon = null
		app.tempo_button.custom_minimum_size.x = 0
		app.speed_control.custom_minimum_size.x = 0
		app.main_speed.custom_minimum_size.x = 48 if app.size.x < 600 else 64
		app.speed_unit_layout.add_theme_constant_override("separation", 0)
		for edge: String in ["left", "right"]: app.dock_margin.add_theme_constant_override("margin_" + edge, 8)
		app.metro_button.visible = expanded_controls
		app.metro_button.text = ""
	app.style_quick_listening()
	place_quick_listening(app)
	if repeat_in_header(app):
		app.import_button.hide()
		app.reading_help_button.hide()
		app.header_actions.add_theme_constant_override("h_separation", 2)
	else:
		app.header_actions.remove_theme_constant_override("h_separation")
	fit_part_audio_shortcut(app)
	app.adapt_flow(app.menu_overlay)
	app.adapt_flow(app.root_box)
	# Listening adds two actions. At wide sizes their text can still exceed one
	# horizontal dock; wrap the groups before propagating that minimum to the root.
	if not side_dock and not app.tv_active and not app.dock.vertical and app.dock_margin.get_combined_minimum_size().x > app.size.x:
		app.dock.vertical = true
		app.adapt_flow(app.dock)
	if not app.fit_theater_context_controls():
		app.set_theater_context_layout(false)
		for picker: OptionButton in app.quick_music_layout: picker.visible = app.size.x >= (600 if picker == app.quick_music_layout[0] else 1200) and app.theme.default_font_size < 30
		app.adapt_flow(app.root_box)
	if app.tv_active:
		app.adapt_flow(app.header_margin)
		if app.dock_margin.get_parent() != app.header: app.adapt_flow(app.dock_margin)
		if not side_dock:
			var action_width: float = 0
			for action: Button in [app.songs_button, app.tv_button, app.fullscreen_button, app.menu_button]:
				action_width += action.get_combined_minimum_size().x
			app.header_actions.custom_minimum_size.x = action_width + 3 * app.header_actions.get_theme_constant("h_separation")
	fit_drawer_header(app)
	if app.score != null: app.update_page_controls()
	if app.fitting_layout: app.fit_pending = true
	else: app.update_main_scroll.call_deferred()

static func welcome_bounds(viewport_size: Vector2) -> Vector2:
	var inset: float = 4 if viewport_size.x < 600 else 24
	return (viewport_size - Vector2.ONE * inset * 2).min(Vector2(640, 760))

static func fit_drawer_header(app: Control) -> void:
	var widths: Array[float] = []
	var actions: Array[Button] = [app.menu_back, app.menu_close]
	var keys: Array[String] = ["MENU_BACK", "CLOSE"]
	var occupied: float = 0
	for index: int in range(actions.size()):
		var action: Button = actions[index]
		var font: Font = action.get_theme_font("font")
		var caption_width: float = font.get_string_size(app.tr(keys[index]), HORIZONTAL_ALIGNMENT_LEFT, -1, action.get_theme_font_size("font_size")).x
		var width: float = ceilf(caption_width + action.get_theme_stylebox("normal").get_minimum_size().x + action.icon.get_width() + action.get_theme_constant("h_separation"))
		widths.append(width)
		if action.visible: occupied += width
	var width: float = minf(app.drawer.size.x, app.size.x)
	var keep_captions: bool = width >= 480 and app.theme.default_font_size < 30 and occupied + 180 <= width
	for index: int in range(actions.size()):
		actions[index].text = app.tr(keys[index]) if keep_captions else ""
		actions[index].custom_minimum_size.x = maxf(48, widths[index]) if keep_captions else 48
	var short_drawer: bool = app.drawer.size.y < 440 and app.opened_drawer != "WELCOME"
	app.drawer_title.autowrap_mode = TextServer.AUTOWRAP_OFF if short_drawer else TextServer.AUTOWRAP_WORD_SMART
	app.drawer_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if short_drawer else TextServer.OVERRUN_NO_TRIMMING
	place_drawer_title(app, width, short_drawer)

static func place_drawer_title(app: Control, width: float, short_drawer: bool) -> void:
	var title: Label = app.drawer_title
	var header: Control = app.menu_back.get_parent()
	var room: float = width - app.drawer.get_theme_stylebox("panel").get_minimum_size().x
	for action: Button in [app.menu_back, app.menu_close]:
		if action.visible: room -= action.get_combined_minimum_size().x + header.get_theme_constant("separation")
	var font: Font = title.get_theme_font("font")
	var font_size: int = title.get_theme_font_size("font_size")
	var longest: float = 0
	for word: String in title.text.split(" "):
		longest = maxf(longest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	# Between large buttons a title can break inside a word or grow very tall.
	# Give it the whole width on its own row, unless the drawer is too short.
	var stacked: bool = not short_drawer and (longest > room or font.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room * 2)
	var holder: Control = app.drawer_column if stacked else header
	if title.get_parent() != holder:
		title.reparent(holder)
		holder.move_child(title, 1)
	app.menu_close.size_flags_horizontal = (Control.SIZE_EXPAND | Control.SIZE_SHRINK_END) if stacked else Control.SIZE_FILL

static func repeat_in_header(app: Control) -> bool:
	return app.tight_controls and app.size.x < 600 and not app.tv_active

static func place_quick_listening(app: Control) -> void:
	# The narrow transport has room for Play and tempo. Fit active listening
	# actions on the header row alongside Songs and Menu.
	var use_header: bool = app.tight_controls and app.size.x < 480 and not app.tv_active
	var parent: Control = app.header_actions if use_header else app.quick_row
	for action: Button in [app.quick_tuner, app.quick_mute]:
		if action.get_parent() != parent: action.reparent(parent)
	if use_header and (app.quick_tuner.visible or app.quick_mute.visible):
		app.import_button.hide()
		app.reading_help_button.hide()
		app.tuner_button.hide()
		var first: int = mini(app.songs_button.get_index(), app.menu_button.get_index())
		app.header_actions.move_child(app.quick_tuner, first + (2 if app.handedness == "left" else 1))
		app.header_actions.move_child(app.quick_mute, first + (1 if app.handedness == "left" else 2))
	elif not use_header:
		order_children(app.quick_row, [app.part_audio_button, app.speed_control, app.quick_tuner, app.quick_mute] if app.handedness == "left" else [app.speed_control, app.part_audio_button, app.quick_tuner, app.quick_mute])

static func fit_part_audio_shortcut(app: Control) -> void:
	var plain_dock: bool = not app.controls_on_side and not app.tv_active and not app.tight_controls and not app.presentation.inline_transport
	var room_for_shortcut: bool = app.size.x >= 360 and app.theme.default_font_size < 30 and not app.presentation.console
	app.part_audio_button.visible = plain_dock and room_for_shortcut and not app.quick_tuner.visible and not app.quick_mute.visible
	app.part_audio_button.text = app.tr("PART_AUDIO") if app.size.x >= 760 else ""

static func arrange_controls(app: Control, position: String) -> void:
	var side_dock: bool = position in ["left", "right"]
	var header_parent: Node = app.tv_controls_layer if app.tv_active else app.root_box
	if app.header_margin.get_parent() != header_parent: app.header_margin.reparent(header_parent)
	if app.tv_controls_layer != null: app.tv_controls_layer.vertical = not side_dock
	var dock_parent: Node = app.header if side_dock or app.presentation.inline_transport else header_parent
	if app.dock_margin.get_parent() != dock_parent: app.dock_margin.reparent(dock_parent)
	if side_dock:
		header_parent.move_child(app.header_margin, 0 if position == "left" else header_parent.get_child_count() - 1)
	else:
		header_parent.move_child(app.header_margin, 0)
		if not app.presentation.inline_transport: header_parent.move_child(app.dock_margin, 1 if position == "top" else header_parent.get_child_count() - 1)
	if side_dock: app.header.move_child(app.dock_margin, 0 if app.handedness == "left" else app.header.get_child_count() - 1)
	elif app.presentation.inline_transport: app.header.move_child(app.dock_margin, 0)
	var repeat_parent: Control = app.header_actions if repeat_in_header(app) else app.transport_row
	if app.loop_button.get_parent() != repeat_parent: app.loop_button.reparent(repeat_parent)
	# Hand preference changes reach order without changing text direction.
	app.header.move_child(app.brand_label, app.header.get_child_count() - 1 if app.handedness == "left" else 0)
	app.set_child_order(app.header_actions, [app.menu_button, app.loop_button, app.tuner_button, app.reading_help_button, app.fullscreen_button, app.tv_button, app.import_button, app.songs_button] if app.handedness == "left" else [app.songs_button, app.import_button, app.tv_button, app.fullscreen_button, app.reading_help_button, app.tuner_button, app.loop_button, app.menu_button])
	app.set_child_order(app.transport_row, [app.metro_button, app.loop_button, app.play_button, app.stop_button] if app.handedness == "left" else [app.play_button, app.loop_button, app.metro_button, app.stop_button])
	app.set_child_order(app.quick_row, [app.part_audio_button, app.speed_control, app.quick_tuner, app.quick_mute] if app.handedness == "left" else [app.speed_control, app.part_audio_button, app.quick_tuner, app.quick_mute])
	app.set_child_order(app.dock, [app.quick_row, app.transport_row] if app.handedness == "left" else [app.transport_row, app.quick_row])
	app.set_child_order(app.seek_navigation, [app.seek_label, app.seek] if app.handedness == "left" else [app.seek, app.seek_label])
	app.seek_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if app.handedness == "left" else HORIZONTAL_ALIGNMENT_RIGHT
	if app.presentation.rail:
		app.set_child_order(app.header, [app.brand_label, app.header_actions, app.dock_margin, app.interface_navigation])
	app.drawer.position = Vector2(0 if app.handedness == "left" else maxf(0, app.size.x - app.drawer.size.x), 0)

static func arrange_surface(app: Control) -> void:
	var timeline_parent: Node = app.dock_shell if app.presentation.console else app.panel
	if app.seek_navigation.get_parent() != timeline_parent:
		app.seek_navigation.reparent(timeline_parent)
	if app.presentation.console: app.dock_shell.move_child(app.seek_navigation, 0)
	else: app.panel.move_child(app.seek_navigation, app.page_navigation.get_index() + 1)
	for item: Button in app.interface_navigation.get_children():
		item.text = "" if app.presentation.mobile_rail else str(item.get_meta("hover_caption", item.tooltip_text))
		item.set_meta("mobile_rail", app.presentation.mobile_rail)
	app.console_primary.visible = app.presentation.console
	var primary_parent: Node = app.console_primary if app.presentation.console else app.transport_row
	if app.play_button.get_parent() != primary_parent: app.play_button.reparent(primary_parent)
	app.play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if app.presentation.console else Control.SIZE_SHRINK_CENTER
	app.workspace_inspector.visible = app.presentation.inspector
	var reading_parent: Node = app.workspace_tools if app.presentation.inspector else (app.theater_context if app.theater_context.visible else app.panel)
	if app.reading_tools.get_parent() != reading_parent:
		app.reading_tools.reparent(reading_parent)
		if reading_parent == app.panel: app.panel.move_child(app.reading_tools, app.paper.get_index())
	if app.presentation.inspector:
		app.root_box.move_child(app.workspace_inspector, app.root_box.get_child_count() - 1)
	for item: Button in [app.songs_button, app.tuner_button, app.menu_button]:
		item.alignment = HORIZONTAL_ALIGNMENT_CENTER
		item.size_flags_horizontal = Control.SIZE_FILL
		item.set_meta("rail_action", app.presentation.rail)
		item.set_meta("mobile_rail", app.presentation.mobile_rail)

static func order_children(parent: Node, ordered: Array) -> void:
	for index: int in range(ordered.size()):
		var child: Node = ordered[index]
		if child != null and child.get_parent() == parent: parent.move_child(child, index)

static func fit_title(app: Control) -> void:
	var short_title: bool = not app.tv_active and (app.size.x < 600 or app.compact)
	var show_title: bool = app.tv_active or app.size.y >= (700 if app.presentation.console else 500)
	if app.presentation.plain_score: show_title = app.size.y >= 620
	if not app.tv_active and app.size.x < 600 and app.theme.default_font_size >= 30 and app.size.y < 780: show_title = false
	app.song_title.visible = show_title and not app.presentation.mobile_rail and not app.presentation.stacked_toolbar and not app.landscape
	var base_size: int = 22 if short_title else (24 if app.presentation.plain_score else 32)
	app.song_title.add_theme_font_size_override("font_size", roundi(base_size * app.theme.default_font_size / 20.0))
	var single_line: bool = short_title or app.theater_context.visible
	app.song_title.autowrap_mode = TextServer.AUTOWRAP_OFF if single_line else TextServer.AUTOWRAP_WORD_SMART
	app.song_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if single_line else TextServer.OVERRUN_NO_TRIMMING

static func fit_score(app: Control) -> void:
	if not is_instance_valid(app) or not app.is_inside_tree() or app.is_queued_for_deletion(): return
	if app.score_frame == null or app.score == null: return
	if app.fitting_layout: return
	app.fit_pending = false
	if app.studio != null and app.studio.visible: return
	app.fitting_layout = true
	# Container minima settle after wrapping and reparenting. Begin with all
	# appropriate context restored, then remove duplicates before scaling music.
	app.fit_hide_cue = false
	app.fit_hide_seek = false
	fit_title(app)
	app.tv_inline_zoom.vertical = app.size.x < 600 and app.theme.default_font_size >= 30
	for caption: Label in app.tv_zoom_captions:
		if caption.get_parent() == app.tv_inline_zoom: caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if app.tv_inline_zoom.vertical else TextServer.AUTOWRAP_OFF
	app.tv_inline_zoom.visible = app.tv_active
	app.reading_tools.visible = app.presentation.inspector or ((not app.presentation.mobile_rail and app.presentation.context_tools or app.tv_active) and not app.landscape and (app.tv_active or not app.compact))
	for picker: OptionButton in app.quick_music_layout: picker.visible = app.presentation.inspector or (app.size.x >= (600 if picker == app.quick_music_layout[0] else (1700 if app.theater_context.visible else 1200)) and app.theme.default_font_size < 30)
	app.update_page_controls()
	app.song_shelf.visible = app.songs_pin_check.button_pressed
	# Measure the surrounding controls without exposing a temporary tiny score.
	await app.wait_for_layout_stability()
	if not is_instance_valid(app) or not app.is_inside_tree() or app.is_queued_for_deletion(): return
	if app.tv_active:
		app.fit_theater_margins()
		await app.wait_for_layout_stability()
		if not is_instance_valid(app) or not app.is_inside_tree() or app.is_queued_for_deletion(): return
	var cue_row: Control = app.cue.get_parent()
	var oversized_cue: bool = cue_row.visible and cue_row.get_combined_minimum_size().y > app.content_height_budget() * 0.25
	var extras: Array[Control] = [cue_row, app.reading_tools, app.song_title]
	if app.tv_active or app.tight_controls: extras.append(app.seek_navigation)
	# Live input already gives the content its own scroll area. Keep pinned
	# songs available there when the on-screen keyboard fills the view.
	if not app.live.visible: extras.append(app.song_shelf)
	for extra: Control in extras:
		var music_space: float = app.content_height_budget() - (app.content_margin.get_combined_minimum_size().y - app.score_frame.get_combined_minimum_size().y)
		if music_space >= 95 and not (extra == cue_row and oversized_cue): break
		if not extra.visible: continue
		var focus: Control = app.get_viewport().gui_get_focus_owner()
		var restore_songs_focus: bool = extra == app.song_shelf and focus != null and extra.is_ancestor_of(focus)
		extra.hide()
		if restore_songs_focus: app.songs_button.grab_focus()
		if extra == cue_row: app.fit_hide_cue = true
		if extra == app.seek_navigation: app.fit_hide_seek = true
		await app.wait_for_layout_stability()
		if not is_instance_valid(app) or not app.is_inside_tree() or app.is_queued_for_deletion(): return
	var other_height: float = app.content_margin.get_combined_minimum_size().y - app.score_frame.get_combined_minimum_size().y
	var music_space: float = app.content_height_budget() - other_height
	app.score_frame.fit_height(maxf(100, music_space) if app.live.visible else music_space)
	# Optional input controls can scroll on short or enlarged layouts while the
	# transport stays reachable. Preserve the ordinary score-only fit policy.
	app.scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if app.live.visible else ScrollContainer.SCROLL_MODE_DISABLED
	if not app.live.visible: app.scroll.scroll_vertical = 0
	app.root_box.queue_sort()
	await app.wait_for_layout_stability()
	if not is_instance_valid(app) or not app.is_inside_tree() or app.is_queued_for_deletion(): return
	app.fitting_layout = false
	app.place_tv_edge()
	app.report_state()
	if app.fit_pending: app.update_main_scroll.call_deferred()

static func signature(app: Control) -> String:
	var parts: PackedStringArray = []
	for control: Control in [app.root_box, app.content_margin, app.scroll, app.score_frame, app.score]:
		parts.append("%s:%s:%s:%s" % [control.name, control.position, control.size, control.get_combined_minimum_size()])
	parts.append("score_height:%f" % app.score.drawing_height())
	parts.append("systems:%d" % app.score_frame.system_count)
	return "|".join(parts)

static func wait_stable(app: Control, max_frames: int = 8) -> void:
	var previous: String = ""
	var stable_frames: int = 0
	for _frame: int in range(max_frames):
		if not is_instance_valid(app) or not app.is_inside_tree() or app.is_queued_for_deletion(): return
		await app.get_tree().process_frame
		if not is_instance_valid(app) or not app.is_inside_tree() or app.is_queued_for_deletion(): return
		var current: String = app.layout_signature()
		if current == previous:
			stable_frames += 1
		else:
			stable_frames = 0
		previous = current
		if stable_frames >= 2: return

static func height_budget(app: Control) -> float:
	if app.controls_on_side: return app.size.y
	if app.presentation.inline_transport: return maxf(0, app.size.y - app.header_margin.get_combined_minimum_size().y)
	return app.size.y if app.tv_active else maxf(0, app.size.y - app.header_margin.get_combined_minimum_size().y - app.dock_margin.get_combined_minimum_size().y)

static func fit_controls(app: Control, node: Node) -> void:
	if node is Button and not node is OptionButton and not node is CheckButton and not node is CheckBox:
		node.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if node.text.is_empty() else HORIZONTAL_ALIGNMENT_LEFT
	if node is Button and node.get_meta("mobile_rail", false):
		node.custom_minimum_size.x = 64
		return
	if node.has_meta("input_actions"): return
	if node != app.page_navigation and (node is HFlowContainer or (node is BoxContainer and not node.vertical)):
		for child: Node in node.get_children():
			if child is Button:
				if child in [app.menu_back, app.menu_close]: continue
				# OptionButton owns its selected label; never expand a compact row
				# to the full translated item width. Its picker retains the full text.
				if child is OptionButton: continue
				child.clip_text = false
				if child.text.is_empty():
					child.custom_minimum_size.x = 64 if child.get_meta("mobile_rail", false) else (120 if child == app.play_button and not app.controls_on_side and not app.tight_controls else 56)
					continue
				var font: Font = child.get_theme_font("font")
				var font_size: int = roundi(float(child.get_meta("base_font_size", 20)) * app.theme.default_font_size / 20.0)
				var available: float = minf(app.size.x - 64, 496) if app.drawer.is_ancestor_of(node) else app.size.x - 56
				if app.controls_on_side and app.dock.is_ancestor_of(node): available = app.dock.custom_minimum_size.x
				if app.workspace_inspector.is_ancestor_of(node): available = 196
				var needed: float = font.get_string_size(child.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + (34 if child.icon != null else 0) + (20 if child.has_meta("compact") else (72 if child is CheckButton or child is CheckBox else 28))
				var limit: float = available
				if node == app.seek_navigation: limit = (available - 56) / 2
				elif node is BoxContainer and node != app.header: limit = available / 2
				child.custom_minimum_size.x = maxf(120, minf(needed, available)) if child == app.play_button else minf(needed, maxf(80, limit))
				if child.get_meta("rail_action", false): child.custom_minimum_size.x = app.presentation.rail_width
	for child: Node in node.get_children(): app.adapt_flow(child)
	if node == app.dock:
		if app.tv_active and not app.controls_on_side:
			app.play_button.custom_minimum_size = Vector2(64, 64)
		elif app.controls_on_side:
			app.play_button.custom_minimum_size = Vector2(app.dock.custom_minimum_size.x - (64 if app.theme.default_font_size >= 30 or app.landscape else 0), 80 if app.size.y >= 360 or (app.theme.default_font_size >= 30 and app.size.y >= 320) else 64)
		elif app.tight_controls:
			app.play_button.custom_minimum_size = Vector2(56, 64)
		elif app.compact_listening_transport():
			app.play_button.custom_minimum_size = Vector2(72, 64)
		elif app.size.x < 760 and not app.tight_controls:
			app.play_button.custom_minimum_size = Vector2(96, 56)
		else:
			app.play_button.custom_minimum_size = Vector2(120, 64)
		if app.play_uses_caption():
			# Reserve the same space during count-in, play and pause so the
			# speed slider remains stationary under a held pointer.
			var font: Font = app.play_button.get_theme_font("font")
			var font_size: int = roundi(float(app.play_button.get_meta("base_font_size", 20)) * app.theme.default_font_size / 20.0)
			var text_height: float = ceilf(font.get_height(font_size)) + app.play_button.get_theme_stylebox("normal").get_minimum_size().y
			app.play_button.custom_minimum_size.y = maxf(app.play_button.custom_minimum_size.y, text_height)
			var label_width: float = 0.0
			var recenter_key: String = app.recenter_caption_key()
			for key: String in ["PLAY", "PAUSE", "REPLAY", recenter_key]:
				label_width = maxf(label_width, font.get_string_size(app.tr(key), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
			app.play_button.custom_minimum_size.x = maxf(app.play_button.custom_minimum_size.x, minf(label_width + 62, app.size.x - 56))
		if app.presentation.mobile_rail: app.play_button.custom_minimum_size = Vector2(64, 64)
		elif app.presentation.console: app.play_button.custom_minimum_size = Vector2(0, 80)
		elif app.presentation.inline_transport: app.play_button.custom_minimum_size = Vector2(64, 48)
		for row: Control in app.dock.get_children():
			var row_width: float = 0
			for item: Control in row.get_children():
				if item.visible: row_width += maxf(item.custom_minimum_size.x, item.get_combined_minimum_size().x) + 8
			row.custom_minimum_size.x = maxf(0, row_width - 8) if not app.dock.vertical else 0
			row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if not app.dock.vertical else Control.SIZE_FILL
