extends CharacterBody2D

@export var patrol_distance: float = 56.0
@export var speed: float = 38.0
@export var patrol_whole_platform: bool = true   # walk edge to edge of the platform he stands on
@export var has_gun: bool = false          # armed guards shoot when you get close
@export var shoot_range: float = 260.0
@export var shoot_interval: float = 1.6

const BULLET_SCENE = preload("res://scenes/enemy_bullet.tscn")

const MAX_HEALTH = 5

var health: int = MAX_HEALTH
var origin_x: float
var facing: float = -1.0
var attack_cooldown: float = 0.4
var stun_time: float = 0.0
var attacking: bool = false
var attack_token: int = 0
var shoot_cooldown: float = 1.0
var aiming: bool = false
var patrolling: bool = false
var pause_timer: float = 0.0      # > 0 while the guard is standing still
var walk_timer: float = 3.0       # time until the next random stop
var glance_timer: float = 0.0
var leg_speed: float = 1.0        # each walk uses a slightly different speed

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	origin_x = global_position.x
	add_to_group("security_guards")
	_clear_alert()
	facing = -1.0 if randf() < 0.5 else 1.0
	pause_timer = randf_range(0.3, 1.5)     # guards do not all start walking at once
	walk_timer = randf_range(2.0, 4.5)
	leg_speed = randf_range(0.8, 1.05)

func _can_see(player: CharacterBody2D) -> bool:
	# only shoot if a straight bullet from the blaster would actually reach the player:
	# same height (bullet lands on their body) and nothing solid in between
	var dy := player.global_position.y - global_position.y
	if dy < -18.0 or dy > 8.0:
		return false
	var gun := global_position + Vector2(0, 2)
	var target := Vector2(player.global_position.x, gun.y)
	var query := PhysicsRayQueryParameters2D.create(gun, target + Vector2(signf(target.x - gun.x) * 4.0, 0), 1)
	query.exclude = [get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit["collider"] == player

# Natural patrol: walk, stop at the ends, stop randomly, glance around.
func _patrol_velocity(delta: float) -> float:
	if pause_timer > 0.0:
		pause_timer -= delta
		glance_timer -= delta
		if glance_timer <= 0.0 and pause_timer > 0.5:
			facing = -facing            # looks the other way for a moment
			glance_timer = randf_range(0.8, 1.6)
		if pause_timer <= 0.0:
			_end_pause()
		return 0.0
	walk_timer -= delta
	if walk_timer <= 0.0:
		_start_pause(randf_range(0.9, 2.2))
		return 0.0
	return facing * speed * leg_speed

func _start_pause(length: float):
	pause_timer = length
	glance_timer = randf_range(0.5, 1.1)

# true if there's floor just ahead of his feet in that direction
func _ground_ahead(dir: float) -> bool:
	var from := global_position + Vector2(dir * 12.0, 20.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 24), 1)
	query.exclude = [get_rid()]
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()

