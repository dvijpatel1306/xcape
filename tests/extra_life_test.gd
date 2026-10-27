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
	for i in range(99):
		state.collect_coin("reward_test/%d" % i)
	_check(state.get_score() == 9900 and state.lives == 3, "No extra life before 10000 points.")
	_check(not current_scene.get_node("HUD/LivesDisplay/RewardOverlay/Message").visible, "No reward message before an extra life is earned.")
	state.collect_coin("reward_test/99")
	await _settle()
	_check(state.get_score() == 10000 and state.lives == 4 and state.bonus_lives_earned == 1, "10000 points must award exactly one extra life.")
	_check(current_scene.get_node("HUD/LivesDisplay/Faces").get_child_count() == 4, "The extra life must have a fourth player-face icon.")
	_check(current_scene.get_node("HUD/LivesDisplay/RewardOverlay/Message").visible, "Earning a life must show the reward message.")
	var first_message_deadline: int = state.extra_life_message_until_msec
	await create_timer(2.8).timeout
	await _settle()
	_check(not current_scene.get_node("HUD/LivesDisplay/RewardOverlay/Message").visible, "The reward message must disappear after a short delay.")
	state.collect_coin("reward_test/99")
	_check(state.lives == 4, "Duplicate coin collection must not grant another life.")
	_check(state.extra_life_message_until_msec == first_message_deadline, "Duplicate rewards must not show a new message.")
	state.register_death()
	_check(state.get_score() == 9500 and state.lives == 3, "Death must retain its normal score and life penalties.")
	for i in range(100,105):
		state.collect_coin("reward_test/%d" % i)
	_check(state.get_score() == 10000 and state.lives == 3, "Crossing the same milestone again must not grant another life.")
	for i in range(105,205):
		state.collect_coin("reward_test/%d" % i)
	await _settle()
	_check(state.get_score() == 20000 and state.lives == 4 and state.bonus_lives_earned == 2, "20000 points must award the next extra life.")
	_check(current_scene.get_node("HUD/LivesDisplay/RewardOverlay/Message").visible, "The next milestone must show the message again.")
	var faces = current_scene.get_node("HUD/LivesDisplay/Faces")
	_check(faces.get_child_count() == 5 and faces.get_child(4).modulate.a < 1.0, "Face display must include bonus lives and dim spent lives.")
	state.finish_level()
	await _settle()
	_check(current_scene.scene_file_path == "res://scenes/level_2.tscn" and state.lives == 4, "Bonus lives must carry into the next level.")
	_check(state.next_extra_life_score == 30000, "Level changes must not reset milestone progress.")
	_check(current_scene.get_node("HUD/LivesDisplay/RewardOverlay/Message").visible, "A recent reward message must survive a level transition.")
	state.start_game()
	await _settle()
	_check(state.lives == 3 and state.bonus_lives_earned == 0 and state.next_extra_life_score == 10000, "Starting a new game must reset bonus-life progress.")
	_check(current_scene.get_node("HUD/LivesDisplay/Faces").get_child_count() == 3, "New game must restore the three-face display.")
	_check(not current_scene.get_node("HUD/LivesDisplay/RewardOverlay/Message").visible, "New game must clear old reward messages.")
	state.coins = 99
	state.lives = 0
	state.collect_coin("too_late")
	_check(state.coins == 99 and state.lives == 0, "Coin collection after Game Over must not revive the player.")
	if not failed:
		print("PASS: 10000-point life milestones, no duplicate rewards, face icons, death penalties, level carryover, new-game reset and Game Over protection.")
	quit(1 if failed else 0)
