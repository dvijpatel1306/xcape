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
	_check(state.LEVELS.size() == 5, "Game must contain exactly five levels.")
	state.start_game()
	await _settle()
	for number in range(1, 6):
		var expected := "res://scenes/level_%d.tscn" % number
		_check(current_scene.scene_file_path == expected, "Incorrect level progression: " + expected)
		_check(String(current_scene.name) == "Level%d" % number, "Level root name must match its number.")
		if number == 5:
			_check(current_scene.has_node("Hazards/FireVent1") and current_scene.has_node("Hazards/WaterJet"), "Former Level 6 must now be the final Level 5.")
		state.finish_level()
		await _settle()
	_check(current_scene.scene_file_path == state.MENU, "Completing Level 5 must return to the menu.")
	if not failed:
		print("PASS: five-level progression, matching scene names, former Level 6 as Level 5 and final menu transition.")
	quit(1 if failed else 0)
