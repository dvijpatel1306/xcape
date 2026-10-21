extends Camera2D

const ZOOM_OUT_AMOUNT = 0.5   # smaller number = zooms out more
const ZOOM_SPEED = 6.0

var normal_zoom = Vector2.ONE

func _ready():
	normal_zoom = zoom

func _process(delta):
	var target = normal_zoom
	if Input.is_key_pressed(KEY_Z):
		target = normal_zoom * ZOOM_OUT_AMOUNT
	zoom = zoom.lerp(target, ZOOM_SPEED * delta)
