extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/ciro.gd")
const LEVEL_LENGTH := 5200.0
const GROUND_Y := 610.0

var player: CharacterBody2D
var camera: Camera2D
var hud: CanvasLayer
var level := 1
var collected := 0
var lives := 3
var paused := false
var message_timer := 0.0
var message := "¡A juntar papois!"
var poop_positions: Array[Vector2] = []
var burger_positions: Array[Vector2] = []
var platforms: Array[Rect2] = []

func _ready() -> void:
	_build_level()
	_build_player()
	_build_hud()
	queue_redraw()

func _build_level() -> void:
	platforms = [
		Rect2(520, 490, 250, 28), Rect2(930, 420, 240, 28),
		Rect2(1390, 485, 280, 28), Rect2(1840, 390, 250, 28),
		Rect2(2310, 470, 300, 28), Rect2(2820, 390, 260, 28),
		Rect2(3300, 470, 300, 28), Rect2(3780, 380, 270, 28),
		Rect2(4250, 470, 300, 28), Rect2(4700, 390, 250, 28)
	]
	poop_positions.clear()
	for i in range(38):
		poop_positions.append(Vector2(330 + i * 128.0, 560 if i % 3 else 440))
	burger_positions = [Vector2(1100, 375), Vector2(2480, 425), Vector2(3920, 335)]
	_add_solid(Rect2(0, GROUND_Y, LEVEL_LENGTH, 110))
	for platform in platforms:
		_add_solid(platform)

func _add_solid(area: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = area.position + area.size / 2.0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector2(160, GROUND_Y - 70)
	add_child(player)
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 23
	capsule.height = 112
	shape.shape = capsule
	shape.position.y = -1
	player.add_child(shape)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = 0
	camera.limit_right = int(LEVEL_LENGTH)
	camera.limit_top = 0
	camera.limit_bottom = 720
	player.add_child(camera)
	camera.make_current()

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 18)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.09, 0.16, 0.82)))
	hud.add_child(panel)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 26)
	panel.add_child(stats)
	for label_text in ["NIVEL 1 / 30", "♥ ♥ ♥", "🍔 0", "💩 0"]:
		var label := Label.new()
		label.text = label_text
		label.add_theme_font_size_override("font_size", 23)
		label.add_theme_color_override("font_color", Color.WHITE)
		stats.add_child(label)
		label.name = "Stat" + str(stats.get_child_count())
	var pause := Button.new()
	pause.text = "Ⅱ  PAUSA"
	pause.position = Vector2(1090, 20)
	pause.custom_minimum_size = Vector2(160, 58)
	pause.pressed.connect(_toggle_pause)
	hud.add_child(pause)
	var left := _make_touch_button("◀", Vector2(36, 590), "move_left")
	var right := _make_touch_button("▶", Vector2(150, 590), "move_right")
	var jump_button := _make_touch_button("SALTAR", Vector2(1080, 570), "jump")
	left.custom_minimum_size = Vector2(100, 90)
	right.custom_minimum_size = Vector2(100, 90)
	jump_button.custom_minimum_size = Vector2(160, 120)

