# SPDX-License-Identifier: Apache-2.0
class_name SongDocument
extends RefCounted

var source: MidiSource
var division: int = 480
var notes: Array[Dictionary] = []
var parts: Array[Dictionary] = []
var tempos: Array[Dictionary] = []
var meters: Array[Dictionary] = []
var measures: Array[Dictionary] = []
var diagnostics: Array[String] = []
var end_tick: int = 0

# A two-part song can present its higher and lower parts together. This is a
# display choice only; each note retains its original source part and timing.
func staff_pair() -> Array[int]:
	var totals: Dictionary = {}
	var counts: Dictionary = {}
	for index: int in range(parts.size()):
		if not bool(parts[index].get("percussion", false)):
			totals[index] = 0
			counts[index] = 0
	if totals.size() != 2: return []
	for note: Dictionary in notes:
		var index: int = int(note.part)
		if totals.has(index):
			totals[index] = int(totals[index]) + int(note.pitch)
			counts[index] = int(counts[index]) + 1
	var indices: Array[int] = []
	for index: int in totals:
		if int(counts[index]) == 0: return []
		indices.append(index)
	indices.sort_custom(func(a: int, b: int) -> bool:
		var left: float = float(totals[a]) / int(counts[a])
		var right: float = float(totals[b]) / int(counts[b])
		return a < b if is_equal_approx(left, right) else left > right)
	return indices

func warn(code: String) -> void:
	if not diagnostics.has(code):
		diagnostics.append(code)

# Playback and drawing convert every note, so tempo changes are summed once and
# searched rather than walked each time.
var _clock: Array = []
var _clock_division: int = 0
var _clock_ticks: PackedFloat64Array
var _clock_seconds: PackedFloat64Array
var _clock_tempos: PackedFloat64Array

func _index_tempos() -> void:
	if is_same(_clock, tempos) and _clock_division == division and _clock_ticks.size() == tempos.size() + 1: return
	_clock = tempos
	_clock_division = division
	_clock_ticks = PackedFloat64Array([0.0])
	_clock_seconds = PackedFloat64Array([0.0])
	_clock_tempos = PackedFloat64Array([500000.0])
	var total: float = 0.0
	for change: Dictionary in tempos:
		var index: int = _clock_ticks.size() - 1
		total += (float(change.tick) - _clock_ticks[index]) * _clock_tempos[index] / (division * 1000000.0)
		_clock_ticks.append(float(change.tick))
		_clock_seconds.append(total)
		_clock_tempos.append(float(change.tempo))

func seconds_at(tick: float) -> float:
	_index_tempos()
	var index: int = maxi(0, _clock_ticks.bsearch(tick, false) - 1)
	return _clock_seconds[index] + (tick - _clock_ticks[index]) * _clock_tempos[index] / (division * 1000000.0)

func tick_at(seconds: float) -> float:
	_index_tempos()
	var index: int = maxi(0, _clock_seconds.bsearch(seconds, false) - 1)
	return _clock_ticks[index] + (seconds - _clock_seconds[index]) * division * 1000000.0 / _clock_tempos[index]

func measure_at(tick: float) -> int:
	for index: int in range(measures.size()):
		if tick < float(measures[index].end):
			return index
	return maxi(0, measures.size() - 1)

func first_sounding_measure(selected_part: int = -1) -> int:
	var found: bool = false
	var first_tick: float = 0.0
	for note: Dictionary in notes:
		if selected_part >= 0 and int(note.part) != selected_part: continue
		if float(note.end) <= float(note.start): continue
		if not found or float(note.start) < first_tick:
			found = true
			first_tick = float(note.start)
	return measure_at(first_tick) if found and not measures.is_empty() else 0

func build_measures() -> bool:
	var tick: float = 0.0
	var meter_index: int = 0
	var numerator: int = 4
	var denominator: int = 4
	while tick < maxf(end_tick, division * 4):
		while meter_index < meters.size() and float(meters[meter_index].tick) <= tick:
			numerator = int(meters[meter_index].numerator)
			denominator = int(meters[meter_index].denominator)
			meter_index += 1
		var next: float = tick + division * 4.0 * numerator / denominator
		if meter_index < meters.size() and float(meters[meter_index].tick) < next:
			next = float(meters[meter_index].tick)
			warn("WARN_PARTIAL")
		measures.append({"start": tick, "end": next, "numerator": numerator, "denominator": denominator})
		if measures.size() > 256:
			return false
		tick = next
	return true
