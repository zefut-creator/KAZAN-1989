extends CharacterBody2D

@export var move_speed: float = 155.0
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

func _draw() -> void:
	# Рома: пиксельный силуэт в тёмной милицейской одежде.
	# Тень и ботинки.
	draw_rect(Rect2(-12, 12, 25, 6), Color("#111315", 0.65))
	draw_rect(Rect2(-8, 6, 6, 12), Color("#25292d"))
	draw_rect(Rect2(2, 6, 6, 12), Color("#25292d"))
	draw_rect(Rect2(-10, 15, 9, 4), Color("#111315"))
	draw_rect(Rect2(1, 15, 9, 4), Color("#111315"))
	# Пальто и плечи.
	draw_rect(Rect2(-9, -7, 18, 17), Color("#35434b"))
	draw_rect(Rect2(-12, -5, 4, 12), Color("#29363e"))
	draw_rect(Rect2(8, -5, 4, 12), Color("#29363e"))
	draw_rect(Rect2(-7, -5, 14, 3), Color("#53616a"))
	draw_rect(Rect2(-2, -5, 4, 14), Color("#202b32"))
	# Ремень и кобура как часть формы, без детализации оружия.
	draw_rect(Rect2(-8, 7, 16, 2), Color("#1b2024"))
	draw_rect(Rect2(7, 1, 4, 7), Color("#25292b"))
	# Голова, волосы и фуражка.
	draw_rect(Rect2(-6, -16, 12, 10), Color("#c29470"))
	draw_rect(Rect2(-7, -19, 14, 5), Color("#272729"))
	draw_rect(Rect2(-9, -16, 18, 3), Color("#343538"))
	draw_rect(Rect2(-4, -13, 2, 2), Color("#292321"))
	draw_rect(Rect2(3, -13, 2, 2), Color("#292321"))
	# Красный пиксельный знак на плече.
	draw_rect(Rect2(-10, -3, 3, 3), Color("#b33c35"))
