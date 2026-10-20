extends CharacterBody2D

const SPEED = 150.0
const JUMP_VELOCITY = -350.0
const FALL_LIMIT = 700.0
const RESPAWN_DELAY = 0.8
const SPRITE_SHIFT = 8.0

@onready var anim = $AnimatedSprite2D

var spawn_position = Vector2.ZERO
var is_dead = false
var deaths = 0

func _ready():
	spawn_position = global_position
	anim.offset.x = SPRITE_SHIFT

func _physics_process(delta):
	if is_dead:
		return

	# fell off the map
	if global_position.y > FALL_LIMIT:
		die(false)
		return

	# gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# jump with space bar or up arrow
	if (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up")) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# left and right
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction != 0:
		velocity.x = direction * SPEED
		anim.flip_h = direction < 0
		anim.offset.x = -SPRITE_SHIFT if direction < 0 else SPRITE_SHIFT
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	update_animation(direction)

func update_animation(direction):
	if velocity.y < 0 and not is_on_floor():
		anim.play("jump")
	elif direction != 0:
		anim.play("run")
	else:
		anim.play("idle")

func die(play_animation = true):
	if is_dead:
		return
	is_dead = true
	deaths += 1
	velocity = Vector2.ZERO

	if play_animation:
		anim.play("death")
		await anim.animation_finished
	else:
		anim.visible = false

	await get_tree().create_timer(RESPAWN_DELAY).timeout

	global_position = spawn_position
	anim.visible = true
	is_dead = false
