# SPDX-License-Identifier: Apache-2.0
class_name StudioArrange
extends StudioUI

var desk: Control
var handles: Dictionary = {}
var start: Vector2
var source: String = ""
var destination: String = ""
var drop: String = ""
var drag: bool = false
var phone: bool
var command: Button
var undo: Button
var redo: Button
var scrolling: ScrollContainer

func build(height: float) -> void:
	phone = desk.folded and not desk.diagram
	var row: BoxContainer = box(self)
	fit(row, Rect2(4, 4, size.x - 8, height - 8))
	var big: bool = size.x / unit > 694
	action(row, tr("ST_CANCEL") if big else "", "SETTINGS_CANCEL", desk.finish_edit.bind(true), "", tr("ST_CANCEL"))
	if big:
		var title: Label = label(row, tr("ST_TURN_HEADER") % desk.space_title(desk.model.data.current), 17, INK, true)
		trim(title)
		stretch(title)
	else: spring(row)
	undo = action(row, "", "RESET_SETTINGS", history.bind(false), "dim", tr("ST_UNDO"))
	redo = action(row, "", "ST_REDO", history.bind(true), "dim", tr("ST_REDO"))
	if not phone: action(row, tr("ST_ALL") if big else "", "RESET_SETTINGS", turn.bind(true), "button", tr("ST_ALL"))
	if size.x > 410: action(row, tr("ST_RESET") if big else "", "PAGE_FOLLOW", reset, "button", tr("ST_RESET"))
	action(row, "", "PAUSE" if app.audio.playing_practice else "PLAY", toggle_play, "strong", tr("PLAY"))
	action(row, tr("ST_DONE"), "", desk.finish_edit.bind(false), "play")
	for key: String in desk.panels:
		var pane: Control = desk.panels[key]
		var cover: Panel = backdrop(self, Color(BAR, 0.58), 5, MINT if key == desk.selected else EDGE)
		cover.mouse_filter = MOUSE_FILTER_STOP
		cover.mouse_default_cursor_shape = CURSOR_MOVE
		var button: Button = action(cover, tool_name(key), ICONS[key], select.bind(key), "on" if key == desk.selected else "button")
		button.mouse_filter = MOUSE_FILTER_IGNORE
		button.focus_mode = FOCUS_ALL
		trim(button, 24)
		handles[key] = {"cover": cover, "button": button, "pane": pane}
		cover.gui_input.connect(pointer.bind(key))
	var footer: Panel = backdrop(self, HEAD)
	fit(footer, Rect2(0, size.y - 58, size.x, 58))
	scrolling = ScrollContainer.new()
	footer.add_child(scrolling)
	fill(scrolling, 4)
	scrolling.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scrolling.follow_focus = true
	var actions: BoxContainer = box(scrolling)
	if desk.moving != "":
		label(actions, tr("ST_TARGET"), 16, MINT)
		action(actions, tr("ST_CANCEL"), "", move.bind(""), "button")
	elif phone:
		command = action(actions, tr("ST_SIDE"), "", position_menu, "button")
		action(actions, tr("ST_ADD") if size.x >= 360 else "", "NUMBER_MORE", choose.bind("phone"), "button", tr("ST_ADD"))
		action(actions, tr("ST_FULL"), "INTERFACE_STUDIO", show_diagram, "on")
		if desk.selected != "score":
			action(actions, tr("ST_EARLIER"), "PREVIOUS", reorder.bind(-1), "button")
			action(actions, tr("ST_LATER"), "NEXT", reorder.bind(1), "button")
			action(actions, tr("ST_REMOVE"), "ST_REMOVE", remove, "button")
	else:
		if desk.folded: action(actions, tr("ST_PHONE"), "", show_diagram, "on")
		var options: Dictionary = {"CHANGE": "INTERFACE", "SPLIT_X": "ST_SPLIT_X", "SPLIT_Y": "ST_SPLIT_Y", "ADD_TAB": "ST_FOLDER", "TURN": "RESET_SETTINGS", "SWAP": "ST_SWAP", "MOVE": "ST_MOVE", "REMOVE": "ST_REMOVE"}
		for id: String in options:
			var callback: Callable = choose.bind(id)
			match id:
				"TURN": callback = turn.bind(false)
				"MOVE", "SWAP": callback = move.bind(id)
				"REMOVE": callback = remove
			var item: Button = action(actions, tr("ST_" + id), options[id], callback, "button")
			if command == null: command = item
			item.disabled = (desk.selected == "score" and id in ["REMOVE", "ADD_TAB", "CHANGE"]) or (desk.panels.size() == 1 and id in ["TURN", "MOVE", "SWAP"])
			stretch(item)
	update_buttons()

func update_buttons() -> void:
	undo.disabled = desk.model.undo_stack.is_empty()
	redo.disabled = desk.model.redo_stack.is_empty()
	for key: String in handles:
		var entry: Dictionary = handles[key]
		var rect: Rect2 = entry.pane.get_rect()
		fit(entry.cover, rect)
		var extent: Vector2 = Vector2(minf(154, rect.size.x - 6), minf(46, rect.size.y - 4))
		fit(entry.button, Rect2((rect.size - extent) / 2, extent))
		entry.cover.clip_contents = true

