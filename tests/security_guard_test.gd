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
	var energy = level.get_node("HUD/EnergyDisplay")
	player.set_physics_process(false)
	guard.set_physics_process(false)
	player.global_position = Vector2(1392, 290)
	guard.global_position = Vector2(1424, 290)
	state.has_key = true
	door._on_body_entered(player)
	_check(not door.opening, "Exit must remain locked while the guard is alive.")
	player.get_node("AnimatedSprite2D").flip_h = true
	guard.receive_hit(player)
	_check(guard.health == 5, "Punches facing away must not hit the guard.")
	player.get_node("AnimatedSprite2D").flip_h = false
	for hit in range(5):
		guard.stun_time = 0.0
		player.attack_cooldown = 0.0
		var event := InputEventKey.new()
		event.physical_keycode = KEY_F
		event.pressed = true
		player._unhandled_input(event)
		await create_timer(0.40).timeout
		# Wait for the chained animation timers even on slower test frames.
		for frame in range(60):
			if not player.is_attacking:
				break
			await process_frame
		_check(guard.health == 4 - hit, "Each punch must remove exactly one guard health.")
		_check(energy.get_node("Columns/Guard/Bar").value == guard.health, "Guard energy bar must track punch damage.")
	_check(get_nodes_in_group("security_guards").is_empty(), "Defeated guard must release the exit lock.")
	await create_timer(0.5).timeout
	var attacker = load("res://scenes/security_guard.tscn").instantiate()
	attacker.position = Vector2(1424, 290)
	level.add_child(attacker)
	attacker.set_physics_process(false)
	for hit in range(5):
		attacker._attack(player)
		_check(attacker.get_node("AlertLabel").text == "!", "Guard strike must show its warning first.")
		await create_timer(0.4).timeout
		_check(player.health == 4 - hit, "Each guard punch must remove exactly one health.")
		_check(energy.get_node("Columns/Player/Bar").value == player.health, "Player energy bar must track punch damage.")
		if hit < 4:
			_check(not player.is_dead and state.lives == 3 and state.get_score() == 0, "First four punches must not cost lives or points.")
			player.receive_guard_hit()
			_check(player.health == 4 - hit, "Hit protection must prevent double damage.")
			await create_timer(0.55).timeout
	_check(player.is_dead, "The fifth guard punch must defeat the player.")
	_check(state.lives == 2 and state.get_score() == -500, "Fifth punch must cost exactly one life and 500 points.")
	player.die()
	_check(state.lives == 2, "Repeated death callbacks must not cost extra lives.")
	await create_timer(2.2).timeout
	var respawned = current_scene.get_node("player")
	_check(not respawned.is_dead and respawned.health == 5, "Respawn must restore five health.")
	_check(state.lives == 2 and state.get_score() == -500, "Respawn must preserve life and score penalties.")
	if not failed:
		print("PASS: player punches, guard defeat, exit lock, five-hit player health, hit protection, life/score penalty, full-health respawn and both energy bars.")
	quit(1 if failed else 0)
