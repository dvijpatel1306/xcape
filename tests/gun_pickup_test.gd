extends SceneTree

var failed: bool = false

func _initialize():
	_run.call_deferred()

func _check(condition: bool, message: String):
	if not condition:
		push_error(message)
		failed = true

func _frames(count: int):
	for i in range(count):
		await physics_frame
		await process_frame

func _jump_right_to(player, target_x: float):
	Input.action_press("ui_accept")
	Input.action_press("ui_right")
	await _frames(2)
	Input.action_release("ui_accept")
	for frame in range(50):
		if player.global_position.x >= target_x:
			break
		await _frames(1)
	Input.action_release("ui_right")
	await _frames(35)

func _press_shoot(player):
	var event := InputEventKey.new()
	event.physical_keycode = KEY_J
	event.pressed = true
	player._unhandled_input(event)

func _run():
	var state = root.get_node("GameState")
	state._start_at_level(2)
	await _frames(20)
	var player = current_scene.get_node("player")
	_press_shoot(player)
	_check(get_nodes_in_group("player_bullets").is_empty(), "Player must not shoot before collecting the gun.")
	await _jump_right_to(player, 110.0)
	_check(player.is_on_floor() and player.global_position.y < 260.0, "The first raised gun ledge must be reachable with a normal jump.")
	await _jump_right_to(player, 174.0)
	_check(player.is_on_floor() and player.global_position.y < 215.0, "The upper gun ledge must be reachable with the next jump.")
	_check(state.has_gun and player.get_node("HeldGun").visible, "Touching the raised gun must equip and display it.")
	_check(current_scene.get_node_or_null("Pickups/GunPickup") == null, "Collected gun must disappear.")
	var guard = load("res://scenes/security_guard.tscn").instantiate()
	guard.position = player.global_position + Vector2(110, 0)
	current_scene.add_child(guard)
	guard.set_physics_process(false)
	player.get_node("AnimatedSprite2D").flip_h = false
	_press_shoot(player)
	await _frames(18)
	_check(guard.health == 4, "A bullet must damage a guard once.")
	player.shoot_cooldown = 0.0
	player.get_node("AnimatedSprite2D").flip_h = true
	_press_shoot(player)
	await _frames(1)
	var bullets := get_nodes_in_group("player_bullets")
	_check(not bullets.is_empty() and bullets.back().direction == -1.0, "Shooting must follow the player's facing direction.")
	var wall := StaticBody2D.new()
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(8, 60)
	shape_node.shape = shape
	wall.add_child(shape_node)
	wall.position = player.global_position + Vector2(16, 5)
	current_scene.add_child(wall)
	await _frames(2)
	player.shoot_cooldown = 0.0
	guard.stun_time = 0.0
	player.get_node("AnimatedSprite2D").flip_h = false
	_press_shoot(player)
	await _frames(18)
	_check(guard.health == 4, "Walls must block bullets, even when the muzzle extends beyond the wall.")
	player.die(false)
	await create_timer(1.0).timeout
	await _frames(3)
	_check(current_scene.scene_file_path == state.LEVELS[2] and state.has_gun, "Normal retries must retain the collected gun.")
	_check(current_scene.get_node_or_null("Pickups/GunPickup") == null, "Retries must not respawn an already-owned gun pickup.")
	state.finish_level()
	await _frames(3)
	_check(current_scene.scene_file_path == state.LEVELS[3] and state.has_gun and state.checkpoint_has_gun, "The gun must carry into Level 4 and the saved checkpoint.")
	state.retry_game()
	await _frames(3)
	_check(state.has_gun and current_scene.get_node("player/HeldGun").visible, "Checkpoint retries must restore the saved gun.")
	state.start_game()
	await _frames(3)
	_check(not state.has_gun, "New games must start without the gun.")
	if not failed:
		print("PASS: two-jump gun route, collection, J shooting, facing, guard damage, wall blocking, retry persistence, checkpoint weapon and new-game reset.")
	quit(1 if failed else 0)
