# SPDX-License-Identifier: Apache-2.0
class_name TabProjection
extends RefCounted

const TUNING: Array[int] = [40, 45, 50, 55, 59, 64]
const BASS_TUNING: Array[int] = [28, 33, 38, 43]
const MAX_FRET: int = 20
const BASIC: String = "basic"
const PICK: String = "pick"
const FINGER: String = "finger"
const MAX_CHORD_STATES: int = 512
var placements: Dictionary = {}
var omitted: Array = []
var strums: Array[Dictionary] = []
var barres: Array[Dictionary] = []
var right_hand: Dictionary = {}
var eligible: int = 0
var placed: int = 0
var mute_marks: int = 0
var style: String = BASIC
var bass: bool = false

static func tuning_for(is_bass: bool) -> Array[int]:
	return BASS_TUNING if is_bass else TUNING

func string_label(number: int) -> String:
	return ["G", "D", "A", "E"][number - 1] if bass else str(number)

func string_count() -> int:
	return tuning_for(bass).size()

# M0 deterministic low-fret baseline, NOT the M3 whole-phrase optimizer.
func build(song: SongDocument, part: int, requested_style: String = BASIC, use_bass: bool = false) -> void:
	placements.clear()
	omitted.clear()
	strums.clear()
	barres.clear()
	right_hand.clear()
	eligible = 0
	placed = 0
	mute_marks = 0
	bass = use_bass
	style = requested_style if not bass and requested_style in [BASIC, PICK, FINGER] else BASIC
	if style == PICK:
		build_pick(song, part)
	elif style == FINGER:
		build_finger(song, part)
	else:
		build_basic(song, part)
	if not bass: detect_barres(song, part)

func build_basic(song: SongDocument, part: int) -> void:
	var active: Array[Dictionary] = []
	var tuning: Array[int] = tuning_for(bass)
	for note: Dictionary in song.notes:
		if int(note.part) != part or note.end <= note.start:
			continue
		eligible += 1
		var held: Array[Dictionary] = []
		for other: Dictionary in active:
			if other.end > note.start:
				held.append(other)
		active = held
		var best: Dictionary = {}
		for string_index: int in range(tuning.size()):
			var string_number: int = tuning.size() - string_index
			var fret: int = int(note.pitch) - tuning[string_index]
			if fret < 0 or fret > MAX_FRET:
				continue
			var free: bool = true
			var low: int = fret if fret > 0 else 99
			var high: int = fret
			for other: Dictionary in active:
				if int(other.string) == string_number:
					free = false
				if int(other.fret) > 0:
					low = mini(low, int(other.fret))
					high = maxi(high, int(other.fret))
			if free and high - low <= 4 and (best.is_empty() or fret < int(best.fret)):
				best = {"string": string_number, "fret": fret, "end": note.end}
		if not best.is_empty():
			placements[note.id] = best
			active.append(best)
			placed += 1
		elif bass:
			omitted.append(note.id)

# A bounded per-onset projection for pick users. Each resulting shape occupies
# one string span; unused strings inside it receive an explicit mute (X). This
# is a derived tab variant only: source notes, durations and playback stay exact.
func build_pick(song: SongDocument, part: int) -> void:
	build_onsets(song, part, false)

func build_finger(song: SongDocument, part: int) -> void:
	build_onsets(song, part, true)

func build_onsets(song: SongDocument, part: int, finger_style: bool) -> void:
	var groups: Dictionary = {}
	var order: Array[int] = []
	for note: Dictionary in song.notes:
		if int(note.part) != part or note.end <= note.start:
			continue
		eligible += 1
		var tick: int = int(note.start)
		if not groups.has(tick):
			groups[tick] = []
			order.append(tick)
		groups[tick].append(note)
	order.sort()
	var active: Array[Dictionary] = []
	var known_shapes: Dictionary = {}
	for tick: int in order:
		var occupied: Array[int] = []
		var held_frets: Array[int] = []
		var still_active: Array[Dictionary] = []
		for held: Dictionary in active:
			if int(held.end) <= tick: continue
			still_active.append(held)
			occupied.append(int(held.string))
			if int(held.fret) > 0: held_frets.append(int(held.fret))
		active = still_active
		var notes: Array = groups[tick]
		var assigned: Dictionary = shape_placements(notes, finger_style, occupied, held_frets, known_shapes)
		for note: Dictionary in notes:
			var id: Variant = note.id
			if assigned.has(id):
				var placement: Dictionary = assigned[id]
				placement["end"] = note.end
				placements[id] = placement
				if finger_style: right_hand[id] = hand_role(int(placement.string))
				placed += 1
				active.append({"string": placement.string, "fret": placement.fret, "end": note.end})
			else:
				omitted.append(id)
		if finger_style or assigned.size() < 2:
			continue
		var strum_strings: Array[int] = occupied.duplicate()
		for id: Variant in assigned:
			strum_strings.append(int(assigned[id].string))
		strum_strings.sort()
		var mutes: Array[int] = []
		for string_number: int in range(strum_strings.front(), strum_strings.back() + 1):
			if not strum_strings.has(string_number): mutes.append(string_number)
		mute_marks += mutes.size()
		strums.append({"tick": tick, "first_string": strum_strings.front(), "last_string": strum_strings.back(), "mutes": mutes})

