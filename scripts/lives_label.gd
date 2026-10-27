extends PanelContainer

var displayed_lives: int = -1

func _ready():
	_update_lives()

func _process(_delta):
	_update_lives()

func _update_lives():
	if displayed_lives == GameState.lives:
		return
	displayed_lives = GameState.lives
	for i in range($Faces.get_child_count()):
		var face := $Faces.get_child(i) as TextureRect
		face.modulate = Color.WHITE if i < displayed_lives else Color(0.35, 0.35, 0.35, 0.35)
	tooltip_text = "%d of %d lives remaining" % [displayed_lives, GameState.STARTING_LIVES]
