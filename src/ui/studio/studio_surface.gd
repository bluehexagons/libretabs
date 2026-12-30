# SPDX-License-Identifier: Apache-2.0
class_name StudioSurface
extends StudioUI

const GAP: float = 9.0
var model: StudioLayout = StudioLayout.new()
var profile: String = "desktop"
var edge: String = "bottom"
var mirrored: bool = false
var folded: bool = false
var focused: bool = false
var guide_mode: int = 0
var selected: String = "score"
var editing: bool = false
var diagram: bool = false
var moving: String = ""
var dial_mode: int = 0
var second: int = -1
var linked_view: String = ""
var mix_snapshot: Array = []
var solo: int = -1
var board: Control
var chrome: StudioChrome
var guide: StudioGuide
var panels: Dictionary = {}
var dividers: Array[Control] = []
var split_data: Array[Dictionary] = []
var view: Dictionary = {}
var area: Rect2
var modal: Control
var popover: Panel
var choices: VBoxContainer
var modal_focus: Control
var dirty: bool = false
var last_signature: Array = []
var edit: StudioArrange
var edge_origin: Vector2
var saving: Timer
var held_pitch: int = -1

func setup(owner_app: Control) -> void:
	app = owner_app
	name = "Studio"
	hide()
	app.add_child(self)
	app.move_child(self, app.menu_overlay.get_index())
	fill(self)
	clip_contents = true
	saving = Timer.new()
	saving.one_shot = true
	saving.wait_time = 0.25
	saving.timeout.connect(save)
	add_child(saving)
	board = Control.new()
	add_child(board)
	fill(board)
	guide = StudioGuide.new()
	guide.app = app
	guide.desk = self
	add_child(guide)
	guide.hide()
	modal = Control.new()
	add_child(modal)
	fill(modal)
	modal.hide()
	modal.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed: close_popup())
	if app.persist_preferences and not app.host.load_studio(model): app.set_status.call_deferred("SETTINGS_RECOVERY")
	resized.connect(request_build)

func save() -> void:
	if app.persist_preferences and not editing and not app.host.save_studio(model): app.set_status("STORAGE_SESSION")

func changed() -> void:
	if not editing: save()
	request_build()

func sync() -> void:
	var use: bool = app.interface_id == "studio" and not app.tv_active and not app.capture_active
	if use != visible:
		if not use:
			if editing: finish_edit(true)
			close_popup()
			guide.end_audition()
			park()
			app.score_frame.reparent(app.paper, false)
			app.score_frame.custom_minimum_size = Vector2(240, 100)
			app.score_frame.dense = app.tv_active
			app.score_frame.zoom = app.tv_zoom
			app.score_frame.music_lines = app.tv_music_layout.lines if app.tv_active else app.music_layout.lines
			app.score_frame.show()
			app.score_frame.theme = null
			app.score_frame.score.studio = false
			app.score_frame.score.guide = false
			app.score_frame.score.invalidate()
			app.score_frame.arrange()
			app.root_box.visible = not app.capture_active
		visible = use
		if use:
			app.root_box.hide()
			app.score_frame.score.studio = true
			app.score_frame.custom_minimum_size = Vector2.ZERO
			request_build()
	if use:
		app.root_box.hide()
		app.backdrop.hide()
		if app.menu_overlay.visible: close_popup()
		if signature() != last_signature: request_build()

func signature() -> Array:
	return [size, app.song, app.part, app.handedness, app.theme.default_font_size, app.font_style, app.appearance_mode, app.active_preset, app.score.mode, app.score.follow_pages, app.live.visible, app.song_shelf.visible, str(app.notation_rows), str(app.music_layout), app.shape_cues, app.reduced_motion, app.arrangement_picker.selected]

func request_build() -> void:
	if dirty: return
	dirty = true
	rebuild.call_deferred()

func park() -> void:
	if is_ancestor_of(app.score_frame): app.score_frame.reparent(self, false)
	for item: Control in [app.live, app.song_shelf]:
		if is_ancestor_of(item): item.reparent(app.panel, false)
	if is_instance_valid(edit): edit.cancel_drag()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BAR)

