extends CharacterBody2D

const SPEED = 150.0
const JUMP_VELOCITY = -350.0
const FALL_LIMIT = 700.0
const RESPAWN_DELAY = 0.8
const SPRITE_SHIFT = 8.0
const STEP_HEIGHT = 18.0   # one 16 pixel tile plus a little extra
const MAX_HEALTH = 5
const MAX_ENERGY = 100.0
const MOVE_ENERGY_PER_SECOND = 1.5
const JUMP_ENERGY_COST = 3.0
const BULLET_SCENE = preload("res://scenes/player_bullet.tscn")
const GUN_VISUAL_SCENE = preload("res://scenes/gun_visual.tscn")

@export var movement_energy_enabled: bool = true

@onready var anim = $AnimatedSprite2D

var spawn_position = Vector2.ZERO
var is_dead = false
var is_attacking = false
var attack_cooldown: float = 0.0
var health: int = MAX_HEALTH
var energy: float = MAX_ENERGY
var damage_locked: bool = false
var hurt_time: float = 0.0
var attack_id: int = 0
var shoot_cooldown: float = 0.0
var gun_visual: Node2D


func _ready():
	add_to_group("player")
	spawn_position = global_position
	anim.offset.x = SPRITE_SHIFT
	gun_visual = GUN_VISUAL_SCENE.instantiate()
	gun_visual.name = "HeldGun"
	add_child(gun_visual)
	_update_gun_visual()

func _physics_process(delta):
	shoot_cooldown = maxf(0.0, shoot_cooldown - delta)
	_update_gun_visual()
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hurt_time = maxf(0.0, hurt_time - delta)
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
		_spend_energy(JUMP_ENERGY_COST)
		if is_dead:
			return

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
	# Only walking under player control costs energy, not waiting on a lift.
	if direction != 0.0 and absf(velocity.x) > 0.1:
		_spend_energy(MOVE_ENERGY_PER_SECOND * delta)
	if is_dead:
		return
	update_animation(direction)

func _spend_energy(amount: float):
	if not movement_energy_enabled or is_dead:
		return
	energy = maxf(0.0, energy - amount)
	if energy <= 0.0:
		die()

func restore_energy(amount: float = 25.0) -> bool:
	if is_dead:
		return false
	if movement_energy_enabled:
		if energy >= MAX_ENERGY:
			return false
		energy = minf(MAX_ENERGY, energy + amount)
	else:
		# Level 2 keeps its five-punch combat health instead of movement drain.
		if health >= MAX_HEALTH:
			return false
		health = mini(MAX_HEALTH, health + 1)
	return true

func try_step_up(direction, delta):
	# only walk up steps while standing on the ground
	if not is_on_floor():
		return
	var forward = Vector2(direction * SPEED * delta, 0)
	# nothing in the way, no step needed
	if not test_move(global_transform, forward):
		return
	# something blocks us, so check if lifting up clears it
	var up = Vector2(0, -STEP_HEIGHT)
	if test_move(global_transform, up):
		return
	var raised = global_transform.translated(up)
	if not test_move(raised, forward):
		global_position.y -= STEP_HEIGHT

func update_animation(direction):
	if is_attacking or hurt_time > 0.0:
		return
	if velocity.y < 0 and not is_on_floor():
		anim.play("jump")
	elif direction != 0:
		anim.play("run")
	else:
		anim.play("idle")

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F:
		_start_attack()
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_J:
		_shoot_gun()

func equip_gun():
	GameState.has_gun = true
	_update_gun_visual()

func _update_gun_visual():
	gun_visual.visible = GameState.has_gun and not is_dead
	var facing := -1.0 if anim.flip_h else 1.0
	gun_visual.position = Vector2(facing * 14.0, 7)
	gun_visual.scale = Vector2(facing * 0.6, 0.6)

func _shoot_gun():
	if not GameState.has_gun or is_dead or shoot_cooldown > 0.0 or hurt_time > 0.0:
		return
	shoot_cooldown = 0.3
	var facing := -1.0 if anim.flip_h else 1.0
	var bullet = BULLET_SCENE.instantiate()
	bullet.direction = facing
	bullet.shooter_rid = get_rid()
	bullet.shot_origin = global_position + Vector2(0, 7)
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position + Vector2(facing * 30.0, 7)

func _start_attack():
	if is_dead or is_attacking or attack_cooldown > 0.0 or hurt_time > 0.0:
		return
	is_attacking = true
	attack_id += 1
	var token := attack_id
	attack_cooldown = 0.45
	anim.play("attack")
	await get_tree().create_timer(0.12).timeout
	if not is_dead and token == attack_id:
		for guard in get_tree().get_nodes_in_group("security_guards"):
			guard.receive_hit(self)
	await get_tree().create_timer(0.23).timeout
	if token == attack_id:
		is_attacking = false

func receive_guard_hit():
	if is_dead or damage_locked:
		return
	health -= 1
	if health <= 0:
		die()
		return
	damage_locked = true
	hurt_time = 0.25
	attack_id += 1
	is_attacking = false
	anim.play("damage")
	anim.modulate = Color("ff8b7b")
	await get_tree().create_timer(0.65).timeout
	damage_locked = false
	if not is_dead:
		anim.modulate = Color.WHITE

func die(play_animation = true):
	if is_dead:
		return
	is_dead = true
	gun_visual.visible = false
	health = 0
	energy = 0.0
	anim.modulate = Color.WHITE
	GameState.register_death()
	velocity = Vector2.ZERO

	if play_animation:
		anim.play("death")
		await anim.animation_finished
	else:
		anim.visible = false

	await get_tree().create_timer(RESPAWN_DELAY).timeout

	GameState.restart_after_death()
