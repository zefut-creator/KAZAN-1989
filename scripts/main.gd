extends Node2D

const PlayerScene = preload("res://scenes/player.tscn")
const JANITOR := Vector2(535, 270)
const NEIGHBOR := Vector2(690, 260)
const CLUE := Vector2(455, 150)

const INK := Color("#101116")
const RED := Color("#e04443")
const CREAM := Color("#f2e8d0")
const MUTED := Color("#b5aa9a")
const CYAN := Color("#4e9a9a")

var player: CharacterBody2D
var objective_label: Label
var dialogue_panel: Panel
var speaker_label: Label
var dialogue_label: Label
var action_button: Button
var intro_layer: ColorRect
var intro_canvas: CanvasLayer
var intro_title: Label
var intro_text: Label
var intro_button: Button
var near_target := ""
var dialogue_lines: Array[String] = []
var dialogue_index := 0
var dialogue_active := false
var mission_stage := 0
var clue_found := false
var mission_finished := false
var dialogue_result := ""
var world_time := 0.0

func _ready() -> void:
	scale = Vector2(0.5, 0.5)
	_build_world()
	player = PlayerScene.instantiate()
	player.position = Vector2(480, 315)
	add_child(player)
	_build_hud()
	_build_touch_controls()
	_show_intro()

func _process(delta: float) -> void:
	world_time += delta
	queue_redraw()
	if not is_instance_valid(player) or intro_layer != null:
		return
	_update_near_target()

func _update_near_target() -> void:
	near_target = ""
	if dialogue_active:
		action_button.visible = true
		action_button.text = "ДАЛЕЕ"
		return
	var best := 99999.0
	var janitor_dist := player.global_position.distance_to(JANITOR)
	var neighbor_dist := player.global_position.distance_to(NEIGHBOR)
	var clue_dist := player.global_position.distance_to(CLUE)
	if janitor_dist < 62 and janitor_dist < best and mission_stage == 0:
		best = janitor_dist
		near_target = "janitor"
	if clue_dist < 58 and clue_dist < best and mission_stage == 1:
		best = clue_dist
		near_target = "clue"
	if neighbor_dist < 62 and neighbor_dist < best and mission_stage == 2:
		best = neighbor_dist
		near_target = "neighbor"
	action_button.visible = near_target != ""
	match near_target:
		"janitor": action_button.text = "ПОГОВОРИТЬ"
		"clue": action_button.text = "ОСМОТРЕТЬ"
		"neighbor": action_button.text = "ПОГОВОРИТЬ"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
			_interact()

func _build_world() -> void:
	queue_redraw()

