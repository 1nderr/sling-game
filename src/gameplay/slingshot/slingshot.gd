extends Node2D

@export var sling: Node2D
@export var mouse_area: Area2D
@export var connecting_line: Line2D

const MAX_RADIUS = 200
const SLING_INDEX = 1

var grabbed = false
var mouse_offset = Vector2.ZERO
var origin = Vector2.ZERO


func _ready() -> void:
	mouse_area.input_event.connect(_on_mouse_area_input_event)
	origin = sling.position
	connecting_line.add_point(sling.position)
	connecting_line.add_point(sling.position)


func _process(_delta: float) -> void:
	_update_connecting_line()

	if not grabbed:
		return

	if not Input.is_action_pressed("left_click"):
		_reset()
		return

	_follow_mouse()


func _follow_mouse() -> void:
	var mouse_position = get_local_mouse_position() - mouse_offset
	var origin_to_mouse = mouse_position - origin

	if origin_to_mouse.length() > MAX_RADIUS:
		sling.position = origin + (origin_to_mouse.normalized() * MAX_RADIUS)
	else:
		sling.position = mouse_position


func _update_connecting_line() -> void:
	connecting_line.set_point_position(SLING_INDEX, sling.position)


func _reset() -> void:
	grabbed = false
	sling.position = origin


func _on_mouse_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventMouseButton and event.is_action_pressed("left_click"):
		mouse_offset = get_global_mouse_position() - sling.global_position
		grabbed = true
