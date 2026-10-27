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
	state.start_game()
	await _settle()
	for number in range(1,4):
		_check(state.checkpoint_level == 0, "Checkpoint must not unlock before clearing Level 3.")
		state.finish_level()
		await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[3] and state.checkpoint_level == 3, "Clearing Level 3 must save Level 4 as the checkpoint.")
	state.lives = 1
	state.register_death()
	state.restart_after_death()
	await _settle()
	_check(current_scene.scene_file_path == state.GAME_OVER, "Losing the last life must still show Game Over.")
	_check(current_scene.get_node("Center/Panel/VBox/TryAgain").text == "Continue from Level 4", "Game Over must show the saved checkpoint.")
	current_scene.get_node("Center/Panel/VBox/TryAgain").pressed.emit()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[3], "Checkpoint retry must start at Level 4, not Level 1.")
	_check(state.lives == 3 and state.get_score() == 0 and current_scene.get_node("player").energy == 100.0, "Checkpoint retry must restore three lives and full energy with a fresh score.")
	state.finish_level()
	await _settle()
	state.register_death()
	state.restart_after_death()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[4] and state.lives == 2, "A normal death in Level 5 must restart Level 5.")
	state.lives = 1
	state.register_death()
	state.restart_after_death()
	await _settle()
	current_scene.get_node("Center/Panel/VBox/TryAgain").pressed.emit()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[3] and state.checkpoint_level == 3, "The checkpoint must remain available for repeated Game Over retries.")
	state.start_game()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVEL and state.checkpoint_level == 0, "Starting a new game must reset the checkpoint.")
	if not failed:
		print("PASS: Level 3 checkpoint unlock, Game Over continuation to Level 4, restored lives/energy, current-level retries and new-game reset.")
	quit(1 if failed else 0)
