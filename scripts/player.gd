extends CharacterBody2D

@export var move_speed: float = 300.0
var touch_direction := Vector2.ZERO
var facing := Vector2.DOWN

func _physics_process(_delta: float) -> void:
	var keyboard_direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := keyboard_direction if keyboard_direction.length() > 0.1 else touch_direction
	if direction.length() > 0.1:
		facing = direction
	velocity = direction.normalized() * move_speed
	move_and_slide()
	queue_redraw()

func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/roma.svg")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
