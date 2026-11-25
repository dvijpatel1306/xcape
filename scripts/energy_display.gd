extends PanelContainer

var guard: Node = null
var has_guard: bool = false

func _ready():
	_update_bars()

func _process(_delta):
	_update_bars()

func _update_bars():
	var player = get_tree().get_first_node_in_group("player")
	var level_has_guards := not get_tree().get_nodes_in_group("security_guards").is_empty() or has_guard
	if is_instance_valid(player):
		if player.movement_energy_enabled:
			$Columns/Player/Title.text = "ENERGY"
			$Columns/Player/Bar.max_value = player.MAX_ENERGY
			$Columns/Player/Bar.value = player.energy
			# levels with guards also show a health bar for guard hits
			$Columns/Player/HealthTitle.visible = level_has_guards
			$Columns/Player/HealthBar.visible = level_has_guards
			$Columns/Player/HealthBar.max_value = player.MAX_HEALTH
			$Columns/Player/HealthBar.value = player.health
		else:
			$Columns/Player/Title.text = "HEALTH"
			$Columns/Player/Bar.max_value = player.MAX_HEALTH
			$Columns/Player/Bar.value = player.health
			$Columns/Player/HealthTitle.visible = false
			$Columns/Player/HealthBar.visible = false
	var guards := get_tree().get_nodes_in_group("security_guards")
	if not guards.is_empty():
		# with more than one guard, show the one closest to the player
		guard = guards[0]
		if is_instance_valid(player):
			for g in guards:
				if g.global_position.distance_to(player.global_position) < guard.global_position.distance_to(player.global_position):
					guard = g
		has_guard = true
		$Columns/Guard/Bar.max_value = guard.MAX_HEALTH
	$Columns/Guard.visible = has_guard
	if has_guard:
		var health: int = guard.health if is_instance_valid(guard) else 0
		$Columns/Guard/Bar.value = health
		$Columns/Guard/Title.text = "GUARD" if health > 0 else "GUARD DEFEATED"
