extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/ciro.gd")
const SOFIA_BOSS_TEXTURE: Texture2D = preload("res://art/sofia_boss.svg")
const VIEW_W := 960.0
const VIEW_H := 720.0
const GROUND_Y := 610.0
const LEVEL_LENGTH := 3200.0
const GRAVITY := 1500.0

var player: CharacterBody2D
var camera: Camera2D
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var music_enabled := true
var hud: CanvasLayer
var stats_label: Label
var message_label: Label
var level := 1
var lives := 3
var papois := 0
var burgers := 0
var points := 0
var monster_time := 0.0
var paused := false
var shop_open := false
var game_over := false
var message_time := 0.0
var message_text := ""
var poop_items: Array[Vector2] = []
var burger_items: Array[Vector2] = []
var heart_items: Array[Vector2] = []
var monster_items: Array[Vector2] = []
var platforms: Array[Rect2] = []
var spike_items: Array[Vector2] = []
var enemies: Array[Vector2] = []
var enemy_dirs: Array[float] = []
var enemy_alive: Array[bool] = []
var solids: Array[StaticBody2D] = []
var boss_active := false
var boss_hp := 4
var boss_position := Vector2.ZERO
var boss_cooldown := 0.0
var boss_hit_flash := 0.0
var invulnerable := 0.0

func _build_audio() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -20.0
	add_child(music_player)
	sfx_player = AudioStreamPlayer.new()
	sfx_player.volume_db = -8.0
	add_child(sfx_player)
	music_player.stream = _make_arcade_music()
	music_player.play()

func _make_arcade_music() -> AudioStreamWAV:
	# Melodía chiptune original, suave y en bucle; generada localmente, sin archivos externos.
	var rate := 22050
	var seconds := 8.0
	var count := int(rate * seconds)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var notes := [261.63, 329.63, 392.0, 329.63, 293.66, 349.23, 440.0, 349.23]
	for i in range(count):
		var t := float(i) / float(rate)
		var beat := int(t / 0.5) % notes.size()
		var local_t := fmod(t, 0.5)
		var envelope := minf(1.0, local_t * 18.0) * (0.72 + 0.28 * cos(local_t * PI))
		var fundamental := sin(TAU * notes[beat] * t)
		var harmony := sin(TAU * notes[beat] * 2.0 * t) * 0.22
		var bass := sin(TAU * (notes[beat] * 0.5) * t) * 0.18
		var sample := (fundamental * 0.55 + harmony + bass) * envelope * 0.22
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	return wav

func _play_sfx(frequency: float, duration: float) -> void:
	var rate := 22050
	var count := int(rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(rate)
		var envelope := 1.0 - float(i) / float(count)
		var sample := sin(TAU * frequency * t) * envelope * 0.28
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = bytes
	sfx_player.stream = wav
	sfx_player.play()

func _toggle_music() -> void:
	music_enabled = not music_enabled
	if music_enabled:
		music_player.play()
		music_player.volume_db = -20.0
	else:
		music_player.stop()

func _ready() -> void:
	for action in ["move_left", "move_right", "jump"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)
	_add_key("jump", KEY_SPACE)
	_add_key("jump", KEY_UP)
	_build_audio()
	_build_player()
	_build_hud()
	_start_level(1)

func _add_key(action: String, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector2(120, GROUND_Y - 60)
	add_child(player)
	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 21
	capsule.height = 112
	collision.shape = capsule
	player.add_child(collision)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_bottom = int(VIEW_H)
	player.add_child(camera)
	camera.make_current()

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var top := PanelContainer.new()
	top.position = Vector2(14, 12)
	top.add_theme_stylebox_override("panel", _panel_style(Color("#10213bdc")))
	hud.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	top.add_child(row)
	stats_label = Label.new()
	stats_label.add_theme_font_size_override("font_size", 16)
	stats_label.add_theme_color_override("font_color", Color.WHITE)
	row.add_child(stats_label)
	var music := _button("♫ ON", Vector2(744, 14), Vector2(118, 54))
	music.pressed.connect(_toggle_music)
	var pause := _button("Ⅱ", Vector2(874, 14), Vector2(70, 62))
	pause.pressed.connect(_toggle_pause)
	var shop := _button("TIENDA", Vector2(14, 90), Vector2(125, 48))
	shop.pressed.connect(_toggle_shop)
	message_label = Label.new()
	message_label.position = Vector2(250, 105)
	message_label.size = Vector2(460, 72)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 38)
	message_label.add_theme_color_override("font_color", Color("#fff4a8"))
	message_label.add_theme_color_override("font_outline_color", Color("#43251d"))
	message_label.add_theme_constant_override("outline_size", 7)
	hud.add_child(message_label)
	var left := _button("◀", Vector2(32, 604), Vector2(94, 88))
	left.button_down.connect(func(): Input.action_press("move_left"))
	left.button_up.connect(func(): Input.action_release("move_left"))
	var right := _button("▶", Vector2(138, 604), Vector2(94, 88))
	right.button_down.connect(func(): Input.action_press("move_right"))
	right.button_up.connect(func(): Input.action_release("move_right"))
	var jump := _button("A", Vector2(812, 590), Vector2(112, 112))
	jump.button_down.connect(func(): Input.action_press("jump"))
	jump.button_up.connect(func(): Input.action_release("jump"))
	_update_hud()

func _button(caption: String, pos: Vector2, dimensions: Vector2) -> Button:
	var b := Button.new()
	b.text = caption
	b.position = pos
	b.custom_minimum_size = dimensions
	b.add_theme_font_size_override("font_size", 25)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _panel_style(Color("#24365ee8")))
	b.add_theme_stylebox_override("pressed", _panel_style(Color("#e35b3f")))
	hud.add_child(b)
	return b

