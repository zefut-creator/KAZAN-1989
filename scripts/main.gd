extends Node2D

const PlayerScene = preload("res://scenes/player.tscn")
const NPC_POSITION := Vector2(535, 270)

var player: CharacterBody2D
var info_label: Label
var dialogue_label: Label
var interact_button: Button
var near_npc := false
var dialogue_step := 0

const INK := Color("#17191d")
const NIGHT := Color("#202329")
const CONCRETE := Color("#68645b")
const CONCRETE_LIGHT := Color("#898174")
const RED := Color("#b83b35")
const CREAM := Color("#e8d9b9")

func _ready() -> void:
	_build_world()
	player = PlayerScene.instantiate()
	player.position = Vector2(480, 310)
	add_child(player)
	_build_hud()
	_build_touch_controls()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	near_npc = player.global_position.distance_to(NPC_POSITION) < 72
	interact_button.visible = near_npc
	if near_npc and dialogue_label.text == "":
		dialogue_label.text = "E  /  ПОГОВОРИТЬ"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and event.keycode == KEY_E):
		_interact()

func _build_world() -> void:
	queue_redraw()

func _draw() -> void:
	# Казанский двор: вид сверху, крупный пиксельный рисунок.
	draw_rect(Rect2(0, 0, 960, 540), Color("#24272b"))
	# Асфальт и его потёртая фактура.
	draw_rect(Rect2(0, 0, 960, 540), Color("#3c4142"))
	for i in range(95):
		var x := float((i * 137 + 29) % 950)
		var y := float((i * 83 + 17) % 530)
		draw_rect(Rect2(x, y, 3 + (i % 4), 2), Color("#515451", 0.55))
	# Верхняя полоса домов и нижний проезд.
	_draw_building(Rect2(24, 20, 360, 126), Color("#77756b"), true)
	_draw_building(Rect2(576, 20, 360, 126), Color("#6c706c"), true)
	_draw_building(Rect2(24, 394, 360, 122), Color("#777168"), true)
	_draw_building(Rect2(576, 394, 360, 122), Color("#77756b"), true)
	# Дорожки и двор.
	draw_rect(Rect2(0, 158, 960, 10), Color("#25292b"))
	draw_rect(Rect2(0, 374, 960, 12), Color("#25292b"))
	draw_rect(Rect2(0, 168, 960, 205), Color("#555650"))
	draw_rect(Rect2(0, 168, 960, 7), Color("#858174"))
	draw_rect(Rect2(0, 365, 960, 8), Color("#858174"))
	# Трещины, пятна и плитка.
	for i in range(34):
		var x := float((i * 71 + 13) % 940)
		var y := float(180 + ((i * 43 + 9) % 170))
		draw_rect(Rect2(x, y, 7 + (i % 5) * 2, 2), Color("#77756a", 0.45))
	for x in range(35, 950, 48):
		draw_line(Vector2(x, 169), Vector2(x, 181), Color("#77736a", 0.55), 1)
	# Центральная площадка и дорожка к подъезду.
	draw_rect(Rect2(320, 204, 320, 130), Color("#66645b"))
	draw_rect(Rect2(326, 210, 308, 118), Color("#777267"))
	for x in range(336, 635, 32):
		draw_line(Vector2(x, 212), Vector2(x, 326), Color("#625f57", 0.65), 1)
	for y in range(220, 329, 27):
		draw_line(Vector2(328, y), Vector2(632, y), Color("#625f57", 0.65), 1)
	# Подъезды с козырьками.
	_draw_entrance(Vector2(455, 145))
	_draw_entrance(Vector2(455, 394))
	# Скамейки, урны, мусорные баки.
	_draw_bench(Vector2(355, 246))
	_draw_bench(Vector2(595, 300))
	_draw_bin(Vector2(270, 292))
	_draw_bin(Vector2(690, 220))
	# Старые машины во дворе.
	_draw_car(Vector2(115, 248), Color("#8a3c35"), false)
	_draw_car(Vector2(790, 298), Color("#777d75"), true)
	# Фонари и лужи.
	_draw_lamp(Vector2(220, 187))
	_draw_lamp(Vector2(735, 350))
	_draw_puddle(Vector2(420, 350))
	_draw_puddle(Vector2(850, 190))
	# Пиксельные кусты у домов.
	_draw_bush(Vector2(80, 178))
	_draw_bush(Vector2(870, 178))
	_draw_bush(Vector2(80, 365))
	_draw_bush(Vector2(870, 365))
	# Дворник.
	_draw_person(NPC_POSITION, Color("#53614c"), Color("#332d28"))
	# Верхняя рамка сцены.
	draw_rect(Rect2(0, 0, 960, 5), RED)
	draw_rect(Rect2(0, 535, 960, 5), INK)

