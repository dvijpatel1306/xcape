extends Control

func _ready():
	if GameState.checkpoint_level > 0:
		$Center/Panel/VBox/Subtitle.text = "Level 3 cleared. Your checkpoint is saved."
		$Center/Panel/VBox/TryAgain.text = "Continue from Level %d" % (GameState.checkpoint_level + 1)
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
	$Center/Panel.modulate.a = 0.0
	create_tween().tween_property($Center/Panel, "modulate:a", 1.0, 0.3)

func _try_again():
	GameState.retry_game()

func _main_menu():
	get_tree().change_scene_to_file(GameState.MENU)
