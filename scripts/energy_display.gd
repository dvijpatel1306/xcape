extends PanelContainer

var guard: Node = null
var has_guard: bool = false

const ENERGY_FULL = Color(0.23, 0.88, 0.5)    # green
const ENERGY_MID = Color(1.0, 0.8, 0.2)       # yellow
const ENERGY_LOW = Color(1.0, 0.27, 0.22)     # red

var energy_fill: StyleBoxFlat
var normal_fill_color: Color
var blink_time: float = 0.0

func _ready():
	# own copy of the fill so changing its color only affects this bar
	energy_fill = $Columns/Player/Bar.get_theme_stylebox("fill").duplicate()
	$Columns/Player/Bar.add_theme_stylebox_override("fill", energy_fill)
	normal_fill_color = energy_fill.bg_color
	_update_bars()

func _process(delta):
	blink_time += delta
	_update_bars()

# Energy bar goes green, then yellow below 50%, then red and blinking below 25%.
func _color_energy_bar(energy: float, max_energy: float):
	var ratio := energy / max_energy
	var color: Color
	if ratio > 0.5:
		color = ENERGY_FULL
	elif ratio > 0.25:
		color = ENERGY_MID
	else:
		color = ENERGY_LOW
		if ratio > 0.0 and sin(blink_time * 10.0) > 0.0:
			color = color.lightened(0.45)
	energy_fill.bg_color = color

func _update_bars():
	var player = get_tree().get_first_node_in_group("player")
	var level_has_guards := not get_tree().get_nodes_in_group("security_guards").is_empty() or has_guard
	if is_instance_valid(player):
		if player.movement_energy_enabled:
			$Columns/Player/Title.text = "ENERGY"
			$Columns/Player/Bar.max_value = player.MAX_ENERGY
			$Columns/Player/Bar.value = player.energy
			_color_energy_bar(player.energy, player.MAX_ENERGY)
			# levels with guards also show a health bar for guard hits
			$Columns/Player/HealthTitle.visible = level_has_guards
			$Columns/Player/HealthBar.visible = level_has_guards
			$Columns/Player/HealthBar.max_value = player.MAX_HEALTH
			$Columns/Player/HealthBar.value = player.health
		else:
			$Columns/Player/Title.text = "HEALTH"
			$Columns/Player/Bar.max_value = player.MAX_HEALTH
			$Columns/Player/Bar.value = player.health
			energy_fill.bg_color = normal_fill_color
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
