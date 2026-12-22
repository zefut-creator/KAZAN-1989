extends Node2D

@export_enum("janitor", "neighbor", "contact") var character_type: String = "janitor"

var anim_time := 0.0

func _process(delta: float) -> void:
	anim_time += delta
	queue_redraw()

func _px(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw() -> void:
	var bob := sin(anim_time * 2.0 + position.x * 0.02) * 0.65
	var blink := sin(anim_time * 0.9 + position.x) > 0.985
	var skin := Color("#bd8d6d")
	var outline := Color("#17171f")
	var coat := Color("#53604a")
	var coat_light := Color("#788064")
	var hair := Color("#29252a")
	var legs := sin(anim_time * 1.7) * 0.35
	if character_type == "neighbor":
		coat = Color("#82464d")
		coat_light = Color("#ad6266")
		hair = Color("#35262c")
	elif character_type == "contact":
		coat = Color("#303744")
		coat_light = Color("#59616d")
		hair = Color("#171a22")
	# Ground shadow, feet and trouser legs.
	draw_set_transform(Vector2(0, 14), 0.0, Vector2(1.45, 0.42))
	draw_circle(Vector2.ZERO, 9.0, Color(0.02, 0.025, 0.04, 0.58))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_px(-7 + legs, 8 + bob, 5, 8, outline)
	_px(-6 + legs, 9 + bob, 4, 6, Color("#353039"))
	_px(2 - legs, 8 + bob, 5, 8, outline)
	_px(3 - legs, 9 + bob, 4, 6, Color("#353039"))
	_px(-8 + legs, 14 + bob, 7, 3, Color("#171820"))
	_px(1 - legs, 14 + bob, 8, 3, Color("#171820"))
	# Coat silhouette, sleeves and folds.
	_px(-11, -9 + bob, 22, 20, outline)
	_px(-9, -8 + bob, 18, 17, coat)
	_px(-12, -5 + bob, 5, 12, outline)
	_px(7, -5 + bob, 5, 12, outline)
	_px(-9, -5 + bob, 3, 8, coat_light)
	_px(6, -5 + bob, 3, 8, coat_light.darkened(0.18))
	_px(-7, -8 + bob, 14, 3, coat_light)
	_px(-2, -6 + bob, 4, 14, coat.darkened(0.25))
	_px(-8, 5 + bob, 16, 2, Color("#b89a6c"))
	_px(-2, -2 + bob, 4, 4, Color("#d1b27b"))
	# Neck and head.
	_px(-4, -14 + bob, 8, 7, skin)
	_px(-8, -24 + bob, 16, 13, outline)
	_px(-7, -23 + bob, 14, 11, skin)
	_px(-8, -25 + bob, 16, 5, hair)
	_px(-9, -23 + bob, 3, 8, hair)
	_px(6, -23 + bob, 3, 8, hair)
	if character_type == "neighbor":
		_px(-9, -26 + bob, 18, 6, hair)
		_px(-10, -22 + bob, 4, 11, hair)
		_px(6, -22 + bob, 4, 11, hair)
		_px(-8, -16 + bob, 3, 8, Color("#4b303b"))
		_px(6, -16 + bob, 3, 8, Color("#4b303b"))
	elif character_type == "contact":
		_px(-9, -27 + bob, 18, 5, hair)
		_px(-10, -25 + bob, 20, 4, Color("#252c37"))
		_px(-11, -23 + bob, 22, 3, Color("#252c37"))
		_px(-4, -14 + bob, 8, 3, Color("#9c4652"))
		_px(-2, -11 + bob, 4, 8, Color("#b65b5e"))
	else:
		_px(-10, -27 + bob, 20, 5, Color("#343a35"))
		_px(-11, -24 + bob, 22, 4, Color("#55594f"))
		_px(-2, -23 + bob, 4, 2, Color("#d2b878"))
	# Face pixels and tiny eye blink.
	if not blink:
		_px(-5, -19 + bob, 2, 2, Color("#28201e"))
		_px(3, -19 + bob, 2, 2, Color("#28201e"))
	_px(-3, -14 + bob, 6, 1, Color("#80574b"))
	# Small coat details.
	_px(-8, -3 + bob, 2, 5, coat_light)
	_px(6, -3 + bob, 2, 5, coat_light)
	_px(4, 0 + bob, 2, 2, Color("#d1b77a"))