func _panel_style(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = Color("#dce8f5")
	s.set_border_width_all(3)
	s.set_corner_radius_all(18)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _start_level(number: int) -> void:
	level = clampi(number, 1, 30)
	for body in solids:
		if is_instance_valid(body):
			body.queue_free()
	solids.clear()
	platforms.clear()
	spike_items.clear()
	poop_items.clear()
	burger_items.clear()
	heart_items.clear()
	monster_items.clear()
	enemies.clear()
	enemy_dirs.clear()
	enemy_alive.clear()
	boss_active = level == 30
	boss_hp = 4
	boss_cooldown = 0.0
	boss_hit_flash = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = level * 92831 + 771
	_add_solid(Rect2(0, GROUND_Y, LEVEL_LENGTH, 120))
	for i in range(9):
		var x := 430.0 + i * 300.0 + rng.randf_range(-45, 45)
		var y := 485.0 - float((i + level) % 3) * 48.0
		var p := Rect2(x, y, rng.randf_range(175, 245), 28)
		platforms.append(p)
		_add_solid(p)
	for i in range(3 + int(level / 2)):
		spike_items.append(Vector2(900.0 + i * 760.0, GROUND_Y - 16))
	for i in range(24 + level):
		var x := 300.0 + i * 112.0
		var y := GROUND_Y - 48 if i % 4 != 1 else GROUND_Y - 150
		poop_items.append(Vector2(x, y))
	for i in range(3 + int(level / 4)):
		burger_items.append(Vector2(700.0 + i * 700.0, GROUND_Y - 150.0 if i % 2 == 0 else GROUND_Y - 205.0))
	if level % 2 == 0:
		heart_items.append(Vector2(LEVEL_LENGTH * 0.55, GROUND_Y - 165))
	if level % 2 == 1:
		monster_items.append(Vector2(LEVEL_LENGTH * 0.72, GROUND_Y - 48))
	for i in range(3 + int(level / 3)):
		enemies.append(Vector2(620.0 + i * 560.0, GROUND_Y - 42))
		enemy_dirs.append(1.0 if i % 2 == 0 else -1.0)
		enemy_alive.append(true)
	if boss_active:
		boss_position = Vector2(LEVEL_LENGTH - 245, GROUND_Y - 90)
	player.position = Vector2(110, GROUND_Y - 65)
	player.velocity = Vector2.ZERO
	camera.limit_right = int(LEVEL_LENGTH)
	_show_message("NIVEL %d / 30" % level, 1.8)
	_update_hud()
	queue_redraw()

func _add_solid(area: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = area.position + area.size / 2.0
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	shape_node.shape = shape
	body.add_child(shape_node)
	add_child(body)
	solids.append(body)

func _physics_process(delta: float) -> void:
	if paused or shop_open or game_over:
		return
	if monster_time > 0:
		monster_time = maxf(0, monster_time - delta)
	if message_time > 0:
		message_time -= delta
		message_label.text = message_text
	else:
		message_label.text = ""
	if invulnerable > 0:
		invulnerable -= delta
	if boss_cooldown > 0:
		boss_cooldown -= delta
	if boss_hit_flash > 0:
		boss_hit_flash -= delta
	_collect_items()
	_update_enemies(delta)
	_update_boss()
	if player.position.y > VIEW_H + 180:
		_lose_life()
	for spike in spike_items:
		if absf(player.global_position.x - spike.x) < 34 and absf(player.global_position.y - spike.y) < 58:
			_lose_life()
	if player.position.x >= LEVEL_LENGTH - 70:
		if level < 30:
			_start_level(level + 1)
		else:
			if not boss_active:
				_win_game()
	_update_hud()
	queue_redraw()

func _collect_items() -> void:
	for i in range(poop_items.size() - 1, -1, -1):
		if player.global_position.distance_to(poop_items[i]) < 52:
			poop_items.remove_at(i)
			papois += 1
			_play_sfx(720.0, 0.09)
			points += 100
			if papois % 10 == 0:
				_show_message("¡PAPOI!", 1.5)
	for i in range(burger_items.size() - 1, -1, -1):
		if player.global_position.distance_to(burger_items[i]) < 55:
			burger_items.remove_at(i)
			burgers += 1
			_play_sfx(510.0, 0.16)
			points += 250
			_show_message("¡SÚPER PAPOI!", 1.6)
	for i in range(heart_items.size() - 1, -1, -1):
		if player.global_position.distance_to(heart_items[i]) < 52:
			heart_items.remove_at(i)
			lives = mini(lives + 1, 5)
			_play_sfx(880.0, 0.2)
			_show_message("¡VIDA EXTRA!", 1.4)
	for i in range(monster_items.size() - 1, -1, -1):
		if player.global_position.distance_to(monster_items[i]) < 52:
			monster_items.remove_at(i)
			monster_time = 8.0
			_play_sfx(330.0, 0.28)
			_show_message("MONSTER: ¡MÁS VELOCIDAD!", 1.5)

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size()):
		if not enemy_alive[i]:
			continue
		enemies[i].x += enemy_dirs[i] * (70.0 + level * 3.0) * delta
		if enemies[i].x < 500.0 + i * 530.0 - 115:
			enemy_dirs[i] = 1.0
		if enemies[i].x > 740.0 + i * 530.0 + 115:
			enemy_dirs[i] = -1.0
		if player.global_position.distance_to(enemies[i]) < 48:
			if player.velocity.y > 100 and player.global_position.y < enemies[i].y - 4:
				enemy_alive[i] = false
				player.velocity.y = -390
				points += 300
			else:
				_lose_life()

func _update_boss() -> void:
	if not boss_active or boss_hp <= 0:
		return
	if player.global_position.distance_to(boss_position) < 100 and boss_cooldown <= 0:
		if player.velocity.y > 100 and player.global_position.y < boss_position.y - 25:
			boss_hp -= 1
			boss_cooldown = 0.8
			boss_hit_flash = 0.25
			player.velocity.y = -440
			points += 1000
			_show_message("¡GOLPE A SOFÍA!  %d/4" % (4 - boss_hp), 1.0)
			if boss_hp <= 0:
				_show_message("¡DERROTaste A LA JEFA FINAL!", 2.5)
		else:
			_lose_life()
	if boss_hp <= 0 and player.position.x > LEVEL_LENGTH - 90:
		_win_game()

func _lose_life() -> void:
	if invulnerable > 0:
		return
	lives -= 1
	invulnerable = 1.5
	player.velocity = Vector2(-220, -400)
	_show_message("¡CUIDADO! PERDISTE UNA VIDA", 1.2)
	if lives <= 0:
		game_over = true
		_show_end_dialog("FIN DEL JUEGO", "Te quedaste sin vidas. Puntos: %d" % points, true)

func _show_end_dialog(title_text: String, body_text: String, can_retry: bool) -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = title_text
	dialog.dialog_text = body_text
	dialog.ok_button_text = "VOLVER A JUGAR"
	dialog.cancel_button_text = "CERRAR"
	hud.add_child(dialog)
	dialog.confirmed.connect(func():
		lives = 3
		papois = 0
		burgers = 0
		points = 0
		game_over = false
		_start_level(1)
	)
	dialog.canceled.connect(func(): game_over = false)
	dialog.popup_centered()

func _win_game() -> void:
	game_over = true
	_show_end_dialog("¡LO LOGRASTE!", "¡Ciro llegó a la montaña de hamburguesas, Monster y su PC gamer! Puntos: %d" % points, true)

func _show_message(text_value: String, duration: float) -> void:
	message_text = text_value
	message_time = duration
	message_label.text = text_value

func _update_hud() -> void:
	if not is_instance_valid(stats_label):
		return
	var hearts := ""
	for i in range(lives):
		hearts += "♥ "
	stats_label.text = "VIDAS: %d   %s     PUNTOS: %06d     NIVEL: %02d/30     💩 %d   🍔 %d" % [lives, hearts, points, level, papois, burgers]

func _toggle_pause() -> void:
	if game_over or shop_open:
		return
	paused = not paused
	get_tree().paused = paused
	if paused:
		var dialog := ConfirmationDialog.new()
		dialog.process_mode = Node.PROCESS_MODE_ALWAYS
		dialog.title = "PAUSA"
		dialog.dialog_text = "¿Qué querés hacer?"
		dialog.ok_button_text = "NUEVO JUEGO"
		dialog.cancel_button_text = "SEGUIR"
		hud.add_child(dialog)
		dialog.confirmed.connect(func():
			get_tree().paused = false
			paused = false
			lives = 3
			papois = 0
			burgers = 0
			points = 0
			_start_level(1)
		)
		dialog.canceled.connect(func():
			get_tree().paused = false
			paused = false
		)
		dialog.popup_centered()

func _toggle_shop() -> void:
	if paused or game_over:
		return
	shop_open = true
	get_tree().paused = true
	var dialog := AcceptDialog.new()
	dialog.process_mode = Node.PROCESS_MODE_ALWAYS
	dialog.title = "TIENDA DE CIRO"
	dialog.dialog_text = "Hamburguesas disponibles: %d\nComprá una vida extra por 3 hamburguesas o una protección por 2." % burgers
	dialog.add_cancel_button("VOLVER")
	dialog.confirmed.connect(func():
		if burgers >= 3 and lives < 5:
			burgers -= 3
			lives += 1
			_show_message("¡VIDA COMPRADA!", 1.5)
		elif burgers >= 2:
			burgers -= 2
			invulnerable = 8.0
			_show_message("¡PROTECCIÓN ACTIVADA!", 1.5)
		else:
			_show_message("NO ALCANZAN LAS HAMBURGUESAS", 1.5)
		_update_hud()
	)
	dialog.canceled.connect(func():
		shop_open = false
		get_tree().paused = false
	)
	dialog.confirmed.connect(func():
		shop_open = false
		get_tree().paused = false
	)
	hud.add_child(dialog)
	dialog.popup_centered()

func _draw() -> void:
	var cx := camera.global_position.x if is_instance_valid(camera) else VIEW_W / 2
	# Cielo azul arcade y skyline en capas
	draw_rect(Rect2(cx - 600, 0, 1800, VIEW_H), Color("#1689ee"))
	for i in range(16):
		var bx := cx - 600 + i * 125
		var bh := 115 + (i * 47 % 155)
		draw_rect(Rect2(bx, 470 - bh, 94, bh), Color("#2476c6"))
		for wy in range(3):
			for wx in range(3):
				draw_rect(Rect2(bx + 15 + wx * 24, 485 - bh + wy * 32, 11, 15), Color("#54a5ee"))
	_draw_cloud(Vector2(cx - 320, 155))
	_draw_cloud(Vector2(cx + 320, 210))
	_draw_cloud(Vector2(cx + 650, 125))
	for i in range(6):
		var tx := cx - 420 + i * 185
		_draw_tree(Vector2(tx, GROUND_Y))
	# casa / valla decorativa
	var house_x := floorf((cx - 450) / 720.0) * 720.0 + 100
	_draw_house(Vector2(house_x, GROUND_Y))
	# terreno y césped
	draw_rect(Rect2(0, GROUND_Y, LEVEL_LENGTH, 120), Color("#713b2d"))
	for row in range(3):
		for col in range(105):
			var bx := col * 32.0
			var by := GROUND_Y + 22 + row * 32
			draw_rect(Rect2(bx, by, 29, 29), Color("#98533c"))
			draw_rect(Rect2(bx + 2, by + 2, 25, 24), Color("#a65c42"))
			draw_line(Vector2(bx + 3, by + 25), Vector2(bx + 24, by + 25), Color("#6b382d"), 2)
	# césped con borde pixelado
	draw_rect(Rect2(0, GROUND_Y - 12, LEVEL_LENGTH, 18), Color("#287e28"))
	draw_rect(Rect2(0, GROUND_Y - 15, LEVEL_LENGTH, 12), Color("#68d936"))
	for i in range(200):
		var gx := i * 17.0
		draw_rect(Rect2(gx, GROUND_Y - 20 - (i % 3) * 2, 9, 7), Color("#83ef4b"))
	# plataformas de ladrillo
	for p in platforms:
		draw_rect(p, Color("#65362d"))
		for y in range(2):
			for x in range(int(p.size.x / 36)):
				var ox := p.position.x + x * 36 + (18 if y == 1 else 0)
				var oy := p.position.y + y * 13
				draw_rect(Rect2(ox, oy, 33, 11), Color("#b95d3b"))
				draw_rect(Rect2(ox + 3, oy + 2, 27, 6), Color("#d8794d"))
		draw_rect(Rect2(p.position.x, p.position.y - 8, p.size.x, 10), Color("#4ebd30"))
		draw_rect(Rect2(p.position.x, p.position.y - 12, p.size.x, 7), Color("#8bec49"))
	# props
	for spike in spike_items:
		_draw_spikes(spike)
	for p in poop_items:
		_draw_poop(p)
	for p in burger_items:
		_draw_burger(p)
	for p in heart_items:
		_draw_heart(p)
	for p in monster_items:
		_draw_monster(p)
	for i in range(enemies.size()):
		if enemy_alive[i]:
			_draw_enemy(enemies[i])
	if boss_active and boss_hp > 0:
		_draw_sofia_boss(boss_position)
	if level == 30 and boss_hp <= 0:
		_draw_final_prize(Vector2(LEVEL_LENGTH - 160, GROUND_Y - 70))

func _draw_cloud(p: Vector2) -> void:
	for v in [Vector2(-32, 0), Vector2(0, -18), Vector2(32, 0), Vector2(60, 5)]:
		draw_rect(Rect2(p + v, Vector2(58, 25)), Color("#ffffff"))
	draw_rect(Rect2(p + Vector2(-5, 5), Vector2(112, 22)), Color("#ffffff"))

func _draw_tree(base: Vector2) -> void:
	draw_rect(Rect2(base.x - 12, base.y - 190, 26, 190), Color("#643a2b"))
	draw_rect(Rect2(base.x - 58, base.y - 132, 13, 72), Color("#643a2b"))
	draw_rect(Rect2(base.x + 36, base.y - 150, 13, 75), Color("#643a2b"))
	for p in [Vector2(-45,-190),Vector2(-12,-220),Vector2(25,-205),Vector2(52,-175),Vector2(-48,-158),Vector2(0,-170)]:
		var q := base + p
		draw_rect(Rect2(q, Vector2(66, 48)), Color("#08733d"))
		draw_rect(Rect2(q + Vector2(7, -7), Vector2(48, 35)), Color("#22a34b"))
		draw_rect(Rect2(q + Vector2(17, 0), Vector2(20, 8)), Color("#49c94e"))

func _draw_house(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 90, p.y - 205, 180, 205), Color("#9a5138"))
	for y in range(6):
		for x in range(5):
			draw_rect(Rect2(p.x - 84 + x * 36 + (18 if y % 2 else 0), p.y - 196 + y * 31, 32, 25), Color("#c16b49"))
	draw_rect(Rect2(p.x - 68, p.y - 140, 70, 82), Color("#173b66"))
	draw_rect(Rect2(p.x - 61, p.y - 133, 56, 68), Color("#298be1"))
	draw_rect(Rect2(p.x - 8, p.y - 143, 8, 88), Color("#332c32"))
	draw_rect(Rect2(p.x + 45, p.y - 180, 16, 36), Color("#252a34"))
	draw_rect(Rect2(p.x + 48, p.y - 175, 10, 22), Color("#ffe15a"))

