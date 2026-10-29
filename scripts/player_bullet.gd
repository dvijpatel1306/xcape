extends Node2D

const SPEED = 520.0
var direction: float = 1.0
var shooter_rid: RID
var shot_origin: Vector2
var first_step: bool = true
var lifetime: float = 1.2

func _ready():
	add_to_group("player_bullets")
	queue_redraw()

func _physics_process(delta):
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	var next_position := global_position + Vector2(direction * SPEED * delta, 0)
	var ray_start := shot_origin if first_step else global_position
	first_step = false
	var query := PhysicsRayQueryParameters2D.create(ray_start, next_position, 3)
	query.exclude = [shooter_rid]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target = hit["collider"]
		if target.has_method("receive_projectile_hit"):
			target.receive_projectile_hit()
		set_physics_process(false)
		queue_free()
		return
	global_position = next_position

func _draw():
	draw_line(Vector2(-direction * 8, 0), Vector2.ZERO, Color("ffb44c"), 3.0)
	draw_circle(Vector2.ZERO, 2.0, Color("fff4c5"))