func _make_touch_button(caption: String, pos: Vector2, action: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.custom_minimum_size = Vector2(100, 90)
	button.add_theme_font_size_override("font_size", 25)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	hud.add_child(button)
	return button

func _panel_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _physics_process(delta: float) -> void:
	if paused:
		return
	if message_timer > 0:
		message_timer -= delta
	for i in range(poop_positions.size() - 1, -1, -1):
		if player.global_position.distance_to(poop_positions[i]) < 58:
			poop_positions.remove_at(i)
			collected += 1
			_show_message("¡PAPOI!")
	for i in range(burger_positions.size() - 1, -1, -1):
		if player.global_position.distance_to(burger_positions[i]) < 58:
			burger_positions.remove_at(i)
			collected += 5
			_show_message("¡SÚPER PAPOI!")
	if player.position.x > LEVEL_LENGTH - 120:
		level = mini(level + 1, 30)
		player.position = Vector2(120, GROUND_Y - 70)
		_show_message("NIVEL " + str(level) + " / 30")
		queue_redraw()
	_update_hud()

func _show_message(text_value: String) -> void:
	message = text_value
	message_timer = 1.5

func _update_hud() -> void:
	var stats := hud.get_child(0).get_child(0)
	stats.get_child(0).text = "NIVEL %d / 30" % level
	stats.get_child(1).text = "♥ ".repeat(lives).strip_edges()
	stats.get_child(2).text = "🍔 %d" % int(collected / 5)
	stats.get_child(3).text = "💩 %d" % collected

func _toggle_pause() -> void:
	paused = not paused
	get_tree().paused = paused
	if paused:
		var popup := AcceptDialog.new()
		popup.title = "PAUSA"
		popup.dialog_text = "Juego en pausa"
		popup.add_cancel_button("Volver")
		popup.confirmed.connect(func(): _new_game())
		popup.canceled.connect(func(): _resume())
		hud.add_child(popup)
		popup.popup_centered()
	else:
		get_tree().paused = false

func _resume() -> void:
	paused = false
	get_tree().paused = false

func _new_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _draw() -> void:
	var rect := get_viewport_rect()
	var cam_x := camera.global_position.x if camera else 0.0
	# Cielo con gradiente vertical
	draw_rect(Rect2(cam_x - 700, 0, 2700, 720), Color("#69d5f2"))
	draw_rect(Rect2(cam_x - 700, 300, 2700, 310), Color("#a9d989"))
	# Sol y rayos suaves
	draw_circle(Vector2(cam_x + 470, 135), 58, Color("#fff2a6"))
	for i in range(7):
		var x := cam_x - 500 + i * 220
		_draw_tree(Vector2(x, 605), 0.65 if i % 2 == 0 else 0.85)
	# Colinas lejanas
	for i in range(8):
		var x := cam_x - 700 + i * 390
		draw_colored_polygon(PackedVector2Array([Vector2(x, 470), Vector2(x + 170, 330), Vector2(x + 390, 470)]), Color("#6ba879"))
	# Suelo estratificado
	draw_rect(Rect2(0, GROUND_Y, LEVEL_LENGTH, 110), Color("#805037"))
	draw_rect(Rect2(0, GROUND_Y, LEVEL_LENGTH, 18), Color("#65a84d"))
	draw_rect(Rect2(0, GROUND_Y + 18, LEVEL_LENGTH, 8), Color("#b6d96c"))
	for i in range(120):
		var x := fposmod(i * 83.0, LEVEL_LENGTH)
		draw_line(Vector2(x, GROUND_Y + 26), Vector2(x + 14, GROUND_Y + 4), Color("#387c45"), 4)
		draw_line(Vector2(x + 20, GROUND_Y + 26), Vector2(x + 30, GROUND_Y + 8), Color("#387c45"), 3)
	# Plataformas con borde superior iluminado
	for p in platforms:
		draw_rect(p, Color("#70452f"))
		draw_rect(Rect2(p.position.x, p.position.y, p.size.x, 9), Color("#82c95d"))
		draw_rect(Rect2(p.position.x, p.position.y + 10, p.size.x, 5), Color("#a96c3c"))
		for j in range(int(p.size.x / 48)):
			draw_rect(Rect2(p.position.x + 8 + j * 48, p.position.y + 15, 25, 8), Color("#d28a4b"))
	for p in poop_positions:
		_draw_poop(p)
	for p in burger_positions:
		_draw_burger(p)
	if message_timer > 0:
		draw_string(ThemeDB.fallback_font, Vector2(cam_x - 150, 95), message, HORIZONTAL_ALIGNMENT_CENTER, 300, 36, Color.WHITE)

func _draw_tree(base: Vector2, scale: float) -> void:
	draw_rect(Rect2(base.x - 14 * scale, base.y - 220 * scale, 28 * scale, 220 * scale), Color("#65432f"))
	draw_line(base + Vector2(0, -125 * scale), base + Vector2(-72 * scale, -185 * scale), Color("#65432f"), 12 * scale)
	draw_line(base + Vector2(0, -145 * scale), base + Vector2(80 * scale, -205 * scale), Color("#65432f"), 12 * scale)
	for j in range(5):
		var center := base + Vector2((j - 2) * 35 * scale, -235 * scale - abs(j - 2) * 15 * scale)
		draw_circle(center, 48 * scale, Color("#176b46"))
		draw_circle(center + Vector2(-8, -9) * scale, 34 * scale, Color("#278b50"))
		draw_arc(center + Vector2(-8, -9) * scale, 34 * scale, 3.4, 5.5, 24, Color("#55a75e"), 5 * scale)

func _draw_poop(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 3), 17, Color("#422b21"))
	draw_circle(p + Vector2(-7, -8), 10, Color("#70452e"))
	draw_circle(p + Vector2(7, -12), 9, Color("#8b5a37"))
	draw_circle(p + Vector2(0, -23), 7, Color("#a16a43"))
	draw_circle(p + Vector2(-5, 1), 2.5, Color.WHITE)
	draw_circle(p + Vector2(6, 1), 2.5, Color.WHITE)

func _draw_burger(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 24, p.y - 7, 48, 15), Color("#8d4a21"))
	draw_rect(Rect2(p.x - 24, p.y - 2, 48, 5), Color("#5b9e3d"))
	draw_rect(Rect2(p.x - 24, p.y - 12, 48, 7), Color("#e5a33e"))
	draw_arc(p + Vector2(0, -12), 24, PI, TAU, 24, Color("#f3b64f"), 12)

func _process(_delta: float) -> void:
	queue_redraw()
