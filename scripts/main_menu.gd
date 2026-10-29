extends Control

func _ready():
	$VBox/StartButton.pressed.connect(_on_start)
	$VBox/HowButton.pressed.connect(_on_how)
	$VBox/QuitButton.pressed.connect(_on_quit)
	$HowPanel/VBox/BackButton.pressed.connect(_on_back)
	$VBox/StartButton.grab_focus()
	$VBox.modulate.a = 0.0
	$MenuCard.modulate.a = 0.0
	var intro := create_tween().set_parallel(true)
	intro.tween_property($VBox, "modulate:a", 1.0, 0.35)
	intro.tween_property($MenuCard, "modulate:a", 1.0, 0.35)

func _on_start():
	Sound.play("click")
	GameState.start_game()

func _on_how():
	Sound.play("click")
	$MenuCard.visible = false
	$VBox.visible = false
	$HowPanel.visible = true
	$HowPanel/VBox/Scroll.scroll_vertical = 0
	$HowPanel/VBox/BackButton.grab_focus()

func _on_back():
	Sound.play("click")
	$MenuCard.visible = true
	$HowPanel.visible = false
	$VBox.visible = true
	$VBox/HowButton.grab_focus()

func _unhandled_input(event):
	if $HowPanel.visible and event.is_action_pressed("ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()

func _on_quit():
	Sound.play("click")
	get_tree().quit()