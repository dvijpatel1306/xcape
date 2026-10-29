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
	state.coins = 8
	state.deaths = 0
	state.lives = 3
	state.collected_coins.clear()
	var level = load("res://scenes/level_2.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	await _settle()
	for death in range(3):
		state.register_death()
		state.restart_after_death()
		await _settle()
		if death < 2:
			_check(current_scene.scene_file_path == "res://scenes/level_2.tscn", "The first two deaths must restart the current level.")
	_check(current_scene.scene_file_path == state.GAME_OVER, "Third death must open the dedicated Game Over screen.")
	_check(current_scene.get_node("Center/Panel/VBox/Score").text == "Final score: -700", "Game Over must preserve the final score including all death penalties.")
	current_scene.get_node("Center/Panel/VBox/TryAgain").pressed.emit()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVEL, "Try Again must restart at Level 1.")
	_check(state.lives == 3 and state.get_score() == 0 and state.collected_coins.is_empty(), "Try Again must reset lives, score and collected coins.")
	state.lives = 0
	state.deaths = 3
	state.restart_after_death()
	await _settle()
	current_scene.get_node("Center/Panel/VBox/MainMenu").pressed.emit()
	await _settle()
	_check(current_scene.scene_file_path == state.MENU, "Main Menu button must return to the menu.")
	if not failed:
		print("PASS: first two retries, third-death Game Over, final score, Try Again reset and Main Menu navigation.")
	quit(1 if failed else 0)
