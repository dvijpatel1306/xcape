extends Area2D

var pickup_id: String

func _ready():
	var level: Node = self
	while level.get_parent() != get_tree().root:
		level = level.get_parent()
	pickup_id = level.scene_file_path + ":" + str(level.get_path_to(self))
	if GameState.collected_coins.has(pickup_id):
		queue_free()
		return
	body_entered.connect(_on_body_entered)
	$AnimatedSprite2D.play()

func _on_body_entered(body):
	if body.has_method("die") and not body.is_dead and GameState.lives > 0:
		Sound.play("coin")
		GameState.collect_coin(pickup_id)
		queue_free()
