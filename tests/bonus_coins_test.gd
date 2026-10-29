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
	var coin_script = load("res://scripts/money.gd")
	for number in range(1, state.LEVELS.size() + 1):
		state.collected_coins.clear()
		var path := "res://scenes/level_%d.tscn" % number
		var level = load(path).instantiate()
		root.add_child(level)
		current_scene = level
		await physics_frame
		await process_frame
		var player = level.get_node("player")
		player.set_physics_process(false)
		var coins: Array = []
		for node in level.find_children("*", "Area2D", true, false):
			if node.get_script() == coin_script:
				coins.append(node)
		_check(coins.size() == [24, 32, 40, 56, 64][number - 1], "Incorrect coin total in Level %d: %d" % [number, coins.size()])
		var ids: Dictionary = {}
		for coin in coins:
			_check(not ids.has(coin.pickup_id), "Duplicate coin identity in Level %d" % number)
			ids[coin.pickup_id] = true
			if not String(coin.name).begins_with("BonusCoin"):
				continue
			_check(absf(coin.global_scale.x - 1.0) < 0.01, "Bonus coins must keep their normal size.")
			var query := PhysicsPointQueryParameters2D.new()
			query.position = coin.global_position
			query.collision_mask = 1
			query.collide_with_areas = false
			query.exclude = [player.get_rid()]
			var solid: Array = level.get_world_2d().direct_space_state.intersect_point(query)
			_check(solid.is_empty(), "Bonus coin inside solid terrain in Level %d: %s at %s" % [number, coin.get_path(), coin.global_position])
		# A coin must award 100 points once and stay collected after a retry.
		state.coins = 0
		state.deaths = 0
		state.lives = 3
		var sample = coins.back()
		var sample_path: NodePath = level.get_path_to(sample)
		sample._on_body_entered(player)
		sample._on_body_entered(player)
		_check(state.get_score() == 100, "Coin must award exactly 100 points once.")
		level.free()
		current_scene = null
		var retry = load(path).instantiate()
		root.add_child(retry)
		current_scene = retry
		await process_frame
		await process_frame
		_check(retry.get_node_or_null(sample_path) == null, "A collected bonus coin must stay collected after retry.")
		retry.free()
		current_scene = null
		print("Checked Level %d: %d coins" % [number, coins.size()])
	if not failed:
		print("PASS: increasing coin totals, unique pickups, unobstructed bonus coins, normal sprite size, 100-point rewards and retry persistence.")
	quit(1 if failed else 0)