func _draw() -> void:
	# Плотная ночная палитра: асфальт, холодные тени, тёплые окна.
	draw_rect(Rect2(0, 0, 960, 540), Color("#22252b"))
	draw_rect(Rect2(0, 0, 960, 540), Color("#35383a"))
	for i in range(130):
		var x := float((i * 137 + 29) % 950)
		var y := float((i * 83 + 17) % 530)
		draw_rect(Rect2(x, y, 2 + (i % 4), 2), Color("#77746b", 0.32))
	# Четыре советских корпуса вокруг двора.
	_draw_building(Rect2(18, 16, 365, 128), Color("#77766d"))
	_draw_building(Rect2(577, 16, 365, 128), Color("#656d70"))
	_draw_building(Rect2(18, 396, 365, 128), Color("#6e6b62"))
	_draw_building(Rect2(577, 396, 365, 128), Color("#777066"))
	# Бордюры и внутренний двор.
	draw_rect(Rect2(0, 154, 960, 13), Color("#202329"))
	draw_rect(Rect2(0, 373, 960, 13), Color("#202329"))
	draw_rect(Rect2(0, 167, 960, 206), Color("#4a4d4b"))
	draw_rect(Rect2(0, 167, 960, 5), Color("#a39a83"))
	draw_rect(Rect2(0, 368, 960, 5), Color("#a39a83"))
	# Плиточная дорожка в центре.
	draw_rect(Rect2(315, 200, 330, 138), Color("#5e5d56"))
	draw_rect(Rect2(321, 206, 318, 126), Color("#777165"))
	for x in range(330, 640, 32):
		draw_line(Vector2(x, 207), Vector2(x, 330), Color("#55544e", 0.8), 2)
	for y in range(218, 332, 26):
		draw_line(Vector2(323, y), Vector2(637, y), Color("#55544e", 0.8), 2)
	# Пятна, трещины и лужи.
	for i in range(28):
		var x := float((i * 71 + 13) % 940)
		var y := float(178 + ((i * 43 + 9) % 178))
		draw_rect(Rect2(x, y, 8 + (i % 4) * 3, 2), Color("#8a8272", 0.35))
	_draw_puddle(Vector2(420, 350))
	_draw_puddle(Vector2(850, 190))
	_draw_entrance(Vector2(455, 145))
	_draw_entrance(Vector2(455, 396))
	_draw_bench(Vector2(355, 246))
	_draw_bench(Vector2(595, 305))
	_draw_bin(Vector2(270, 292))
	_draw_bin(Vector2(690, 220))
	_draw_car(Vector2(115, 248), Color("#a13f3d"), false)
	_draw_car(Vector2(790, 298), Color("#687a78"), true)
	_draw_lamp(Vector2(220, 187))
	_draw_lamp(Vector2(735, 350))
	_draw_bush(Vector2(80, 178))
	_draw_bush(Vector2(870, 178))
	_draw_bush(Vector2(80, 365))
	_draw_bush(Vector2(870, 365))
	# NPC и интерактивная улика.
	_draw_person(JANITOR, Color("#56624b"), Color("#282a2b"), false)
	_draw_person(NEIGHBOR, Color("#7a4b4b"), Color("#342d31"), true)
	if not clue_found:
		_draw_clue(CLUE)
	# Тонкие красные края как в криминальном неон-нуаре.
	draw_rect(Rect2(0, 0, 960, 4), RED)
	draw_rect(Rect2(0, 536, 960, 4), INK)
	# Локальный свет фонарей.
	_draw_light(Vector2(220, 187), 52)
	_draw_light(Vector2(735, 350), 44)

func _draw_building(r: Rect2, wall: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(6, 8), r.size), Color("#14161a", 0.65))
	draw_rect(r, wall)
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 8), Color("#b5a58a"))
	draw_rect(Rect2(r.position.x, r.position.y + 8, r.size.x, 5), Color("#3c4144"))
	for row in range(2):
		for col in range(6):
			var wx := r.position.x + 18 + col * 56
			var wy := r.position.y + 25 + row * 43
			draw_rect(Rect2(wx - 2, wy - 2, 34, 27), Color("#282d32"))
			var lit := (col * 3 + row + int(r.position.x)) % 5 == 0
			draw_rect(Rect2(wx, wy, 13, 19), Color("#d6a96d") if lit else Color("#52616a"))
			draw_rect(Rect2(wx + 15, wy, 13, 19), Color("#6c7471") if lit else Color("#3b484f"))
			draw_rect(Rect2(wx - 3, wy + 20, 35, 3), Color("#353a3b"))
	for col in range(1, 6):
		draw_rect(Rect2(r.position.x + col * 56, r.position.y + 12, 2, r.size.y - 16), Color("#454b4d", 0.5))

func _draw_entrance(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 38, pos.y - 8, 76, 30), Color("#282b2d"))
	draw_rect(Rect2(pos.x - 31, pos.y - 4, 62, 24), Color("#b1a184"))
	draw_rect(Rect2(pos.x - 20, pos.y, 40, 20), Color("#252c32"))
	draw_rect(Rect2(pos.x - 15, pos.y + 3, 30, 17), Color("#53636a"))
	draw_rect(Rect2(pos.x + 8, pos.y + 8, 3, 3), Color("#e5b96d"))
	draw_rect(Rect2(pos.x - 42, pos.y + 20, 84, 5), Color("#353637"))

