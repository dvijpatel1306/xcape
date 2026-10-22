extends Label

func _process(_delta):
	text = "Cash: " + str(GameState.cash)
