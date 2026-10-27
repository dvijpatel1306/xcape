extends PanelContainer

var displayed_lives: int = -1
var displayed_total: int = -1

func _ready():
	_update_lives()
	_update_reward_message()

func _process(_delta):
	_update_lives()
	_update_reward_message()

func _update_reward_message():
	var remaining: float = (GameState.extra_life_message_until_msec - Time.get_ticks_msec()) / 1000.0
	$RewardOverlay/Message.visible = remaining > 0.0
	$RewardOverlay/Message.modulate.a = clampf(remaining / 0.5, 0.0, 1.0)

func _update_lives():
	var total_lives: int = GameState.STARTING_LIVES + GameState.bonus_lives_earned
	if displayed_lives == GameState.lives and displayed_total == total_lives:
		return
	displayed_lives = GameState.lives
	displayed_total = total_lives
	while $Faces.get_child_count() < total_lives:
		var new_face := $Faces/Face1.duplicate() as TextureRect
		$Faces.add_child(new_face)
	while $Faces.get_child_count() > total_lives:
		var last_face := $Faces.get_child($Faces.get_child_count() - 1)
		$Faces.remove_child(last_face)
		last_face.queue_free()
	# Grow toward the left so the right edge stays pinned to the screen.
	offset_left = -18.0 - (16.0 + total_lives * 36.0 + (total_lives - 1) * 8.0)
	for i in range($Faces.get_child_count()):
		var face := $Faces.get_child(i) as TextureRect
		face.modulate = Color.WHITE if i < displayed_lives else Color(0.35, 0.35, 0.35, 0.35)
	tooltip_text = "%d lives remaining | Next extra life: %d points" % [displayed_lives, GameState.next_extra_life_score]