func rebuild() -> void:
	dirty = false
	if not visible or app.song == null or size.x <= 0 or size.y <= 0: return
	var focus: Control = get_viewport().gui_get_focus_owner()
	var previous: String = focus.accessibility_name if focus != null and is_ancestor_of(focus) else ""
	close_popup()
	park()
	erase_children(board)
	panels.clear()
	dividers.clear()
	split_data.clear()
	last_signature = signature()
	mirrored = app.handedness == "left"
	unit = clampf(app.theme.default_font_size / 20.0, 1.0, 1.65)
	profile = "desktop"
	if size.x < 700 or size.y < 510: profile = "landscape" if size.x > size.y else "portrait"
	edge = model.data[profile].edge
	if edge.is_empty(): edge = app.handedness if profile == "landscape" else app.control_position
	if profile == "portrait" and edge in ["left", "right"]: edge = "bottom"
	var side: bool = edge in ["left", "right"]
	var bar_h: float = (46 if profile != "desktop" else 58) + roundf((unit - 1) * 18)
	var dock_h: float = (68 if profile == "desktop" else 56) + roundf((unit - 1) * 14)
	var dock_w: float = 76 if size.y > 500 else 62
	var dock_rect: Rect2 = Rect2(0, size.y - dock_h, size.x, dock_h)
	area = Rect2(0, bar_h, size.x, size.y - bar_h)
	if editing:
		area = area.grow_individual(-5, -6, -5, -64)
	elif side:
		dock_rect = Rect2(0 if edge == "left" else size.x - dock_w, bar_h, dock_w, area.size.y)
		area.size.x -= dock_w
		if edge == "left": area.position.x += dock_w
	else:
		area.size.y -= dock_h
		if edge == "top":
			dock_rect.position.y = bar_h
			area.position.y += dock_h
	chrome = StudioChrome.new()
	chrome.app = app
	chrome.desk = self
	chrome.unit = unit
	board.add_child(chrome)
	chrome.mouse_filter = MOUSE_FILTER_IGNORE
	fill(chrome)
	if not editing: chrome.build(bar_h, dock_rect, side)
	if guide_mode == 2 and (app.live.visible or app.song_shelf.visible) and guide.visible and not guide.get_meta("reopened", false):
		guide_mode = 1
		guide.end_audition()
	var expanded: bool = guide_mode == 2 and not editing
	guide.visible = guide_mode != 0 and not editing
	if guide.visible:
		var across: bool = profile == "landscape"
		var extent: float = minf(area.size.y * 0.55, 322 * unit) if expanded else 44
		var rect: Rect2 = area
		if across and expanded:
			rect.size.x = area.size.x * 0.47
			area.size.x -= rect.size.x
			if mirrored: area.position.x += rect.size.x
			else: rect.position.x = area.end.x
		else:
			area.size.y -= extent
			rect.size.y = extent
			if edge == "top": area.position.y += extent
			else: rect.position.y = area.end.y
		fit(guide, rect.grow(-4))
		guide.unit = unit
		guide.build()
	if not editing:
		for item: Control in [app.live, app.song_shelf]:
			var tray: ScrollContainer = ScrollContainer.new()
			board.add_child(tray)
			var height: float = minf(area.size.y * 0.5, item.get_combined_minimum_size().y + 8) if item.visible and not expanded else 0.0
			area.size.y -= height
			fit(tray, Rect2(area.position.x, area.end.y, area.size.x, height))
			item.reparent(tray, false)
			item.size_flags_horizontal = SIZE_EXPAND_FILL
	var minimum: Vector2 = minimum_for(model.tree())
	folded = profile != "desktop" or minimum.x > area.size.x or minimum.y > area.size.y
	view = model.tree()
	if (focused or expanded) and not editing: view = StudioLayout.leaf("score")
	elif folded and not (editing and diagram): view = compact_tree()
	if StudioLayout.find(view, selected).is_empty(): selected = "score"
	if editing and not StudioLayout.find(view, selected).is_empty(): StudioLayout.find(view, selected).active = selected
	app.score_frame.visible = not (editing and diagram)
	layout_node(view, area, true)
	if editing:
		edit = StudioArrange.new()
		edit.app = app
		edit.desk = self
		edit.unit = unit
		board.add_child(edit)
		fill(edit)
		edit.mouse_filter = MOUSE_FILTER_IGNORE
		edit.build(bar_h)
	else: edit = null
	if not previous.is_empty(): restore_focus(board, previous)
	if not app.menu_overlay.visible and get_viewport().gui_get_focus_owner() == null and not editing: chrome.play.grab_focus()

