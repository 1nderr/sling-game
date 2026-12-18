class_name Slingshot extends Node2D

# TODO
# Use a separate area for ball detection
# Add a catch function that takes in a ball
# Update catch function name on ball
# If two ball detection areas cross, then then not grabbed one should call catch on
# the other one and set its ball reference to null

@export var sling: Node2D
@export var mouse_area: Area2D
@export var connecting_line: Line2D

const MIN_RADIUS = 100
const MAX_RADIUS = 300
const SLING_INDEX = 1

var grabbed = false
var mouse_offset = Vector2.ZERO
var origin = Vector2.ZERO
var ball: Ball
var cooldown_timer: Timer
var _is_min = false


func _ready() -> void:
	mouse_area.input_event.connect(_on_mouse_area_input_event)
	mouse_area.body_entered.connect(_on_body_entered)

	origin = sling.position
	connecting_line.add_point(sling.position)
	connecting_line.add_point(sling.position)

	cooldown_timer = Timer.new()
	cooldown_timer.wait_time = 1
	cooldown_timer.autostart = false
	cooldown_timer.timeout.connect(_on_cooldown_timer_timeout)
	add_child(cooldown_timer)


func _process(_delta: float) -> void:
	_update_connecting_line()

	if ball:
		_position_ball()

	if not grabbed:
		return

	if not Input.is_action_pressed("left_click"):
		if ball and _is_min:
			_shoot_ball()
		_reset()
		return

	_follow_mouse()


func _follow_mouse() -> void:
	var mouse_position = get_local_mouse_position() - mouse_offset
	var origin_to_mouse = mouse_position - origin
	_is_min = origin_to_mouse.length() > MIN_RADIUS

	if origin_to_mouse.length() > MAX_RADIUS:
		sling.position = origin + (origin_to_mouse.normalized() * MAX_RADIUS)
	else:
		sling.position = mouse_position


func _update_connecting_line() -> void:
	connecting_line.set_point_position(SLING_INDEX, sling.position)


func _position_ball() -> void:
	if not ball:
		return
	ball.global_position = sling.global_position


func _shoot_ball() -> void:
	ball.global_position = to_global(origin)
	ball.shoot(origin - sling.position)
	ball = null
	mouse_area.set_deferred("monitoring", false)
	cooldown_timer.start()


func _reset() -> void:
	grabbed = false
	sling.position = origin


func _on_mouse_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int):
	if event is InputEventMouseButton and event.is_action_pressed("left_click"):
		mouse_offset = get_global_mouse_position() - sling.global_position
		grabbed = true


func _on_body_entered(body: Node2D) -> void:
	if body is Ball:
		ball = body
		ball.catch()


func _on_cooldown_timer_timeout() -> void:
	mouse_area.set_deferred("monitoring", true)
