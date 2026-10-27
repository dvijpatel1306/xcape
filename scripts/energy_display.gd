extends PanelContainer

var guard: Node = null
var has_guard: bool = false

func _ready():
	_update_bars()

func _process(_delta):
	_update_bars()

func _update_bars():
	var player = get_tree().get_first_node_in_group("player")
	if is_instance_valid(player):
		if player.movement_energy_enabled:
			$Columns/Player/Title.text = "PLAYER ENERGY"
			$Columns/Player/Bar.max_value = player.MAX_ENERGY
			$Columns/Player/Bar.value = player.energy
		else:
			$Columns/Player/Title.text = "PLAYER"
			$Columns/Player/Bar.max_value = player.MAX_HEALTH
			$Columns/Player/Bar.value = player.health
	var guards := get_tree().get_nodes_in_group("security_guards")
	if not guards.is_empty():
		guard = guards[0]
		has_guard = true
		$Columns/Guard/Bar.max_value = guard.MAX_HEALTH
	$Columns/Guard.visible = has_guard
	if has_guard:
		var health: int = guard.health if is_instance_valid(guard) else 0
		$Columns/Guard/Bar.value = health
		$Columns/Guard/Title.text = "GUARD" if health > 0 else "GUARD DEFEATED"
