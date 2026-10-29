extends SceneTree

var failed: bool = false

func _initialize():
	_run.call_deferred()

func _check(condition: bool, message: String):
	if not condition:
		push_error(message)
		failed = true

func _settle():
	await process_frame
	await process_frame
	await process_frame

func _run():
	var state = root.get_node("GameState")
	var coin_script = load("res://scripts/money.gd")
	for index in range(state.LEVELS.size()):
		state._start_at_level(index)
		await _settle()
		var player = current_scene.get_node("player")
		player.set_physics_process(false)
		var coins: Array = []
		for node in current_scene.find_children("*", "Area2D", true, false):
			if node.get_script() == coin_script:
				coins.append(node)
		_check(coins.size() >= 2, "Each level needs coins for the reward check.")
		state.coins = 99
		coins[0]._on_body_entered(player)
		await _settle()
		_check(state.get_score() == 10000 and state.lives == 4, "Level %d must grant a life at 10000 points." % (index + 1))
		_check(current_scene.get_node("HUD/LivesDisplay/RewardOverlay/Message").visible, "Each level must display the extra-life message.")
		state.coins = 199
		coins[1]._on_body_entered(player)
		await _settle()
		_check(state.get_score() == 20000 and state.lives == 5, "Level %d must grant another life at 20000 points." % (index + 1))
		_check(current_scene.get_node("HUD/LivesDisplay/Faces").get_child_count() == 5, "Every level must show earned lives as faces.")
		print("Level %d: extra lives at 10000 and 20000 points verified." % (index + 1))
	if not failed:
		print("PASS: real coin pickups award recurring 10000-point extra lives in every level.")
	quit(1 if failed else 0)
