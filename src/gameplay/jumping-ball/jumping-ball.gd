class_name JumpingBall extends CharacterBody2D

@export var sling: Node2D
@export var connecting_line: Line2D

const MAX_RADIUS = 300
const SLING_INDEX = 1

var _grabbed = false
var _mouse_offset = Vector2.ZERO
var _origin = Vector2.ZERO


func _ready() -> void:
	_origin = sling.position
	connecting_line.add_point(sling.position)
	connecting_line.add_point(sling.position)


func _process(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 100 * delta)
	move_and_slide()
	_update_connecting_line()

	if not _grabbed and Input.is_action_pressed("left_click"):
		_mouse_offset = get_global_mouse_position() - sling.global_position
		_grabbed = true
	elif _grabbed and Input.is_action_just_released("left_click"):
		velocity = _origin - sling.position
		_reset()
	elif _grabbed:
		_follow_mouse()


func _follow_mouse() -> void:
	var mouse_position = get_local_mouse_position() - _mouse_offset
	var origin_to_mouse = mouse_position - _origin

	if origin_to_mouse.length() > MAX_RADIUS:
		sling.position = _origin + (origin_to_mouse.normalized() * MAX_RADIUS)
	else:
		sling.position = mouse_position


func _update_connecting_line() -> void:
	connecting_line.set_point_position(SLING_INDEX, sling.position)


func _reset() -> void:
	_grabbed = false
	sling.position = _origin