func _draw_bench(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 23, pos.y + 8, 46, 5), Color("#242322"))
	draw_rect(Rect2(pos.x - 21, pos.y, 42, 7), Color("#865d3e"))
	draw_rect(Rect2(pos.x - 21, pos.y + 8, 42, 4), Color("#4c392d"))
	draw_rect(Rect2(pos.x - 16, pos.y + 11, 4, 12), Color("#282a29"))
	draw_rect(Rect2(pos.x + 12, pos.y + 11, 4, 12), Color("#282a29"))

func _draw_bin(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 12, pos.y - 2, 25, 27), Color("#202728"))
	draw_rect(Rect2(pos.x - 10, pos.y, 21, 22), Color("#65736b"))
	draw_rect(Rect2(pos.x - 14, pos.y - 5, 29, 5), Color("#303b39"))
	draw_rect(Rect2(pos.x - 7, pos.y + 5, 2, 13), Color("#343b38"))
	draw_rect(Rect2(pos.x + 4, pos.y + 5, 2, 13), Color("#343b38"))

func _draw_car(pos: Vector2, paint: Color, vertical: bool) -> void:
	if vertical:
		draw_rect(Rect2(pos.x - 27, pos.y - 44, 54, 92), Color("#15191d"))
		draw_rect(Rect2(pos.x - 23, pos.y - 40, 46, 84), paint)
		draw_rect(Rect2(pos.x - 18, pos.y - 28, 36, 27), Color("#263c46"))
		draw_rect(Rect2(pos.x - 17, pos.y + 5, 34, 24), Color("#3d5055"))
		draw_rect(Rect2(pos.x - 18, pos.y - 32, 36, 4), Color("#b7a58a"))
		draw_rect(Rect2(pos.x - 20, pos.y + 35, 9, 5), Color("#e5bd76"))
		draw_rect(Rect2(pos.x + 10, pos.y + 35, 9, 5), Color("#e5bd76"))
		for yy in [-28, 22]:
			draw_rect(Rect2(pos.x - 29, pos.y + yy, 6, 15), INK)
			draw_rect(Rect2(pos.x + 23, pos.y + yy, 6, 15), INK)
	else:
		draw_rect(Rect2(pos.x - 49, pos.y - 24, 98, 48), Color("#15191d"))
		draw_rect(Rect2(pos.x - 45, pos.y - 20, 90, 40), paint)
		draw_rect(Rect2(pos.x - 23, pos.y - 15, 46, 30), Color("#263c46"))
		draw_rect(Rect2(pos.x - 19, pos.y - 12, 17, 24), Color("#65787a"))
		draw_rect(Rect2(pos.x + 3, pos.y - 12, 17, 24), Color("#536a70"))
		draw_rect(Rect2(pos.x - 44, pos.y - 17, 4, 10), Color("#f0d28a"))
		draw_rect(Rect2(pos.x + 40, pos.y - 17, 4, 10), Color("#f0d28a"))
		draw_rect(Rect2(pos.x - 44, pos.y + 8, 4, 9), RED)
		draw_rect(Rect2(pos.x + 40, pos.y + 8, 4, 9), RED)
		for xx in [-31, 25]:
			draw_rect(Rect2(pos.x + xx, pos.y - 27, 15, 6), INK)
			draw_rect(Rect2(pos.x + xx, pos.y + 21, 15, 6), INK)

func _draw_lamp(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 2, pos.y - 2, 4, 27), Color("#202326"))
	draw_rect(Rect2(pos.x - 6, pos.y - 7, 12, 7), Color("#f2c47c"))
	draw_rect(Rect2(pos.x - 11, pos.y - 11, 22, 3), Color("#e2bf7b", 0.4))

func _draw_light(pos: Vector2, radius: float) -> void:
	# Pixelated light spill, deliberately blocky rather than a smooth gradient.
	for i in range(5):
		var size := radius - i * 8
		var alpha := 0.025 + i * 0.009
		draw_rect(Rect2(pos.x - size, pos.y - size * 0.55, size * 2, size * 1.1), Color("#e5ad69", alpha))

