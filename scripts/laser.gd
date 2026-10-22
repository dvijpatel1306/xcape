extends Area2D

@export var length = 96.0       # how long the beam is, in pixels
@export var warn_time = 0.6
@export var on_time = 1.5
@export var off_time = 1.5
@export var start_delay = 0.0

func _ready():
	body_entered.connect(_on_body_entered)
	$Beam.scale.y = length / 32.0
	$Impact.position = Vector2(0, 8 + length)
	var shape = RectangleShape2D.new()
	shape.size = Vector2(8, length)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(0, 8 + length / 2.0)
	set_state("off")
	if start_delay > 0:
		await get_tree().create_timer(start_delay).timeout
	while true:
		set_state("warn")
		await get_tree().create_timer(warn_time).timeout
		set_state("on")
		await get_tree().physics_frame
		# catch anyone standing in the beam when it fires
		for b in get_overlapping_bodies():
			_on_body_entered(b)
		await get_tree().create_timer(on_time).timeout
		set_state("off")
		await get_tree().create_timer(off_time).timeout

func set_state(s):
	$Emitter.play(s)
	$Beam.visible = (s != "off")
	if s != "off":
		$Beam.play(s)
	$Impact.visible = (s == "on")
	if s == "on":
		$Impact.play()
	$CollisionShape2D.set_deferred("disabled", s != "on")

func _on_body_entered(body):
	if body.has_method("die"):
		body.die()
