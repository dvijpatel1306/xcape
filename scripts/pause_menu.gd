extends CanvasLayer

# Pause menu that opens when you press Esc during a level.
# It builds itself in code, so no scene needs to be edited.

const GOLD = Color(1, 0.84, 0.43)
const MENU_THEME = "res://themes/menu_theme.tres"

var panel: PanelContainer
var title_label: Label
var page_main: VBoxContainer
var page_controls: VBoxContainer
var page_audio: VBoxContainer
var pages: Array[VBoxContainer] = []
var key_buttons = {}
var waiting_action: String = ""
var music_value_label: Label
var sfx_value_label: Label
var music_mute_button: Button
var sfx_mute_button: Button
var first_main_button: Button

func _ready():
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS    # keeps working while the game is paused
	Sound.process_mode = Node.PROCESS_MODE_ALWAYS   # so music and clicks still play while paused
	visible = false
	_build()

# ---------------- opening and closing ----------------

func _in_level() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return false
	return GameState.LEVELS.has(scene.scene_file_path)

func _player_is_dead() -> bool:
	for p in get_tree().get_nodes_in_group("player"):
		if p.get("is_dead"):
			return true
	return false

func open_menu():
	Sound.play("click")
	_show_page(page_main)
	visible = true
	get_tree().paused = true
	first_main_button.grab_focus()

func close_menu():
	waiting_action = ""
	visible = false
	get_tree().paused = false

func _unhandled_input(event):
	if not event.is_action_pressed("ui_cancel"):
		return
	if visible:
		if page_main.visible:
			Sound.play("click")
			close_menu()
		else:
			_go_back()
		get_viewport().set_input_as_handled()
	elif _in_level() and not _player_is_dead():
		open_menu()
		get_viewport().set_input_as_handled()

func _go_back():
	Sound.play("click")
	waiting_action = ""
	_show_page(page_main)
	first_main_button.grab_focus()

func _show_page(page: VBoxContainer):
	for p in pages:
		p.visible = (p == page)
	if page == page_main:
		title_label.text = "PAUSED"
	elif page == page_controls:
		title_label.text = "SETTINGS"
		_refresh_keys()
	else:
		title_label.text = "MUSIC AND SOUND"
		_refresh_mute_buttons()

# ---------------- building the screen ----------------

func _build():
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists(MENU_THEME):
		root.theme = load(MENU_THEME)
	add_child(root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.6)
	root.add_child(dim)

	panel = PanelContainer.new()
	# small box in the middle that only grows as big as what is inside it
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = Vector2(440, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.075, 0.1, 0.98)
	style.border_color = Color(0.78, 0.63, 0.36, 0.85)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	panel.add_child(outer)

	# header: title on the left, X on the right
	var header := HBoxContainer.new()
	outer.add_child(header)
	title_label = Label.new()
	title_label.text = "PAUSED"
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_color_override("font_color", GOLD)
	title_label.add_theme_font_size_override("font_size", 26)
	header.add_child(title_label)
	var x_button := Button.new()
	x_button.text = "X"
	x_button.tooltip_text = "Close (Esc)"
	x_button.custom_minimum_size = Vector2(40, 40)
	x_button.pressed.connect(_on_x_pressed)
	header.add_child(x_button)

	page_main = _new_page(outer)
	page_controls = _new_page(outer)
	page_audio = _new_page(outer)
	_build_main_page()
	_build_controls_page()
	_build_audio_page()
	_show_page(page_main)

func _new_page(parent: Control) -> VBoxContainer:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	parent.add_child(page)
	pages.append(page)
	return page

func _make_button(text: String, action: Callable, parent: Control, height: float = 46) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, height)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

# ---------------- main page ----------------

func _build_main_page():
	first_main_button = _make_button("SETTINGS", _open_settings, page_main)
	_make_button("MUSIC AND SOUND", _open_audio, page_main)
	_make_button("EXIT TO MAIN MENU", _exit_to_main_menu, page_main)
	_make_button("LEAVE GAME", _leave_game, page_main)

func _on_x_pressed():
	Sound.play("click")
	close_menu()

func _open_settings():
	Sound.play("click")
	_show_page(page_controls)
	key_buttons.values()[0].grab_focus()

func _open_audio():
	Sound.play("click")
	_show_page(page_audio)
	page_audio.find_child("MusicSlider", true, false).grab_focus()

func _exit_to_main_menu():
	Sound.play("click")
	close_menu()
	get_tree().change_scene_to_file(GameState.MENU)

