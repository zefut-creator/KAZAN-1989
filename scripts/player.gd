extends CharacterBody2D

@export var move_speed: float = 270.0
@export var sprint_speed: float = 405.0
@export var acceleration: float = 1900.0
@export var friction: float = 2300.0

const OUTLINE := Color("#171820")
const COAT := Color("#334b59")
const COAT_LIGHT := Color("#536c77")
const SKIN := Color("#c18d6d")
const HAIR := Color("#24242a")
const BOOT := Color("#171a20")

var touch_direction := Vector2.ZERO
var facing := Vector2.DOWN
var walk_time := 0.0
var sprint_held := false
var stamina := 100.0
var moving := false
var sprinting := false

func set_sprinting(value: bool) -> void:
	sprint_held = value

func _physics_process(delta: float) -> void:
	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard_direction if keyboard_direction.length() > 0.1 else touch_direction
	sprinting = (sprint_held or Input.is_key_pressed(KEY_SHIFT)) and direction.length() > 0.1 and stamina > 1.0
	var current_speed := sprint_speed if sprinting else move_speed
	if sprinting:
		stamina = maxf(0.0, stamina - 34.0 * delta)
	else:
		stamina = minf(100.0, stamina + 22.0 * delta)
	moving = direction.length() > 0.1
	if moving:
		facing = direction.normalized()
		velocity = velocity.move_toward(direction.normalized() * current_speed, acceleration * delta)
		walk_time += delta * (17.0 if sprinting else 11.0)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()
	position.x = clamp(position.x, 26.0, 934.0)
	position.y = clamp(position.y, 28.0, 512.0)
	queue_redraw()

func _px(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw() -> void:
	var step := sin(walk_time) if moving else 0.0
	var bob := absf(step) * (1.4 if sprinting else 0.7)
	# Hard-edged ground shadow and animated feet.
	draw_set_transform(Vector2(0, 14), 0.0, Vector2(1.5, 0.48))
	draw_circle(Vector2.ZERO, 8.0, Color(0.02, 0.025, 0.04, 0.58))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var leg_a := step * 2.2
	var leg_b := -step * 2.2
	_px(-7 + leg_a, 7 + bob, 5, 8, OUTLINE)
	_px(-6 + leg_a, 8 + bob, 4, 6, Color("#34343a"))
	_px(2 + leg_b, 7 + bob, 5, 8, OUTLINE)
	_px(3 + leg_b, 8 + bob, 4, 6, Color("#34343a"))
	_px(-8 + leg_a, 13 + bob, 7, 3, BOOT)
	_px(1 + leg_b, 13 + bob, 8, 3, BOOT)
	# Long dark-blue militia coat, shoulder silhouette and belt.
	_px(-10, -8 + bob, 20, 18, OUTLINE)
	_px(-9, -7 + bob, 18, 16, COAT)
	_px(-11, -5 + bob, 4, 11, OUTLINE)
	_px(7, -5 + bob, 4, 11, OUTLINE)
	_px(-9, -4 + bob, 3, 8, COAT_LIGHT)
	_px(6, -4 + bob, 3, 8, Color("#263b49"))
	_px(-7, -7 + bob, 14, 3, COAT_LIGHT)
	_px(-2, -6 + bob, 4, 13, Color("#1e303b"))
	_px(-8, 4 + bob, 16, 2, Color("#bd9a68"))
	_px(-2, -2 + bob, 4, 4, Color("#d1b17b"))
	# Neck, face and hair/cap.
	_px(-4, -13 + bob, 8, 6, SKIN)
	_px(-7, -22 + bob, 14, 12, OUTLINE)
	_px(-6, -21 + bob, 12, 10, SKIN)
	_px(-7, -23 + bob, 14, 5, HAIR)
	_px(-8, -21 + bob, 3, 7, HAIR)
	_px(5, -21 + bob, 3, 7, HAIR)
	_px(-5, -18 + bob, 2, 2, Color("#28211f"))
	_px(3, -18 + bob, 2, 2, Color("#28211f"))
	_px(-3, -13 + bob, 6, 1, Color("#855a4c"))
	# Militia cap, tiny badge and pixel highlights.
	_px(-8, -26 + bob, 16, 5, OUTLINE)
	_px(-6, -25 + bob, 12, 3, Color("#283743"))
	_px(-2, -24 + bob, 4, 2, Color("#d7b36f"))
	_px(-8, -3 + bob, 2, 5, Color("#71818a"))
	_px(6, -2 + bob, 2, 4, Color("#71818a"))
	# Sprint streaks and stamina meter.
	if sprinting and moving:
		for i in range(3):
			_px(-15 - i * 3, -2 + i * 4, 3, 1, Color("#c7b69c", 0.55 - i * 0.12))
	_px(-10, -34, 20, 3, Color("#101116"))
	_px(-9, -33, 18, 1, Color("#514b43"))
	_px(-9, -33, 18.0 * stamina / 100.0, 1, Color("#d4a45e") if stamina > 25.0 else Color("#c94b45"))
