# SPDX-License-Identifier: Apache-2.0
class_name StudioLayout
extends RefCounted

# Only presentation state belongs here. Keep the session and the temporary
# phone projection out of the split tree so neither rotation nor Undo seeks.
const TOOLS: Array[String] = ["score", "linked", "tracks", "dial", "mixer", "fretboard", "keyboard", "songs", "tuning"]
const EDGES: Array[String] = ["bottom", "top", "left", "right"]
const MAX_BYTES: int = 16384
const MAX_COPIES: int = 2
const MAX_HISTORY: int = 40
var data: Dictionary
var undo_stack: Array[Dictionary] = []
var redo_stack: Array[Dictionary] = []
var initial: Dictionary = {}

static func leaf(tool: String) -> Dictionary:
	return {"tabs": [tool], "active": tool}

static func split(axis: String, ratio: float, a: Dictionary, b: Dictionary) -> Dictionary:
	return {"axis": axis, "ratio": ratio, "a": a, "b": b}

static func workspace(index: int) -> Dictionary:
	var tree: Dictionary = leaf("score")
	if index == 1:
		tree = split("x", 0.716, split("y", 0.643, tree, leaf("tracks")), split("y", 0.59, leaf("dial"), leaf("mixer")))
	elif index == 2:
		tree = split("y", 0.698, split("x", 0.5, tree, leaf("linked")), leaf("tracks"))
	return {"tree": tree, "base": index, "name": "", "order": ["dial", "linked", "tracks", "mixer", "fretboard", "keyboard", "songs", "tuning"], "phone": "dial", "zoom": 1.0, "linked_zoom": 1.0}

func _init() -> void:
	data = {"version": 1, "current": 0, "spaces": [workspace(0), workspace(1), workspace(2)], "flip": false,
		"desktop": profile(), "portrait": profile(), "landscape": profile()}

static func profile() -> Dictionary:
	return {"edge": "", "side": "", "ratio": 0.59}

func current() -> Dictionary:
	return data.spaces[int(data.current)]

func tree() -> Dictionary:
	return current().tree

static func tools(node: Dictionary) -> Array:
	if node.has("tabs"): return node.tabs.duplicate()
	return tools(node.a) + tools(node.b)

static func find(node: Dictionary, tool: String) -> Dictionary:
	if node.has("tabs"): return node if node.tabs.has(tool) else {}
	var found: Dictionary = find(node.a, tool)
	return find(node.b, tool) if found.is_empty() else found

static func pair(node: Dictionary, tool: String) -> Dictionary:
	if node.has("tabs"): return {}
	for child: Dictionary in [node.a, node.b]:
		if child.has("tabs") and child.tabs.has(tool): return node
		var found: Dictionary = pair(child, tool)
		if not found.is_empty(): return found
	return {}

func phone_tabs() -> Array:
	var available: Array = tools(tree())
	return current().order.filter(func(tool: String) -> bool: return tool in available)

func begin() -> void:
	initial = data.duplicate(true)
	undo_stack.clear()
	redo_stack.clear()

func finish(cancel: bool) -> void:
	if cancel and not initial.is_empty(): data = initial
	initial = {}
	undo_stack.clear()
	redo_stack.clear()

func checkpoint() -> void:
	if initial.is_empty(): return
	undo_stack.append(data.duplicate(true))
	if undo_stack.size() > MAX_HISTORY: undo_stack.pop_front()
	redo_stack.clear()

func restore(redo: bool) -> void:
	var from: Array[Dictionary] = redo_stack if redo else undo_stack
	if from.is_empty(): return
	var to: Array[Dictionary] = undo_stack if redo else redo_stack
	to.append(data)
	data = from.pop_back()

func copy_space(title: String) -> void:
	if data.spaces.size() >= 3 + MAX_COPIES: return
	var copy: Dictionary = current().duplicate(true)
	copy.name = title.strip_edges().left(24)
	if copy.name.is_empty(): return
	data.current = data.spaces.size()
	data.spaces.append(copy)

func reset() -> void:
	checkpoint()
	var fresh: Dictionary = workspace(int(current().base))
	fresh.name = current().name
	data.spaces[int(data.current)] = fresh

static func eject(node: Dictionary, tool: String) -> Dictionary:
	if node.has("tabs"):
		node.tabs.erase(tool)
		if node.tabs.is_empty(): return {}
		if node.active == tool: node.active = node.tabs.front()
		return node
	node.a = eject(node.a, tool)
	node.b = eject(node.b, tool)
	if node.a.is_empty(): return node.b
	if node.b.is_empty(): return node.a
	return node

func remove(tool: String) -> void:
	if tool == "score" or find(tree(), tool).is_empty(): return
	checkpoint()
	current().tree = eject(tree(), tool)

