extends CharacterBody2D

@export var move_speed: float = 155.0
var touch_direction := Vector2.ZERO

func _physics_process(_delta: float) -> void:
	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard_direction if keyboard_direction.length() > 0.1 else touch_direction
	velocity = direction.normalized() * move_speed
	move_and_slide()
	queue_redraw()

func _draw() -> void:
	# Временный спрайт Ромы; позже заменим пиксельной анимацией.
	draw_circle(Vector2(0, 2), 9.0, Color("#202020"))
	draw_rect(Rect2(-6, -8, 12, 13), Color("#343f4a"))
	draw_rect(Rect2(-5, -11, 10, 6), Color("#b7a58b"))
	draw_rect(Rect2(-4, -13, 8, 3), Color("#3c3029"))
