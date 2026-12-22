# SPDX-License-Identifier: Apache-2.0
class_name SongSearchField
extends LineEdit

# A phone with large text cannot fit the full hint, so it gets a short one that
# stays whole. The accessibility name keeps the full wording.
func _init() -> void:
	clear_button_enabled = true
	max_length = 128

func _ready() -> void:
	accessibility_name = tr("SONG_CATALOG_SEARCH_PLACEHOLDER")
	fit_hint()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_RESIZED, NOTIFICATION_THEME_CHANGED] and is_node_ready(): fit_hint()

func fit_hint() -> void:
	var room: float = size.x - get_theme_stylebox("normal").get_minimum_size().x
	if right_icon != null: room -= right_icon.get_width()
	var full: String = tr("SONG_CATALOG_SEARCH_PLACEHOLDER")
	var needed: float = get_theme_font("font").get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size("font_size")).x
	var hint: String = full if needed <= room else tr("SONG_CATALOG_SEARCH_SHORT")
	if placeholder_text != hint: placeholder_text = hint
