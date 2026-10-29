extends Label

const SCORE_FONT = preload("res://assets/sprites/brackeys_platformer_assets/fonts/PixelOperator8-Bold.ttf")
const POSITIVE_COLOR = Color("ffd45c")
const NEGATIVE_COLOR = Color("ff5c5c")

func _ready():
	add_theme_font_override("font", SCORE_FONT)
	add_theme_color_override("font_outline_color", Color("191820"))
	_update_score()

func _process(_delta):
	_update_score()

func _update_score():
	var score: int = GameState.get_score()
	text = "Score: " + str(score)
	var score_color := Color.WHITE
	if score > 0:
		score_color = POSITIVE_COLOR
	elif score < 0:
		score_color = NEGATIVE_COLOR
	add_theme_color_override("font_color", score_color)
