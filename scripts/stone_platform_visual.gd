@tool
extends Sprite2D

@export var thin: bool = false   # slim slab for floating ledges
var platform_width: float = 64.0
var pixel_width: float = 1.0

func _ready():
	_fit_platform()

func _process(_delta):
	if Engine.is_editor_hint():
		_fit_platform()

func _fit_platform():
	var collision := get_parent().get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision == null or not collision.shape is RectangleShape2D:
		return
	platform_width = collision.shape.size.x
	pixel_width = 1.0 / maxf(absf(get_parent().scale.x), 0.01)
	texture = null
	region_enabled = false
	position = collision.position
	scale = Vector2.ONE
	queue_redraw()

func _draw():
	var left := -platform_width / 2.0
	# Warm gray stone stands out against the cooler courtyard walls.
	draw_rect(Rect2(left, -3, platform_width, 12 if thin else 23), Color("252a30"))
	var block_width := 28.0 * pixel_width
	for row in range(1 if thin else 2):
		var x := left - row * block_width / 2.0
		var index: int = row
		while x < left + platform_width:
			var start := maxf(left + pixel_width, x + pixel_width)
			var end := minf(left + platform_width - pixel_width, x + block_width - pixel_width)
			if end > start:
				var shade := Color("93928a") if index % 2 == 0 else Color("7c817d")
				draw_rect(Rect2(start, 2 + row * 8, end - start, 7), shade)
				draw_rect(Rect2(start, 2 + row * 8, end - start, 1), Color("b4b4a9"))
			x += block_width
			index += 1
	# Cream coping highlights the actual collision surface at y = -3.
	draw_rect(Rect2(left, -3, platform_width, 3), Color("e1d8b7"))
	draw_rect(Rect2(left, 0, platform_width, 2), Color("b3b29e"))
	for fraction in ([] if thin else [0.18, 0.82]):
		var x: float = left + platform_width * fraction
		draw_colored_polygon(PackedVector2Array([Vector2(x, 19), Vector2(x + 10 * pixel_width, 19), Vector2(x, 31)]), Color("303d48"))
		draw_line(Vector2(x, 20), Vector2(x, 29), Color("7d8b95"), pixel_width)
		draw_rect(Rect2(x + pixel_width, 20, 2 * pixel_width, 2), Color("c7ccd0"))
