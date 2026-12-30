# SPDX-License-Identifier: Apache-2.0
class_name MeasureCanvas
extends Control

var ink: Color = Color("202d49")
var muted: Color = Color("79849b")
var accent: Color = Color("4665d8")
var rest_color: Color = Color("756782")
var warning: Color = Color("b3434c")
var shape_cues: bool = false
var music_font: Font = preload("res://assets/fonts/Bravura.otf")
var ui_font: Font = ThemeDB.fallback_font
var song: SongDocument
var projection: TabProjection
var part: int = 0
var index: int = 0
var continuous: bool = true
var notation: String = "both"
var split_staff: bool = false
var compact_staff: bool = false
var tab_y_offset: float = 0
var show_measure_title: bool = true
var measure_number_only: bool = false
var joined_print: bool = false
var music_y_offset: float = 0
var draw_count: int = 0
var fret_tile: StyleBoxFlat

func _draw() -> void:
	draw_count += 1
	ink = get_theme_color("ink", "LibreTabs")
	muted = get_theme_color("muted", "LibreTabs")
	accent = get_theme_color("accent", "LibreTabs")
	rest_color = get_theme_color("rest", "LibreTabs")
	warning = get_theme_color("warning", "LibreTabs")
	draw_measure(index, Vector2.ZERO, size.x)

func text_size(font_size: int) -> int:
	return roundi(font_size * minf(1.0, scale.y)) if font_size >= 22 else font_size

func text_at(at: Vector2, text: String, font_size: int = 15, color: Color = Color(-1, -1, -1)) -> void:
	draw_set_transform(at, 0, Vector2(1, 1 / scale.y))
	draw_string(ui_font, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size(font_size), ink if color.r < 0 else color)
	draw_set_transform(Vector2.ZERO)

func glyph(at: Vector2, code: int, font_size: int = 32, color: Color = Color(-1, -1, -1)) -> void:
	draw_set_transform(at, 0, Vector2(1, 1 / scale.y))
	draw_string(music_font, Vector2.ZERO, String.chr(code), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(font_size * scale.y), ink if color.r < 0 else color)
	draw_set_transform(Vector2.ZERO)

func draw_shape_cue(center: Vector2, token: String, color: Color, radius: float = 4.5) -> void:
	# These small outline badges sit beside the notation, preserving the
	# conventional notehead and tab number while adding a non-color cue.
	if token == "note_open":
		draw_arc(center, radius, 0, TAU, 16, color, 1.5, true)
		return
	var points: PackedVector2Array
	if token == "note_first":
		points = PackedVector2Array([center + Vector2(0, -radius), center + Vector2(radius, radius), center + Vector2(-radius, radius)])
	else:
		points = PackedVector2Array([center + Vector2(0, -radius), center + Vector2(radius, 0), center + Vector2(0, radius), center + Vector2(-radius, 0)])
	points.append(points[0])
	draw_polyline(points, color, 1.5, true)