func _draw_spikes(p: Vector2) -> void:
	for i in range(3):
		var x := p.x - 25 + i * 18
		draw_colored_polygon(PackedVector2Array([Vector2(x, p.y), Vector2(x + 9, p.y - 28), Vector2(x + 18, p.y)]), Color("#cbd4df"))
		draw_line(Vector2(x + 9, p.y - 24), Vector2(x + 9, p.y - 2), Color("#667487"), 2.0)

func _draw_poop(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 18, p.y - 10, 36, 20), Color("#201c21"))
	draw_rect(Rect2(p.x - 14, p.y - 21, 28, 17), Color("#754026"))
	draw_rect(Rect2(p.x - 9, p.y - 31, 20, 14), Color("#96552e"))
	draw_rect(Rect2(p.x - 4, p.y - 40, 12, 12), Color("#b77a40"))
	draw_rect(Rect2(p.x - 8, p.y - 18, 5, 6), Color.WHITE)
	draw_rect(Rect2(p.x + 4, p.y - 18, 5, 6), Color.WHITE)
	draw_rect(Rect2(p.x - 7, p.y - 17, 2, 4), Color.BLACK)
	draw_rect(Rect2(p.x + 5, p.y - 17, 2, 4), Color.BLACK)

func _draw_burger(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 24, p.y - 12, 48, 15), Color("#71361f"))
	draw_rect(Rect2(p.x - 27, p.y - 18, 54, 8), Color("#45a72d"))
	draw_rect(Rect2(p.x - 25, p.y - 25, 50, 8), Color("#f5c43e"))
	draw_rect(Rect2(p.x - 25, p.y - 36, 50, 13), Color("#e99b26"))
	draw_rect(Rect2(p.x - 16, p.y - 34, 4, 3), Color("#fff1a0"))
	draw_rect(Rect2(p.x + 4, p.y - 32, 4, 3), Color("#fff1a0"))

