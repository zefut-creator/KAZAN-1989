extends Node2D

const PlayerScene = preload("res://scenes/player.tscn")
const JANITOR := Vector2(230, 170)
const NEIGHBOR := Vector2(250, 430)
const CLUE := Vector2(620, 310)
const CAR := Vector2(105, 120)
const NIGHT_CONTACT := Vector2(260, 365)
const NIGHT_CLUE := Vector2(178, 425)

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
var dialogue_portrait: TextureRect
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
var night_chapter := false
var night_tint := 0.0
var night_contact_sprite: Node2D
var night_contact_blocker: StaticBody2D
var dialogue_result := ""
var world_time := 0.0
var world_characters: Array[Node2D] = []
var journal_panel: Panel
var journal_text: Label
var journal_button: Button
var journal_open := false
var journal_entries: Array[String] = ["06:42 — Прибыл к третьему подъезду после ночного конфликта."]
var joystick_touch_index := -1
var joystick_knob: Panel
var joystick_center := Vector2.ZERO

func _ready() -> void:
	scale = Vector2(0.5, 0.5)
	y_sort_enabled = true
	_build_world()
	_start_ambience()
	player = PlayerScene.instantiate()
	player.position = Vector2(510, 320)
	player.set_physics_process(false)
	add_child(player)
	_build_hud()
	_build_touch_controls()
	_show_intro()

func _start_ambience() -> void:
	# Original, locally generated soundtrack and city ambience.
	var music := AudioStreamPlayer.new()
	music.name = "KazanNoirSoundtrack"
	music.stream = load("res://assets/audio/01_kazan_noir_theme.wav")
	music.volume_db = -20.0
	music.bus = "Master"
	add_child(music)
	music.finished.connect(music.play)
	music.play()
	var ambience := AudioStreamPlayer.new()
	ambience.name = "KazanRainAndCity"
	ambience.stream = load("res://assets/audio/02_kazan_rain_city.wav")
	ambience.volume_db = -16.0
	ambience.bus = "Master"
	add_child(ambience)
	ambience.finished.connect(ambience.play)
	ambience.play()

func _process(delta: float) -> void:
	world_time += delta
	for character in world_characters:
		if is_instance_valid(character):
			var base_y: float = character.get_meta("base_y", character.position.y)
			character.position.y = base_y + sin(world_time * 2.0 + character.position.x * 0.02) * 1.2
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
	var janitor_dist := player.position.distance_to(JANITOR)
	var neighbor_dist := player.position.distance_to(NEIGHBOR)
	var clue_dist := player.position.distance_to(CLUE)
	var car_dist := player.position.distance_to(CAR)
	var contact_dist := player.position.distance_to(NIGHT_CONTACT)
	var night_clue_dist := player.position.distance_to(NIGHT_CLUE)
	if janitor_dist < 62 and janitor_dist < best and mission_stage == 0:
		best = janitor_dist
		near_target = "janitor"
	if clue_dist < 58 and clue_dist < best and mission_stage == 1:
		best = clue_dist
		near_target = "clue"
	if neighbor_dist < 62 and neighbor_dist < best and mission_stage == 2:
		best = neighbor_dist
		near_target = "neighbor"
	if car_dist < 72 and car_dist < best and (mission_stage == 3 or mission_stage == 6):
		best = car_dist
		near_target = "car"
	if contact_dist < 62 and mission_stage == 4:
		best = contact_dist
		near_target = "contact"
	if night_clue_dist < 58 and mission_stage == 5:
		best = night_clue_dist
		near_target = "night_clue"
	action_button.visible = near_target != ""
	match near_target:
		"janitor": action_button.text = "ПОГОВОРИТЬ"
		"clue": action_button.text = "ОСМОТРЕТЬ"
		"neighbor": action_button.text = "ПОГОВОРИТЬ"
		"car": action_button.text = "СЕСТЬ В МАШИНУ"
		"contact": action_button.text = "ПОГОВОРИТЬ"
		"night_clue": action_button.text = "ОСМОТРЕТЬ"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
			_interact()
		elif event.keycode == KEY_J:
			_toggle_journal()
		elif event.keycode == KEY_ESCAPE:
			_toggle_journal()

