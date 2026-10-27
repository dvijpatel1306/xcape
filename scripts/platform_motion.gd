extends AnimatableBody2D

@export var travel = Vector2(192, 0)
@export var duration = 5.0

var origin = Vector2.ZERO
var elapsed = 0.0

func _ready():
	origin = position

func _physics_process(delta):
	elapsed += delta
	var progress = (1.0 - cos(elapsed * TAU / duration)) * 0.5
	position = origin + travel * progress
