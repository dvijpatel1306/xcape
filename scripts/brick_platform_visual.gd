@tool
extends Sprite2D

# Match each existing collision shape without changing the platform's physics.
var platform_width: float = 64.0
var brick_width: float = 16.0

func _ready():
	_fit_platform()

func _process(_delta):
	if Engine.is_editor_hint():
		_fit_platform()

func _fit_platform():
	var collision := get_parent().get_node("CollisionShape2D") as CollisionShape2D
	var rectangle := collision.shape as RectangleShape2D
	platform_width = rectangle.size.x
	brick_width = 16.0 / absf(get_parent().scale.x)
	texture = null
	region_enabled = false
	position = collision.position
	scale = Vector2.ONE
	queue_redraw()

func _draw():
	var left := -platform_width / 2.0
	var top := -3.0
	# A thick dark border keeps the silhouette visible over grass and trees.
	draw_rect(Rect2(left, top, platform_width, 20.0), Color("40252b"))
	var inset := 1.0 / absf(get_parent().scale.x)
	draw_rect(Rect2(left + inset, top + 2.0, platform_width - inset * 2.0, 15.0), Color("e4b38e"))
	for row in range(2):
		var x := left - brick_width * 0.5 * row
		while x < left + platform_width:
			var start := maxf(x + inset, left + inset)
			var finish := minf(x + brick_width - inset, left + platform_width - inset)
			if finish > start:
				var color := Color("c9543c") if row == 0 else Color("a63c32")
				draw_rect(Rect2(start, top + 3.0 + row * 7.0, finish - start, 6.0), color)
				draw_rect(Rect2(start, top + 3.0 + row * 7.0, finish - start, 1.0), Color("ee8260"))
			x += brick_width
	# The bright upper lip marks the actual landing surface.
	draw_rect(Rect2(left, top, platform_width, 2.0), Color("ffe2a6"))
