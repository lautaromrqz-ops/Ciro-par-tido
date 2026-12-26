extends CharacterBody2D

const SPEED := 330.0
const JUMP_VELOCITY := -610.0
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing := 1.0
var walk_phase := 0.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0:
		facing = sign(direction)
		velocity.x = direction * SPEED
		walk_phase += delta * 11.0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 0.8)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	move_and_slide()
	queue_redraw()

func _draw() -> void:
	# Ilustración vectorial provisional, con volumen, luces y contorno.
	var step := sin(walk_phase) * 7.0 if abs(velocity.x) > 10 else 0.0
	# piernas y zapatillas
	draw_line(Vector2(-10, 35), Vector2(-13 + step, 61), Color("#bd8063"), 13)
	draw_line(Vector2(10, 35), Vector2(13 - step, 61), Color("#bd8063"), 13)
	draw_line(Vector2(-13 + step, 61), Vector2(-22 + step, 64), Color("#332c35"), 10)
	draw_line(Vector2(13 - step, 61), Vector2(22 - step, 64), Color("#332c35"), 10)
	# musculosa larga gris
	var shirt := PackedVector2Array([Vector2(-22,-19), Vector2(-29,-10), Vector2(-24,35), Vector2(24,35), Vector2(29,-10), Vector2(21,-19), Vector2(11,-23), Vector2(-11,-23)])
	draw_colored_polygon(shirt, Color("#858f99"))
	draw_polyline(PackedVector2Array([Vector2(-22,-19), Vector2(-29,-10), Vector2(-24,35), Vector2(24,35), Vector2(29,-10), Vector2(21,-19)]), Color("#d6e0e6"), 2.5)
	draw_line(Vector2(-17, -8), Vector2(17, -8), Color("#b8c4cc"), 2)
	draw_line(Vector2(-18, 7), Vector2(18, 7), Color("#65727d"), 2)
	# brazo izquierdo libre
	draw_line(Vector2(-23,-12), Vector2(-31, 13), Color("#d59a7c"), 10)
	draw_circle(Vector2(-31, 15), 6, Color("#d59a7c"))
	# brazo derecho en yeso con codo doblado
	draw_line(Vector2(23,-12), Vector2(34,2), Color("#d59a7c"), 9)
	draw_line(Vector2(34,2), Vector2(25,17), Color("#d59a7c"), 10)
	draw_line(Vector2(34,2), Vector2(25,17), Color("#f1eee6"), 15)
	draw_line(Vector2(34,2), Vector2(25,17), Color("#c9c7c0"), 2)
	# cuello y cabeza
	draw_rect(Rect2(-6,-31,12,12), Color("#d59a7c"))
	draw_circle(Vector2(0,-48), 23, Color("#d59a7c"))
	draw_circle(Vector2(-7,-51), 2.4, Color("#29252a"))
	draw_circle(Vector2(7,-51), 2.4, Color("#29252a"))
	draw_arc(Vector2(0,-42), 7, 0.25, 2.85, 12, Color("#754b43"), 2)
	# pelo negro enrulado: mechones redondeados superpuestos
	for p in [Vector2(-17,-64), Vector2(-8,-72), Vector2(2,-75), Vector2(12,-70), Vector2(20,-61), Vector2(-20,-55), Vector2(0,-62), Vector2(15,-56)]:
		draw_circle(p, 9, Color("#17191e"))
		draw_arc(p + Vector2(-2,-2), 6, 3.5, 5.5, 10, Color("#45444c"), 2)
