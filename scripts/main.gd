extends Node2D

const PlayerScene = preload("res://scenes/player.tscn")

var player: CharacterBody2D
var info_label: Label

func _ready() -> void:
	_build_world()
	player = PlayerScene.instantiate()
	player.position = Vector2(480, 270)
	add_child(player)
	_build_hud()

func _build_world() -> void:
	queue_redraw()

func _draw() -> void:
	# Temporary courtyard layout; final pixel-art tiles will replace this.
	draw_rect(Rect2(0, 0, 960, 540), Color("#55534c"))
	draw_rect(Rect2(28, 28, 904, 484), Color("#777166"))
	# Apartment blocks
	draw_rect(Rect2(48, 48, 250, 105), Color("#777b78"))
	draw_rect(Rect2(662, 48, 250, 105), Color("#777b78"))
	draw_rect(Rect2(48, 387, 250, 105), Color("#777b78"))
	draw_rect(Rect2(662, 387, 250, 105), Color("#777b78"))
	# Courtyard paths
	draw_rect(Rect2(298, 175, 364, 18), Color("#aaa18e"))
	draw_rect(Rect2(298, 347, 364, 18), Color("#aaa18e"))
	draw_rect(Rect2(471, 153, 18, 234), Color("#aaa18e"))
	# Benches and yard details
	for point in [Vector2(370, 245), Vector2(590, 295)]:
		draw_rect(Rect2(point, Vector2(42, 8)), Color("#443b32"))
	# Street edge
	draw_rect(Rect2(0, 0, 960, 18), Color("#292a2a"))
	draw_rect(Rect2(0, 522, 960, 18), Color("#292a2a"))

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0.06, 0.07, 0.07, 0.88)
	panel.position = Vector2(16, 16)
	panel.size = Vector2(340, 58)
	layer.add_child(panel)
	info_label = Label.new()
	info_label.position = Vector2(28, 24)
	info_label.text = "КАЗАНЬ • 1989     ДЕНЬ 1\nДвор жилого дома"
	info_label.add_theme_color_override("font_color", Color("#e5dfce"))
	info_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(info_label)
