extends SceneTree

var failed: bool = false

func _initialize():
	_run.call_deferred()

func _check(condition: bool, message: String):
	if not condition:
		push_error(message)
		failed = true

func _run():
	var state = root.get_node("GameState")
	state.coins = 0
	state.deaths = 0
	state.lives = 3
	state.collected_coins.clear()
	var level = load("res://scenes/level_2.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	await process_frame
	var player = level.get_node("player")
	var guard = level.get_node("SecurityGuard")
	var door = level.get_node("Exitdoor")
	player.set_physics_process(false)
	guard.set_physics_process(false)
	player.global_position = Vector2(1392, 290)
	guard.global_position = Vector2(1424, 290)
	state.has_key = true
	door._on_body_entered(player)
	_check(not door.opening, "Exit must remain locked while the guard is alive.")
	player.get_node("AnimatedSprite2D").flip_h = true
	guard.receive_hit(player)
	_check(guard.health == 3, "Punches facing away must not hit the guard.")
	player.get_node("AnimatedSprite2D").flip_h = false
	for hit in range(3):
		guard.stun_time = 0.0
		player.attack_cooldown = 0.0
		var event := InputEventKey.new()
		event.physical_keycode = KEY_F
		event.pressed = true
		player._unhandled_input(event)
		await create_timer(0.40).timeout
		_check(guard.health == 2 - hit, "Each punch must remove exactly one guard health.")
	_check(get_nodes_in_group("security_guards").is_empty(), "Defeated guard must release the exit lock.")
	await create_timer(0.5).timeout
	var attacker = load("res://scenes/security_guard.tscn").instantiate()
	attacker.position = Vector2(1424, 290)
	level.add_child(attacker)
	attacker.set_physics_process(false)
	attacker._attack(player)
	_check(attacker.get_node("HealthLabel").text == "!", "Guard strike must show its warning first.")
	await create_timer(0.8).timeout
	_check(player.is_dead, "A guard strike in range must defeat the player.")
	_check(state.lives == 2 and state.get_score() == -500, "Guard strike must cost exactly one life and 500 points.")
	player.die()
	_check(state.lives == 2, "Repeated death callbacks must not cost extra lives.")
	if not failed:
		print("PASS: punch direction, three-hit guard defeat, exit lock, warning, death penalty and duplicate-death protection.")
	quit(1 if failed else 0)