func _draw_building(r: Rect2, wall: Color, has_windows: bool) -> void:
	draw_rect(Rect2(r.position + Vector2(5, 7), r.size), Color("#17191b", 0.55))
	draw_rect(r, wall)
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 9), Color("#a59b83"))
	draw_rect(Rect2(r.position.x, r.position.y + 9, r.size.x, 5), Color("#4a4b49"))
	if has_windows:
		for row in range(2):
			for col in range(6):
				var wx := r.position.x + 18 + col * 55
				var wy := r.position.y + 25 + row * 43
				draw_rect(Rect2(wx, wy, 29, 22), Color("#343b40"))
				draw_rect(Rect2(wx + 3, wy + 3, 10, 15), Color("#b18c5c") if (col + row) % 4 == 0 else Color("#59676b"))
				draw_rect(Rect2(wx + 16, wy + 3, 10, 15), Color("#59676b"))
				draw_rect(Rect2(wx - 2, wy + 20, 33, 3), Color("#393c3c"))
	# Facade seams and worn patches.
	for col in range(1, 6):
		draw_rect(Rect2(r.position.x + col * 55, r.position.y + 12, 2, r.size.y - 16), Color("#555650", 0.35))

func _draw_entrance(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 36, pos.y - 8, 72, 28), Color("#3a3a37"))
	draw_rect(Rect2(pos.x - 29, pos.y - 4, 58, 23), Color("#a69b82"))
	draw_rect(Rect2(pos.x - 19, pos.y, 38, 19), Color("#282d31"))
	draw_rect(Rect2(pos.x - 14, pos.y + 3, 28, 16), Color("#59636a"))
	draw_rect(Rect2(pos.x + 8, pos.y + 8, 3, 3), Color("#d6b36d"))
	draw_rect(Rect2(pos.x - 40, pos.y + 20, 80, 5), Color("#393a37"))

func _draw_bench(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 23, pos.y + 8, 46, 5), Color("#242322"))
	draw_rect(Rect2(pos.x - 21, pos.y, 42, 7), Color("#78533a"))
	draw_rect(Rect2(pos.x - 21, pos.y + 8, 42, 4), Color("#4c392d"))
	draw_rect(Rect2(pos.x - 16, pos.y + 11, 4, 12), Color("#282a29"))
	draw_rect(Rect2(pos.x + 12, pos.y + 11, 4, 12), Color("#282a29"))

func _draw_bin(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 12, pos.y - 2, 25, 27), Color("#292d2c"))
	draw_rect(Rect2(pos.x - 10, pos.y, 21, 22), Color("#52605b"))
	draw_rect(Rect2(pos.x - 14, pos.y - 5, 29, 5), Color("#343a38"))
	draw_rect(Rect2(pos.x - 7, pos.y + 5, 2, 13), Color("#343b38"))
	draw_rect(Rect2(pos.x + 4, pos.y + 5, 2, 13), Color("#343b38"))

func _draw_car(pos: Vector2, paint: Color, vertical: bool) -> void:
	if vertical:
		draw_rect(Rect2(pos.x - 25, pos.y - 42, 50, 88), Color("#202326"))
		draw_rect(Rect2(pos.x - 22, pos.y - 39, 44, 82), paint)
		draw_rect(Rect2(pos.x - 18, pos.y - 27, 36, 27), Color("#343f43"))
		draw_rect(Rect2(pos.x - 17, pos.y + 5, 34, 24), Color("#424e51"))
		draw_rect(Rect2(pos.x - 18, pos.y - 31, 36, 4), Color("#b7a58a"))
		draw_rect(Rect2(pos.x - 23, pos.y - 27, 4, 13), Color("#1a1b1c"))
		draw_rect(Rect2(pos.x + 19, pos.y - 27, 4, 13), Color("#1a1b1c"))
		draw_rect(Rect2(pos.x - 19, pos.y + 35, 9, 5), Color("#d5c18d"))
		draw_rect(Rect2(pos.x + 10, pos.y + 35, 9, 5), Color("#d5c18d"))
	else:
		draw_rect(Rect2(pos.x - 48, pos.y - 22, 96, 44), Color("#202326"))
		draw_rect(Rect2(pos.x - 45, pos.y - 19, 90, 38), paint)
		draw_rect(Rect2(pos.x - 22, pos.y - 15, 43, 30), Color("#343f43"))
		draw_rect(Rect2(pos.x - 19, pos.y - 12, 17, 24), Color("#68777a"))
		draw_rect(Rect2(pos.x + 3, pos.y - 12, 15, 24), Color("#59696b"))
		draw_rect(Rect2(pos.x - 44, pos.y - 16, 4, 10), Color("#d7c18d"))
		draw_rect(Rect2(pos.x + 40, pos.y - 16, 4, 10), Color("#d7c18d"))
		draw_rect(Rect2(pos.x - 44, pos.y + 7, 4, 9), Color("#a33c35"))
		draw_rect(Rect2(pos.x + 40, pos.y + 7, 4, 9), Color("#a33c35"))
	# Wheels.
	if vertical:
		for yy in [-28, 22]:
			draw_rect(Rect2(pos.x - 28, pos.y + yy, 6, 15), INK)
			draw_rect(Rect2(pos.x + 22, pos.y + yy, 6, 15), INK)
	else:
		for xx in [-31, 25]:
			draw_rect(Rect2(pos.x + xx, pos.y - 25, 15, 6), INK)
			draw_rect(Rect2(pos.x + xx, pos.y + 19, 15, 6), INK)

