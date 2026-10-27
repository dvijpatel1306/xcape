extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)
	$AnimatedSprite2D.play()

func _on_body_entered(body):
	if body.has_method("die"):
		GameState.coins += 1
		queue_free()
		
		
