extends CharacterBody2D

@export var move_speed: float = 270.0
@export var sprint_speed: float = 405.0
@export var acceleration: float = 1900.0
@export var friction: float = 2300.0

var touch_direction := Vector2.ZERO
var facing := Vector2.DOWN
var sprite: Sprite2D
var walk_time := 0.0
var base_sprite_y := -2.0
var sprint_held := false
var stamina := 100.0

func _ready() -> void:
	y_sort_enabled = true
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/roma.svg")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = Vector2(0, base_sprite_y)
	add_child(sprite)

func set_sprinting(value: bool) -> void:
	sprint_held = value

func _physics_process(delta: float) -> void:
	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard_direction if keyboard_direction.length() > 0.1 else touch_direction
	var wants_sprint := (sprint_held or Input.is_key_pressed(KEY_SHIFT)) and direction.length() > 0.1 and stamina > 1.0
	var current_speed := sprint_speed if wants_sprint else move_speed
	if wants_sprint:
		stamina = maxf(0.0, stamina - 34.0 * delta)
	else:
		stamina = minf(100.0, stamina + 22.0 * delta)
	if direction.length() > 0.1:
		facing = direction.normalized()
		velocity = velocity.move_toward(direction.normalized() * current_speed, acceleration * delta)
		walk_time += delta * (15.0 if wants_sprint else 10.0)
		sprite.position.y = base_sprite_y + sin(walk_time) * (2.0 if wants_sprint else 1.2)
		sprite.rotation = sin(walk_time * 0.5) * (0.045 if wants_sprint else 0.02)
		sprite.flip_h = direction.x < -0.1
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		sprite.position.y = move_toward(sprite.position.y, base_sprite_y, 10.0 * delta)
		sprite.rotation = move_toward(sprite.rotation, 0.0, 0.2 * delta)
	move_and_slide()
	position.x = clamp(position.x, 26.0, 934.0)
	position.y = clamp(position.y, 28.0, 512.0)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(0, 15), 0.0, Vector2(1.4, 0.45))
	draw_circle(Vector2.ZERO, 8.0, Color(0.03, 0.04, 0.05, 0.48))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(-10, -31, 20, 3), Color("#17191c"))
	draw_rect(Rect2(-9, -30, 18, 1), Color("#514b43"))
	draw_rect(Rect2(-9, -30, 18.0 * stamina / 100.0, 1), Color("#d4a45e") if stamina > 25.0 else Color("#c94b45"))
