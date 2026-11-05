extends Node

# Saves the player's controls and volume so they stay the same next time.
const SAVE_PATH = "user://settings.cfg"

# action name: [label shown in the menu, default keys]
const ACTIONS = {
	"move_left": ["Move left", [KEY_LEFT, KEY_A]],
	"move_right": ["Move right", [KEY_RIGHT, KEY_D]],
	"jump": ["Jump", [KEY_SPACE, KEY_UP]],
	"punch": ["Punch", [KEY_F]],
	"shoot": ["Shoot", [KEY_J]],
	"zoom": ["Zoom out (hold)", [KEY_Z]],
}

var music_volume: float = 0.8   # 0.0 to 1.0
var sfx_volume: float = 1.0     # 0.0 to 1.0
var music_muted: bool = false
var sfx_muted: bool = false
var keys = {}                   # action name -> list of keycodes

const SFX_BUS = "SFX"

func _ready():
	_setup_sfx_bus()
	for action in ACTIONS:
		keys[action] = ACTIONS[action][1].duplicate()
	_load()
	for action in ACTIONS:
		_apply_action(action)
	apply_audio.call_deferred()

# Every sound effect player in the game goes on its own SFX bus, so muting
# and volume work for all of them, including lasers and anything added later.
func _setup_sfx_bus():
	if AudioServer.get_bus_index(SFX_BUS) == -1:
		AudioServer.add_bus()
		var idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, SFX_BUS)
		AudioServer.set_bus_send(idx, "Master")
	get_tree().node_added.connect(_on_node_added)
	_move_existing_players(get_tree().root)

func _move_existing_players(node: Node):
	_on_node_added(node)
	for c in node.get_children():
		_move_existing_players(c)

func _on_node_added(node: Node):
	if not (node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D):
		return
	if node == Sound.music_player:
		return
	node.bus = SFX_BUS

func get_label(action: String) -> String:
	return ACTIONS[action][0]

func get_key_text(action: String) -> String:
	var names = []
	for k in keys[action]:
		names.append(OS.get_keycode_string(k))
	if names.is_empty():
		return "None"
	return " / ".join(names)

func set_key(action: String, keycode: int):
	# a key can only do one thing, so take it off any other action first
	for other in keys:
		if other != action and keycode in keys[other]:
			keys[other].erase(keycode)
			_apply_action(other)
	keys[action] = [keycode]
	_apply_action(action)
	save()

func reset_controls():
	for action in ACTIONS:
		keys[action] = ACTIONS[action][1].duplicate()
		_apply_action(action)
	save()

func set_music_volume(value: float):
	music_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	save()

func set_sfx_volume(value: float):
	sfx_volume = clampf(value, 0.0, 1.0)
	apply_audio()
	save()

func set_music_muted(value: bool):
	music_muted = value
	apply_audio()
	save()

func set_sfx_muted(value: bool):
	sfx_muted = value
	apply_audio()
	save()

func apply_audio():
	Sound.music_player.stream_paused = music_muted   # fully stops the music while muted
	if music_muted:
		Sound.music_player.volume_db = -80.0
	else:
		Sound.music_player.volume_db = Sound.MUSIC_BASE_DB + _to_db(music_volume)
	var bus := AudioServer.get_bus_index(SFX_BUS)
	if bus != -1:
		AudioServer.set_bus_mute(bus, sfx_muted)
		AudioServer.set_bus_volume_db(bus, _to_db(sfx_volume))
	Sound.sfx_offset_db = 0.0   # the SFX bus handles volume now

func _to_db(v: float) -> float:
	if v <= 0.001:
		return -80.0
	return linear_to_db(v)

func _apply_action(action: String):
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	InputMap.action_erase_events(action)
	for k in keys[action]:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func save():
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "music_muted", music_muted)
	cfg.set_value("audio", "sfx_muted", sfx_muted)
	for action in keys:
		cfg.set_value("controls", action, keys[action])
	cfg.save(SAVE_PATH)

func _load():
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	music_volume = cfg.get_value("audio", "music", music_volume)
	sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
	music_muted = cfg.get_value("audio", "music_muted", false)
	sfx_muted = cfg.get_value("audio", "sfx_muted", false)
	for action in ACTIONS:
		var saved = cfg.get_value("controls", action, null)
		if saved is Array and saved.size() > 0:
			keys[action] = saved
