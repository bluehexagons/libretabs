# SPDX-License-Identifier: Apache-2.0
class_name StudioUI
extends Control

const MINT: Color = Color("72ead4")
const GOLD: Color = Color("ffb16a")
const LILAC: Color = Color("baa8ff")
const INK: Color = Color("eef5ff")
const FAINT: Color = Color("a9bbcf")
const BAR: Color = Color("0c131c")
const BASE: Color = Color("101922")
const HEAD: Color = Color("192430")
const DOCK: Color = Color("1c2a39")
const PAPER: Color = Color("151e28")
const EDGE: Color = Color("354556")
const WELL: Color = Color("233141")
const ON: Color = Color("203e40")
const ICONS: Dictionary = {"tracks": "ST_TRACKS", "score": "SCORE_VIEW", "mixer": "ST_MIXER", "dial": "ST_DIAL", "linked": "PART_AUDIO", "songs": "ST_FOLDER", "keyboard": "ADD_PIANO_ROW", "fretboard": "ST_STRINGS", "tuning": "TUNER"}

var app: Control
var unit: float = 1.0
var fonts: Dictionary = {}

func flat(fill: Color, radius: int = 0, stroke: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var style: StyleBoxFlat = UIAppearance.box(fill, 0)
	style.set_corner_radius_all(radius)
	if stroke.a > 0:
		style.set_border_width_all(1)
		style.border_color = stroke
	style.content_margin_left = 0
	style.content_margin_right = 0
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	return style

func backdrop(parent: Control, color: Color, radius: int = 0, border: Color = Color.TRANSPARENT) -> Panel:
	var panel: Panel = Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", flat(color, radius, border))
	parent.add_child(panel)
	return panel

func fit(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size.max(Vector2.ZERO)

func fill(node: Control, gap: int = 0) -> void:
	node.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, gap)

func stretch(node: Control, vertical: bool = false) -> void:
	if vertical: node.size_flags_vertical = SIZE_EXPAND_FILL
	else: node.size_flags_horizontal = SIZE_EXPAND_FILL

func box(parent: Control, vertical: bool = false, gap: int = 4) -> BoxContainer:
	var result: BoxContainer = BoxContainer.new()
	result.vertical = vertical
	result.add_theme_constant_override("separation", gap)
	result.alignment = BoxContainer.ALIGNMENT_CENTER
	result.size_flags_horizontal = SIZE_EXPAND_FILL
	result.size_flags_vertical = SIZE_EXPAND_FILL
	parent.add_child(result)
	return result

func spring(parent: Control) -> Control:
	var empty: Control = Control.new()
	empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(empty)
	stretch(empty)
	stretch(empty, true)
	return empty

func font(bold: bool = false) -> Font:
	var key: String = app.font_style + str(bold)
	if not fonts.has(key): fonts[key] = UIAppearance.ui_font(app.font_style, bold)
	return fonts[key]

func label(parent: Control, caption: String, pixels: int = 15, tint: Color = INK, bold: bool = false) -> Label:
	var value: Label = Label.new()
	value.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	value.text = caption
	value.add_theme_font_size_override("font_size", roundi(pixels * unit))
	value.add_theme_font_override("font", font(bold))
	value.add_theme_color_override("font_color", tint)
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(value)
	return value

func action(parent: Control, caption: String, icon_key: String, callback: Callable, kind: String = "", tip: String = "") -> Button:
	var item: Button = Button.new()
	item.auto_translate_mode = AUTO_TRANSLATE_MODE_DISABLED
	item.text = caption
	item.tooltip_text = tip if not tip.is_empty() else (caption if not caption.is_empty() else tr(icon_key))
	item.accessibility_name = item.tooltip_text
	item.icon = UIIcons.get_icon(icon_key)
	item.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	item.add_theme_font_override("font", font(kind in ["tab", "play", "brand", "strong"]))
	item.add_theme_font_size_override("font_size", roundi((21 if kind == "brand" else (17 if kind == "play" else 15)) * unit))
	item.add_theme_constant_override("icon_max_width", 26 if kind == "brand" else 20)
	item.add_theme_constant_override("h_separation", 6)
	item.custom_minimum_size = Vector2(36, 34)
	item.size_flags_vertical = SIZE_SHRINK_CENTER
	if caption.is_empty() or kind == "play": item.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paint(item, kind)
	item.pressed.connect(callback)
	parent.add_child(item)
	return item

func paint(item: Button, kind: String) -> void:
	if item.get_meta("studio_style", "!") == kind: return
	item.set_meta("studio_style", kind)
	var primary: bool = kind == "play"
	var active: bool = kind in ["tab", "on"]
	var bg: Color = MINT if primary else (ON if kind == "on" else (WELL if kind in ["button", "tab"] else Color.TRANSPARENT))
	var fg: Color = BAR if primary else (MINT if active else (FAINT if kind == "dim" else INK))
	var idle: StyleBoxFlat = flat(bg, 6, EDGE if kind == "button" else (Color("426965") if kind == "on" else Color.TRANSPARENT))
	if kind == "tab":
		idle.border_width_bottom = 3
		idle.border_color = MINT
		idle.corner_radius_bottom_left = 0
		idle.corner_radius_bottom_right = 0
	var padding: int = 5 if item.text.is_empty() else (12 if kind == "tab" else 8)
	idle.content_margin_left = padding
	idle.content_margin_right = padding
	var focus: StyleBoxFlat = flat(Color.TRANSPARENT, 5, GOLD)
	focus.set_border_width_all(2)
	item.add_theme_stylebox_override("normal", idle)
	item.add_theme_stylebox_override("disabled", idle)
	item.add_theme_stylebox_override("focus", focus)
	item.add_theme_color_override("font_disabled_color", Color("8293a5"))
	item.add_theme_color_override("icon_disabled_color", Color("8293a5"))
	item.add_theme_color_override("icon_normal_color", MINT if kind in ["strong", "brand"] else fg)
	for state: String in ["", "hover_", "pressed_", "hover_pressed_", "focus_"]:
		item.add_theme_color_override("font_" + state + "color", fg)
		if state != "": item.add_theme_color_override("icon_" + state + "color", MINT if kind in ["strong", "brand"] else fg)
	for state: String in ["hover", "pressed", "hover_pressed"]:
		var style: StyleBoxFlat = idle.duplicate()
		style.bg_color = Color("a1f6e6") if primary else (Color("304355") if state == "hover" else Color("3b5562"))
		item.add_theme_stylebox_override(state, style)

func trim(item: Control, width: float = 10) -> void:
	item.custom_minimum_size.x = width
	if item is Button:
		item.clip_text = true
		item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if item is Label: item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

func slider(parent: Control, caption: String, tint: Color = MINT) -> HSlider:
	var control: HSlider = HSlider.new()
	control.accessibility_name = caption
	control.tooltip_text = caption
	control.custom_minimum_size = Vector2(38, 30)
	stretch(control)
	control.scrollable = false
	control.size_flags_vertical = SIZE_SHRINK_CENTER
	control.add_theme_stylebox_override("grabber_area", flat(tint, 3))
	control.add_theme_stylebox_override("grabber_area_highlight", flat(tint.lightened(0.2), 3))
	var rail: StyleBoxFlat = flat(Color("516374"), 2)
	rail.content_margin_top = 2
	rail.content_margin_bottom = 2
	control.add_theme_stylebox_override("slider", rail)
	var knob: DPITexture = DPITexture.create_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><circle cx="8" cy="8" r="7" fill="#%s" stroke="#0c131c" stroke-width="2"/></svg>' % tint.to_html(false))
	control.add_theme_icon_override("grabber", knob)
	control.add_theme_icon_override("grabber_highlight", knob)
	parent.add_child(control)
	return control

func tool_name(tool: String) -> String:
	return tr("ST_" + tool.to_upper())

func erase_children(node: Control) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()