# true if a wall or block is right in front of him
func _wall_ahead(dir: float) -> bool:
	var from := global_position + Vector2(0, 8)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(dir * 14.0, 0), 1)
	query.exclude = [get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and not hit["collider"].is_in_group("player")

# punches only land if nothing solid (like a platform) is between him and the player
func _clear_line_to(player: CharacterBody2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, 4), player.global_position + Vector2(0, 4), 1)
	query.exclude = [get_rid(), player.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _end_pause():
	if patrol_whole_platform:
		walk_timer = randf_range(2.0, 4.5)
		leg_speed = randf_range(0.8, 1.05)
		if not _ground_ahead(facing) or _wall_ahead(facing):
			facing = -facing
		return
	walk_timer = randf_range(2.0, 4.5)
	leg_speed = randf_range(0.8, 1.05)
	# never walk out of the patrol area after looking around
	if global_position.x <= origin_x - patrol_distance + 2.0:
		facing = 1.0
	elif global_position.x >= origin_x + patrol_distance - 2.0:
		facing = -1.0

func _physics_process(delta):
	if health <= 0:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	stun_time = maxf(0.0, stun_time - delta)
	shoot_cooldown = maxf(0.0, shoot_cooldown - delta)
	velocity.y += get_gravity().y * delta
	velocity.x = 0.0
	aiming = false
	patrolling = false
	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if stun_time > 0.0 or attacking:
		move_and_slide()
		return
	if player != null and not player.is_dead and absf(player.global_position.y - global_position.y) < 32.0:
		var distance := player.global_position.x - global_position.x
		if has_gun and absf(distance) <= shoot_range and absf(distance) > 60.0 and _can_see(player):
			# armed: stop, face the player and shoot
			pause_timer = 0.0
			facing = -1.0 if distance < 0.0 else 1.0
			aiming = true
			if shoot_cooldown <= 0.0:
				_shoot(player)
		elif absf(distance) < 120.0 and absf(player.global_position.y - global_position.y) < 20.0:
			pause_timer = 0.0
			facing = -1.0 if distance < 0.0 else 1.0
			if absf(distance) <= 36.0:
				if attack_cooldown <= 0.0:
					_attack(player)
			else:
				velocity.x = facing * speed
		else:
			velocity.x = _patrol_velocity(delta)
			patrolling = true
	else:
		velocity.x = _patrol_velocity(delta)
		patrolling = true
	if patrol_whole_platform:
		var dir := signf(velocity.x)
		if dir != 0.0 and is_on_floor() and (not _ground_ahead(dir) or _wall_ahead(dir)):
			# reached the end of the platform: stop, turn around, take a breather
			if patrolling and pause_timer <= 0.0:
				facing = -dir
				_start_pause(randf_range(1.0, 2.6))
			velocity.x = 0.0
	elif global_position.x <= origin_x - patrol_distance:
		if patrolling:
			if facing < 0.0 and pause_timer <= 0.0:
				# reached the left end: turn around and take a breather
				facing = 1.0
				_start_pause(randf_range(1.0, 2.6))
				velocity.x = 0.0
		else:
			velocity.x = maxf(0.0, velocity.x)
	elif global_position.x >= origin_x + patrol_distance:
		if patrolling:
			if facing > 0.0 and pause_timer <= 0.0:
				facing = -1.0
				_start_pause(randf_range(1.0, 2.6))
				velocity.x = 0.0
		else:
			velocity.x = minf(0.0, velocity.x)
	if velocity.x != 0.0:
		facing = signf(velocity.x)   # always face the way he's walking, no moonwalking
	sprite.flip_h = facing < 0.0
	sprite.offset.x = facing * 8.0
	if not attacking:
		if aiming:
			sprite.play("aim")     # blaster raised, waiting for the next shot
		else:
			sprite.play("run" if velocity.x != 0.0 else "idle")
	move_and_slide()

func _attack(player: CharacterBody2D):
	attacking = true
	attack_cooldown = 0.85
	attack_token += 1
	var token := attack_token
	sprite.play("idle")
	sprite.modulate = Color("ff7868")
	$AlertLabel.text = "!"
	await get_tree().create_timer(0.35).timeout
	if health <= 0 or token != attack_token:
		return
	sprite.modulate = Color.WHITE
	sprite.play("attack")
	if is_instance_valid(player) and not player.is_dead:
		var offset := player.global_position - global_position
		if absf(offset.x) <= 40.0 and absf(offset.y) < 20.0 and offset.x * facing >= -4.0 and _clear_line_to(player):
			player.receive_guard_hit()
	await get_tree().create_timer(0.30).timeout
	if health > 0 and token == attack_token:
		attacking = false
		_clear_alert()

func _shoot(player: CharacterBody2D):
	attacking = true
	shoot_cooldown = shoot_interval
	attack_token += 1
	var token := attack_token
	sprite.play("shoot")                 # raise the blaster, then fire (frame 4)
	sprite.modulate = Color("ffb0a0")    # slight red tint while charging so you can react
	$AlertLabel.text = "!"
	await get_tree().create_timer(4.0 / 9.0).timeout
	if health <= 0 or token != attack_token:
		return
	sprite.modulate = Color.WHITE
	var bullet = BULLET_SCENE.instantiate()
	bullet.direction = facing
	bullet.shooter_rid = get_rid()
	bullet.shot_origin = global_position + Vector2(0, 2)
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position + Vector2(facing * 24.0, 2)
	Sound.play("laser", -8.0)
	await get_tree().create_timer(4.0 / 9.0).timeout   # rest of the animation
	if health > 0 and token == attack_token:
		attacking = false
		_clear_alert()

func receive_hit(player: CharacterBody2D):
	if health <= 0 or stun_time > 0.0:
		return
	var offset := global_position - player.global_position
	var direction := -1.0 if player.get_node("AnimatedSprite2D").flip_h else 1.0
	if absf(offset.x) > 48.0 or absf(offset.y) > 20.0 or offset.x * direction < -4.0:
		return
	if not _clear_line_to(player):
		return   # can't punch him through a platform
	_take_damage()

func receive_projectile_hit():
	if health <= 0 or stun_time > 0.0:
		return
	_take_damage()

func _take_damage():
	health -= 1
	stun_time = 0.15      # short hit flash only, so he can punch right back
	if health <= 0:
		attack_token += 1
		attacking = false
		velocity = Vector2.ZERO
		sprite.modulate = Color.WHITE
		_clear_alert()
	else:
		_flash_hit()
		# hit him while he's idle and he fights back straight away
		if not attacking:
			attack_cooldown = 0.0
	if health <= 0:
		remove_from_group("security_guards")
		$AlertLabel.text = "DEFEATED"
		$CollisionShape2D.set_deferred("disabled", true)
		sprite.play("death")
		await sprite.animation_finished
		queue_free()

func _flash_hit():
	var keep := sprite.modulate
	sprite.modulate = Color(1, 1, 1, 0.5)
	await get_tree().create_timer(0.08).timeout
	if health > 0:
		sprite.modulate = keep

func _clear_alert():
	$AlertLabel.text = ""