func restore_focus(parent: Control, caption: String) -> bool:
	for item: Node in parent.get_children():
		if not item is Control or not item.visible: continue
		if item.focus_mode == FOCUS_ALL and item.accessibility_name == caption:
			item.grab_focus()
			return true
		if restore_focus(item, caption): return true
	return false

func compact_tree() -> Dictionary:
	var tabs: Array = model.phone_tabs()
	if tabs.is_empty(): return StudioLayout.leaf("score")
	var pref: Dictionary = model.data[profile]
	var across: bool = area.size.x > area.size.y
	var side: String = pref.side
	if across and side not in ["left", "right"]: side = app.handedness
	if not across and side not in ["top", "bottom"]: side = "top" if edge == "top" else "bottom"
	var first: bool = side in ["top", "left"]
	var active: String = model.current().phone
	var group: Dictionary = {"tabs": tabs, "active": active if active in tabs else tabs.front()}
	var music: Dictionary = StudioLayout.leaf("score")
	var ratio: float = pref.ratio
	var root: Dictionary = StudioLayout.split("x" if across else "y", 1.0 - ratio if first else ratio, group if first else music, music if first else group)
	root["compact"] = true
	return root

func minimum_for(node: Dictionary) -> Vector2:
	if editing and diagram: return Vector2(40, 36)
	if node.has("tabs"):
		var music: bool = node.active in ["score", "linked"]
		return Vector2(310 if music else 232, 226 if music else (156 if node.active == "tracks" else 209)) * minf(unit, 1.3)
	var a: Vector2 = minimum_for(node.a)
	var b: Vector2 = minimum_for(node.b)
	return Vector2(a.x + b.x + GAP, maxf(a.y, b.y)) if node.axis == "x" else Vector2(maxf(a.x, b.x), a.y + b.y + GAP)

func layout_node(node: Dictionary, rect: Rect2, create: bool) -> void:
	if node.has("tabs"):
		var tool: String = node.active
		var panel: StudioPanel
		if create:
			panel = StudioPanel.new()
			panel.name = tool
			panel.app = app
			panel.desk = self
			panel.unit = unit
			board.add_child(panel)
			panels[tool] = panel
		else: panel = panels[tool]
		fit(panel, rect)
		if create: panel.build(node)
		return
	var axis: int = 0 if node.axis == "x" else 1
	var reverse: bool = axis == 0 and mirrored and not node.has("compact")
	var length: float = maxf(1, rect.size[axis] - GAP)
	var low: float = minimum_for(node.a)[axis]
	var high: float = length - minimum_for(node.b)[axis]
	if high < low or node.has("compact"):
		low = minf(0.38 * length, 192 if axis == 0 else 150)
		high = length - low
	var a_size: float = roundf(clampf(length * node.ratio, low, high))
	var first: Rect2 = rect
	var last: Rect2 = rect
	first.size[axis] = a_size
	last.size[axis] = length - a_size
	if reverse: first.position[axis] += length - a_size + GAP
	else: last.position[axis] += a_size + GAP
	layout_node(node.a, first, create)
	layout_node(node.b, last, create)
	var index: int = dividers.size() if create else int(node_index(node))
	if create:
		var handle: StudioDivider = StudioDivider.new()
		board.add_child(handle)
		handle.setup(self, node, axis, reverse)
		dividers.append(handle)
		split_data.append(node)
	var divider: StudioDivider = dividers[index]
	divider.bounds = rect
	var slot: Rect2 = rect
	slot.position[axis] += (length - a_size if reverse else a_size) - 3
	slot.size[axis] = GAP + 6
	fit(divider, slot)

func node_index(node: Dictionary) -> int:
	for i: int in split_data.size():
		if is_same(split_data[i], node): return i
	return -1

func resize_split(node: Dictionary, value: float) -> void:
	node.ratio = clampf(value, 0.06, 0.94)
	if node.has("compact"):
		node.ratio = clampf(node.ratio, 0.15, 0.85)
		model.data[profile].ratio = node.ratio if node.a.active == "score" else 1.0 - node.ratio
	layout_node(view, area, false)
	if editing: edit.update_buttons()
	else: saving.start()