# Target is a tool ID, so moving the last tab out of a sibling may collapse
# its parent without invalidating the destination.
func place(tool: String, target: String, edge: String) -> void:
	if tool == target or tool not in TOOLS or find(tree(), target).is_empty(): return
	if edge == "tab" and "score" in [tool, target]: return
	if edge not in EDGES and edge != "tab": return
	checkpoint()
	current().tree = eject(tree(), tool)
	var dest: Dictionary = find(tree(), target)
	if edge == "tab":
		dest.tabs.append(tool)
		dest.active = tool
	else:
		var old: Dictionary = dest.duplicate(true)
		var before: bool = edge in ["left", "top"]
		dest.clear()
		dest.merge(split("x" if edge in ["left", "right"] else "y", 0.5, leaf(tool) if before else old, old if before else leaf(tool)))
	if tool != "score": current().phone = tool

func replace(tool: String, other: String) -> void:
	if tool == other or other not in TOOLS: return
	var source: Dictionary = find(tree(), tool)
	var dest: Dictionary = find(tree(), other)
	if source.is_empty() or (tool == "score" and (dest.is_empty() or dest.tabs.size() > 1)) or (other == "score" and source.tabs.size() > 1): return
	checkpoint()
	var index: int = source.tabs.find(tool)
	if not dest.is_empty():
		dest.tabs[dest.tabs.find(other)] = tool
		if dest.active == other: dest.active = tool
	source.tabs[index] = other
	source.active = other
	if other != "score": current().phone = other

static func rotate(node: Dictionary, recursive: bool, mirrored: bool) -> void:
	if node.has("tabs"): return
	if recursive:
		rotate(node.a, true, mirrored)
		rotate(node.b, true, mirrored)
	if (node.axis == "y") != mirrored:
		var temp: Dictionary = node.a
		node.a = node.b
		node.b = temp
		node.ratio = 1.0 - float(node.ratio)
	node.axis = "y" if node.axis == "x" else "x"

func turn(tool: String, mirrored: bool) -> void:
	var node: Dictionary = tree() if tool.is_empty() else pair(tree(), tool)
	if node.is_empty() or node.has("tabs"): return
	checkpoint()
	rotate(node, tool.is_empty(), mirrored)

static func numeric(value: Variant, low: float, high: float) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= low and value <= high

static func valid_tree(node: Variant, seen: Array, depth: int = 0) -> bool:
	if depth >= TOOLS.size() or not node is Dictionary: return false
	if node.has("tabs"):
		if node.size() != 2 or not node.tabs is Array or node.tabs.size() > TOOLS.size() or not node.tabs.has(node.get("active")): return false
		for tool: Variant in node.tabs:
			if not tool is String or tool not in TOOLS or seen.has(tool) or (tool == "score" and node.tabs.size() != 1): return false
			seen.append(tool)
		return true
	return node.size() == 4 and node.get("axis") in ["x", "y"] and numeric(node.get("ratio"), 0.05, 0.95) and valid_tree(node.get("a"), seen, depth + 1) and valid_tree(node.get("b"), seen, depth + 1)

static func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 7 or value.get("version") != 1 or not value.get("flip") is bool: return false
	if not value.get("spaces") is Array or value.spaces.size() < 3 or value.spaces.size() > 3 + MAX_COPIES: return false
	if not numeric(value.get("current"), 0, value.spaces.size() - 1) or int(value.current) != value.current: return false
	for key: String in ["portrait", "landscape", "desktop"]:
		var settings: Variant = value.get(key)
		if not settings is Dictionary or settings.size() != 3 or not numeric(settings.get("ratio"), 0.1, 0.9): return false
		if settings.get("edge") not in ["", "left", "right", "bottom", "top"] or settings.get("side") not in ["", "left", "right", "bottom", "top"]: return false
	for i: int in value.spaces.size():
		var item: Variant = value.spaces[i]
		if not item is Dictionary or item.size() != 7 or not numeric(item.get("base"), 0, 2) or int(item.base) != item.base or (i < 3 and item.base != i): return false
		if not item.get("name") is String or item.name.length() > 24 or (i < 3 and not item.name.is_empty()): return false
		if not numeric(item.get("zoom"), 0.5, 2.0) or not numeric(item.get("linked_zoom"), 0.5, 2.0): return false
		if not item.get("order") is Array or item.order.size() != TOOLS.size() - 1 or not item.order.has(item.get("phone")): return false
		for tool: String in TOOLS:
			if tool != "score" and not item.order.has(tool): return false
		var seen: Array = []
		if not valid_tree(item.get("tree"), seen) or not seen.has("score"): return false
	return true

func decode(raw: String) -> bool:
	if raw.is_empty(): return true
	if raw.length() > MAX_BYTES: return false
	var parser: JSON = JSON.new()
	if parser.parse(raw) != OK or not valid(parser.data): return false
	data = parser.data
	data.current = int(data.current)
	data.version = int(data.version)
	for item: Dictionary in data.spaces: item.base = int(item.base)
	return true

func encode() -> String:
	if not valid(data): return ""
	var raw: String = JSON.stringify(data)
	return raw if raw.length() <= MAX_BYTES else ""
