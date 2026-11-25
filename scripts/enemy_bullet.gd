extends Node2D

# A guard's bullet. It flies straight and hurts the player if it touches them.
const SPEED = 280.0
var direction: float = 1.0
var shooter_rid: RID
var shot_origin: Vector2
var first_step: bool = true
var lifetime: float = 1.6

func _ready():
	queue_redraw()

func _physics_process(delta):
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	var next_position := global_position + Vector2(direction * SPEED * delta, 0)
	var ray_start := shot_origin if first_step else global_position
	first_step = false
	var query := PhysicsRayQueryParameters2D.create(ray_start, next_position, 1)
	query.exclude = [shooter_rid]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target = hit["collider"]
		if target.is_in_group("player") and target.has_method("receive_guard_hit"):
			target.receive_guard_hit()
		set_physics_process(false)
		queue_free()
		return
	global_position = next_position

func _draw():
	# glowing plasma bolt with a short fading trail
	var back := -direction
	for i in range(5):
		var f := 1.0 - float(i) / 5.0
		draw_circle(Vector2(back * (4 + i * 4), 0), 2.2 * f, Color(0.3, 0.9, 1.0, 0.45 * f))
	draw_circle(Vector2.ZERO, 5.0, Color(0.3, 0.85, 1.0, 0.25))
	draw_circle(Vector2.ZERO, 3.2, Color(0.4, 0.95, 1.0, 0.9))
	draw_circle(Vector2.ZERO, 1.6, Color(1, 1, 1, 1))
