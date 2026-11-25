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
	var right := platform_width / 2.0
	if thin:
		draw_rect(Rect2(left, -3, platform_width, 12), Color("141e29"))
		draw_rect(Rect2(left + pixel_width, 3, platform_width - pixel_width * 2, 3), Color("344f65"))
		draw_rect(Rect2(left, 6, platform_width, 3), Color("6f8797"))
	else:
		draw_rect(Rect2(left, -3, platform_width, 24), Color("141e29"))
		draw_rect(Rect2(left + pixel_width, 3, platform_width - pixel_width * 2, 14), Color("344f65"))
		draw_rect(Rect2(left, 17, platform_width, 4), Color("6f8797"))
	# High-contrast safety stripes mark the unchanged landing edge.
	draw_rect(Rect2(left, -3, platform_width, 6), Color("f6c44c"))
	var x := left + 6.0 * pixel_width
	while x < right:
		var end := minf(right, x + 6.0 * pixel_width)
		draw_colored_polygon(PackedVector2Array([Vector2(x, -3), Vector2(end, -3), Vector2(maxf(left, end - 4 * pixel_width), 3), Vector2(maxf(left, x - 4 * pixel_width), 3)]), Color("27303a"))
		x += 14.0 * pixel_width
	draw_line(Vector2(left, -3), Vector2(right, -3), Color("ffe5a0"), 1.0)
	# Repeated steel trusses and bright bolts give the beam depth.
	x = left + 4.0 * pixel_width
	while not thin and x < right - 4.0 * pixel_width:
		var end := minf(right - 2 * pixel_width, x + 22.0 * pixel_width)
		draw_line(Vector2(x, 5), Vector2(end, 15), Color("8fa3b0"), 2.0 * pixel_width)
		draw_line(Vector2(x, 15), Vector2(end, 5), Color("536d80"), 2.0 * pixel_width)
		draw_rect(Rect2(x, 5, 2 * pixel_width, 2), Color("d3dce0"))
		draw_rect(Rect2(x, 14, 2 * pixel_width, 2), Color("d3dce0"))
		x += 26.0 * pixel_width