# Strummed songs repeat the same chords, and each search is costly. A chord with
# the same pitches under the same held notes keeps the shape found the first time.
func shape_placements(notes: Array, finger_style: bool, occupied: Array[int], held_frets: Array[int], known_shapes: Dictionary) -> Dictionary:
	var pitches: Array = notes.map(func(note: Dictionary) -> int: return int(note.pitch))
	var key: String = str([pitches, occupied, held_frets])
	if not known_shapes.has(key):
		var found: Dictionary = best_chord_shape(notes, finger_style, occupied, held_frets).get("placements", {})
		var by_position: Dictionary = {}
		for index: int in range(notes.size()):
			if found.has(notes[index].id): by_position[index] = found[notes[index].id]
		known_shapes[key] = by_position
	var assigned: Dictionary = {}
	for index: int in known_shapes[key]:
		assigned[notes[index].id] = known_shapes[key][index].duplicate()
	return assigned

func best_chord_shape(notes: Array, finger_style: bool, reserved_strings: Array = [], reserved_frets: Array = []) -> Dictionary:
	if notes.size() == 1:
		var note: Dictionary = notes[0]
		var best_single: Dictionary = {}
		for string_number: int in range(1, 7):
			if reserved_strings.has(string_number): continue
			var fret: int = int(note.pitch) - TUNING[6 - string_number]
			if fret < 0 or fret > MAX_FRET: continue
			if best_single.is_empty() or fret < int(best_single.fret):
				best_single = {"string": string_number, "fret": fret}
		var frets: Array = reserved_frets.duplicate()
		if int(best_single.get("fret", 0)) > 0: frets.append(best_single.fret)
		return {} if best_single.is_empty() else {"placements": {note.id: best_single}, "frets": frets, "roles": {}, "signature": "%02d:%s;" % [best_single.string, str(note.id)], "mutes": 0}
	var states: Array[Dictionary] = [{"placements": {}, "frets": reserved_frets.duplicate(), "roles": {}, "signature": "", "cost": 0}]
	for string_number: int in range(1, 7):
		if reserved_strings.has(string_number): continue
		var expanded: Array[Dictionary] = []
		for state: Dictionary in states:
			expanded.append(state)
			for note: Dictionary in notes:
				var id: Variant = note.id
				if state.placements.has(id): continue
				var role: String = hand_role(string_number)
				if finger_style and state.roles.has(role): continue
				var fret: int = int(note.pitch) - TUNING[6 - string_number]
				if fret < 0 or fret > MAX_FRET: continue
				var frets: Array = state.frets.duplicate()
				if fret > 0: frets.append(fret)
				if fret_span(frets) > 4: continue
				# Placements are never changed once made, so states can share them.
				var next: Dictionary = {"placements": state.placements.duplicate(), "frets": frets, "roles": state.roles, "signature": state.signature + "%02d:%s;" % [string_number, str(id)]}
				next.placements[id] = {"string": string_number, "fret": fret}
				if finger_style:
					next.roles = state.roles.duplicate()
					next.roles[role] = true
				# Sorting compares each state many times; work its cost out once.
				next["cost"] = comfort_cost(next)
				expanded.append(next)
		expanded.sort_custom(chord_state_before)
		if expanded.size() > MAX_CHORD_STATES: expanded.resize(MAX_CHORD_STATES)
		states = expanded
	var best: Dictionary = {}
	for state: Dictionary in states:
		if state.placements.is_empty(): continue
		var candidate: Dictionary = state.duplicate(true)
		candidate["mutes"] = string_gaps(state.placements)
		if best.is_empty() or chord_shape_before(candidate, best, notes, finger_style): best = candidate
	return best

