extends Area2D

var opening = false

func _ready():
	body_entered.connect(_on_body_entered)
	$AnimatedSprite2D.play("close")

func _on_body_entered(body):
	if opening or not body.has_method("die"):
		return
	if GameState.has_key:
		opening = true
		Sound.play("clear")
		$AnimatedSprite2D.play("open")
		await get_tree().create_timer(1.0).timeout
		GameState.finish_level()
	else:
		show_locked()

func show_locked():
	$Label.visible = true
	await get_tree().create_timer(1.5).timeout
	$Label.visible = false
