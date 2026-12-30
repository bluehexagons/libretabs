# SPDX-License-Identifier: Apache-2.0
extends SceneTree

var checks: int = 0
var failures: int = 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + description)

func parse(bytes: PackedByteArray) -> MidiImport:
	var job: MidiImport = MidiImport.new(bytes)
	var calls: int = 0
	while not job.done and calls < 1000:
		job.step(17)
		calls += 1
	check(job.done, "bounded job completes")
	return job

func fixture(name: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes("res://content/fixtures/%s.mid" % name)

func library_file(name: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes("res://content/library/%s.mid" % name)

func _initialize() -> void:
	if "--self-test-failure" in OS.get_cmdline_user_args():
		check(false, "intentional test-runner failure")
		quit(1)
		return
	studio_layout_checks()
	var laptop: Rect2i = Rect2i(0, 0, 1366, 728)
	var fitted: Rect2i = HostAdapter.fitted_window(Vector2i(1100, 850), laptop, Vector2i(2, 32))
	check(fitted.size == Vector2i(1100, 688) and laptop.encloses(fitted), "a desktop window taller than the screen shrinks to fit: %s" % fitted)
	check(HostAdapter.fitted_window(Vector2i(1100, 850), Rect2i(0, 0, 1920, 1032), Vector2i(2, 32)).size == Vector2i(1100, 850), "a desktop window that fits keeps its size")
	check(HostAdapter.fitted_window(Vector2i(1100, 850), Rect2i(0, 0, 1280, 800), Vector2i.ZERO).size == Vector2i(1100, 760), "an unreported title bar still gets room")
	check(HostAdapter.fitted_window(Vector2i(1100, 850), Rect2i(), Vector2i.ZERO).size == Vector2i(1100, 850), "an unknown screen size leaves the window alone")
	check(PracticeAudio.refill_frames(4095, 4095, true, false) == 662, "preview queues 30 ms instead of a full ring")
	check(PracticeAudio.refill_frames(4095, 3433, true, false) == 0, "full target queues no extra latency")
	check(PracticeAudio.refill_frames(4095, 3500, true, false) == 67, "preview replenishes only consumed frames")
	check(PracticeAudio.refill_frames(4095, 4095, true, true) == 1323, "practice retains 60 ms scheduling headroom")
	check(PracticeAudio.refill_frames(512, 512, false, false) == 512, "small device capacity bounds fill")
	check(PracticeAudio.mix_levels(0.8, 0.8, 0, 0) == 0, "both mixer sliders at zero are silent")
	check(PracticeAudio.mix_levels(0.8, 0, 1, 0) > 0.4, "instrument is audible independently of metronome")
	check(PracticeAudio.mix_levels(0.8, 0.2, 0, 1) == PracticeAudio.mix_levels(0, 0.2, 1, 1), "instrument zero leaves only click")
	check(PracticeAudio.mix_levels(0.8, 0.2, 1, 0) == PracticeAudio.mix_levels(0.8, 0, 1, 1), "click zero leaves only instrument")
	check(absf(PracticeAudio.mix_levels(-32, -1, 1, 1)) < 0.9, "dense mix stays inside output ceiling")
	var print_song: SongDocument = parse(fixture("first_melody")).document
	for notation: String in ["both", "tab", "staff"]:
		for paper: String in ["A4", "Letter"]:
			var plan: Dictionary = PrintLayout.plan(print_song, 0, notation, paper, 0, print_song.measures.size() - 1)
			check(plan.error == "" and not plan.pages.is_empty(), "print plan supports each paper and notation")
			var indices: Array = []
			for page: Array in plan.pages:
				check(page.size() * PrintLayout.row_height(notation) <= plan.height, "print systems including heading clearance fit inside the page")
				for row: Array in page: indices.append_array(row)
			check(indices == range(print_song.measures.size()), "print range includes every measure once in order")
	var joined_plan: Dictionary = PrintLayout.plan(print_song, 0, "both", "A4", 0, 3)
	check(joined_plan.pages[0][0].size() == 4, "simple printed bars share a continuous four-measure system")
	var joined_widths: Array[float] = PrintLayout.system_widths(print_song, 0, joined_plan.pages[0][0])
	var joined_total: float = 0
	for width: float in joined_widths:
		check(width > 0, "printed measure width stays positive")
		joined_total += width
	check(is_equal_approx(joined_total, PrintLayout.WIDTH), "joined print measures exactly fill their system")
	check(PrintLayout.filename("Auld Lang Syne").contains("Auld Lang Syne"), "print filename identifies the song")
	var hostile_filename: String = PrintLayout.filename("../C:\\bad/<score>\n")
	check(not hostile_filename.contains("/") and not hostile_filename.contains("\\") and not hostile_filename.contains(":") and not hostile_filename.contains("\n"), "print title cannot construct a path or unsafe basename")
	check(PrintLayout.filename("") == "libretabs-score.html", "empty title uses a safe print filename")
	check(PrintLayout.plan(print_song, 0, "both", "A4", 2, 1).error == "PRINT_RANGE_ERROR", "backward print range refused")
	check(PrintLayout.plan(print_song, 0, "both", "A4", -1, 1).error == "PRINT_RANGE_ERROR", "negative print range refused")
	var print_html: String = PrintLayout.document(["AAAA"], "<script>alert('x')</script>", "&part", "<img src=x onerror=alert(1)>", "A4")
	check(not print_html.contains("<script>") and not print_html.contains("<img src=x") and print_html.contains("&amp;part"), "imported print metadata cannot become markup")
	check(print_html.contains("210mm 297mm") and print_html.contains("window.print()"), "print document has A4 page geometry and print action")
	var long_print: SongDocument = parse(fixture("first_melody")).document
	while long_print.measures.size() < 512: long_print.measures.append(long_print.measures[0].duplicate())
	check(PrintLayout.plan(long_print, 0, "both", "A4", 0, 511).error == "PRINT_LIMIT", "print page budget refuses oversized selections")
	var defaults: Dictionary = PracticeSettings.DEFAULTS.duplicate()
	check(PracticeSettings.decode(PracticeSettings.encode(defaults)).values == defaults, "preference schema round trip")
	check(PracticeSettings.decode('{"version":2}').status == "unsupported", "future preferences protected")
	check(PracticeSettings.decode("invalid").status == "corrupt", "corrupt preferences detected")
	var legacy: Dictionary = defaults.duplicate()
	for key: String in PracticeSettings.OPTIONAL: legacy.erase(key)
	legacy.instrument_volume = 23
	legacy.keyboard_layout = "home"
	var migrated: Dictionary = PracticeSettings.decode(JSON.stringify({"version": 1, "values": legacy}))
	check(migrated.status == "ok" and migrated.values.instrument == "synth_piano" and migrated.values.instrument_volume == 23 and migrated.values.keyboard_layout == "home", "legacy preferences gain piano without losing existing choices")
	check(migrated.values.reverb and migrated.values.reverb_amount == 18 and not migrated.values.chorus, "older preferences gain gentle room and no chorus")
	check(migrated.values.pause_navigation and not migrated.values.songs_pinned and migrated.values.current_note_style == "emphasis", "old settings gain paused navigation and existing highlight defaults")
	for field: String in ["pause_navigation", "songs_pinned", "current_note_style", "next_note_style", "note_ripples", "score_playhead"]:
		var invalid_style: Dictionary = PracticeSettings.DEFAULTS.duplicate()
		invalid_style[field] = "invalid"
		check(PracticeSettings.encode(invalid_style).is_empty(), "invalid navigation or highlight preference is rejected")
	check(RelativeSpeedSlider.position_for_percent(100) - RelativeSpeedSlider.position_for_percent(25) > RelativeSpeedSlider.position_for_percent(200) - RelativeSpeedSlider.position_for_percent(125), "equal slow intervals occupy more slider room than fast intervals")
	for percent: int in [10, 11, 25, 50, 100, 200, 500, 998, 999]:
		check(RelativeSpeedSlider.percent_for_position(RelativeSpeedSlider.position_for_percent(percent, 999), 999) == percent, "tempo mapping round-trips exact percent")
	var effect_settings: Dictionary = defaults.duplicate()
	effect_settings.reverb = false
	effect_settings.reverb_amount = 35
	effect_settings.chorus = true
	check(PracticeSettings.decode(PracticeSettings.encode(effect_settings)).values == effect_settings, "effect switches and amount round trip independently")
	for key: String in ["reverb", "chorus", "reverb_amount"]:
		var invalid_effect: Dictionary = defaults.duplicate()
		invalid_effect[key] = "bad"
		check(PracticeSettings.decode(JSON.stringify({"version":1, "values":invalid_effect})).status == "corrupt", "invalid effect setting recovers safely")
	for invalid: Variant in [-1, 41, 3.5, true, null]:
		effect_settings.reverb_amount = invalid
		check(PracticeSettings.encode(effect_settings).is_empty(), "invalid effect amount cannot be saved")
	for instrument: String in PracticeSynth.INSTRUMENTS:
		defaults.instrument = instrument
		check(PracticeSettings.decode(PracticeSettings.encode(defaults)).values.instrument == instrument, "instrument choice survives save and reload")
	for invalid: Variant in ["unknown", 2, null, [], {}]:
		defaults.instrument = invalid
		check(PracticeSettings.encode(defaults).is_empty(), "invalid saved instrument is refused")
	defaults.instrument = PracticeSynth.DEFAULT
	defaults.count_measures = -1
	check(PracticeSettings.encode(defaults).is_empty(), "invalid count length rejected")
	defaults = PracticeSettings.DEFAULTS.duplicate()
	defaults["song_name"] = "private"
	check(not PracticeSettings.encode(defaults).contains("private"), "preference allow-list excludes song data")
	var notation_defaults: Array[Dictionary] = NotationRows.defaults()
	check(NotationRows.decode(NotationRows.encode(notation_defaults)).rows == notation_defaults, "notation row schema round trip")
	var custom_rows: Array[Dictionary] = [{"type": "piano", "height": 160}, {"type": "staff", "height": 240}, {"type": "tab", "height": 112}, {"type": "staff", "height": 144}]
	check(NotationRows.valid(custom_rows) and NotationRows.total_height(custom_rows) == 656, "notation rows allow repeats, arbitrary order and individual heights")
	var mini_rows: Array[Dictionary] = [{"type": "treble", "height": 240}, {"type": "mini_bass", "height": 112}]
	check(NotationRows.decode(NotationRows.encode(mini_rows)).rows == mini_rows and NotationRows.has_staff_pair(mini_rows), "compact companion staff survives v1 settings and pairs with treble")
	check(NotationRows.decode('{"version":2,"rows":[]}').status == "unsupported", "future notation row schema protected")
	check(NotationRows.decode('{"version":1,"rows":[{"type":"video","height":160}]}').status == "corrupt", "unknown notation row type recovers safely")
	check(NotationRows.encode([{"type": "piano", "height": 20}]).is_empty(), "unsafe notation height rejected")
	var keys: KeyboardNotes = KeyboardNotes.new()
	check(keys.press(KEY_Z).pitch == 60, "default lower row starts at middle C")
	check(keys.press(KEY_Z).is_empty(), "held key does not retrigger")
	check(keys.press(KEY_S).pitch == 61 and keys.press(KEY_COMMA).pitch == 72, "lower accidentals and octave endpoint")
	for note: Dictionary in keys.held.values():
		if note.has("string"): check(TabProjection.TUNING[6 - int(note.string)] + int(note.fret) == note.pitch, "live fret matches sounding pitch")
	keys.held.clear()
	keys.layout = "home"
	check(keys.press(KEY_A).pitch == 60 and keys.press(KEY_W).pitch == 61 and keys.press(KEY_K).pitch == 72, "home row and black keys match pitches")
	keys.octave = 3
	check(keys.release(KEY_A).pitch == 60, "release retains pitch from key down across octave change")
	check(ScoreLayout.staff_y(64) == 62.5 and ScoreLayout.tab_y(1) == 176 and ScoreLayout.tab_y(6) == 281, "shared staff and tab centers")
	check(ScoreLayout.staff_y(52) == ScoreLayout.STAFF_BOTTOM and ScoreLayout.staff_y(65) == ScoreLayout.STAFF_TOP, "staff pitches land on the bottom E and top F lines")
	check(ScoreLayout.staff_y(64) - ScoreLayout.staff_y(65) == ScoreLayout.STAFF_SPACE / 2, "adjacent diatonic pitches are separated by half a staff space")
	var beam_song: SongDocument = SongDocument.new()
	beam_song.division = 480
	beam_song.measures = [{"start": 720, "end": 1440}]
	beam_song.notes = [
		{"id": "a", "part": 0, "pitch": 64, "start": 720, "end": 840},
		{"id": "b", "part": 0, "pitch": 64, "start": 840, "end": 960},
		{"id": "c", "part": 0, "pitch": 64, "start": 960, "end": 1080},
		{"id": "d", "part": 0, "pitch": 64, "start": 1080, "end": 1200},
		{"id": "e", "part": 0, "pitch": 64, "start": 1200, "end": 1320},
		{"id": "f", "part": 0, "pitch": 64, "start": 1320, "end": 1440},
	]
	var original_beam_notes: Array = beam_song.notes.duplicate(true)
	var groups: Dictionary = ScoreLayout.beam_groups(beam_song, 0, 0, "staff")
	check(beam_song.notes == original_beam_notes, "beam projection preserves original note intervals")
	check(groups.a.count == 4 and groups.a.beams == 2 and groups.a.group == groups.d.group and groups.e.group != groups.d.group, "sixteenths use two beams and beats begin at the measure, including odd 3/8 bars")
	beam_song.notes.append({"id": "held", "part": 0, "pitch": 60, "start": 0, "end": 1300})
	check(ScoreLayout.beam_groups(beam_song, 0, 0, "staff").is_empty(), "a note held from the preceding bar prevents a false monophonic beam")
	beam_song.notes.pop_back()
	beam_song.notes[1].start = 960
	beam_song.notes[1].end = 1080
	beam_song.notes.resize(2)
	check(ScoreLayout.beam_groups(beam_song, 0, 0, "staff").is_empty(), "a sixteenth rest prevents a beam between separate attacks")
	beam_song.notes.assign(original_beam_notes.slice(0, 2).duplicate(true))
	beam_song.notes[0].end = 900
	check(ScoreLayout.beam_groups(beam_song, 0, 0, "staff").is_empty(), "overlapping notes keep individual flags")
	beam_song.notes.assign(original_beam_notes.slice(0, 2).duplicate(true))
	beam_song.notes[1].start = 720
	check(ScoreLayout.beam_groups(beam_song, 0, 0, "staff").is_empty(), "chord attacks are not connected as a melodic beam")
	beam_song.notes = [
		{"id": "a", "part": 0, "pitch": 64, "start": 720, "end": 960},
		{"id": "b", "part": 0, "pitch": 64, "start": 960, "end": 1200},
	]
	groups = ScoreLayout.beam_groups(beam_song, 0, 0, "staff")
	check(groups.a.beams == 1 and groups.a.count == 2, "eighth notes use one beam")
	beam_song.notes[0].end = 900
	beam_song.notes[1].end = 1140
	check(ScoreLayout.beam_groups(beam_song, 0, 0, "staff").size() == 2, "short articulation releases that fill the display grid preserve a beam")
	beam_song.notes[0].end = 840
	beam_song.notes[1].start = 840
	check(ScoreLayout.beam_groups(beam_song, 0, 0, "staff").is_empty(), "mixed note values retain separate flags rather than an incorrect beam count")
	var rest_segments: Array[Dictionary] = ScoreLayout.rest_segments([{"part": 0, "start": 0, "end": 480}, {"part": 0, "start": 1440, "end": 1920}], 0, 0, 1920, 480)
	check(rest_segments.size() == 1 and rest_segments[0].name == "half" and rest_segments[0].glyph == 0xe4e4, "empty two-beat gaps use a half-rest glyph")
	var whole_rest: Array[Dictionary] = ScoreLayout.rest_segments([], 0, 0, 1440, 480)
	check(whole_rest.size() == 1 and whole_rest[0].whole_measure and whole_rest[0].glyph == 0xe4e3, "an empty measure uses a whole-measure rest")
	check(MidiImport.clean_text("Café لحن.mid") == "Café لحن.mid", "display-name sanitizing preserves ordinary Unicode")
	check(MidiImport.clean_text("safe\u0007\u0085\u202e\u2066\ufeff.mid") == "safe.mid", "display-name sanitizing removes controls and invisible direction overrides")
	var bytes: PackedByteArray = fixture("first_melody")
	var imported: MidiImport = parse(bytes)
	check(imported.error.is_empty(), "format 1 imports")
	var song: SongDocument = imported.document
	check(song.parts.size() == 2 and song.notes.size() == 19, "two pitched parts, nineteen notes")
	check(song.measures.size() == 4, "four measures")
	var library_files: PackedStringArray = DirAccess.get_files_at("res://content/library")
	library_files.sort()
	var library_count: int = 0
	for filename: String in library_files:
		if not filename.ends_with(".mid"): continue
		library_count += 1
		var name: String = filename.trim_suffix(".mid")
		var library_import: MidiImport = parse(library_file(name))
		check(library_import.error.is_empty(), "%s default library MIDI imports" % name)
		var library_song: SongDocument = library_import.document
		check(library_song.parts.size() == 2 and library_song.staff_pair() == [0, 1] and library_song.notes.size() >= 8, "%s has distinct higher melody and lower bass parts" % name)
		check(library_song.diagnostics.is_empty(), "%s imports without musical-data warnings" % name)
		var valid_intervals: bool = true
		var staff_fits: bool = true
		var part_ends: Dictionary = {}
		var low_notes: int = 0
		for note: Dictionary in library_song.notes:
			var part: int = int(note.part)
			if part == 0:
				var staff_y: float = ScoreLayout.staff_y(int(note.pitch))
				staff_fits = staff_fits and staff_y >= 12 and staff_y <= 172
			valid_intervals = valid_intervals and int(note.end) > int(note.start) and int(note.end) <= library_song.end_tick
			valid_intervals = valid_intervals and int(note.start) >= int(part_ends.get(part, 0)) and note.source_event_ids.size() == 2
			part_ends[part] = int(note.end)
			if int(note.part) == 1 and int(note.pitch) < 60: low_notes += 1
		check(staff_fits, "%s melody fits the default guitar staff without pitch-marker fallback" % name)
		check(valid_intervals, "%s has positive, paired, nonoverlapping note intervals within the song" % name)
		check(low_notes >= library_song.measures.size(), "%s provides bass notes throughout the practice excerpt" % name)
		var library_projection: TabProjection = TabProjection.new()
		library_projection.build(library_import.document, 0)
		check(library_projection.placed == library_projection.eligible, "%s stays within the default guitar range" % name)
	check(library_count == 35, "every bundled library song receives import and guitar-placement checks")
	var canon: SongDocument = parse(library_file("canon_in_d")).document
	var ground_pitches: Array[int] = [50, 45, 47, 42, 43, 38, 43, 45]
	var ground_index: int = 0
	for note: Dictionary in canon.notes:
		if int(note.part) != 1 or int(note.start) >= 3840: continue
		check(int(note.pitch) == ground_pitches[ground_index] and int(note.start) == ground_index * 480 and int(note.end) == ground_index * 480 + 450, "Canon ground bass follows each opening quarter-note harmony")
		ground_index += 1
	check(ground_index == 8, "Canon ground bass completes its cycle in two bars")
	var duet: SongDocument = parse(library_file("ode_to_joy")).document
	var duet_transport: PracticeTransport = PracticeTransport.new()
	for muted_part: int in [0, 1]:
		duet_transport.configure(duet, 0, 1920, 1.0, false, false, false, [muted_part])
		var heard: Array[int] = []
		for event: Dictionary in duet_transport.take_events(PracticeTransport.RATE * 2):
			if event.kind == "on": heard.append(int(event.note.part))
		check(not heard.is_empty() and not heard.has(muted_part) and heard.has(1 - muted_part), "separate melody and bass source parts mute independently")
	var auld_lang_syne: SongDocument = parse(library_file("auld_lang_syne")).document
	check(auld_lang_syne.measures[0].numerator == 4 and auld_lang_syne.measures[0].denominator == 4, "Auld Lang Syne keeps its 4/4 meter")
	var final_auld_note: Dictionary = {}
	for note: Dictionary in auld_lang_syne.notes:
		if int(note.part) == 0 and int(note.end) == auld_lang_syne.end_tick: final_auld_note = note
	check(not final_auld_note.is_empty() and int(final_auld_note.pitch) == 60 and int(final_auld_note.end) - int(final_auld_note.start) == 1920, "Auld Lang Syne holds its closing tonic for the source's four beats")
	var minuet: SongDocument = parse(library_file("minuet_in_g")).document
	var minuet_bass: Array[int] = []
	for note: Dictionary in minuet.notes:
		if int(note.part) == 1 and int(note.start) >= 19 * 1440 and int(note.start) < 20 * 1440: minuet_bass.append(int(note.pitch))
	check(minuet_bass == [45, 52], "Minuet uses A and E bass under the C-sharp passage, avoiding a C-natural clash")
	var macdonald: SongDocument = parse(library_file("old_macdonald")).document
	var macdonald_second_line: Array[int] = []
	for note: Dictionary in macdonald.notes:
		if int(note.part) == 0 and int(note.start) >= 7200 and int(note.start) < 9600: macdonald_second_line.append(int(note.pitch))
	check(macdonald.measures.size() == 16 and macdonald_second_line == [55, 60, 60, 60, 55], "Old MacDonald includes the low-G lead-in and second farm line in its complete 16-bar teaching form")
	var brahms_lullaby: SongDocument = parse(library_file("brahms_lullaby")).document
	check(brahms_lullaby.measures[0].numerator == 3 and brahms_lullaby.measures[0].denominator == 4, "Brahms Lullaby keeps its 3/4 meter")
	var score_layout: ScoreLayout = ScoreLayout.new()
	score_layout.build(song)
	var third_beat: Dictionary = {"start": song.measures[0].start + 2 * song.division}
	check(is_equal_approx(ScoreLayout.note_x(song, third_beat, 0, score_layout.widths[0], true), score_layout.timeline_x(third_beat.start)), "on-grid notes align with the scrolling playhead")
	var final_grid_note: Dictionary = {"start": song.measures[0].end - song.division / 4}
	check(ScoreLayout.note_x(song, final_grid_note, 0, score_layout.widths[0], true) < score_layout.widths[0], "last note grid stays inside its measure barline")
	var penultimate: Dictionary = {"start": final_grid_note.start - song.division / 4}
	check(ScoreLayout.note_x(song, penultimate, 0, 144, true) < ScoreLayout.note_x(song, final_grid_note, 0, 144, true), "narrow bars keep final subdivisions distinct")
	for bars: int in range(1, 5):
		var count: PracticeTransport = PracticeTransport.new()
		count.configure(song, 0, song.end_tick, 0.5, false, true, false, [], -1, bars)
		check(count.count_frames == roundi(4.8 * bars * PracticeTransport.RATE), "custom count length follows speed")
		var pulses: int = 0
		var accents: int = 0
		for event: Dictionary in count.schedule:
			if event.kind == "click" and event.frame < 0:
				pulses += 1
				if event.note.accent: accents += 1
		check(pulses == bars * 4 and accents == bars, "count-in accents each measure")
		check(count.count_beat_at(-1) == 0 and count.count_beat_at(0) == 1 and count.count_beat_at(count.count_frames) == 0, "count visual has half-open playback boundaries")
		for index: int in range(count.count_beats.size()):
			var at: int = count.count_beats[index]
			check(count.count_beat_at(at) == index % 4 + 1, "count visual advances at the exact scheduled click")
			if index > 0: check(count.count_beat_at(at - 1) == (index - 1) % 4 + 1, "count visual never advances before the click")
	var compound: SongDocument = SongDocument.new()
	compound.measures.append({"start": 0, "end": 1440, "numerator": 6, "denominator": 8})
	compound.end_tick = 1440
	var compound_count: PracticeTransport = PracticeTransport.new()
	compound_count.configure(compound, 0, 1440, 1, false, true, false, [], -1, 4)
	check(compound_count.count_frames == 6 * PracticeTransport.RATE, "four 6/8 measures use destination duration")
	var compound_pulses: int = 0
	for event: Dictionary in compound_count.schedule:
		if event.kind == "click" and event.frame < 0: compound_pulses += 1
	check(compound_pulses == 8, "6/8 count-in uses two dotted-quarter pulses per measure")
	check(compound_count.count_beat_at(0) == 1 and compound_count.count_beat_at(compound_count.count_beats[1]) == 2 and compound_count.count_beat_at(compound_count.count_beats[2]) == 1, "compound-meter visual uses two pulses per measure")
	compound_count.configure(compound, 0, 1440, 1, false, false, false, [], -1, 4)
	check(compound_count.count_frames == 0, "off disables count-in regardless of stored length")
	check(compound_count.count_beat_at(0) == 0, "count visual resets when count-in is disabled")
	var crossing: SongDocument = SongDocument.new()
	crossing.end_tick = 960
	crossing.measures.append({"start": 0, "end": 1920, "numerator": 4, "denominator": 4})
	crossing.notes = [{"id": 90, "part": 0, "channel": 0, "pitch": 64, "velocity": 90, "start": 0, "end": 960}]
	var crossing_transport: PracticeTransport = PracticeTransport.new()
	crossing_transport.configure(crossing, 240, 960, 1.0, false, false, false, [])
	var restored: Array[Dictionary] = crossing_transport.schedule.filter(func(event: Dictionary) -> bool: return event.kind == "restore")
	check(restored.size() == 1 and is_equal_approx(float(restored[0].note.restore_seconds), 0.25), "seek schedule restores a note already sounding at the destination")
	check(is_equal_approx(song.seconds_at(1920), 2.4), "100 BPM measure")
	check(song.source.bytes_copy() == bytes, "exact source bytes")
	var copy: PackedByteArray = song.source.bytes_copy()
	copy[0] = 0
	var events: Array[Dictionary] = song.source.events_copy()
	events[0]["tick"] = 99
	check(song.source.bytes_copy()[0] == 77 and song.source.events_copy()[0].tick == 0, "immutable source copies")
	for event: Dictionary in song.source.events_copy():
		check(event.byte_offset >= 0 and event.byte_offset + event.byte_length <= bytes.size(), "source span in bounds")
	var zero: MidiImport = parse(fixture("format0"))
	check(zero.error.is_empty() and zero.document.parts.size() == 2, "format 0 channel split")
	var running: MidiImport = parse(fixture("running_status"))
	check(running.error.is_empty() and running.document.notes.size() == 1 and running.document.notes[0].end == 480, "running status and velocity-zero ending")
	var tempo: SongDocument = parse(fixture("changing_tempo")).document
	check(is_equal_approx(tempo.seconds_at(7680), 11.2), "piecewise tempo conversion")
	for tick: int in range(0, 7681, 7):
		check(absf(tempo.tick_at(tempo.seconds_at(tick)) - tick) < 0.00001, "tempo map inverse")
	var mapped: SongDocument = SongDocument.new()
	check(is_equal_approx(mapped.seconds_at(960), 1.0), "a song without tempo changes plays at 120 BPM")
	mapped.tempos.append({"tick": 960, "tempo": 1000000})
	mapped.tempos.append({"tick": 960, "tempo": 250000})
	check(is_equal_approx(mapped.seconds_at(1920), 1.5) and is_equal_approx(mapped.tick_at(1.5), 1920), "added tempo changes apply, and the last at a tick wins")
	mapped.tempos = [{"tick": 0, "tempo": 1000000}, {"tick": 480, "tempo": 500000}]
	check(is_equal_approx(mapped.seconds_at(960), 1.5) and is_equal_approx(mapped.seconds_at(-480), -0.5), "a replaced tempo list is read again")
	var projection: TabProjection = TabProjection.new()
	projection.build(song, 0)
	check(projection.placed == 15 and projection.eligible == 15, "fixture placement coverage")
	projection.build(song, 0, TabProjection.PICK)
	check(projection.placed == 15 and projection.placements.has(song.notes[0].id), "pick variant preserves imported stable string note IDs")
	var held: SongDocument = parse(fixture("held_notes")).document
	projection.build(held, 0)
	check(projection.eligible == 3 and projection.placed == 2, "unplaced note stays in denominator")
	check(projection.placements[held.notes[0].id].string != projection.placements[held.notes[1].id].string, "overlapping duplicates reserve distinct strings")
	for note: Dictionary in held.notes:
		if projection.placements.has(note.id):
			var p: Dictionary = projection.placements[note.id]
			check(TabProjection.TUNING[6 - int(p.string)] + int(p.fret) == int(note.pitch), "fret reproduces source pitch")
	var strummed: SongDocument = SongDocument.new()
	for chord: int in range(3):
		for index: int in range(6):
			strummed.notes.append({"id": "%d" % (chord * 6 + index), "part": 0, "pitch": [40, 47, 52, 56, 59, 64][index], "start": chord * 480, "end": (chord + 1) * 480})
	for style: String in [TabProjection.PICK, TabProjection.FINGER]:
		projection.build(strummed, 0, style)
		var first_shape: Array = strummed.notes.slice(0, 6).map(func(note: Dictionary) -> Variant: return projection.placements.get(note.id, {}).get("string"))
		var last_shape: Array = strummed.notes.slice(12, 18).map(func(note: Dictionary) -> Variant: return projection.placements.get(note.id, {}).get("string"))
		check(projection.placed > 0 and first_shape == last_shape, "a repeated chord keeps one shape")
		check(projection.placements.get("0", {}).get("end") != projection.placements.get("12", {}).get("end"), "repeated chords do not share placement records")
	var bass_song: SongDocument = SongDocument.new()
	var bass_pitches: Array[int] = [28, 33, 38, 43, 63, 64, 27]
	for index: int in range(bass_pitches.size()):
		bass_song.notes.append({"id": index, "part": 0, "pitch": bass_pitches[index], "start": index * 480, "end": (index + 1) * 480})
	var bass_source: Array[Dictionary] = bass_song.notes.duplicate(true)
	projection.build(bass_song, 0, TabProjection.PICK, true)
	check(projection.string_count() == 4 and projection.style == TabProjection.BASIC and projection.barres.is_empty(), "bass uses four strings without guitar picking annotations")
	for index: int in range(4):
		check(projection.placements[index].string == 4 - index and projection.placements[index].fret == 0, "bass open string uses G–D–A–E tab order")
	check(projection.placements[4].fret == 20 and projection.omitted == [5, 6], "bass keeps fret 20 and reports pitches outside its range")
	check(bass_song.notes == bass_source, "bass projection preserves sounding pitches and timing")
	var bass_rows: Array[Dictionary] = [{"type": "bass", "height": 160}, {"type": "bass_tab", "height": 144}]
	check(NotationRows.decode(NotationRows.encode(bass_rows)).rows == bass_rows, "saved bass layout round-trips")
	check(not NotationRows.valid(bass_rows + [{"type": "tab", "height": 144}]), "a layout has one tab tuning")
	var leading_measures: SongDocument = SongDocument.new()
	leading_measures.end_tick = 5760
	leading_measures.notes = [{"id": 40, "part": 0, "pitch": 64, "start": 1440, "end": 1920}, {"id": 41, "part": 1, "pitch": 60, "start": 3840, "end": 4320}]
	check(leading_measures.build_measures(), "leading-measure fixture builds")
	check(leading_measures.first_sounding_measure(0) == 0 and leading_measures.first_sounding_measure(1) == 2, "first sounding measure preserves pickups and skips empty leading measures")
	var held_technique: SongDocument = SongDocument.new()
	held_technique.notes = [
		{"id": 50, "part": 0, "pitch": 64, "start": 0, "end": 960},
		{"id": 51, "part": 0, "pitch": 65, "start": 480, "end": 960},
	]
	for technique: String in [TabProjection.PICK, TabProjection.FINGER]:
		projection.build(held_technique, 0, technique)
		check(projection.placed == 2 and projection.placements[50].string != projection.placements[51].string, "%s reserves strings across held note onsets" % technique)
	var pick_song: SongDocument = SongDocument.new()
	pick_song.notes = []
	var chord_pitches: Array[int] = [40, 45, 50, 55, 59, 64, 67]
	for index: int in range(chord_pitches.size()):
		pick_song.notes.append({"id": 100 + index, "part": 0, "pitch": chord_pitches[index], "start": 0, "end": 480})
	var source_notes: Array[Dictionary] = pick_song.notes.duplicate(true)
	projection.build(pick_song, 0, TabProjection.PICK)
	check(projection.eligible == 7 and projection.placed == 6 and projection.omitted.size() == 1, "pick variant simplifies a chord that exceeds six strings")
	check(pick_song.notes == source_notes, "pick variant never mutates source notes")
	for id: Variant in projection.placements:
		var note: Dictionary = pick_song.notes[int(id) - 100]
		var p: Dictionary = projection.placements[id]
		check(TabProjection.TUNING[6 - int(p.string)] + int(p.fret) == int(note.pitch), "pick fret reproduces its retained source pitch")
	for strum: Dictionary in projection.strums:
		var occupied: Array[int] = []
		for id: Variant in projection.placements:
			if int(pick_song.notes[int(id) - 100].start) == int(strum.tick): occupied.append(int(projection.placements[id].string))
		for string_number: int in range(int(strum.first_string), int(strum.last_string) + 1):
			check(occupied.has(string_number) or strum.mutes.has(string_number), "pick strum has a fret or mute on every swept string")
	var mute_song: SongDocument = SongDocument.new()
	mute_song.notes = [
		{"id": 200, "part": 0, "pitch": 40, "start": 0, "end": 480},
		{"id": 201, "part": 0, "pitch": 66, "start": 0, "end": 480},
	]
	projection.build(mute_song, 0, TabProjection.PICK)
	check(projection.placed == 2 and projection.strums.size() == 1 and projection.mute_marks > 0, "pick variant marks skipped strings with mutes")
	check(int(projection.placements[201].fret) == 2, "pick comfort scoring avoids an unnecessary high-fret voicing")
	var finger_song: SongDocument = SongDocument.new()
	finger_song.notes = []
	var finger_pitches: Array[int] = [40, 48, 55, 60, 64]
	for index: int in range(finger_pitches.size()):
		finger_song.notes.append({"id": 300 + index, "part": 0, "pitch": finger_pitches[index], "start": 0, "end": 480})
	var finger_source: Array[Dictionary] = finger_song.notes.duplicate(true)
	projection.build(finger_song, 0, TabProjection.FINGER)
	check(projection.placed == 4 and projection.omitted.size() == 1 and projection.strums.is_empty(), "fingerpick variant limits a chord to four distinct picking roles")
	check(projection.placements.has(300) and projection.placements.has(304), "fingerpick simplification retains the outside voices")
	var roles: Array = projection.right_hand.values()
	check(roles.size() == 4 and roles.duplicate().all(func(role: Variant) -> bool: return role in ["thumb", "index", "middle", "ring"]), "fingerpick placements carry known semantic picking roles")
	var unique_roles: Dictionary = {}
	for role: Variant in roles: unique_roles[role] = true
	check(unique_roles.size() == roles.size(), "fingerpick assigns each right-hand role once per onset")
	check(finger_song.notes == finger_source, "fingerpick variant never mutates source notes")
	var first_finger_placements: Dictionary = projection.placements.duplicate(true)
	var first_finger_roles: Dictionary = projection.right_hand.duplicate(true)
	projection.build(finger_song, 0, TabProjection.FINGER)
	check(projection.placements == first_finger_placements and projection.right_hand == first_finger_roles, "fingerpick projection is deterministic")
	var barre_song: SongDocument = SongDocument.new()
	barre_song.notes = []
	var barre_pitches: Array[int] = [41, 48, 53, 57, 60, 65]
	for index: int in range(barre_pitches.size()):
		barre_song.notes.append({"id": 400 + index, "part": 0, "pitch": barre_pitches[index], "start": 0, "end": 480})
	projection.build(barre_song, 0, TabProjection.PICK)
	check(projection.barres.size() == 1 and projection.barres[0].fret == 1 and projection.barres[0].first_string == 1 and projection.barres[0].last_string == 6, "safe repeated frets produce an inferred full-barre mark")
	projection.build(mute_song, 0)
	check(projection.style == TabProjection.BASIC and projection.omitted.is_empty() and projection.strums.is_empty() and projection.right_hand.is_empty() and projection.barres.is_empty(), "basic tab remains the default and clears technique annotations")
	for length: int in range(bytes.size()):
		check(not parse(bytes.slice(0, length)).error.is_empty(), "every truncation rejected")
	check(parse(fixture("short_header")).error == "ERR_LENGTH", "short tag is rejected without Unicode errors")
	check(parse(fixture("invalid_text")).document.diagnostics.has("WARN_TEXT"), "invalid text safely diagnosed")
	var format_two: PackedByteArray = bytes.duplicate()
	format_two[9] = 2
	check(parse(format_two).error == "ERR_FORMAT", "format 2 specific error")
	var smpte: PackedByteArray = bytes.duplicate()
	smpte[12] = 0xe7
	check(parse(smpte).error == "ERR_DIVISION", "SMPTE specific error")
	var oversized: PackedByteArray = PackedByteArray()
	oversized.resize(MidiImport.MAX_BYTES + 1)
	check(parse(oversized).error == "ERR_SIZE", "file size gate")
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 7122026
	for iteration: int in range(300):
		var fuzz: PackedByteArray = bytes.duplicate()
		for _mutation: int in range(5):
			fuzz[random.randi_range(0, fuzz.size() - 1)] = random.randi_range(0, 255)
		var first: MidiImport = parse(fuzz)
		var second: MidiImport = parse(fuzz)
		check(first.error == second.error, "fuzz result deterministic")
	test_transport(tempo)
	print("RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func test_transport(song: SongDocument) -> void:
	test_subframe_notes()
	var transport: PracticeTransport = PracticeTransport.new()
	transport.configure(song, 0, 7680, 0.6, false, false, false, [])
	var trace: Array[Dictionary] = transport.take_events(PracticeTransport.RATE * 20)
	var onsets: Array[int] = []
	for event: Dictionary in trace:
		if event.kind == "on":
			onsets.append(int(event.frame))
	check(onsets.size() == 15, "all source attacks scheduled")
	check(onsets[1] == PracticeTransport.RATE, "60 percent preserves pitch and scales timing")
	transport.configure(song, 0, 1920, 1.0, true, true, true, [])
	var seen: int = 0
	var frames: int = PracticeTransport.RATE * 600
	while frames > 0:
		var block: int = mini(441, frames)
		for event: Dictionary in transport.take_events(block):
			check(event.offset >= 0 and event.offset < block, "event within injected block")
			if event.kind == "on" and event.note.start == 0:
				seen += 1
		frames -= block
	check(seen == 249, "ten minutes of loop boundaries without duplicate starts")
	check(transport.seconds_at_frame(transport.count_frames + transport.cycle_frames) == 0.0, "half-open loop wraps")
	transport.configure(song, 480, 1920, 1.0, false, false, false, [])
	check(transport.rendered_frames == 0, "seek invalidates old scheduling generation")
	transport.configure(song, 480, 1920, 1.0, true, false, false, [], 0)
	check(is_equal_approx(transport.seconds_at_frame(0), 0.6), "paused loop resumes at original position")
	check(transport.seconds_at_frame(transport.initial_frames) == 0.0, "partial first iteration returns to full loop start")
	transport.configure(song, 0, 1920, 1.0, false, false, false, [0])
	var muted_trace: Array[Dictionary] = transport.take_events(100000)
	var muted_attacks: int = 0
	for event: Dictionary in muted_trace:
		if event.kind == "on": muted_attacks += 1
	check(muted_attacks == 0, "mute filters selected part")

func test_subframe_notes() -> void:
	# One tick is less than one output frame at this valid MIDI division.
	var song: SongDocument = SongDocument.new()
	song.division = 32767
	song.end_tick = 32767
	check(song.build_measures(), "subframe test song has a bounded measure map")
	for tick: int in [0, 1, 32766]:
		song.notes.append({"id": str(tick), "start": tick, "end": tick + 1, "part": 0, "channel": 0, "pitch": 60, "velocity": 80})
	var original: Array[Dictionary] = song.notes.duplicate(true)
	for speed: float in [0.25, 1.0, 2.0]:
		for looped: bool in [false, true]:
			var transport: PracticeTransport = PracticeTransport.new()
			transport.configure(song, 0, song.end_tick, speed, looped, false, false, [])
			var active: Dictionary = {}
			var attacks: int = 0
			var releases: int = 0
			var length: int = transport.cycle_frames * (2 if looped else 1)
			while transport.rendered_frames <= length:
				for event: Dictionary in transport.take_events(mini(127, length + 1 - transport.rendered_frames)):
					if event.frame >= length: continue
					if event.kind == "on":
						active[event.note.id] = event.frame
						attacks += 1
					elif event.kind == "off":
						check(active.has(event.note.id), "short note releases only after its attack")
						if active.has(event.note.id):
							check(event.frame > active[event.note.id], "short notes occupy at least one audio frame")
							active.erase(event.note.id)
							releases += 1
			# The final source note ends at the playback boundary; its reset and
			# release are outside the half-open trace counted here.
			check(attacks == (6 if looped else 3), "short notes retain every attack through loop boundaries")
			check(releases == (5 if looped else 2), "short notes release within each playback interval")
			check(active.size() == 1, "only the boundary note remains before final reset")
	check(song.notes == original, "sample rounding leaves source notes unchanged")

func studio_layout_checks() -> void:
	var layout: StudioLayout = StudioLayout.new()
	layout.data.current = 1
	var initial: String = layout.encode()
	check(not initial.is_empty(), "default workspace encodes")
	layout.begin()
	for i: int in 4: layout.turn("", false)
	check(layout.encode() == initial, "four rotations restore all splits")
	layout.place("mixer", "tracks", "tab")
	layout.place("fretboard", "dial", "bottom")
	check(StudioLayout.find(layout.tree(), "tracks").active == "mixer", "merge and re-split by stable tool IDs")
	layout.remove("score")
	check("score" in StudioLayout.tools(layout.tree()), "protect main score")
	layout.restore(false)
	check("fretboard" not in StudioLayout.tools(layout.tree()), "undo just the last valid edit")
	layout.restore(true)
	check("fretboard" in StudioLayout.tools(layout.tree()), "redo split")
	layout.finish(true)
	check(layout.encode() == initial, "cancel entire arrangement")
	layout.copy_space("Duet")
	layout.turn("tracks", true)
	check(layout.data.spaces[1].tree != layout.tree(), "custom copy owns its split geometry")
	var reloaded: StudioLayout = StudioLayout.new()
	check(reloaded.decode(layout.encode()) and reloaded.encode() == layout.encode(), "studio round trip")
	var bad: Dictionary = layout.data.duplicate(true)
	bad.spaces[0].tree.tabs.append("score")
	check(not reloaded.decode(JSON.stringify(bad)) and reloaded.encode() == layout.encode(), "reject duplicate tools without partially loading")
	check(not reloaded.decode("x".repeat(StudioLayout.MAX_BYTES + 1)), "bounded workspace storage")
