extends Control

func _ready():
	$VBox/StartButton.pressed.connect(_on_start)
	$VBox/HowButton.pressed.connect(_on_how)
	$VBox/QuitButton.pressed.connect(_on_quit)
	$HowPanel/VBox/BackButton.pressed.connect(_on_back)

func _on_start():
	GameState.start_game()

func _on_how():
	$HowPanel.visible = true

func _on_back():
	$HowPanel.visible = false

func _on_quit():
	get_tree().quit()
