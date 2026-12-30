# SPDX-License-Identifier: Apache-2.0
class_name StudioDivider
extends Control

var desk: Control
var split: Dictionary
var axis: int
var reverse: bool
var bounds: Rect2
var dragging: bool = false

func setup(surface: Control, node: Dictionary, direction: int, mirrored: bool) -> void:
	desk = surface
	split = node
	axis = direction
	reverse = mirrored
	focus_mode = FOCUS_ALL
	mouse_default_cursor_shape = CURSOR_HSIZE if axis == 0 else CURSOR_VSIZE
	accessibility_name = tr("ST_RESIZE")
	tooltip_text = accessibility_name
	for change: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited]: change.connect(queue_redraw)

func _draw() -> void:
	var delta: Vector2 = Vector2(0, 20) if axis == 0 else Vector2(20, 0)
	var hot: bool = has_focus() or get_local_mouse_position().is_equal_approx(get_local_mouse_position().clamp(Vector2.ZERO, size))
	draw_line(size / 2 - delta, size / 2 + delta, StudioUI.MINT if hot else Color("657e94"), 3, true)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if dragging: desk.model.checkpoint()
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		var amount: float = (get_global_mouse_position()[axis] - bounds.position[axis]) / bounds.size[axis]
		desk.resize_split(split, 1.0 - amount if reverse else amount)
		accept_event()
	elif event is InputEventKey and event.pressed and event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		var forward: bool = event.keycode in [KEY_RIGHT, KEY_DOWN]
		if not event.echo: desk.model.checkpoint()
		desk.resize_split(split, split.ratio + (0.03 if forward != reverse else -0.03))
		accept_event()