func activate_tab(node: Dictionary, tool: String) -> void:
	model.checkpoint()
	if folded and not diagram: model.current().phone = tool
	else: node.active = tool
	selected = tool
	changed()

func switch_space(index: int) -> void:
	if index < 0 or index >= model.data.spaces.size(): return
	model.data.current = index
	guide_mode = 0
	guide.end_audition()
	focused = false
	selected = "score"
	changed()

func space_title(index: int) -> String:
	return tr(["ST_READ", "ST_PRACTICE", "ST_PARTS"][index]) if index < 3 else model.data.spaces[index].name

func choose_hand() -> void:
	var next: int = 1 if mirrored else 0
	app.handedness_picker.select(next)
	app.handedness_picker.item_selected.emit(next)

# Both the toolbar and the settings picker change the same hand preference.
# Mirror a manually chosen side even if the player keeps tools opposite Play.
func mirror_placement() -> void:
	for key: String in ["landscape", "desktop"]:
		var pref: Dictionary = model.data[key]
		if key == "desktop" and pref.edge == "" and app.control_position in ["left", "right"]:
			pref.edge = app.control_position
		for field: String in ["edge", "side"]:
			if pref[field] in ["left", "right"]:
				pref[field] = "right" if pref[field] == "left" else "left"
	changed()

func dock_at(value: String) -> void:
	if profile == "portrait" and value in ["left", "right"]: return
	model.data[profile].edge = value
	changed()

func toggle_focus() -> void:
	focused = not focused
	show_guide(0)

func show_guide(mode: int) -> void:
	guide.set_meta("reopened", mode == 2 and (app.live.visible or app.song_shelf.visible))
	if mode != 2: guide.end_audition()
	guide_mode = mode
	request_build()

func arrange(tool: String = "score") -> void:
	model.begin()
	editing = true
	focused = false
	selected = tool
	diagram = false
	request_build()

func finish_edit(cancel: bool) -> void:
	editing = false
	moving = ""
	diagram = false
	model.finish(cancel)
	changed()

func part_changed(index: int) -> void:
	if app.importer != null or index == app.part: return
	guide.end_audition()
	var playing: bool = app.audio.playing_practice
	var tick: float = app.source_tick
	if second == index: second = app.part
	app.part_picker.select(index)
	app.select_part(index)
	app.source_tick = tick
	app.update_position()
	if playing: app.start(false)
	request_build()

func solo_part(index: int) -> void:
	if solo == -1: mix_snapshot = app.muted.duplicate()
	solo = -1 if solo == index else index
	for i: int in app.song.parts.size():
		app.set_part_enabled(i, i == solo if solo >= 0 else i not in mix_snapshot)
	if solo == -1: mix_snapshot.clear()

func sound(pitch: int) -> void:
	if pitch < 0 or pitch > 127: return
	if held_pitch >= 0: app.audio.live_off({"id": "studio"})
	held_pitch = pitch
	app.audio.live_on({"pitch": pitch, "id": "studio", "velocity": 98})
	get_tree().create_timer(0.6).timeout.connect(release_reference.bind(pitch))

func release_reference(pitch: int) -> void:
	if pitch == held_pitch:
		app.audio.live_off({"id": "studio"})
		held_pitch = -1

func open_menu(anchor: Control) -> void:
	close_popup()
	modal_focus = anchor
	modal.show()
	popover = backdrop(modal, HEAD, 8, EDGE)
	popover.mouse_filter = MOUSE_FILTER_STOP
	popover.size = Vector2(minf(size.x - 16, 252 * unit), minf(size.y - 16, 400))
	var scroller: ScrollContainer = ScrollContainer.new()
	popover.add_child(scroller)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.follow_focus = true
	fill(scroller, 6)
	choices = VBoxContainer.new()
	stretch(choices)
	scroller.add_child(choices)
	position_popup.call_deferred(popover)

func position_popup(panel: Panel) -> void:
	if not is_instance_valid(panel) or popover != panel or not is_instance_valid(modal_focus): return
	panel.size.y = minf(size.y - 16, choices.get_combined_minimum_size().y + 14)
	var anchor: Rect2 = modal_focus.get_global_rect()
	var y: float = anchor.end.y + 4
	if y + panel.size.y > size.y: y = anchor.position.y - panel.size.y - 4
	panel.position = Vector2(clampf(anchor.position.x, 8, size.x - panel.size.x - 8), clampf(y, 8, size.y - panel.size.y - 8))
	if choices.get_child_count(): choices.get_child(0).grab_focus()

