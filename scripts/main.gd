extends Node2D

const PlayerScene = preload("res://scenes/player.tscn")
const NPC_POSITION := Vector2(535, 270)

var player: CharacterBody2D
var info_label: Label
var dialogue_label: Label
var interact_button: Button
var near_npc := false
var dialogue_step := 0

func _ready() -> void:
	_build_world()
	player = PlayerScene.instantiate()
	player.position = Vector2(480, 270)
	add_child(player)
	_build_hud()
	_build_touch_controls()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	near_npc = player.global_position.distance_to(NPC_POSITION) < 62
	interact_button.visible = near_npc
	if near_npc and dialogue_label.text == "":
		dialogue_label.text = "Нажми E или ПОГОВОРИТЬ"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and event.keycode == KEY_E):
		_interact()

func _build_world() -> void:
	queue_redraw()

func _draw() -> void:
	# Временный двор: позже заменим на пиксельные тайлы и спрайты.
	draw_rect(Rect2(0, 0, 960, 540), Color("#55534c"))
	draw_rect(Rect2(28, 28, 904, 484), Color("#777166"))
	draw_rect(Rect2(48, 48, 250, 105), Color("#777b78"))
	draw_rect(Rect2(662, 48, 250, 105), Color("#777b78"))
	draw_rect(Rect2(48, 387, 250, 105), Color("#777b78"))
	draw_rect(Rect2(662, 387, 250, 105), Color("#777b78"))
	draw_rect(Rect2(298, 175, 364, 18), Color("#aaa18e"))
	draw_rect(Rect2(298, 347, 364, 18), Color("#aaa18e"))
	draw_rect(Rect2(471, 153, 18, 234), Color("#aaa18e"))
	for point in [Vector2(370, 245), Vector2(590, 295)]:
		draw_rect(Rect2(point, Vector2(42, 8)), Color("#443b32"))
	draw_rect(Rect2(0, 0, 960, 18), Color("#292a2a"))
	draw_rect(Rect2(0, 522, 960, 18), Color("#292a2a"))
	# Дворник у подъезда — первый NPC.
	draw_circle(NPC_POSITION + Vector2(0, 3), 11, Color("#29221d"))
	draw_rect(Rect2(NPC_POSITION + Vector2(-7, -13), Vector2(14, 22)), Color("#59634f"))
	draw_circle(NPC_POSITION + Vector2(0, -17), 7, Color("#c5a17e"))
	draw_rect(Rect2(NPC_POSITION + Vector2(-7, -24), Vector2(14, 5)), Color("#39332d"))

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
	dialogue_label = Label.new()
	dialogue_label.position = Vector2(300, 430)
	dialogue_label.size = Vector2(360, 60)
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.add_theme_color_override("font_color", Color("#fff0cf"))
	dialogue_label.add_theme_font_size_override("font_size", 17)
	layer.add_child(dialogue_label)

func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TouchControls"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	_add_direction_button(root, "▲", Vector2(88, -166), Vector2.UP)
	_add_direction_button(root, "◀", Vector2(18, -96), Vector2.LEFT)
	_add_direction_button(root, "▼", Vector2(88, -96), Vector2.DOWN)
	_add_direction_button(root, "▶", Vector2(158, -96), Vector2.RIGHT)
	interact_button = Button.new()
	interact_button.text = "ПОГОВОРИТЬ"
	interact_button.size = Vector2(150, 62)
	interact_button.anchor_left = 1.0
	interact_button.anchor_right = 1.0
	interact_button.anchor_top = 1.0
	interact_button.anchor_bottom = 1.0
	interact_button.offset_left = -178
	interact_button.offset_right = -18
	interact_button.offset_top = -100
	interact_button.offset_bottom = -28
	interact_button.visible = false
	interact_button.pressed.connect(_interact)
	root.add_child(interact_button)

func _add_direction_button(root: Control, caption: String, offset: Vector2, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(64, 64)
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 64
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 64
	button.add_theme_font_size_override("font_size", 24)
	button.button_down.connect(_set_touch_direction.bind(direction))
	button.button_up.connect(_clear_touch_direction)
	root.add_child(button)

func _set_touch_direction(direction: Vector2) -> void:
	if is_instance_valid(player):
		player.touch_direction = direction

func _clear_touch_direction() -> void:
	if is_instance_valid(player):
		player.touch_direction = Vector2.ZERO

func _interact() -> void:
	if not near_npc:
		return
	dialogue_step += 1
	if dialogue_step == 1:
		dialogue_label.text = "Дворник: Ты новенький из участка?\nС утра тут опять шумели..."
	elif dialogue_step == 2:
		dialogue_label.text = "Дворник: Поищи у третьего подъезда.\nТам соседка кое-что видела."
	else:
		dialogue_label.text = "Дворник: Больше мне добавить нечего."
