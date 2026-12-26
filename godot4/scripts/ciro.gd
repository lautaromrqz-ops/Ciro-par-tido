extends CharacterBody2D

const SPEED := 340.0
const JUMP_VELOCITY := -650.0
const CIRO_TEXTURE: Texture2D = preload("res://art/ciro_idle.svg")

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing := 1.0
var sprite: Sprite2D
var anim_time := 0.0
var was_on_floor := true
var step_phase := 0.0
var blink_time := 0.0

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = CIRO_TEXTURE
	sprite.scale = Vector2(0.48, 0.48)
	sprite.position = Vector2(0, -59)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

func _make_jump_smoke() -> void:
	var smoke := CPUParticles2D.new()
	smoke.position = Vector2(-facing * 18, 25)
	smoke.emitting = false
	smoke.one_shot = true
	smoke.amount = 18
	smoke.lifetime = 0.62
	smoke.explosiveness = 0.92
	smoke.direction = Vector2(-facing, -0.25)
	smoke.spread = 58.0
	smoke.gravity = Vector2(-facing * 25, -32)
	smoke.initial_velocity_min = 24.0
	smoke.initial_velocity_max = 78.0
	smoke.scale_amount_min = 5.0
	smoke.scale_amount_max = 12.0
	smoke.color = Color("#65d94b")
	add_child(smoke)
	smoke.finished.connect(smoke.queue_free)
	smoke.emitting = true

func _physics_process(delta: float) -> void:
	anim_time += delta
	if not is_on_floor():
		velocity.y += gravity * delta
	var direction := Input.get_axis("move_left", "move_right")
	var game = get_parent()
	var boost := 1.55 if game.monster_time > 0.0 else 1.0
	if direction != 0:
		facing = sign(direction)
		velocity.x = direction * SPEED * boost
		sprite.flip_h = facing < 0
		step_phase += delta * (13.0 if boost > 1.0 else 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 1.1 * delta)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		_make_jump_smoke()
	move_and_slide()
	if is_on_floor() and absf(velocity.x) > 20.0:
		sprite.position.y = -1.0 + absf(sin(step_phase)) * 4.0
		sprite.rotation = sin(step_phase * 0.5) * 0.035
	elif is_on_floor():
		sprite.position.y = -1.0 + sin(anim_time * 3.0) * 1.5
		sprite.rotation = 0.0
	else:
		sprite.position.y = -1.0
		sprite.rotation = -0.04 * facing
	# Pequeño parpadeo al recibir daño sin ocultar permanentemente al personaje.
	if game.invulnerable > 0.0:
		blink_time += delta
		sprite.modulate.a = 0.42 if int(blink_time * 12.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0
