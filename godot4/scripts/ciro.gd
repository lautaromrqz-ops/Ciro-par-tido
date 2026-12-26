extends CharacterBody2D

const SPEED := 340.0
const JUMP_VELOCITY := -650.0
const CIRO_TEXTURE: Texture2D = preload("res://art/ciro_idle.svg")

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing := 1.0
var sprite: Sprite2D
var anim_time := 0.0

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = CIRO_TEXTURE
	sprite.scale = Vector2(0.92, 0.92)
	sprite.position = Vector2(0, -1)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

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
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 1.1 * delta)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	move_and_slide()
	if is_on_floor() and absf(velocity.x) < 15.0:
		sprite.position.y = -1.0 + sin(anim_time * 3.0) * 1.5
	else:
		sprite.position.y = -1.0
