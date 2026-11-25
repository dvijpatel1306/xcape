extends Node

const LEVEL = "res://scenes/level_1.tscn"
const LEVELS = [
	LEVEL,
	"res://scenes/level_2.tscn",
	"res://scenes/level_3.tscn",
	"res://scenes/level_4.tscn",
	"res://scenes/level_5.tscn",
]
const MENU = "res://scenes/main_menu.tscn"
const GAME_OVER = "res://scenes/game_over.tscn"
const VICTORY = "res://scenes/victory.tscn"
const COIN_POINTS = 100
const STARTING_LIVES = 3
const DEATH_PENALTY = 500
const EXTRA_LIFE_SCORE = 10000

var current_level = 0
var checkpoint_level: int = 0
var checkpoint_has_gun: bool = false
var has_gun: bool = false
var has_key = false
var coins = 0
var deaths = 0
var lives = STARTING_LIVES
var bonus_lives_earned: int = 0
var next_extra_life_score: int = EXTRA_LIFE_SCORE
var extra_life_message_until_msec: int = 0
var collected_coins: Dictionary = {}

func reset_run():
	has_key = false

func get_score() -> int:
	return coins * COIN_POINTS - deaths * DEATH_PENALTY

func collect_coin(pickup_id: String):
	if lives <= 0 or collected_coins.has(pickup_id):
		return
	collected_coins[pickup_id] = true
	coins += 1
	_award_extra_lives()

func _award_extra_lives():
	# Each score milestone can reward a life only once during this game.
	while get_score() >= next_extra_life_score:
		lives += 1
		bonus_lives_earned += 1
		next_extra_life_score += EXTRA_LIFE_SCORE
		extra_life_message_until_msec = Time.get_ticks_msec() + 2500

func register_death():
	if lives <= 0:
		return
	deaths += 1
	lives -= 1
	has_key = false

func restart_after_death():
	reset_run()
	if lives <= 0:
		get_tree().change_scene_to_file(GAME_OVER)
	else:
		get_tree().reload_current_scene()

func start_game():
	checkpoint_level = 0
	checkpoint_has_gun = false
	_start_at_level(0)

func retry_game():
	_start_at_level(checkpoint_level)

func _start_at_level(level_index: int):
	current_level = level_index
	has_gun = checkpoint_has_gun if level_index > 0 and level_index == checkpoint_level else false
	has_key = false
	coins = 0
	deaths = 0
	lives = STARTING_LIVES
	bonus_lives_earned = 0
	next_extra_life_score = EXTRA_LIFE_SCORE
	extra_life_message_until_msec = 0
	collected_coins.clear()
	get_tree().call_deferred("change_scene_to_file", LEVELS[current_level])

func finish_level():
	if lives <= 0:
		return
	# Resolve the scene as well so testing a level with F6 advances correctly.
	current_level = LEVELS.find(get_tree().current_scene.scene_file_path) + 1
	# Once Level 3 is cleared, Game Over retries return there.
	if current_level == 3:
		checkpoint_level = 2
		checkpoint_has_gun = has_gun
	has_key = false
	collected_coins.clear()
	var next_scene = VICTORY   # after the last level you get the victory screen
	if current_level < LEVELS.size():
		next_scene = LEVELS[current_level]
	get_tree().call_deferred("change_scene_to_file", next_scene)