func _build_world() -> void:
	var background := Sprite2D.new()
	background.texture = load("res://assets/apartment_map.svg")
	background.position = Vector2(480, 270)
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.z_index = -100
	add_child(background)
	_add_world_character(JANITOR, "res://assets/janitor.svg", 0)
	_add_world_character(NEIGHBOR, "res://assets/neighbor.svg", 0)
	_add_world_character(NIGHT_CONTACT, "res://assets/contact.svg", 0)
	# Solid outer walls and room partitions. Door gaps remain open for exploration.
	_add_obstacle(Rect2(348, 0, 16, 118))
	# Leave the entrance gap open so Roma can actually leave the building and reach the courtyard.
	_add_obstacle(Rect2(348, 222, 16, 318))
	_add_obstacle(Rect2(944, 0, 16, 540))
	_add_obstacle(Rect2(348, 0, 612, 18))
	_add_obstacle(Rect2(348, 462, 612, 16))
	_add_obstacle(Rect2(612, 18, 18, 100))
	_add_obstacle(Rect2(612, 350, 18, 112))
	_add_obstacle(Rect2(714, 18, 18, 215))
	_add_obstacle(Rect2(714, 365, 18, 97))
	_add_obstacle(Rect2(370, 118, 242, 10))
	_add_obstacle(Rect2(370, 452, 242, 10))
	_add_obstacle(Rect2(732, 132, 212, 10))
	_add_obstacle(Rect2(732, 452, 212, 10))
	queue_redraw()