func _leave_game():
	Sound.play("click")
	get_tree().quit()

# ---------------- settings (controls) page ----------------

func _build_controls_page():
	var hint := Label.new()
	hint.text = "Click a key, then press the new key you want. Esc cancels."
	hint.add_theme_color_override("font_color", Color(0.76, 0.82, 0.8))
	hint.add_theme_font_size_override("font_size", 16)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page_controls.add_child(hint)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 10)
	page_controls.add_child(grid)
	for action in Settings.ACTIONS:
		var name_label := Label.new()
		name_label.text = Settings.get_label(action)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size", 20)
		grid.add_child(name_label)
		var kb := Button.new()
		kb.custom_minimum_size = Vector2(200, 42)
		kb.pressed.connect(_start_rebind.bind(action))
		grid.add_child(kb)
		key_buttons[action] = kb
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	page_controls.add_child(spacer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	page_controls.add_child(row)
	var reset := _make_button("RESET TO DEFAULT", _on_reset_controls, row, 44)
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var back := _make_button("BACK", _go_back, row, 44)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _refresh_keys():
	for action in key_buttons:
		key_buttons[action].text = Settings.get_key_text(action)

func _start_rebind(action: String):
	Sound.play("click")
	_refresh_keys()
	waiting_action = action
	key_buttons[action].text = "Press a key..."

func _on_reset_controls():
	Sound.play("click")
	waiting_action = ""
	Settings.reset_controls()
	_refresh_keys()

# Catches the next key press while waiting for a new key.
func _input(event):
	if waiting_action == "" or not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode != KEY_ESCAPE:
			Settings.set_key(waiting_action, event.physical_keycode)
			Sound.play("click")
		waiting_action = ""
		_refresh_keys()
		get_viewport().set_input_as_handled()

# ---------------- music and sound page ----------------

func _build_audio_page():
	music_value_label = _add_slider("Music", "MusicSlider", Settings.music_volume, _on_music_changed, _on_music_mute)
	sfx_value_label = _add_slider("Sound effects", "SfxSlider", Settings.sfx_volume, _on_sfx_changed, _on_sfx_mute)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	page_audio.add_child(spacer)
	_make_button("BACK", _go_back, page_audio, 44)

func _add_slider(label_text: String, slider_name: String, start: float, on_change: Callable, on_mute: Callable) -> Label:
	var name_label := Label.new()
	name_label.text = label_text
	name_label.add_theme_font_size_override("font_size", 20)
	page_audio.add_child(name_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	page_audio.add_child(row)
	var slider := HSlider.new()
	slider.name = slider_name
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 5
	slider.value = roundf(start * 100.0)
	slider.custom_minimum_size = Vector2(0, 32)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	var value_label := Label.new()
	value_label.custom_minimum_size = Vector2(60, 0)
	value_label.text = "%d%%" % int(slider.value)
	value_label.add_theme_font_size_override("font_size", 20)
	row.add_child(value_label)
	var mute_button := Button.new()
	mute_button.custom_minimum_size = Vector2(130, 40)
	mute_button.pressed.connect(on_mute)
	row.add_child(mute_button)
	if slider_name == "MusicSlider":
		music_mute_button = mute_button
	else:
		sfx_mute_button = mute_button
	slider.value_changed.connect(on_change)
	return value_label

func _refresh_mute_buttons():
	music_mute_button.text = "UNMUTE" if Settings.music_muted else "MUTE"
	sfx_mute_button.text = "UNMUTE" if Settings.sfx_muted else "MUTE"

func _on_music_mute():
	Settings.set_music_muted(not Settings.music_muted)
	Sound.play("click")
	_refresh_mute_buttons()

func _on_sfx_mute():
	var turning_on: bool = Settings.sfx_muted
	Settings.set_sfx_muted(not Settings.sfx_muted)
	if turning_on:
		Sound.play("click")
	_refresh_mute_buttons()

func _on_music_changed(value: float):
	if Settings.music_muted and value > 0:
		Settings.set_music_muted(false)
		_refresh_mute_buttons()
	Settings.set_music_volume(value / 100.0)
	music_value_label.text = "%d%%" % int(value)

func _on_sfx_changed(value: float):
	if Settings.sfx_muted and value > 0:
		Settings.set_sfx_muted(false)
		_refresh_mute_buttons()
	Settings.set_sfx_volume(value / 100.0)
	sfx_value_label.text = "%d%%" % int(value)
	Sound.play("coin")
