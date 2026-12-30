# SPDX-License-Identifier: Apache-2.0
class_name NotationMeasureStack
extends Control

var song: SongDocument
var projection: TabProjection
var part: int = 0
var staff_pair: Array[int] = []
var index: int = 0
var studio: bool = false
var continuous: bool = true
var notation: String = "both"
var notation_rows: Array[Dictionary] = []
var shape_cues: bool = false
var ui_font: Font = ThemeDB.fallback_font
var music_font: Font = preload("res://assets/fonts/Bravura.otf")
var canvases: Array[MeasureCanvas] = []

func configure() -> void:
	for child: Node in get_children(): child.queue_free()
	canvases.clear()
	if notation_rows.is_empty():
		add_canvas(notation, 0, ScoreLayout.row_height(notation), ScoreLayout.row_height(notation))
		return
	var top: float = 0
	var has_title: bool = false
	var split_staff: bool = NotationRows.has_staff_pair(notation_rows)
	var pair: Array[int] = staff_pair if not staff_pair.is_empty() else song.staff_pair()
	for row: Dictionary in notation_rows:
		var height: float = float(row.height)
		if row.type != "piano":
			var row_part: int = NotationRows.part_for_row(str(row.type), part, pair, notation_rows)
			add_canvas(str(row.type), top, height, NotationRows.native_height(str(row.type)), not has_title, split_staff and pair.is_empty(), row_part)
			has_title = true
		top += height

func add_canvas(type: String, top: float, height: float, native_height: float, show_title: bool = true, split_staff: bool = false, row_part: int = -1) -> void:
	var canvas: MeasureCanvas = MeasureCanvas.new()
	canvas.song = song
	canvas.part = part if row_part < 0 else row_part
	canvas.projection = projection
	canvas.index = index
	canvas.continuous = continuous
	canvas.measure_number_only = studio
	canvas.notation = "tab" if NotationRows.is_tab(type) else NotationRows.clef(type)
	canvas.compact_staff = type in ["mini_treble", "mini_bass"]
	canvas.split_staff = split_staff and NotationRows.clef(type) in ["treble", "bass"]
	canvas.shape_cues = shape_cues
	canvas.tab_y_offset = -48 if NotationRows.is_tab(type) and not notation_rows.is_empty() else 0
	canvas.show_measure_title = show_title
	canvas.ui_font = ui_font
	canvas.music_font = music_font
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.position = Vector2(0, top)
	canvas.scale = Vector2(1, height / native_height)
	canvas.size = Vector2(size.x, native_height)
	add_child(canvas)
	canvases.append(canvas)

func resize_width(width: float) -> void:
	size.x = width
	for canvas: MeasureCanvas in canvases:
		canvas.size.x = width
		canvas.queue_redraw()

func drawing_count() -> int:
	var result: int = 0
	for canvas: MeasureCanvas in canvases: result += canvas.draw_count
	return result
