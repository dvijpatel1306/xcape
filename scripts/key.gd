extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)
	$AnimatedSprite2D.play("spin")

func _on_body_entered(body):
	if body.has_method("die"):
		Sound.play("key")
		GameState.has_key = true
		queue_free()
