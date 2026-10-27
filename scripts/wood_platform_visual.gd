@tool
extends Sprite2D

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
	draw_rect(Rect2(left, -3, platform_width, 20), Color("302019"))
	draw_rect(Rect2(left + pixel_width, -1, platform_width - pixel_width * 2, 7), Color("bb7d43"))
	draw_rect(Rect2(left + pixel_width, 7, platform_width - pixel_width * 2, 7), Color("8f572f"))
	# Bright upper edge marks the unchanged landing surface.
	draw_rect(Rect2(left, -3, platform_width, 2), Color("efc58a"))
	var x := left + 7.0 * pixel_width
	var index: int = 0
	while x < left + platform_width - 5.0 * pixel_width:
		var grain_length := minf(14.0 * pixel_width, left + platform_width - x - pixel_width)
		draw_rect(Rect2(x, 2, grain_length, 1), Color("e0a262"))
		draw_rect(Rect2(x + 2 * pixel_width, 10, maxf(pixel_width, grain_length - 4 * pixel_width), 1), Color("613a25"))
		if index % 2 == 0:
			draw_rect(Rect2(x, -1, pixel_width, 7), Color("5e3927"))
		x += 24.0 * pixel_width
		index += 1
	# Steel straps and rivets distinguish these from the old thin ledges.
	for fraction in [0.16, 0.84]:
		var strap_x: float = left + platform_width * fraction
		draw_rect(Rect2(strap_x, -1, 4 * pixel_width, 18), Color("424d58"))
		draw_rect(Rect2(strap_x, -1, pixel_width, 18), Color("84919b"))
		for y in [2, 12]:
			draw_rect(Rect2(strap_x + pixel_width, y, 2 * pixel_width, 2), Color("c5c9c9"))
