extends Node

const LEVEL = "res://scenes/game.tscn"
const MENU = "res://scenes/main_menu.tscn"

var has_key = false
var cash = 0
var deaths = 0


func reset_run():
	has_key = false
	cash = 0

func start_game():
	has_key = false
	cash = 0
	deaths = 0
	get_tree().call_deferred("change_scene_to_file", LEVEL)

func finish_level():
	has_key = false
	get_tree().call_deferred("change_scene_to_file", MENU)
