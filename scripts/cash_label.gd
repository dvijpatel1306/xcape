extends Label

func _process(_delta):
	text = "Score: " + str(GameState.coins * GameState.COIN_POINTS)