func hand_role(string_number: int) -> String:
	if string_number >= 4: return "thumb"
	return ["", "ring", "middle", "index"][string_number]

func string_gaps(values: Dictionary) -> int:
	if values.size() < 2: return 0
	var low: int = 6
	var high: int = 1
	for id: Variant in values:
		low = mini(low, int(values[id].string))
		high = maxi(high, int(values[id].string))
	return high - low + 1 - values.size()

func fret_span(frets: Array) -> int:
	if frets.size() < 2: return 0
	var low: int = int(frets[0])
	var high: int = low
	for value: Variant in frets:
		low = mini(low, int(value))
		high = maxi(high, int(value))
	return high - low

func fret_total(frets: Array) -> int:
	var total: int = 0
	for value: Variant in frets: total += int(value)
	return total

func highest_fret(frets: Array) -> int:
	var highest: int = 0
	for value: Variant in frets: highest = maxi(highest, int(value))
	return highest

func comfort_cost(shape: Dictionary) -> int:
	return highest_fret(shape.frets) * 3 + fret_total(shape.frets) + fret_span(shape.frets) * 4 + string_gaps(shape.placements) * 5

func chord_state_before(a: Dictionary, b: Dictionary) -> bool:
	if a.placements.size() != b.placements.size(): return a.placements.size() > b.placements.size()
	if a.cost != b.cost: return a.cost < b.cost
	return String(a.signature) < String(b.signature)

func chord_shape_before(a: Dictionary, b: Dictionary, notes: Array, finger_style: bool) -> bool:
	if a.placements.size() != b.placements.size(): return a.placements.size() > b.placements.size()
	if finger_style:
		var a_outer: int = outer_voice_count(a.placements, notes)
		var b_outer: int = outer_voice_count(b.placements, notes)
		if a_outer != b_outer: return a_outer > b_outer
	if a.cost != b.cost: return a.cost < b.cost
	return String(a.signature) < String(b.signature)

func outer_voice_count(values: Dictionary, notes: Array) -> int:
	if notes.is_empty(): return 0
	var low: Dictionary = notes[0]
	var high: Dictionary = notes[0]
	for note: Dictionary in notes:
		if int(note.pitch) < int(low.pitch): low = note
		if int(note.pitch) > int(high.pitch): high = note
	return int(values.has(low.id)) + int(high.id != low.id and values.has(high.id))

func detect_barres(song: SongDocument, part: int) -> void:
	var groups: Dictionary = {}
	for note: Dictionary in song.notes:
		if int(note.part) != part or not placements.has(note.id): continue
		var tick: int = int(note.start)
		if not groups.has(tick): groups[tick] = {}
		groups[tick][note.id] = placements[note.id]
	for tick: Variant in groups:
		var shape: Dictionary = groups[tick]
		var best: Dictionary = {}
		var frets: Array[int] = []
		for placement: Dictionary in shape.values():
			var fret: int = int(placement.fret)
			if fret > 0 and not frets.has(fret): frets.append(fret)
		frets.sort()
		for fret: int in frets:
			var matching: Array[int] = []
			for placement: Dictionary in shape.values():
				if int(placement.fret) == fret: matching.append(int(placement.string))
			if matching.size() < 2: continue
			matching.sort()
			var safe: bool = true
			for string_number: int in range(matching.front(), matching.back() + 1):
				var covered: bool = false
				for placement: Dictionary in shape.values():
					if int(placement.string) == string_number and int(placement.fret) >= fret:
						covered = true
						break
				if not covered:
					safe = false
					break
			if safe:
				var candidate: Dictionary = {"tick": int(tick), "fret": fret, "first_string": matching.front(), "last_string": matching.back()}
				var span: int = int(candidate.last_string) - int(candidate.first_string)
				var best_span: int = int(best.get("last_string", 0)) - int(best.get("first_string", 0))
				if best.is_empty() or span > best_span or (span == best_span and fret < int(best.fret)): best = candidate
		if not best.is_empty(): barres.append(best)