func _draw_puddle(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 22, pos.y, 42, 7), Color("#303d47"))
	draw_rect(Rect2(pos.x - 15, pos.y - 3, 28, 3), Color("#78858a", 0.7))
	draw_rect(Rect2(pos.x - 5, pos.y + 3, 18, 2), Color("#a39b83", 0.45))

func _draw_bush(pos: Vector2) -> void:
	for p in [Vector2(-13, 0), Vector2(-5, -7), Vector2(4, -4), Vector2(12, 2), Vector2(0, 5)]:
		draw_rect(Rect2(pos + p, Vector2(12, 10)), Color("#263b32"))
	draw_rect(Rect2(pos + Vector2(-5, -5), Vector2(14, 7)), Color("#52634b"))

func _draw_person(pos: Vector2, coat: Color, cap: Color, woman: bool) -> void:
	# Персонажи отличаются силуэтом, одеждой и цветом.
	draw_rect(Rect2(pos.x - 12, pos.y + 12, 25, 6), Color("#111315", 0.65))
	draw_rect(Rect2(pos.x - 8, pos.y + 5, 6, 12), Color("#25292d"))
	draw_rect(Rect2(pos.x + 2, pos.y + 5, 6, 12), Color("#25292d"))
	draw_rect(Rect2(pos.x - 10, pos.y + 14, 9, 4), INK)
	draw_rect(Rect2(pos.x + 1, pos.y + 14, 9, 4), INK)
	if woman:
		draw_rect(Rect2(pos.x - 10, pos.y - 7, 20, 17), coat)
		draw_rect(Rect2(pos.x - 12, pos.y - 5, 4, 12), coat.darkened(0.2))
		draw_rect(Rect2(pos.x + 8, pos.y - 5, 4, 12), coat.darkened(0.2))
		draw_rect(Rect2(pos.x - 7, pos.y - 17, 14, 11), Color("#c28f70"))
		draw_rect(Rect2(pos.x - 8, pos.y - 19, 16, 5), cap)
		draw_rect(Rect2(pos.x - 9, pos.y - 15, 3, 10), cap)
		draw_rect(Rect2(pos.x + 6, pos.y - 15, 3, 10), cap)
	else:
		draw_rect(Rect2(pos.x - 9, pos.y - 5, 18, 14), coat)
		draw_rect(Rect2(pos.x - 12, pos.y - 3, 4, 12), coat.darkened(0.2))
		draw_rect(Rect2(pos.x + 8, pos.y - 3, 4, 12), coat.darkened(0.2))
		draw_rect(Rect2(pos.x - 6, pos.y - 14, 12, 9), Color("#b98d6c"))
		draw_rect(Rect2(pos.x - 8, pos.y - 17, 16, 5), cap)
		draw_rect(Rect2(pos.x - 5, pos.y - 19, 10, 3), cap.lightened(0.12))

