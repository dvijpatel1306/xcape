@tool
extends Area2D

@export var restore_amount: float = 25.0

var elapsed: float = 0.0
var collected: bool = false

func _ready():
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)

func _process(delta):
	elapsed += delta
	queue_redraw()

func _on_body_entered(body):
	if collected or not body.has_method("restore_energy"):
		return
	# Leave the pickup available if the player is already full.
	if body.restore_energy(restore_amount):
		collected = true
		queue_free()

func _draw():
	draw_set_transform(Vector2(0, sin(elapsed * 3.0) * 2.0))
	draw_circle(Vector2.ZERO, 17, Color(0.15, 1.0, 0.65, 0.12))
	draw_rect(Rect2(-9, -12, 18, 24), Color("12352e"))
	draw_rect(Rect2(-7, -10, 14, 20), Color("23b980"))
	draw_rect(Rect2(-7, -10, 2, 20), Color("85ffd0"))
	draw_rect(Rect2(-4, -15, 8, 3), Color("b9ded0"))
	draw_rect(Rect2(-5, 10, 10, 2), Color("087d5d"))
	draw_colored_polygon(PackedVector2Array([Vector2(1, -8), Vector2(-5, 1), Vector2(-1, 1), Vector2(-2, 8), Vector2(5, -2), Vector2(1, -2)]), Color("fff19c"))