func _add_obstacle(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size * 0.5
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	body.add_child(shape)
	add_child(body)

func _add_world_character(at: Vector2, asset_path: String, layer: int) -> void:
	var blocker := StaticBody2D.new()
	blocker.position = at + Vector2(0, 7)
	if at == NIGHT_CONTACT:
		night_contact_blocker = blocker
		blocker.collision_layer = 0
		blocker.collision_mask = 0
	var blocker_shape := CollisionShape2D.new()
	var blocker_circle := CircleShape2D.new()
	blocker_circle.radius = 11.0
	blocker_shape.shape = blocker_circle
	blocker.add_child(blocker_shape)
	add_child(blocker)
	var visual := Node2D.new()
	visual.set_script(load("res://scripts/pixel_character.gd"))
	if asset_path.contains("janitor"):
		visual.set("character_type", "janitor")
	elif asset_path.contains("neighbor"):
		visual.set("character_type", "neighbor")
	else:
		visual.set("character_type", "contact")
	visual.position = at
	visual.z_index = layer
	if at == NIGHT_CONTACT:
		night_contact_sprite = visual
		visual.visible = false
	visual.set_meta("base_y", at.y)
	world_characters.append(visual)
	add_child(visual)

func _draw() -> void:
	# Подсветка интерактивной улики поверх готового пиксельного окружения.
	if not clue_found:
		_draw_clue(CLUE)
	if night_chapter and mission_stage == 5:
		_draw_clue(NIGHT_CLUE)
	var marker_position := JANITOR
	match mission_stage:
		1: marker_position = CLUE
		2: marker_position = NEIGHBOR
		3: marker_position = CAR
		4: marker_position = NIGHT_CONTACT
		5: marker_position = NIGHT_CLUE
		6: marker_position = CAR
		_: marker_position = JANITOR
	_draw_objective_marker(marker_position)
	draw_rect(Rect2(0, 0, 960, 4), RED)
	draw_rect(Rect2(0, 536, 960, 4), INK)
	for y in range(0, 540, 4):
		draw_rect(Rect2(0, y, 960, 1), Color("#090b10", 0.10))
	_draw_rain_and_lighting()
	if night_chapter:
		draw_rect(Rect2(0, 0, 960, 540), Color("#111a38", 0.24))
		for i in range(7):
			var glow_x := 42.0 + float(i) * 137.0
			draw_rect(Rect2(glow_x, 34, 18, 3), Color("#d85a65", 0.20))

func _draw_rain_and_lighting() -> void:
	# Тонкий дождь и затемнение по краям создают холодную атмосферу раннего утра.
	for i in range(34):
		var x := fposmod(float(i * 83) + world_time * 34.0, 960.0)
		var y := fposmod(float(i * 47) + world_time * 92.0, 540.0)
		draw_line(Vector2(x, y), Vector2(x - 3, y + 8), Color("#a9b8b8", 0.22), 1.0)
	for i in range(5):
		var alpha := 0.035 + float(i) * 0.018
		draw_rect(Rect2(0, i * 4, 960, 4), Color("#080b10", alpha))
		draw_rect(Rect2(0, 520 + i * 4, 960, 4), Color("#080b10", alpha))

func _draw_objective_marker(pos: Vector2) -> void:
	var bob := sin(world_time * 5.0) * 2.0
	draw_rect(Rect2(pos.x - 2, pos.y - 36 + bob, 4, 10), RED)
	draw_rect(Rect2(pos.x - 2, pos.y - 23 + bob, 4, 4), RED)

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
	top_style.bg_color = Color("#0b0d13", 0.96)
	top_style.border_color = RED
	top_style.set_border_width_all(2)
	top_style.set_corner_radius_all(0)
	top.add_theme_stylebox_override("panel", top_style)
	layer.add_child(top)
	var heading := Label.new()
	heading.position = Vector2(8, 3)
	heading.text = "КАЗАНЬ / 1989     •     06:42"
	heading.add_theme_color_override("font_color", CREAM)
	heading.add_theme_font_size_override("font_size", 10)
	top.add_child(heading)
	objective_label = Label.new()
	objective_label.position = Vector2(8, 21)
	objective_label.text = "ЗАДАЧА: НАЙТИ СВИДЕТЕЛЕЙ"
	objective_label.add_theme_color_override("font_color", Color("#e5a09a"))
	objective_label.add_theme_font_size_override("font_size", 8)
	top.add_child(objective_label)
	var chapter := Panel.new()
	chapter.position = Vector2(350, 6)
	chapter.size = Vector2(123, 30)
	var chapter_style := StyleBoxFlat.new()
	chapter_style.bg_color = Color("#0b0d13", 0.94)
	chapter_style.border_color = Color("#71636a")
	chapter_style.set_border_width_all(1)
	chapter_style.set_corner_radius_all(0)
	chapter.add_theme_stylebox_override("panel", chapter_style)
	layer.add_child(chapter)
	var chapter_text := Label.new()
	chapter_text.position = Vector2(4, 4)
	chapter_text.size = Vector2(113, 22)
	chapter_text.text = "ГЛАВА 01  /  РАССЛЕДОВАНИЕ"
	chapter_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chapter_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chapter_text.add_theme_color_override("font_color", Color("#d0c2b0"))
	chapter_text.add_theme_font_size_override("font_size", 7)
	chapter.add_child(chapter_text)
	journal_button = Button.new()
	journal_button.text = "ДЕЛО [J]"
	journal_button.position = Vector2(408, 41)
	journal_button.size = Vector2(64, 25)
	journal_button.add_theme_font_size_override("font_size", 8)
	_style_button(journal_button)
	journal_button.pressed.connect(_toggle_journal)
	layer.add_child(journal_button)
	journal_panel = Panel.new()
	journal_panel.position = Vector2(7, 51)
	journal_panel.size = Vector2(230, 112)
	var journal_style := StyleBoxFlat.new()
	journal_style.bg_color = Color("#0b0d13", 0.98)
	journal_style.border_color = Color("#c49a62")
	journal_style.set_border_width_all(2)
	journal_style.set_corner_radius_all(0)
	journal_panel.add_theme_stylebox_override("panel", journal_style)
	journal_panel.visible = false
	layer.add_child(journal_panel)
	var journal_heading := Label.new()
	journal_heading.position = Vector2(8, 5)
	journal_heading.text = "ЛИЧНОЕ ДЕЛО / №01"
	journal_heading.add_theme_color_override("font_color", RED)
	journal_heading.add_theme_font_size_override("font_size", 9)
	journal_panel.add_child(journal_heading)
	journal_text = Label.new()
	journal_text.position = Vector2(8, 22)
	journal_text.size = Vector2(212, 82)
	journal_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_text.add_theme_color_override("font_color", CREAM)
	journal_text.add_theme_font_size_override("font_size", 8)
	journal_text.text = _journal_contents()
	journal_panel.add_child(journal_text)
	dialogue_panel = Panel.new()
	dialogue_panel.position = Vector2(10, 187)
	dialogue_panel.size = Vector2(332, 72)
	var dialog_style := StyleBoxFlat.new()
	dialog_style.bg_color = Color("#0b0d13", 0.98)
	dialog_style.border_color = Color("#81716b")
	dialog_style.set_border_width_all(2)
	dialog_style.set_corner_radius_all(0)
	dialogue_panel.add_theme_stylebox_override("panel", dialog_style)
	dialogue_panel.visible = false
	layer.add_child(dialogue_panel)
	dialogue_portrait = TextureRect.new()
	dialogue_portrait.position = Vector2(7, 16)
	dialogue_portrait.size = Vector2(39, 49)
	dialogue_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dialogue_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dialogue_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dialogue_panel.add_child(dialogue_portrait)
	speaker_label = Label.new()
	speaker_label.position = Vector2(53, 5)
	speaker_label.add_theme_color_override("font_color", RED)
	speaker_label.add_theme_font_size_override("font_size", 9)
	dialogue_panel.add_child(speaker_label)
	dialogue_label = Label.new()
	dialogue_label.position = Vector2(53, 21)
	dialogue_label.size = Vector2(270, 45)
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
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	# Hotline Miami-style mobile layout: analogue movement pad on the left,
	# compact action controls on the right.
	var base := Panel.new()
	base.name = "MovementJoystick"
	base.anchor_left = 0.0
	base.anchor_right = 0.0
	base.anchor_top = 1.0
	base.anchor_bottom = 1.0
	base.offset_left = 18
	base.offset_right = 130
	base.offset_top = -130
	base.offset_bottom = -18
	var base_style := StyleBoxFlat.new()
	base_style.bg_color = Color("#151922", 0.58)
	base_style.border_color = Color("#c7b69c", 0.78)
	base_style.set_border_width_all(2)
	base_style.set_corner_radius_all(56)
	base.add_theme_stylebox_override("panel", base_style)
	root.add_child(base)
	joystick_knob = Panel.new()
	joystick_knob.name = "JoystickKnob"
	joystick_knob.size = Vector2(42, 42)
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color("#d6c6aa", 0.78)
	knob_style.border_color = Color("#f0e3ca", 0.9)
	knob_style.set_border_width_all(2)
	knob_style.set_corner_radius_all(24)
	joystick_knob.add_theme_stylebox_override("panel", knob_style)
	root.add_child(joystick_knob)
	joystick_center = Vector2(74, get_viewport_rect().size.y - 74)
	joystick_knob.position = joystick_center - joystick_knob.size * 0.5
	var sprint_button := Button.new()
	sprint_button.text = "БЕГ"
	sprint_button.size = Vector2(78, 27)
	sprint_button.anchor_left = 1.0
	sprint_button.anchor_right = 1.0
	sprint_button.anchor_top = 1.0
	sprint_button.anchor_bottom = 1.0
	sprint_button.offset_left = -91
	sprint_button.offset_right = -8
	sprint_button.offset_top = -84
	sprint_button.offset_bottom = -57
	sprint_button.add_theme_font_size_override("font_size", 11)
	_style_button(sprint_button)
	sprint_button.button_down.connect(_set_sprinting.bind(true))
	sprint_button.button_up.connect(_set_sprinting.bind(false))
	root.add_child(sprint_button)
	action_button = Button.new()
	action_button.text = "ДЕЙСТВИЕ"
	action_button.size = Vector2(88, 40)
	action_button.anchor_left = 1.0
	action_button.anchor_right = 1.0
	action_button.anchor_top = 1.0
	action_button.anchor_bottom = 1.0
	action_button.offset_left = -101
	action_button.offset_right = -8
	action_button.offset_top = -52
	action_button.offset_bottom = -8
	action_button.visible = false
	action_button.pressed.connect(_interact)
	_style_button(action_button)
	root.add_child(action_button)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and joystick_touch_index == -1 and event.position.distance_to(joystick_center) < 92.0:
			joystick_touch_index = event.index
			_update_virtual_joystick(event.position)
		elif not event.pressed and event.index == joystick_touch_index:
			joystick_touch_index = -1
			if is_instance_valid(player):
				player.touch_direction = Vector2.ZERO
			if is_instance_valid(joystick_knob):
				joystick_knob.position = joystick_center - joystick_knob.size * 0.5
	elif event is InputEventScreenDrag and event.index == joystick_touch_index:
		_update_virtual_joystick(event.position)

func _update_virtual_joystick(screen_position: Vector2) -> void:
	var offset := screen_position - joystick_center
	if offset.length() > 48.0:
		offset = offset.normalized() * 48.0
	if is_instance_valid(player):
		player.touch_direction = offset / 48.0
	if is_instance_valid(joystick_knob):
		joystick_knob.position = joystick_center + offset - joystick_knob.size * 0.5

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

func _set_sprinting(value: bool) -> void:
	if is_instance_valid(player):
		player.set_sprinting(value)

func _show_intro() -> void:
	intro_canvas = CanvasLayer.new()
	intro_canvas.layer = 20
	add_child(intro_canvas)
	intro_layer = ColorRect.new()
	intro_layer.color = Color("#08090f", 0.98)
	intro_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	intro_canvas.add_child(intro_layer)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.position = Vector2(-158, -195)
	box.size = Vector2(316, 390)
	box.add_theme_constant_override("separation", 7)
	intro_layer.add_child(box)
	var kicker := Label.new()
	kicker.text = "КАЗАНЬ • 1989                                      ДЕЛО № 01"
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kicker.add_theme_color_override("font_color", Color("#c5a17b"))
	kicker.add_theme_font_size_override("font_size", 8)
	box.add_child(kicker)
	intro_title = Label.new()
	intro_title.text = "ТИХИЙ\nДВОР"
	intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_title.add_theme_color_override("font_color", Color("#e14d50"))
	intro_title.add_theme_font_size_override("font_size", 34)
	box.add_child(intro_title)
	var sub := Label.new()
	sub.text = "ГЛАВА ПЕРВАЯ  /  06:42 УТРА"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color("#9a9290"))
	sub.add_theme_font_size_override("font_size", 9)
	box.add_child(sub)
	var rule := ColorRect.new()
	rule.color = Color("#9d3d46")
	rule.custom_minimum_size = Vector2(210, 2)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(rule)
	intro_text = Label.new()
	intro_text.text = "Казань. Раннее утро. В третьем подъезде случилось то, о чём двор предпочитает молчать.\n\nРома, 23-летний сотрудник милиции, приехал собрать показания. Одна фамилия может связать это дело с прошлым его семьи.\n\nОсмотри двор и поговори с людьми. Управление: экранные стрелки, «БЕГ» — ускорение."
	intro_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_text.add_theme_color_override("font_color", CREAM)
	intro_text.add_theme_font_size_override("font_size", 8)
	box.add_child(intro_text)
	intro_button = Button.new()
	intro_button.text = "НАЧАТЬ РАССЛЕДОВАНИЕ"
	intro_button.custom_minimum_size = Vector2(230, 38)
	intro_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(intro_button)
	intro_button.pressed.connect(_start_game)
	box.add_child(intro_button)
	intro_button.grab_focus()

