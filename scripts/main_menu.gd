extends Control

func _ready():
	if GameState.lives <= 0:
		$VBox/RunResult.text = "GAME OVER\nFinal score: %d\nSelect Start for three new lives." % GameState.get_score()
		$VBox/RunResult.visible = true
	$VBox/StartButton.pressed.connect(_on_start)
	$VBox/HowButton.pressed.connect(_on_how)
	$VBox/QuitButton.pressed.connect(_on_quit)
	$HowPanel/VBox/BackButton.pressed.connect(_on_back)

func _on_start():
	GameState.start_game()

func _on_how():
	$VBox.visible = false
	$HowPanel.visible = true
	$HowPanel/VBox/Scroll.scroll_vertical = 0
	$HowPanel/VBox/BackButton.grab_focus()

func _on_back():
	$HowPanel.visible = false
	$VBox.visible = true
	$VBox/HowButton.grab_focus()

func _unhandled_input(event):
	if $HowPanel.visible and event.is_action_pressed("ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()

func _on_quit():
	get_tree().quit()
