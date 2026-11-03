extends Area2D

var opening = false

func _ready():
	body_entered.connect(_on_body_entered)
	$AnimatedSprite2D.play("close")

func _on_body_entered(body):
	if opening or not body.has_method("die"):
		return
	if body.is_dead:
		return
	if GameState.has_key:
		if not get_tree().get_nodes_in_group("security_guards").is_empty():
			$Label.text = "Defeat the guard!"
			show_locked()
			return
		opening = true
		Sound.play("clear")
		$AnimatedSprite2D.play("open")
		await get_tree().create_timer(1.0).timeout
		if is_instance_valid(body) and not body.is_dead:
			GameState.finish_level()
	else:
		$Label.text = "Need the Key!"
		show_locked()

func show_locked():
	$Label.visible = true
	await get_tree().create_timer(1.5).timeout
	$Label.visible = false
