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
	for number in range(1,3):
		_check(state.checkpoint_level == 0, "Checkpoint must not unlock before clearing Level 3.")
		state.finish_level()
		await _settle()
	_check(state.checkpoint_level == 0, "Entering Level 3 alone must not unlock the checkpoint.")
	state.has_gun = true
	state.finish_level()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[3] and state.checkpoint_level == 2, "Clearing Level 3 must save Level 3 as the checkpoint.")
	state.register_death()
	state.restart_after_death()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[3], "A death in Level 4 with lives remaining must restart Level 4.")
	_check(state.lives == 2 and state.get_score() == -500 and state.has_gun, "Checkpoint death must preserve remaining lives, score penalty and gun.")
	state.finish_level()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[4], "Clearing replayed levels must allow progression to Level 5.")
	state.register_death()
	state.restart_after_death()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[4] and state.lives == 1, "A death in Level 5 with lives remaining must restart Level 5.")
	state.register_death()
	state.restart_after_death()
	await _settle()
	_check(current_scene.scene_file_path == state.GAME_OVER, "Losing the last life must still show Game Over.")
	_check(current_scene.get_node("Center/Panel/VBox/TryAgain").text == "Continue from Level 3", "Game Over must show Level 3 as the saved checkpoint.")
	current_scene.get_node("Center/Panel/VBox/TryAgain").pressed.emit()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[2], "Game Over continuation must return to Level 3, not Level 1 or 4.")
	_check(state.lives == 3 and state.get_score() == 0 and state.has_gun, "Game Over continuation must restore fresh lives, score and checkpoint gun.")
	state.register_death()
	state.restart_after_death()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVELS[2] and state.lives == 2, "Dying in Level 3 must restart Level 3.")
	state.start_game()
	await _settle()
	_check(current_scene.scene_file_path == state.LEVEL and state.checkpoint_level == 0 and not state.has_gun, "Starting a new game must clear the checkpoint and gun.")
	if not failed:
		print("PASS: Level 3 unlock, same-level retries in Levels 4/5, life/score penalties, checkpoint gun, Game Over continuation and new-game reset.")
	quit(1 if failed else 0)
