# SPDX-License-Identifier: Apache-2.0
class_name CaptionOption
extends OptionButton

# A long choice wraps onto a second line instead of being cut off mid-word.
func _init() -> void:
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Half-width pickers on a phone need the room beside the arrow for the text.
	add_theme_constant_override("arrow_margin", 6)
	add_theme_constant_override("h_separation", 6)

func _get_tooltip(_at_position: Vector2) -> String:
	# The selected value is already visible; the open choice sheet shows full
	# labels when the closed control has to shorten them.
	return ""
