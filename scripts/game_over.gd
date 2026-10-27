extends Control

func _ready():
	var score: int = GameState.get_score()
	$Center/Panel/VBox/Score.text = "Final score: %d" % score
	var score_color := Color.WHITE
	if score > 0:
		score_color = Color("ffd45c")
	elif score < 0:
		score_color = Color("ff5c5c")
	$Center/Panel/VBox/Score.add_theme_color_override("font_color", score_color)
	$Center/Panel/VBox/Details.text = "Coins collected: %d\nLives lost: %d / %d" % [GameState.coins, GameState.deaths, GameState.STARTING_LIVES + GameState.bonus_lives_earned]
	$Center/Panel/VBox/TryAgain.pressed.connect(_try_again)
	$Center/Panel/VBox/MainMenu.pressed.connect(_main_menu)
	$Center/Panel/VBox/TryAgain.grab_focus()

func _try_again():
	GameState.start_game()

func _main_menu():
	get_tree().change_scene_to_file(GameState.MENU)
