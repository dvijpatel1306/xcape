extends CharacterBody2D

@export var patrol_distance: float = 56.0
@export var speed: float = 38.0

const MAX_HEALTH = 5

var health: int = MAX_HEALTH
var origin_x: float
var facing: float = -1.0
var attack_cooldown: float = 0.4
var stun_time: float = 0.0
var attacking: bool = false
var attack_token: int = 0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	origin_x = global_position.x
	add_to_group("security_guards")
	_clear_alert()

func _physics_process(delta):
	if health <= 0:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	stun_time = maxf(0.0, stun_time - delta)
	velocity.y += get_gravity().y * delta
	velocity.x = 0.0
	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if stun_time > 0.0 or attacking:
		move_and_slide()
		return
	if player != null and not player.is_dead and absf(player.global_position.y - global_position.y) < 32.0:
		var distance := player.global_position.x - global_position.x
		if absf(distance) < 120.0:
			facing = -1.0 if distance < 0.0 else 1.0
			if absf(distance) <= 36.0:
				if attack_cooldown <= 0.0:
					_attack(player)
			else:
				velocity.x = facing * speed
		else:
			velocity.x = facing * speed
	else:
		velocity.x = facing * speed
	if global_position.x <= origin_x - patrol_distance:
		facing = 1.0
		velocity.x = maxf(0.0, velocity.x)
	elif global_position.x >= origin_x + patrol_distance:
		facing = -1.0
		velocity.x = minf(0.0, velocity.x)
	sprite.flip_h = facing < 0.0
	sprite.offset.x = facing * 8.0
	if not attacking:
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
		if absf(offset.x) <= 40.0 and absf(offset.y) < 30.0 and offset.x * facing >= -4.0:
			player.receive_guard_hit()
	await get_tree().create_timer(0.30).timeout
	if health > 0 and token == attack_token:
		attacking = false
		_clear_alert()

func receive_hit(player: CharacterBody2D):
	if health <= 0 or stun_time > 0.0:
		return
	var offset := global_position - player.global_position
	var direction := -1.0 if player.get_node("AnimatedSprite2D").flip_h else 1.0
	if absf(offset.x) > 48.0 or absf(offset.y) > 30.0 or offset.x * direction < -4.0:
		return
	_take_damage()

func receive_projectile_hit():
	if health <= 0 or stun_time > 0.0:
		return
	_take_damage()

func _take_damage():
	health -= 1
	attack_token += 1
	attacking = false
	stun_time = 0.35
	velocity = Vector2.ZERO
	sprite.modulate = Color.WHITE
	_clear_alert()
	if health <= 0:
		remove_from_group("security_guards")
		$AlertLabel.text = "DEFEATED"
		$CollisionShape2D.set_deferred("disabled", true)
		sprite.play("death")
		await sprite.animation_finished
		queue_free()
	else:
		sprite.play("hurt")

func _clear_alert():
	$AlertLabel.text = ""
