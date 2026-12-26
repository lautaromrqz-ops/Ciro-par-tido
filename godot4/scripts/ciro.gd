extends CharacterBody2D

const SPEED := 330.0
const JUMP_VELOCITY := -610.0
const CIRO_TEXTURE: Texture2D = preload("res://art/ciro_idle.svg")

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing := 1.0
var sprite: Sprite2D

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = CIRO_TEXTURE
	sprite.scale = Vector2(0.5, 0.5)
	sprite.position = Vector2(0, -2)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0:
		facing = sign(direction)
		velocity.x = direction * SPEED
		sprite.flip_h = facing < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 0.8)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	move_and_slide()