func _draw_heart(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 15, p.y - 18, 30, 25), Color("#e92738"))
	draw_rect(Rect2(p.x - 23, p.y - 12, 14, 15), Color("#e92738"))
	draw_rect(Rect2(p.x + 9, p.y - 12, 14, 15), Color("#e92738"))
	draw_rect(Rect2(p.x - 10, p.y - 20, 9, 7), Color("#e92738"))
	draw_rect(Rect2(p.x + 1, p.y - 20, 9, 7), Color("#e92738"))
	draw_rect(Rect2(p.x - 13, p.y - 13, 8, 5), Color("#ff9ba2"))

func _draw_monster(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 16, p.y - 38, 32, 38), Color("#17232a"))
	draw_rect(Rect2(p.x - 12, p.y - 33, 24, 27), Color("#60d52c"))
	draw_rect(Rect2(p.x - 8, p.y - 29, 16, 17), Color("#173b26"))
	draw_rect(Rect2(p.x - 5, p.y - 27, 10, 13), Color("#a3f044"))

func _draw_enemy(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 28, p.y - 30, 56, 30), Color("#4a2418"))
	draw_rect(Rect2(p.x - 23, p.y - 39, 46, 25), Color("#9b4b24"))
	draw_rect(Rect2(p.x - 16, p.y - 48, 32, 17), Color("#b96931"))
	draw_rect(Rect2(p.x - 15, p.y - 34, 9, 12), Color.WHITE)
	draw_rect(Rect2(p.x + 7, p.y - 34, 9, 12), Color.WHITE)
	draw_rect(Rect2(p.x - 12, p.y - 32, 4, 7), Color.BLACK)
	draw_rect(Rect2(p.x + 10, p.y - 32, 4, 7), Color.BLACK)
	draw_rect(Rect2(p.x - 23, p.y - 51, 20, 5), Color("#23171a"))
	draw_rect(Rect2(p.x + 3, p.y - 51, 20, 5), Color("#23171a"))

