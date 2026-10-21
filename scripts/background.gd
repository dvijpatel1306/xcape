extends Node

func _ready():
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit():
	var screen = get_viewport().get_visible_rect().size
	for s in get_children():
		if s is Sprite2D and s.texture:
			var tex = s.texture.get_size()
			var k = max(screen.x / tex.x, screen.y / tex.y)
			s.scale = Vector2(k, k)
			s.position = screen / 2