func toggle_play() -> void:
	app.toggle_play()
	desk.request_build()

func history(forward: bool) -> void:
	desk.model.restore(forward)
	desk.moving = ""
	desk.request_build()

func reset() -> void:
	desk.model.reset()
	desk.selected = "score"
	desk.request_build()

func turn(all: bool) -> void:
	desk.model.turn("" if all else desk.selected, desk.mirrored)
	desk.request_build()

func show_diagram() -> void:
	desk.diagram = not desk.diagram
	desk.request_build()

func move(mode: String) -> void:
	desk.moving = mode
	desk.request_build()

func position_menu() -> void:
	desk.open_menu(command)
	var across: bool = desk.area.size.x > desk.area.size.y
	for side: String in (["left", "right"] if across else ["top", "bottom"]):
		desk.choice(tr("ST_" + side.to_upper()), position_tools.bind(side), "ST_" + side.to_upper())

func position_tools(side: String) -> void:
	desk.model.checkpoint()
	desk.model.data[desk.profile].side = side
	desk.request_build()

func reorder(step: int) -> void:
	var order: Array = desk.model.current().order
	var tabs: Array = desk.model.phone_tabs()
	var old: int = tabs.find(desk.selected)
	if old < 0: return
	desk.model.checkpoint()
	var target: String = tabs[posmod(old + step, tabs.size())]
	var index: int = order.find(target)
	order.erase(desk.selected)
	order.insert(index, desk.selected)
	desk.request_build()

func choose(mode: String) -> void:
	desk.open_menu(command)
	for key: String in StudioLayout.TOOLS:
		if key == "score" or key == desk.selected: continue
		if mode != "CHANGE" and key in StudioLayout.tools(desk.model.tree()): continue
		desk.choice(tool_name(key), add.bind(mode, key), ICONS[key])
	if phone:
		for key: String in desk.model.phone_tabs():
			desk.choice(tool_name(key), select.bind(key), ICONS[key], key == desk.selected)
	if desk.choices.get_child_count() == 0: desk.choice(tr("ST_ALL_USED"), desk.close_popup)

func add(mode: String, key: String) -> void:
	if mode == "CHANGE": desk.model.replace(desk.selected, key)
	elif mode == "phone":
		var tabs: Array = desk.model.phone_tabs()
		desk.model.place(key, "score" if tabs.is_empty() else tabs.front(), "bottom" if tabs.is_empty() else "tab")
	else:
		var edge: String = "tab" if mode == "ADD_TAB" else ("bottom" if mode == "SPLIT_Y" else ("left" if desk.mirrored else "right"))
		desk.model.place(key, desk.selected, edge)
	desk.selected = key
	desk.request_build()

func remove() -> void:
	desk.model.remove(desk.selected)
	desk.selected = "score"
	desk.request_build()

func select(key: String) -> void:
	if key != desk.selected and desk.moving == "SWAP":
		desk.model.replace(desk.selected, key)
		desk.moving = ""
	elif key != desk.selected and desk.moving == "MOVE":
		desk.open_menu(handles[key].button)
		for side: String in ["left", "right", "top", "bottom", "tab"]:
			if side == "tab" and "score" in [key, desk.selected]: continue
			desk.choice(tr("ST_ADD_TAB" if side == "tab" else "ST_" + side.to_upper()), place.bind(desk.selected, key, side))
		return
	else:
		desk.selected = key
		if phone and key != "score": desk.model.current().phone = key
	desk.request_build()

func place(key: String, target: String, side: String) -> void:
	if desk.mirrored and side in ["left", "right"]: side = "right" if side == "left" else "left"
	desk.model.place(key, target, side)
	desk.moving = ""
	desk.selected = key
	desk.request_build()

func cancel_drag() -> void:
	drag = false
	source = ""
	destination = ""
	queue_redraw()

func pointer(event: InputEvent, key: String) -> void:
	var point: Vector2 = get_local_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			start = point
			source = key
		else:
			if drag and destination != "": place(source, destination, drop)
			elif not drag: select(key)
			cancel_drag()
	elif event is InputEventMouseMotion and source == key and not phone and start.distance_to(point) > 8:
		drag = true
		destination = ""
		for target: String in handles:
			var rect: Rect2 = handles[target].pane.get_rect()
			if target == source or not rect.has_point(point): continue
			destination = target
			var local: Vector2 = (point - rect.position) / rect.size
			var distances: Array = [local.x, 1 - local.x, local.y, 1 - local.y]
			drop = ["left", "right", "top", "bottom"][distances.find(distances.min())]
			if distances.min() > 0.25 and "score" not in [source, target]: drop = "tab"
		queue_redraw()

func _draw() -> void:
	if not drag: return
	if destination != "":
		var rect: Rect2 = handles[destination].pane.get_rect()
		if drop != "tab":
			var axis: int = 0 if drop in ["left", "right"] else 1
			rect.size[axis] *= 0.5
			if drop in ["bottom", "right"]: rect.position[axis] += rect.size[axis]
		draw_rect(rect, Color(MINT, 0.35))
		draw_rect(rect, MINT, false, 3)
	draw_string(font(true), get_local_mouse_position(), tool_name(source), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