func _start_game() -> void:
	if is_instance_valid(player):
		player.set_physics_process(true)
	if is_instance_valid(intro_layer):
		var fade := create_tween()
		fade.tween_property(intro_layer, "modulate:a", 0.0, 0.35)
		fade.tween_callback(_finish_intro)
	else:
		_finish_intro()

func _finish_intro() -> void:
	if is_instance_valid(intro_canvas):
		intro_canvas.queue_free()
	intro_canvas = null
	intro_layer = null

func _journal_contents() -> String:
	var result := ""
	for entry in journal_entries:
		result += "• " + entry + "\n"
	if clue_found:
		result += "\nЗАЦЕПКА: инициалы «В. К.»"
	return result

func _toggle_journal() -> void:
	if not is_instance_valid(journal_panel):
		return
	journal_open = not journal_open
	journal_panel.visible = journal_open
	if journal_open:
		journal_text.text = _journal_contents()

func _show_dialogue(speaker: String, lines: Array[String], result: String = "") -> void:
	dialogue_result = result
	dialogue_lines = lines
	dialogue_index = 0
	dialogue_active = true
	if is_instance_valid(player):
		player.set_physics_process(false)
	dialogue_panel.visible = true
	speaker_label.text = speaker
	var portrait_path := "res://assets/roma.svg"
	if speaker == "ДВОРНИК":
		portrait_path = "res://assets/janitor.svg"
	elif speaker == "СОСЕДКА":
		portrait_path = "res://assets/neighbor.svg"
	dialogue_portrait.texture = load(portrait_path)
	dialogue_label.text = dialogue_lines[0]
	action_button.visible = true
	action_button.text = "ДАЛЕЕ"

