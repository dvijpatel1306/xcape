@tool
extends Area2D

var elapsed: float = 0.0

func _ready():
	if Engine.is_editor_hint():
		return
	if GameState.has_gun:
		queue_free()
		return
	body_entered.connect(_on_body_entered)

func _process(delta):
	elapsed += delta
	$GunVisual.position.y = sin(elapsed * 3.0) * 2.0
	queue_redraw()

func _on_body_entered(body):
	if body.has_method("equip_gun") and not body.is_dead:
		body.equip_gun()
		queue_free()

func _draw():
	draw_circle(Vector2.ZERO, 23, Color(1.0, 0.8, 0.35, 0.13))
	draw_arc(Vector2.ZERO, 20, 0, TAU, 24, Color(1.0, 0.8, 0.35, 0.55), 1.0)
