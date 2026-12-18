class_name Ball extends CharacterBody2D

var _is_held = false


func _physics_process(_delta: float) -> void:
	if _is_held:
		return
	move_and_slide()


func shoot(v: Vector2) -> void:
	_is_held = false
	velocity = v * 2


func catch() -> void:
	_is_held = true
	velocity = Vector2.ZERO