func choice(caption: String, callback: Callable, icon: String = "", active: bool = false) -> Button:
	var item: Button = action(choices, caption, icon, func() -> void:
		close_popup()
		callback.call(), "on" if active else "")
	item.alignment = HORIZONTAL_ALIGNMENT_LEFT
	item.custom_minimum_size.y = 42
	trim(item)
	return item

func close_popup() -> void:
	if not modal.visible: return
	modal.hide()
	erase_children(modal)
	if is_instance_valid(modal_focus) and modal_focus.is_visible_in_tree(): modal_focus.grab_focus()
	popover = null

func tool_menu(anchor: Control, tool: String) -> void:
	open_menu(anchor)
	choice(tr("ST_ARRANGE"), arrange.bind(tool), "INTERFACE_STUDIO")
	if tool in ["score", "linked"]:
		for key: String in ["SCORE_VIEW", "LAYOUTS", "SCORE_ROWS", "HELP", "DETAILS", "TV_VIEW", "PRINT"]:
			choice(tr(key), app.toggle_drawer.bind(key), key)
		choice(tr("FULLSCREEN"), app.toggle_fullscreen, "FULLSCREEN")
	else:
		for other: String in StudioLayout.TOOLS:
			if other in [tool, "score"]: continue
			choice(tool_name(other), replace_tool.bind(tool, other), ICONS[other])
		choice(tr("ST_REMOVE"), remove_tool.bind(tool), "ST_REMOVE")

func replace_tool(tool: String, other: String) -> void:
	model.replace(tool, other)
	changed()

func remove_tool(tool: String) -> void:
	model.remove(tool)
	changed()

func handle_key(event: InputEventKey) -> bool:
	if modal.visible:
		if event.keycode == KEY_ESCAPE: close_popup()
		elif event.keycode == KEY_TAB:
			var index: int = choices.get_children().find(get_viewport().gui_get_focus_owner())
			choices.get_child(posmod(index + (-1 if event.shift_pressed else 1), choices.get_child_count())).grab_focus()
		else: return false
		return true
	if event.echo or event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return false
	var focus: Control = get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit: return false
	if focus is StudioDivider and event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: return false
	if event.keycode == KEY_ESCAPE:
		if editing: finish_edit(true)
		elif guide_mode: show_guide(0)
		elif focused: toggle_focus()
		else: return false
		return true
	# A phone's full layout has placeholders, with no playable controls.
	if editing and event.keycode == KEY_SPACE and is_instance_valid(edit):
		edit.toggle_play()
		return true
	# Shift keeps the existing playable computer-keyboard map intact.
	if event.keycode == KEY_SLASH:
		if event.shift_pressed: show_guide(0 if guide_mode == 2 else 2)
		else: app.toggle_drawer("SONG_MENU")
		return true
	if not editing and event.keycode >= KEY_1 and event.keycode <= KEY_5:
		switch_space(event.keycode - KEY_1)
		return true
	if not event.shift_pressed: return false
	if editing:
		if event.keycode == KEY_T: edit.turn(false)
		elif event.keycode == KEY_A: finish_edit(false)
		else: return false
	elif event.keycode == KEY_A: arrange()
	elif event.keycode == KEY_F: toggle_focus()
	elif event.keycode == KEY_H: choose_hand()
	elif event.keycode == KEY_D: chrome.dock_menu()
	else: return false
	return true

func _process(_delta: float) -> void:
	if not visible or not app.song or app.importer != null: return
	if signature() != last_signature:
		if last_signature.size() > 1 and app.song != last_signature[1]:
			second = -1
			solo = -1
			mix_snapshot.clear()
			guide.reset_session()
		request_build()
	if dirty or not is_instance_valid(chrome): return
	if not editing: chrome.update()
	if guide.visible: guide.update()
	for pane: StudioPanel in panels.values(): pane.update()

func note_at(part: int, tick: float) -> Dictionary:
	for note: Dictionary in app.song.notes:
		if note.start > tick: break
		if note.part == part and tick < note.end: return note
	return {}
