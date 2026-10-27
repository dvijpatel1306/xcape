extends CharacterBody2D

const SPEED = 150.0
const JUMP_VELOCITY = -350.0
const FALL_LIMIT = 700.0
const RESPAWN_DELAY = 0.8
const SPRITE_SHIFT = 8.0
const STEP_HEIGHT = 18.0   # one 16 pixel tile plus a little extra

@onready var anim = $AnimatedSprite2D

var is_dead = false

func _ready():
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
		Sound.play("jump")

	# left and right
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction != 0:
		velocity.x = direction * SPEED
		anim.flip_h = direction < 0
		anim.offset.x = -SPRITE_SHIFT if direction < 0 else SPRITE_SHIFT
		try_step_up(direction, delta)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	update_animation(direction)

func try_step_up(direction, delta):
	if not is_on_floor():
		return
	var forward = Vector2(direction * SPEED * delta, 0)
	if not test_move(global_transform, forward):
		return
	var up = Vector2(0, -STEP_HEIGHT)
	if test_move(global_transform, up):
		return
	var raised = global_transform.translated(up)
	if not test_move(raised, forward):
		global_position.y -= STEP_HEIGHT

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
	Sound.play("death")
	GameState.deaths += 1
	velocity = Vector2.ZERO

	if play_animation:
		anim.play("death")
		await anim.animation_finished
	else:
		anim.visible = false

	await get_tree().create_timer(RESPAWN_DELAY).timeout

	# put everything back to how the level started
	GameState.reset_run()
	get_tree().reload_current_scene()
