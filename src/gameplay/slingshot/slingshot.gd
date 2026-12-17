extends Node2D

@export var sling: Node2D
@export var mouse_area: Area2D
@export var connecting_line: Line2D

const MAX_RADIUS = 400
const SLING_INDEX = 1

var is_pulling = false
var mouse_offset = Vector2.ZERO
var origin = Vector2.ZERO


func _ready() -> void:
	mouse_area.input_event.connect(_input_event)
	origin = sling.global_position
	connecting_line.add_point(sling.global_position)
	connecting_line.add_point(sling.global_position)


func _process(_delta: float) -> void:
	if not is_pulling:
		return

	if not Input.is_action_pressed("left_click"):
		is_pulling = false
		sling.global_position = origin
		connecting_line.set_point_position(SLING_INDEX, origin)
		return

	var mouse_position = get_global_mouse_position()
	var origin_to_mouse = mouse_position - origin

	if origin_to_mouse.length() > MAX_RADIUS:
		sling.global_position = origin + (origin_to_mouse.normalized() * MAX_RADIUS) - mouse_offset
	else:
		sling.global_position = mouse_position - mouse_offset

	connecting_line.set_point_position(SLING_INDEX, sling.global_position)


func _input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventMouseButton and event.is_action_pressed("left_click"):
		mouse_offset = get_global_mouse_position() - sling.global_position
		is_pulling = true
