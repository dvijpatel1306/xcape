extends Node

const LEVEL = "res://scenes/game.tscn"
const LEVELS = [
	LEVEL,
	"res://scenes/level_2.tscn",
	"res://scenes/level_3.tscn",
	"res://scenes/level_4.tscn",
	"res://scenes/level_5.tscn",
	"res://scenes/level_6.tscn",
]
const MENU = "res://scenes/main_menu.tscn"

var current_level = 0
var has_key = false
var coins = 0
var deaths = 0


func reset_run():
	has_key = false
	coins = 0

func start_game():
	current_level = 0
	has_key = false
	coins = 0
	deaths = 0
	get_tree().call_deferred("change_scene_to_file", LEVEL)

func finish_level():
	# Resolve the scene as well so testing a level with F6 advances correctly.
	current_level = LEVELS.find(get_tree().current_scene.scene_file_path) + 1
	reset_run()
	var next_scene = MENU
	if current_level < LEVELS.size():
		next_scene = LEVELS[current_level]
	get_tree().call_deferred("change_scene_to_file", next_scene)