func _draw_clue(pos: Vector2) -> void:
	var pulse := 1.0 + sin(world_time * 4.0) * 0.08
	draw_rect(Rect2(pos.x - 15 * pulse, pos.y - 11 * pulse, 30 * pulse, 22 * pulse), Color("#e04443", 0.15))
	draw_rect(Rect2(pos.x - 7, pos.y - 5, 14, 10), Color("#e3d6b7"))
	draw_rect(Rect2(pos.x - 5, pos.y - 3, 10, 2), Color("#554d43"))
	draw_rect(Rect2(pos.x - 5, pos.y + 1, 7, 2), Color("#554d43"))

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var top := Panel.new()
	top.position = Vector2(7, 6)
	top.size = Vector2(210, 40)
	var top_style := StyleBoxFlat.new()
	top_style.bg_color = Color("#101116", 0.94)
	top_style.border_color = RED
	top_style.set_border_width_all(2)
	top_style.set_corner_radius_all(0)
	top.add_theme_stylebox_override("panel", top_style)
	layer.add_child(top)
	var heading := Label.new()
	heading.position = Vector2(8, 3)
	heading.text = "КАЗАНЬ / 1989  •  06:42"
	heading.add_theme_color_override("font_color", CREAM)
	heading.add_theme_font_size_override("font_size", 10)
	top.add_child(heading)
	objective_label = Label.new()
	objective_label.position = Vector2(8, 21)
	objective_label.text = "ЗАДАНИЕ: ПОГОВОРИ С ДВОРНИКОМ"
	objective_label.add_theme_color_override("font_color", Color("#e5a09a"))
	objective_label.add_theme_font_size_override("font_size", 8)
	top.add_child(objective_label)
	dialogue_panel = Panel.new()
	dialogue_panel.position = Vector2(106, 207)
	dialogue_panel.size = Vector2(268, 58)
	var dialog_style := StyleBoxFlat.new()
	dialog_style.bg_color = Color("#101116", 0.97)
	dialog_style.border_color = Color("#68605a")
	dialog_style.set_border_width_all(2)
	dialog_style.set_corner_radius_all(0)
	dialogue_panel.add_theme_stylebox_override("panel", dialog_style)
	dialogue_panel.visible = false
	layer.add_child(dialogue_panel)
	speaker_label = Label.new()
	speaker_label.position = Vector2(8, 3)
	speaker_label.add_theme_color_override("font_color", RED)
	speaker_label.add_theme_font_size_override("font_size", 9)
	dialogue_panel.add_child(speaker_label)
	dialogue_label = Label.new()
	dialogue_label.position = Vector2(8, 19)
	dialogue_label.size = Vector2(250, 35)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_color_override("font_color", CREAM)
	dialogue_label.add_theme_font_size_override("font_size", 9)
	dialogue_panel.add_child(dialogue_label)

func _build_touch_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TouchControls"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	_add_direction_button(root, "▲", Vector2(42, -82), Vector2.UP)
	_add_direction_button(root, "◀", Vector2(7, -47), Vector2.LEFT)
	_add_direction_button(root, "▼", Vector2(42, -47), Vector2.DOWN)
	_add_direction_button(root, "▶", Vector2(77, -47), Vector2.RIGHT)
	action_button = Button.new()
	action_button.text = "ДЕЙСТВИЕ"
	action_button.size = Vector2(78, 34)
	action_button.anchor_left = 1.0
	action_button.anchor_right = 1.0
	action_button.anchor_top = 1.0
	action_button.anchor_bottom = 1.0
	action_button.offset_left = -91
	action_button.offset_right = -8
	action_button.offset_top = -51
	action_button.offset_bottom = -10
	action_button.visible = false
	action_button.pressed.connect(_interact)
	_style_button(action_button)
	root.add_child(action_button)

func _style_button(button: Button) -> void:
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#181b21", 0.96)
	normal.border_color = RED
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(0)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color("#73312f")
	pressed.border_color = Color("#f06a5d")
	pressed.set_border_width_all(2)
	pressed.set_corner_radius_all(0)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover", normal)

