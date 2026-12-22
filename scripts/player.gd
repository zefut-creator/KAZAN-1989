extends CharacterBody2D

@export var move_speed: float = 300.0
var touch_direction := Vector2.ZERO
var facing := Vector2.DOWN
var sprite: Sprite2D

func _physics_process(_delta: float) -> void:
	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard_direction if keyboard_direction.length() > 0.1 else touch_direction
	if direction.length() > 0.1:
		facing = direction
		if is_instance_valid(sprite):
			sprite.flip_h = direction.x < -0.1
			sprite.position.y = -1 if int(Time.get_ticks_msec() / 120) % 2 == 0 else 0
	else:
		if is_instance_valid(sprite):
			sprite.position.y = 0
	velocity = direction.normalized() * move_speed
	move_and_slide()
	position.x = clamp(position.x, 26.0, 934.0)
	position.y = clamp(position.y, 28.0, 512.0)

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/roma.svg")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