func _advance_dialogue() -> void:
	dialogue_index += 1
	if dialogue_index < dialogue_lines.size():
		dialogue_label.text = dialogue_lines[dialogue_index]
		return
	dialogue_active = false
	if is_instance_valid(player):
		player.set_physics_process(true)
	dialogue_panel.visible = false
	match dialogue_result:
		"janitor":
			mission_stage = 1
			journal_entries.append("06:47 — Дворник подтвердил: записка была у подъезда №3.")
			journal_text.text = _journal_contents()
			objective_label.text = "ЗАДАНИЕ: ОСМОТРИ ПОДЪЕЗД №3"
		"clue":
			mission_stage = 2
			journal_entries.append("06:51 — Рома связал инициалы с фамилией Климов.")
			journal_text.text = _journal_contents()
			objective_label.text = "ЗАДАНИЕ: ПОГОВОРИ С СОСЕДКОЙ"
		"neighbor":
			mission_stage = 3
			journal_entries.append("06:55 — Свидетельница назвала фамилию Климов. Упомянула старые дела.")
			journal_text.text = _journal_contents()
			objective_label.text = "ЗАДАНИЕ: ВЕРНИСЬ К МАШИНЕ"
		"night":
			mission_stage = 4
			night_chapter = true
			if is_instance_valid(night_contact_sprite):
				night_contact_sprite.visible = true
			if is_instance_valid(night_contact_blocker):
				night_contact_blocker.collision_layer = 1
				night_contact_blocker.collision_mask = 1
			world_time = 0.0
			player.position = Vector2(105, 220)
			journal_entries.append("07:02 — Вечером Рома возвращается к арке. Он решил искать Климова без протокола.")
			journal_text.text = _journal_contents()
			objective_label.text = "НОВАЯ ГЛАВА: НАЙТИ СВЯЗНОГО У АРКИ"
		"contact":
			mission_stage = 5
			journal_entries.append("23:18 — Связной подтвердил: Климов появлялся у старого дома.")
			journal_text.text = _journal_contents()
			objective_label.text = "ЗАДАНИЕ: ОСМОТРИ СВЁРТОК У СТЕНЫ"
		"night_clue":
			mission_stage = 6
			journal_entries.append("23:21 — В свёртке найден адрес заброшенной мастерской.")
			journal_text.text = _journal_contents()
			objective_label.text = "ЗАДАНИЕ: ВЕРНИСЬ К МАШИНЕ"
		"night_end":
			mission_stage = 7
			journal_entries.append("23:29 — Дело получило новый адрес. Рома больше не уверен, что сможет остановиться.")
			journal_text.text = _journal_contents()
			mission_finished = true
			objective_label.text = "ГЛАВА 01 ЗАВЕРШЕНА  •  ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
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
			journal_text.text = _journal_contents()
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
		"car":
			if mission_stage == 3:
				_show_dialogue("РОМА", [
					"Климов. Значит, ниточка всё-таки ведёт к нему.",
					"Днём я буду искать его по документам. А ночью попробую выяснить, где он прячется."
				], "night")
			else:
				_show_dialogue("РОМА", [
					"Адрес старой мастерской. Теперь у меня есть место, куда можно вернуться.",
					"Но это уже не служебное дело. И я понимаю, что перехожу черту."
				], "night_end")
		"contact":
			_show_dialogue("СВЯЗНОЙ", [
				"Ты поздно. Я не собираюсь тут долго торчать.",
				"Климов пару раз спрашивал про старую мастерскую за трамвайным кольцом.",
				"Я ничего не говорил. И ты меня здесь не видел."
			], "contact")
		"night_clue":
			_show_dialogue("РОМА", [
				"Свёрток. Внутри адрес и время, написанные от руки.",
				"Теперь понятно, куда ведёт эта история."
			], "night_clue")
		_:
			return

