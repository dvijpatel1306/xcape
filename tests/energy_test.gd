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

func _run():
	var state = root.get_node("GameState")
	for path in state.LEVELS:
		var check_level = load(path).instantiate()
		_check(check_level.find_children("EnergyPickup*", "Area2D", true, false).size() == (0 if path == "res://scenes/level_2.tscn" else 1), "Level 2 must have no battery; other levels must have one: " + path)
		_check(check_level.get_node("player").movement_energy_enabled == (path != "res://scenes/level_2.tscn"), "Only Level 2 must disable movement energy.")
		check_level.free()
	var combat_level = load("res://scenes/level_2.tscn").instantiate()
	var combat_player = combat_level.get_node("player")
	combat_player._spend_energy(1000.0)
	_check(combat_player.energy == 100.0 and combat_player.health == 5, "Movement drain must not affect Level 2.")
	combat_player.health = 4
	_check(combat_player.restore_energy() and combat_player.health == 5, "Level 2 pickup must heal one punch of damage.")
	_check(not combat_player.restore_energy(), "Level 2 pickup must not exceed five health.")
	combat_level.free()
	state.coins = 10
	state.deaths = 0
	state.lives = 3
	state.collected_coins.clear()
	var level = load("res://scenes/level_3.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	await _frames(12)
	var player = level.get_node("player")
	var starting_energy: float = player.energy
	Input.action_press("ui_right")
	await _frames(20)
	Input.action_release("ui_right")
	_check(player.energy < starting_energy, "Walking right must use energy.")
	var before_left: float = player.energy
	Input.action_press("ui_left")
	await _frames(20)
	Input.action_release("ui_left")
	_check(player.energy < before_left, "Walking left must use energy.")
	await _frames(2)
	var before_idle: float = player.energy
	await _frames(15)
	_check(is_equal_approx(player.energy, before_idle), "Standing still must neither drain nor restore energy.")
	var before_jump: float = player.energy
	Input.action_press("ui_accept")
	await _frames(2)
	Input.action_release("ui_accept")
	_check(is_equal_approx(player.energy, before_jump - player.JUMP_ENERGY_COST), "Jumping must use energy once per jump.")
	await _frames(45)
	player.set_physics_process(false)
	player.energy = 40.0
	var pickup = load("res://scenes/energy_pickup.tscn").instantiate()
	pickup.position = Vector2(-1000, -1000)
	level.add_child(pickup)
	pickup._on_body_entered(player)
	pickup._on_body_entered(player)
	_check(player.energy == 65.0 and pickup.collected, "A pickup must restore 25 energy exactly once.")
	player.energy = 95.0
	_check(player.restore_energy() and player.energy == 100.0, "Energy must not exceed its maximum.")
	var full_pickup = load("res://scenes/energy_pickup.tscn").instantiate()
	full_pickup.position = Vector2(-1000, -1000)
	level.add_child(full_pickup)
	full_pickup._on_body_entered(player)
	_check(not full_pickup.collected, "A full-energy player must leave the pickup available.")
	_check(state.get_score() == 1000 and state.lives == 3, "Draining and restoring energy must not change score or lives.")
	player.energy = 0.01
	player._spend_energy(0.02)
	player._spend_energy(10.0)
	_check(player.is_dead and player.energy == 0.0, "Zero energy must defeat the player.")
	_check(state.lives == 2 and state.get_score() == 500, "Exhaustion must cost exactly one life and 500 points.")
	await create_timer(2.2).timeout
	_check(current_scene.scene_file_path == "res://scenes/level_3.tscn", "Exhaustion with lives left must restart the same level.")
	_check(current_scene.get_node("player").energy == 100.0, "Respawn must restore full energy.")
	if not failed:
		print("PASS: all-stage pickups, Level 2 exemption/healing, left/right/jump energy costs, idle, refill limits, single collection, exhaustion penalty and respawn.")
	quit(1 if failed else 0)