func _draw_lamp(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 2, pos.y - 2, 4, 27), Color("#242729"))
	draw_rect(Rect2(pos.x - 6, pos.y - 7, 12, 7), Color("#d2ad68"))
	draw_rect(Rect2(pos.x - 11, pos.y - 11, 22, 3), Color("#e2bf7b", 0.35))

func _draw_puddle(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 22, pos.y, 42, 7), Color("#343f45"))
	draw_rect(Rect2(pos.x - 15, pos.y - 3, 28, 3), Color("#657177", 0.65))
	draw_rect(Rect2(pos.x - 5, pos.y + 3, 18, 2), Color("#8a8c7e", 0.45))

func _draw_bush(pos: Vector2) -> void:
	for p in [Vector2(-13, 0), Vector2(-5, -7), Vector2(4, -4), Vector2(12, 2), Vector2(0, 5)]:
		draw_rect(Rect2(pos + p, Vector2(12, 10)), Color("#303e35"))
	draw_rect(Rect2(pos + Vector2(-5, -5), Vector2(14, 7)), Color("#536047"))

func _draw_person(pos: Vector2, coat: Color, cap: Color) -> void:
	draw_rect(Rect2(pos.x - 11, pos.y + 11, 23, 7), Color("#202123", 0.6))
	# ноги и обувь
	draw_rect(Rect2(pos.x - 7, pos.y + 4, 5, 12), Color("#292b2d"))
	draw_rect(Rect2(pos.x + 2, pos.y + 4, 5, 12), Color("#292b2d"))
	draw_rect(Rect2(pos.x - 9, pos.y + 13, 8, 4), INK)
	draw_rect(Rect2(pos.x + 1, pos.y + 13, 8, 4), INK)
	# пальто, руки, голова и шапка
	draw_rect(Rect2(pos.x - 9, pos.y - 5, 18, 14), coat)
	draw_rect(Rect2(pos.x - 12, pos.y - 3, 4, 12), coat.darkened(0.2))
	draw_rect(Rect2(pos.x + 8, pos.y - 3, 4, 12), coat.darkened(0.2))
	draw_rect(Rect2(pos.x - 6, pos.y - 14, 12, 9), Color("#b98d6c"))
	draw_rect(Rect2(pos.x - 8, pos.y - 17, 16, 5), cap)
	draw_rect(Rect2(pos.x - 5, pos.y - 19, 10, 3), cap.lightened(0.12))

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color("#111418")
	panel.position = Vector2(14, 13)
	panel.size = Vector2(330, 66)
	layer.add_child(panel)
	var stripe := ColorRect.new()
	stripe.color = RED
	stripe.position = Vector2(14, 13)
	stripe.size = Vector2(5, 66)
	layer.add_child(stripe)
	info_label = Label.new()
	info_label.position = Vector2(29, 20)
	info_label.text = "КАЗАНЬ / 1989     ДЕНЬ 01\nКВАРТАЛ  •  СОВЕТСКИЙ РАЙОН"
	info_label.add_theme_color_override("font_color", CREAM)
	info_label.add_theme_font_size_override("font_size", 15)
	layer.add_child(info_label)
	dialogue_label = Label.new()
	dialogue_label.position = Vector2(270, 440)
	dialogue_label.size = Vector2(420, 70)
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.add_theme_color_override("font_color", CREAM)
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
	_style_button(interact_button)
	root.add_child(interact_button)

func _style_button(button: Button) -> void:
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#24282d", 0.94)
	normal.border_color = RED
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(0)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color("#6e302e")
	pressed.border_color = Color("#e36b55")
	pressed.set_border_width_all(2)
	pressed.set_corner_radius_all(0)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover", normal)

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
	_style_button(button)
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
		dialogue_label.text = "ДВОРНИК: Ты новенький из участка?\nС утра тут опять шумели..."
	elif dialogue_step == 2:
		dialogue_label.text = "ДВОРНИК: Поищи у третьего подъезда.\nТам соседка кое-что видела."
	else:
		dialogue_label.text = "ДВОРНИК: Больше мне добавить нечего."
