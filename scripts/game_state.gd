extends Node

const LEVEL = "res://scenes/level_1.tscn"
const LEVELS = [
	LEVEL,
	"res://scenes/level_2.tscn",
	"res://scenes/level_3.tscn",
	"res://scenes/level_4.tscn",
	"res://scenes/level_5.tscn",
	"res://scenes/level_6.tscn",
]
const MENU = "res://scenes/main_menu.tscn"
const GAME_OVER = "res://scenes/game_over.tscn"
const COIN_POINTS = 100
const STARTING_LIVES = 3
const DEATH_PENALTY = 500

var current_level = 0
var has_key = false
var coins = 0
var deaths = 0
var lives = STARTING_LIVES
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
	current_level = 0
	has_key = false
	coins = 0
	deaths = 0
	lives = STARTING_LIVES
	collected_coins.clear()
	get_tree().call_deferred("change_scene_to_file", LEVEL)

func finish_level():
	if lives <= 0:
		return
	# Resolve the scene as well so testing a level with F6 advances correctly.
	current_level = LEVELS.find(get_tree().current_scene.scene_file_path) + 1
	has_key = false
	collected_coins.clear()
	var next_scene = MENU
	if current_level < LEVELS.size():
		next_scene = LEVELS[current_level]
	get_tree().call_deferred("change_scene_to_file", next_scene)
