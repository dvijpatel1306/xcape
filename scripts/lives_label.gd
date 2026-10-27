extends Label

func _ready():
	_update_lives()

func _process(_delta):
	_update_lives()

func _update_lives():
	text = "Lives: %d / %d" % [GameState.lives, GameState.STARTING_LIVES]
	modulate = Color("ff826e") if GameState.lives <= 1 else Color("ffe2a6")