func _add_direction_button(root: Control, caption: String, offset: Vector2, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(32, 32)
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 32
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 32
	button.add_theme_font_size_override("font_size", 13)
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

func _show_intro() -> void:
	intro_canvas = CanvasLayer.new()
	intro_canvas.layer = 20
	add_child(intro_canvas)
	intro_layer = ColorRect.new()
	intro_layer.color = Color("#090b10", 0.97)
	intro_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	intro_canvas.add_child(intro_layer)
	intro_layer.z_index = 100
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.position = Vector2(-145, -112)
	box.size = Vector2(290, 224)
	box.add_theme_constant_override("separation", 7)
	intro_layer.add_child(box)
	intro_title = Label.new()
	intro_title.text = "КАЗАНЬ\n1989"
	intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_title.add_theme_color_override("font_color", RED)
	intro_title.add_theme_font_size_override("font_size", 28)
	box.add_child(intro_title)
	var sub := Label.new()
	sub.text = "ОДИН ГОРОД. ДВЕ ЖИЗНИ. НИ ОДНОГО ПРОСТОГО ВЫБОРА."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", MUTED)
	sub.add_theme_font_size_override("font_size", 7)
	box.add_child(sub)
	intro_text = Label.new()
	intro_text.text = "Казань. Раннее утро.\nРома, 23-летний сотрудник милиции, приезжает во двор, где ночью произошёл конфликт. Для протокола это обычный вызов. Для него — ещё один след, ведущий к людям из прошлого его семьи."
	intro_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_text.add_theme_color_override("font_color", CREAM)
	intro_text.add_theme_font_size_override("font_size", 10)
	box.add_child(intro_text)
	intro_button = Button.new()
	intro_button.text = "НАЧАТЬ ДЕЛО"
	intro_button.custom_minimum_size = Vector2(150, 30)
	intro_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(intro_button)
	intro_button.pressed.connect(_start_game)
	box.add_child(intro_button)

func _start_game() -> void:
	if is_instance_valid(intro_canvas):
		intro_canvas.queue_free()
	intro_canvas = null
	intro_layer = null

func _show_dialogue(speaker: String, lines: Array[String], result: String = "") -> void:
	dialogue_result = result
	dialogue_lines = lines
	dialogue_index = 0
	dialogue_active = true
	dialogue_panel.visible = true
	speaker_label.text = speaker
	dialogue_label.text = dialogue_lines[0]
	action_button.visible = true
	action_button.text = "ДАЛЕЕ"

func _advance_dialogue() -> void:
	dialogue_index += 1
	if dialogue_index < dialogue_lines.size():
		dialogue_label.text = dialogue_lines[dialogue_index]
		return
	dialogue_active = false
	dialogue_panel.visible = false
	match dialogue_result:
		"janitor":
			mission_stage = 1
			objective_label.text = "ЗАДАНИЕ: ОСМОТРИ ПОДЪЕЗД №3"
		"clue":
			mission_stage = 2
			objective_label.text = "ЗАДАНИЕ: ПОГОВОРИ С СОСЕДКОЙ"
		"neighbor":
			mission_stage = 3
			mission_finished = true
			objective_label.text = "ДЕЛО 01: ПЕРВЫЕ ЗАЦЕПКИ НАЙДЕНЫ"
			dialogue_result = ""
			_show_dialogue("РОМА", ["В рапорте будет только то, что я действительно видел.", "Но имя из её рассказа я уже где-то слышал. Похоже, это только начало."])
			return
	dialogue_result = ""
	_update_near_target()

func _interact() -> void:
	if dialogue_active:
		_advance_dialogue()
		return
	match near_target:
		"janitor":
			_show_dialogue("ДВОРНИК", [
				"Ты из участка? Хорошо, что приехали. Тут ночью опять шум подняли.",
				"Я лиц не разглядел. Только заметил: кто-то оставил бумажку возле третьего подъезда.",
				"Я туда не полез. Мне своих проблем хватает."
			], "janitor")
		"clue":
			clue_found = true
			queue_redraw()
			mission_stage = 2
			objective_label.text = "ЗАДАНИЕ: ПОГОВОРИ С СОСЕДКОЙ"
			_show_dialogue("РОМА", [
				"Обрывок записки. На нём адрес и две буквы — «В. К.»",
				"Похоже на зацепку. Надо спросить женщину у машины: дворник сказал, она видела ночной спор."
			], "clue")
		"neighbor":
			_show_dialogue("СОСЕДКА", [
				"Я не хочу неприятностей. Просто ночью двое громко спорили у арки.",
				"Один назвал фамилию Климов. Второй сказал, что старые дела лучше не трогать.",
				"Больше ничего не знаю. Пожалуйста, не записывайте мой адрес."
			], "neighbor")
		_:
			return

