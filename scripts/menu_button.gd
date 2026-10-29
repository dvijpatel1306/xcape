extends Button

var hover_tween: Tween

func _ready():
	resized.connect(_update_pivot)
	_update_pivot()
	mouse_entered.connect(func(): _animate_scale(1.025))
	mouse_exited.connect(func(): _animate_scale(1.015 if has_focus() else 1.0))
	focus_entered.connect(func(): _animate_scale(1.015))
	focus_exited.connect(func(): _animate_scale(1.0))

func _update_pivot():
	pivot_offset = size / 2.0

func _animate_scale(amount: float):
	if hover_tween != null and hover_tween.is_valid():
		hover_tween.kill()
	hover_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	hover_tween.tween_property(self, "scale", Vector2.ONE * amount, 0.12)