func _draw_sofia_boss(p: Vector2) -> void:
	var tint := Color.WHITE if boss_hit_flash <= 0.0 else Color("#ffb7d6")
	var dest := Rect2(p.x - 100, p.y - 252, 200, 252)
	draw_texture_rect(SOFIA_BOSS_TEXTURE, dest, false, tint)
	# Barra de vida grande y legible sobre la jefa.
	draw_rect(Rect2(p.x - 82, p.y - 276, 164, 14), Color("#321c2d"))
	draw_rect(Rect2(p.x - 79, p.y - 273, 158, 8), Color("#69253f"))
	draw_rect(Rect2(p.x - 79, p.y - 273, 158.0 * float(boss_hp) / 4.0, 8), Color("#ff4d9d"))
	draw_string(ThemeDB.fallback_font, p + Vector2(-48, 30), "SOFÍA", HORIZONTAL_ALIGNMENT_LEFT, 120, 20, Color.WHITE)

func _draw_final_prize(p: Vector2) -> void:
	for i in range(5):
		_draw_burger(p + Vector2((i - 2) * 35, -i * 14))
	draw_rect(Rect2(p.x - 38, p.y - 125, 76, 70), Color("#27334a"))
	draw_rect(Rect2(p.x - 30, p.y - 117, 60, 50), Color("#6fdcff"))
	draw_string(ThemeDB.fallback_font, p + Vector2(-55, 20), "¡META!", HORIZONTAL_ALIGNMENT_LEFT, 120, 22, Color.WHITE)
