extends Control

func _ready():
	$VBox/StartButton.pressed.connect(_on_start)
	$VBox/HowButton.pressed.connect(_on_how)
	$VBox/QuitButton.pressed.connect(_on_quit)
	$HowPanel/VBox/BackButton.pressed.connect(_on_back)

func _on_start():
	Sound.play("click")
	GameState.start_game()

func _on_how():
	Sound.play("click")
	$HowPanel.visible = true

func _on_back():
	Sound.play("click")
	$HowPanel.visible = false

func _on_quit():
	Sound.play("click")
	get_tree().quit()
