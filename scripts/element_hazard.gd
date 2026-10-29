@tool
extends Area2D

enum Kind { FIRE, WATER, WATER_JET }

@export var kind: Kind = Kind.FIRE
@export var width: float = 28.0
@export var height: float = 36.0
@export var off_time: float = 2.2
@export var warning_time: float = 0.8
@export var active_time: float = 1.2
@export var phase_offset: float = 0.0

var elapsed: float = 0.0

func _ready():
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, height)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position.y = height / 2.0 if kind == Kind.WATER else -height / 2.0
	if not Engine.is_editor_hint():
		body_entered.connect(_hit)

func _process(delta):
	elapsed += delta
	queue_redraw()

func _physics_process(_delta):
	if Engine.is_editor_hint() or not _is_active():
		return
	# Also catches a player already overlapping when a vent switches on.
	for body in get_overlapping_bodies():
		_hit(body)

func _phase() -> float:
	return fposmod(elapsed + phase_offset, off_time + warning_time + active_time)

func _is_active() -> bool:
	return kind == Kind.WATER or _phase() >= off_time + warning_time

func _hit(body):
	if _is_active() and body.has_method("die"):
		body.die(kind == Kind.FIRE)

func _draw():
	var left := -width / 2.0
	if kind == Kind.WATER:
		draw_rect(Rect2(left, 0, width, height), Color("174c85"))
		draw_rect(Rect2(left, 3, width, minf(18.0, height)), Color("248ed1"))
		for i in range(int(ceil(width / 8.0))):
			var wave := sin(elapsed * 4.0 + i * 0.8) * 2.0
			draw_rect(Rect2(left + i * 8.0, wave, minf(8.0, width - i * 8.0), 3), Color("a4f2ff"))
		return
	var is_fire := kind == Kind.FIRE
	draw_rect(Rect2(left - 3, 0, width + 6, 6), Color("302b39"))
	draw_rect(Rect2(left, 0, width, 2), Color("f8c261") if is_fire else Color("9aeaff"))
	if _is_active():
		for i in range(int(ceil(width / 4.0))):
			var flame_height := height - 5.0 + sin(elapsed * 16.0 + i * 1.7) * 5.0
			var stripe_width := minf(4.0, width - i * 4.0)
			var x := left + i * 4.0
			draw_rect(Rect2(x, -flame_height, stripe_width, flame_height), Color("f05a28") if is_fire else Color("258fd9"))
			draw_rect(Rect2(x, -flame_height * 0.65, stripe_width, flame_height * 0.65), Color("ffda65") if is_fire else Color("b2f5ff"))
	elif _phase() >= off_time:
		var flash := 0.55 + 0.45 * sin(elapsed * 22.0)
		draw_rect(Rect2(left, -6, width, 6), Color(1.0, 0.65, 0.15, flash) if is_fire else Color(0.4, 0.9, 1.0, flash))
		# Rising sparks / spray show that the vent is about to fire.
		for i in range(3):
			draw_rect(Rect2(left + width * (i + 0.5) / 3.0, -11 - i * 4, 2, 3), Color("ffd37a") if is_fire else Color("b2f5ff"))