func draw_measure(index: int, origin: Vector2, width: float) -> void:
	var has_staff: bool = notation != "tab"
	var has_tab: bool = notation in ["both", "tab"]
	var clef: String = notation if notation in ["treble", "bass"] else ("bass" if projection != null and projection.bass else "staff")
	var bar: Dictionary = song.measures[index]
	var left: float = origin.x if continuous else origin.x + 44
	var right: float = origin.x + width if continuous or joined_print else origin.x + width - 12
	var top: float = origin.y + ScoreLayout.STAFF_TOP
	var tab_top: float = origin.y + (176 if notation == "both" else 80) + tab_y_offset
	var start: float = float(bar.start)
	var finish: float = float(bar.end)
	if show_measure_title:
		var title: String = tr("MEASURE_NUMBER_ONLY") % (index + 1) if measure_number_only else tr("MEASURE_TITLE") % [index + 1, song.measures.size()]
		if ui_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > width - 16: title = tr("MEASURE_SHORT") % (index + 1)
		if ui_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > width - 16: title = tr("MEASURE_NUMBER_ONLY") % (index + 1)
		text_at(origin + Vector2(8, 22), title, 16)
	elif compact_staff:
		text_at(origin + Vector2(8, 22), tr("MINI_BASS_LABEL" if clef == "bass" else "MINI_TREBLE_LABEL"), 15, muted)
	# Printed systems reserve space between the heading and high ledger notes.
	origin.y += music_y_offset
	top += music_y_offset
	tab_top += music_y_offset
	if has_staff:
		for line: int in range(5):
			draw_line(Vector2(left, top + line * ScoreLayout.STAFF_SPACE), Vector2(right, top + line * ScoreLayout.STAFF_SPACE), ink.lerp(get_theme_color("paper", "LibreTabs"), 0.63 if measure_number_only else 0.30), 1.0, true)
		if not continuous: glyph(Vector2(origin.x + 9, top + 40.625), 0xe062 if clef == "bass" else 0xe050, ScoreLayout.STAFF_FONT)
		if not continuous and clef == "staff": text_at(Vector2(origin.x + 18, top + 53), "8", 10)
		if not continuous: text_at(Vector2(left + 2, top + 13), str(bar.numerator), 13)
		if not continuous: text_at(Vector2(left + 2, top + 29), str(bar.denominator), 13)
	if has_tab:
		var strings: int = projection.string_count() if projection != null else TabProjection.TUNING.size()
		for string_index: int in range(strings):
			var y: float = tab_top + string_index * 21
			if not continuous:
				var caption: String = projection.string_label(string_index + 1) if projection != null else str(string_index + 1)
				text_at(Vector2(origin.x + 12, y + 5), caption, 13, muted)
			draw_line(Vector2(left, y), Vector2(right, y), muted.lerp(get_theme_color("paper", "LibreTabs"), 0.52) if measure_number_only else muted, 1, true)
		if has_staff: draw_line(Vector2(right, top), Vector2(right, top + 4 * ScoreLayout.STAFF_SPACE), ink, 1.5)
		draw_line(Vector2(right, tab_top), Vector2(right, tab_top + (strings - 1) * 21), ink, 1.5)
	if has_staff and not has_tab: draw_line(Vector2(right, top), Vector2(right, top + 4 * ScoreLayout.STAFF_SPACE), ink, 1.5)
	var music_left: float = origin.x + (16 if continuous else 68)
	var span: float = width if continuous else width - 92
	var visible_count: int = 0
	var beamed: Dictionary = {}
	var beam_groups: Dictionary = ScoreLayout.beam_groups(song, part, index, clef, split_staff) if has_staff else {}
	for note: Dictionary in song.notes:
		if int(note.part) != part or float(note.end) <= start or float(note.start) >= finish or note.end <= note.start:
			continue
		if split_staff and not staff_accepts_pitch(int(note.pitch)): continue
		visible_count += 1
		if visible_count > 48:
			text_at(origin + Vector2(12, size.y - 8), tr("DENSE_DISPLAY"), 12, accent)
			break
		var raw: float = maxf(start, float(note.start))
		var x: float = origin.x + ScoreLayout.note_x(song, note, index, width, continuous)
		var pitch: int = int(note.pitch)
		var y: float = origin.y + ScoreLayout.staff_y(pitch, clef)
		var color: Color = get_theme_color("ink" if clef in ["treble", "bass"] else ScoreLayout.placement_color_token(projection, note), "LibreTabs")
		if has_staff:
			if y >= origin.y + 12 and y <= origin.y + 172:
				# Ledger lines for notes beyond the five staff lines.
				for ledger: int in range(1, 12):
					var below: float = top + 4 * ScoreLayout.STAFF_SPACE + ledger * ScoreLayout.STAFF_SPACE
					var above: float = top - ledger * ScoreLayout.STAFF_SPACE
					if y >= below:
						draw_line(Vector2(x - 15 * scale.y, below), Vector2(x + 15 * scale.y, below), color, 1)
					if y <= above:
						draw_line(Vector2(x - 15 * scale.y, above), Vector2(x + 15 * scale.y, above), color, 1)
				var duration: float = minf(float(note.end), finish) - raw
				var head: int = ScoreLayout.notehead_code(duration, song.division)
				var half_head: float = music_font.get_string_size(String.chr(head), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(ScoreLayout.STAFF_FONT * scale.y)).x / 2
				glyph(Vector2(x - half_head, y), head, ScoreLayout.STAFF_FONT, color)
				if pitch % 12 in [1, 3, 6, 8, 10]:
					glyph(Vector2(x - half_head - 18 * scale.y, y), 0xe262, 42, color)
				var down: bool = y <= top + 2 * ScoreLayout.STAFF_SPACE
				var stem: Vector2 = Vector2(x - half_head + 1 if down else x + half_head - 1, y + (42.25 if down else -42.25))
				if duration < song.division * 4:
					draw_line(Vector2(stem.x, y), stem, color, 1.5, true)
				if duration <= song.division / 2.0:
					var group: Dictionary = beam_groups.get(note.id, {})
					if group.is_empty():
						glyph(stem, (0xe242 if duration <= song.division / 4.0 else 0xe240) + (1 if down else 0), 41, color)
					else:
						var key: int = int(group.group)
						if beamed.has(key):
							var previous: Vector2 = beamed[key]
							for beam_index: int in range(int(group.beams)):
								var offset: Vector2 = Vector2(0, beam_index * (-7 if down else 7))
								draw_line(previous + offset, stem + offset, color, 3, true)
						beamed[key] = stem
				if is_equal_approx(duration / song.division, 1.5) or is_equal_approx(duration / song.division, 3.0):
					draw_circle(Vector2(x + 13, y - 2), 1.8, color)
				if float(note.end) > finish or float(note.start) < start:
					draw_arc(Vector2(x + 13, y + 4), 12, 0.2, PI - 0.2, 20, color, 1.5, true)
				if shape_cues and clef == "staff":
					draw_shape_cue(Vector2(x + half_head + 8, y - 18), ScoreLayout.placement_color_token(projection, note), color)
			else:
				text_at(Vector2(x, top + 16), tr("PITCH_MARKER") % int(note.pitch), 11, accent)
		if has_tab:
			if projection.placements.has(note.id):
				var placement: Dictionary = projection.placements[note.id]
				var tab_y: float = origin.y + ScoreLayout.tab_y(int(placement.string), notation) + tab_y_offset
				var fret: String = str(placement.fret)
				var half: float = ui_font.get_string_size(fret, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size(26)).x / 2
				var tab_box: Rect2 = Rect2(x - half - 4, tab_y - 13, half * 2 + 8, 26)
				# Quiet rounded tiles leave the transport halo as the strongest cue.
				if fret_tile == null:
					fret_tile = UIAppearance.box(Color.TRANSPARENT, 0)
					fret_tile.set_corner_radius_all(5)
				fret_tile.bg_color = get_theme_color("paper", "LibreTabs").lerp(color, 0.02)
				draw_style_box(fret_tile, tab_box)
				text_at(Vector2(x - half, tab_y + (ui_font.get_ascent(text_size(26)) - ui_font.get_descent(text_size(26))) / (2 * scale.y)), fret, 26, color)
				if shape_cues:
					draw_shape_cue(Vector2(tab_box.end.x + 6, tab_box.position.y + 4), ScoreLayout.placement_color_token(projection, note), color, 4.0)
				if projection.right_hand.has(note.id):
					var role_key: String = "FINGER_%s_MARK" % String(projection.right_hand[note.id]).to_upper()
					text_at(Vector2(x + half + 5, tab_y - 5), tr(role_key), 12, accent)
			else:
				text_at(Vector2(x, tab_top + 31), "△" if projection.omitted.has(note.id) else "!", 22, warning)
	if has_tab:
		for strum: Dictionary in projection.strums:
			if float(strum.tick) < start or float(strum.tick) >= finish: continue
			var marker: Dictionary = {"start": strum.tick}
			var x: float = origin.x + ScoreLayout.note_x(song, marker, index, width, continuous)
			var first_y: float = origin.y + ScoreLayout.tab_y(int(strum.first_string), notation) + tab_y_offset
			var last_y: float = origin.y + ScoreLayout.tab_y(int(strum.last_string), notation) + tab_y_offset
			var bracket_x: float = x - 18
			draw_line(Vector2(bracket_x, first_y - 8), Vector2(bracket_x, last_y + 8), accent, 2, true)
			draw_line(Vector2(bracket_x, first_y - 8), Vector2(bracket_x + 6, first_y - 8), accent, 2, true)
			draw_line(Vector2(bracket_x, last_y + 8), Vector2(bracket_x + 6, last_y + 8), accent, 2, true)
			for string_number: int in strum.mutes:
				var y: float = origin.y + ScoreLayout.tab_y(string_number, notation) + tab_y_offset
				var half: float = ui_font.get_string_size("X", HORIZONTAL_ALIGNMENT_LEFT, -1, text_size(22)).x / 2
				draw_rect(Rect2(x - half - 3, y - 12, half * 2 + 6, 24), get_theme_color("paper", "LibreTabs"))
				text_at(Vector2(x - half, y + (ui_font.get_ascent(text_size(22)) - ui_font.get_descent(text_size(22))) / (2 * scale.y)), "X", 22, accent)
		for barre: Dictionary in projection.barres:
			if float(barre.tick) < start or float(barre.tick) >= finish: continue
			var marker: Dictionary = {"start": barre.tick}
			var x: float = origin.x + ScoreLayout.note_x(song, marker, index, width, continuous) + 19
			var first_y: float = origin.y + ScoreLayout.tab_y(int(barre.first_string), notation) + tab_y_offset
			var last_y: float = origin.y + ScoreLayout.tab_y(int(barre.last_string), notation) + tab_y_offset
			draw_line(Vector2(x, first_y), Vector2(x, last_y), accent, 2, true)
			draw_line(Vector2(x - 4, first_y), Vector2(x + 4, first_y), accent, 2, true)
			draw_line(Vector2(x - 4, last_y), Vector2(x + 4, last_y), accent, 2, true)
			text_at(Vector2(x + 4, first_y + 4), tr("BARRE_MARK"), 12, accent)
	# Rests are a conservative display projection of empty sixteenth-grid cells.
	if not has_staff: return
	var staff_notes: Array = song.notes
	if split_staff:
		staff_notes = []
		for note: Dictionary in song.notes:
			if staff_accepts_pitch(int(note.pitch)): staff_notes.append(note)
	for rest: Dictionary in ScoreLayout.rest_segments(staff_notes, part, start, finish, song.division):
		var x: float = music_left + ((float(rest.start) + float(rest.end)) / 2.0 - start) / (finish - start) * span
		var rest_code: int = int(rest.glyph)
		var rest_size: int = roundi(49 * scale.y)
		var half_rest: float = music_font.get_string_size(String.chr(rest_code), HORIZONTAL_ALIGNMENT_LEFT, -1, rest_size).x / 2
		glyph(Vector2(x - half_rest, top + 26), rest_code, 49, rest_color)
		if int(rest.dots) > 0:
			draw_circle(Vector2(x + half_rest + 6, top + 20), 2.5, rest_color, true, -1, true)

func staff_accepts_pitch(pitch: int) -> bool:
	return pitch >= 60 if notation == "treble" else pitch < 60
