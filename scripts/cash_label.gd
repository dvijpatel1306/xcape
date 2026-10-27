extends Label

func _process(_delta):
	text = "Score: " + str(GameState.get_score())
