extends Control

# Each topic is [button label, detail text]. Edit the text here any time.
const TOPICS = [
	["MISSION", "[color=#efca84][b]YOUR MISSION[/b][/color]\n\nEscape through five increasingly difficult levels.\n\nFind the golden key in each level, then touch the exit door to open it and move on. The door stays locked until you have the key.\n\nFinish Level 5 to escape the prison and see the victory screen."],
	["CONTROLS", "[color=#efca84][b]CONTROLS[/b][/color]\n\nThese are the default keys. You can change any of them from the gear button on the main menu.\n\n[b]Left / Right Arrow (or A / D):[/b] move left or right.\n\n[b]Space or Up Arrow:[/b] jump while standing on a platform. You cannot jump again in midair.\n\n[b]F:[/b] punch in the direction you face. Get close to the guard and land 5 punches to beat them. You can punch again after a short cooldown.\n\n[b]J:[/b] shoot in the direction you face after you pick up the gun.\n\n[b]Hold Z:[/b] zoom out to look at the route ahead. Let go of Z to go back to the normal view."],
	["KEYS AND COINS", "[color=#efca84][b]GOLDEN KEYS AND COINS[/b][/color]\n\nTouch the golden key to collect it. Every level needs its own key.\n\nTouch the spinning gold coins to collect them. Each coin is worth 100 points, so 5 coins give you 500 points. Coins are optional, but the key is required to escape.\n\nLater levels have more coins, from 24 in Level 1 up to 64 in Level 5. The extra coins are usually on high arcs, narrow ledges, moving platforms and timed hazard crossings. They give more points but they are riskier."],
	["SCORE AND LIVES", "[color=#efca84][b]SCORE AND LIVES[/b][/color]\n\nYour score carries from level to level. Starting a new game resets it to zero.\n\nYou start with [b]3 lives[/b], shown as player faces at the top right. A face dims each time you lose a life.\n\nEvery death costs 1 life and exactly 500 points. Your score can go below zero. Lives carry between levels.\n\nReach 10,000 points to earn an extra life, then another at 20,000, 30,000 and every 10,000 after that. Each milestone only pays out once per game, even if you lose points and pass it again. Extra lives show up as extra faces."],
	["ENERGY", "[color=#efca84][b]ENERGY AND BATTERIES[/b][/color]\n\nIn Levels 1, 3, 4 and 5, walking slowly uses energy and every jump uses a little more. Standing still or riding a moving platform does not use energy, but it does not fill it back up either.\n\nIf your energy hits zero you lose 1 life and 500 points.\n\nEach of those levels has one glowing green battery near the middle. Grab it to get back 25 energy, up to a max of 100. Batteries come back when you retry the level. Every level and retry starts with full energy.\n\nLevel 2 is different. It uses a five-punch health system, so moving and jumping do not drain anything and there are no batteries."],
	["PLATFORMS", "[color=#efca84][b]PLATFORMS AND JUMPS[/b][/color]\n\nLine up your jumps and aim for the middle of each landing spot.\n\nRide the moving platforms across wide gaps, then jump onto solid ground. If a platform is too far away, wait somewhere safe until it comes back.\n\nIn Level 5 the wooden platforms have a bright top edge and metal straps so you can see where to land."],
	["GUN", "[color=#efca84][b]GUN PICKUP[/b][/color]\n\nThe gun is on a high ledge near the start of Level 3. Use the two small stone ledges to climb up to it, then touch it to pick it up.\n\nPress J to fire in the direction you face. Shots stop at walls and can hurt guards.\n\nYou keep the gun after normal deaths and into later levels. Finishing Level 3 also saves the gun with your checkpoint. A new game starts without a gun."],
	["SECURITY GUARD", "[color=#efca84][b]SECURITY GUARD[/b][/color]\n\nGuards patrol in Levels 2 to 5: near the Level 2 exit, near the key in Level 3, near the key and the exit in Level 4, and in the middle and by the exit in Level 5. Face them and press F to punch.\n\nThe guard flashes red before they strike. Punches don't stop them anymore, they punch right back, so it's a slugfest. Move or jump away if you're low on health.\n\nYou can take 5 guard punches per life. The pink HEALTH bar at the top shows how many more guard hits you can take. In Levels 3 to 5 it sits under your ENERGY bar. The red GUARD bar shows the health of the closest guard. Each punch you land takes 1 health off the guard, and they get a short break from damage after being hit.\n\nThe fifth punch on you costs 1 life and 500 points, and then you restart with full health if you still have lives. Beat every guard and grab the golden key to use the exit."],
	["TRAPS", "[color=#efca84][b]TRAPS AND HAZARDS[/b][/color]\n\n[b]Spikes:[/b] touching them is fatal. Jump over them or find a safe way around.\n\n[b]Lasers:[/b] watch the warning, then cross while the beam is off. An active beam is fatal, even if it turns on while you are standing in it.\n\n[b]Fire vents (Level 5):[/b] sparks warn you that flames are about to rise. Wait for them to stop or jump clear.\n\n[b]Water pools (Level 5):[/b] falling in is fatal. Use the platforms to cross.\n\n[b]Water jet (Level 5):[/b] a warning spray shows up before it fires. Cross during the quiet part or jump clear of the spray.\n\nFalling off the level or touching a kill zone also restarts the level."],
	["WHEN YOU DIE", "[color=#efca84][b]WHEN YOU DIE[/b][/color]\n\nIf you still have lives, you restart the current level from the beginning after losing 1 life and 500 points. Platforms, hazards and the golden key reset, so you need to collect the key again. Your score carries on, and coins you already picked up stay picked up, so each coin only pays once per level.\n\nWhen all your lives (including bonus lives) are gone, the Game Over screen shows your final score.\n\n[b]Checkpoint:[/b] finishing Level 3 unlocks a checkpoint at the start of Level 3. A normal death in Level 4 or 5 just restarts that same level. You only go back to the checkpoint after losing all your lives and choosing Continue on the Game Over screen. Continue gives you 3 lives, full energy and a score of zero. Before you reach the checkpoint, Try Again restarts at Level 1.\n\nStarting a new game from the menu clears the checkpoint and begins at Level 1."],
	["TIPS", "[color=#efca84][b]TIPS FOR A SUCCESSFUL ESCAPE[/b][/color]\n\n- Hold Z to plan your next few jumps.\n- Watch a full hazard cycle before you move.\n- Stop on safe platforms between obstacles.\n- Get to the exit first. Only chase risky coins if you feel good about it.\n- There is no countdown timer, so take your time."],
]

const LOGO_SHADER = """
shader_type canvas_item;
void vertex() {
	VERTEX.y += sin(TIME * 1.6) * 3.0;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float sweep = fract(TIME / 5.0) * 2.4 - 0.7;
	float d = UV.x + UV.y * 0.35 - sweep;
	float band = smoothstep(0.10, 0.0, abs(d));
	COLOR = vec4(c.rgb + vec3(1.0, 0.93, 0.75) * band * 0.9, c.a);
}
"""

const NightBackground = preload("res://scripts/night_background.gd")
const ICON_NAMES = ["mission", "controls", "keys", "score", "energy", "platforms", "gun", "guard", "traps", "die", "tips"]
const ICON_FOLDER = "res://assets/ui/icons/"

var topic_buttons: Array[Button] = []
var detail_label: RichTextLabel
var detail_scroll: ScrollContainer

# settings panels
var controls_panel: PanelContainer
var audio_panel: PanelContainer
var key_buttons = {}          # action name -> Button
var waiting_action: String = ""
var music_value_label: Label
var sfx_value_label: Label
var music_mute_button: Button
var sfx_mute_button: Button

func _ready():
	# animated night background behind everything
	var night := NightBackground.new()
	add_child(night)
	night.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(night, 0)
	$Background.visible = false
	$BackgroundShade.visible = false
	var card_style := $MenuCard.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	card_style.bg_color.a = 0.4
	card_style.shadow_color.a = 0.2
	$MenuCard.add_theme_stylebox_override("panel", card_style)
	$VBox/StartButton.pressed.connect(_on_start)
	$VBox/HowButton.pressed.connect(_on_how)
	$VBox/QuitButton.visible = false   # replaced by the small exit icon
	$HowPanel/VBox/BackButton.pressed.connect(_on_back)
	_build_how_to_play()
	_build_icon_row()
	_build_controls_panel()
	_build_audio_panel()
	_animate_menu()
	$VBox/StartButton.grab_focus()
	$VBox.modulate.a = 0.0
	$MenuCard.modulate.a = 0.0
	var intro := create_tween().set_parallel(true)
	intro.tween_property($VBox, "modulate:a", 1.0, 0.35)
	intro.tween_property($MenuCard, "modulate:a", 1.0, 0.35)

# Menu animations: logo floats and shines, items slide in one by one,
# and the start button gently glows.
func _animate_menu():
	var sh := Shader.new()
	sh.code = LOGO_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	$VBox/Logo.material = mat

	var delay := 0.15
	for child in $VBox.get_children():
		if not (child is Control) or not child.visible:
			continue
		child.modulate.a = 0.0
		var t := create_tween()
		t.tween_interval(delay)
		t.tween_property(child, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
		delay += 0.12

	var start: Button = $VBox/StartButton
	var glow := create_tween().set_loops()
	glow.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	glow.tween_interval(1.5)
	glow.tween_property(start, "self_modulate", Color(1.25, 1.15, 0.9), 0.9)
	glow.tween_property(start, "self_modulate", Color.WHITE, 0.9)

# Builds the topic buttons on the left and the detail box on the right.
# The old long scrolling text in the scene is hidden.
func _build_how_to_play():
	var how_vbox: VBoxContainer = $HowPanel/VBox
	$HowPanel/VBox/Scroll.visible = false

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	how_vbox.add_child(split)
	how_vbox.move_child(split, $HowPanel/VBox/BackButton.get_index())

	# left side: topic buttons
	var list_scroll := ScrollContainer.new()
	list_scroll.custom_minimum_size = Vector2(230, 0)
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(list_scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	list_scroll.add_child(list)

	var group := ButtonGroup.new()
	for i in range(TOPICS.size()):
		var b := Button.new()
		b.text = TOPICS[i][0]
		b.toggle_mode = true
		b.button_group = group
		b.custom_minimum_size = Vector2(0, 44)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("h_separation", 12)
		var icon_path: String = ICON_FOLDER + "icon_" + ICON_NAMES[i] + ".png"
		if ResourceLoader.exists(icon_path):
			b.icon = load(icon_path)
		b.pressed.connect(_show_topic.bind(i))
		list.add_child(b)
		topic_buttons.append(b)

	# right side: detail box
	detail_scroll = ScrollContainer.new()
	detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(detail_scroll)

	detail_label = RichTextLabel.new()
	detail_label.bbcode_enabled = true
	detail_label.fit_content = true
	detail_label.scroll_active = false
	detail_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_label.add_theme_font_size_override("normal_font_size", 20)
	detail_label.add_theme_font_size_override("bold_font_size", 22)
	detail_scroll.add_child(detail_label)

	$HowPanel/VBox/Title.text = "HOW TO PLAY  -  pick a topic"
	_show_topic(0, false)

func _show_topic(index: int, play_sound: bool = true):
	if play_sound:
		Sound.play("click")
	topic_buttons[index].button_pressed = true
	detail_label.text = TOPICS[index][1]
	detail_scroll.scroll_vertical = 0

func _on_start():
	Sound.play("click")
	GameState.start_game()

func _on_how():
	Sound.play("click")
	$MenuCard.visible = false
	$VBox.visible = false
	$HowPanel.visible = true
	_show_topic(0, false)
	topic_buttons[0].grab_focus()

func _on_back():
	Sound.play("click")
	var was_how: bool = $HowPanel.visible
	waiting_action = ""
	$HowPanel.visible = false
	controls_panel.visible = false
	audio_panel.visible = false
	$MenuCard.visible = true
	$VBox.visible = true
	if was_how:
		$VBox/HowButton.grab_focus()
	else:
		$VBox/StartButton.grab_focus()

func _any_panel_open() -> bool:
	return $HowPanel.visible or controls_panel.visible or audio_panel.visible

func _unhandled_input(event):
	if _any_panel_open() and event.is_action_pressed("ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()

# ---------------- small icon buttons under HOW TO PLAY ----------------

func _build_icon_row():
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	$VBox.add_child(row)
	$VBox.move_child(row, $VBox/QuitButton.get_index())
	_add_icon_button(row, "settings", "Controls", _open_panel.bind("controls"))
	_add_icon_button(row, "music", "Music and sound", _open_panel.bind("audio"))
	_add_icon_button(row, "exit", "Exit game", _on_quit)

func _add_icon_button(row: HBoxContainer, icon_name: String, tip: String, action: Callable):
	var b := Button.new()
	b.custom_minimum_size = Vector2(60, 60)
	b.tooltip_text = tip
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var path: String = ICON_FOLDER + "icon_" + icon_name + ".png"
	if ResourceLoader.exists(path):
		b.icon = load(path)
	else:
		b.text = tip.substr(0, 1)
	b.set_script(load("res://scripts/menu_button.gd"))
	b.pressed.connect(action)
	row.add_child(b)

# ---------------- shared panel helpers ----------------

func _make_panel(title_text: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.visible = false
	panel.anchor_left = 0.22
	panel.anchor_right = 0.78
	panel.anchor_top = 0.14
	panel.anchor_bottom = 0.86
	panel.add_theme_stylebox_override("panel", $HowPanel.get_theme_stylebox("panel"))
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := Label.new()
	title.text = title_text
	title.add_theme_color_override("font_color", Color(1, 0.84, 0.43))
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)
	if title_text == "CONTROLS":
		controls_panel = panel
	else:
		audio_panel = panel
	return box

func _add_back_button(box: VBoxContainer, extra: Button = null) -> Button:
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	if extra:
		extra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		extra.custom_minimum_size = Vector2(0, 44)
		row.add_child(extra)
	var back := Button.new()
	back.text = "BACK TO MENU"
	back.custom_minimum_size = Vector2(0, 44)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(_on_back)
	row.add_child(back)
	return back

func _open_panel(which: String):
	Sound.play("click")
	$MenuCard.visible = false
	$VBox.visible = false
	if which == "controls":
		_refresh_keys()
		controls_panel.visible = true
		key_buttons.values()[0].grab_focus()
	else:
		audio_panel.visible = true
		audio_panel.find_child("MusicSlider", true, false).grab_focus()

# ---------------- controls panel ----------------

func _build_controls_panel():
	var box := _make_panel("CONTROLS")
	var hint := Label.new()
	hint.text = "Click a key, then press the new key you want. Esc cancels."
	hint.add_theme_color_override("font_color", Color(0.76, 0.82, 0.8))
	hint.add_theme_font_size_override("font_size", 16)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(hint)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)
	for action in Settings.ACTIONS:
		var name_label := Label.new()
		name_label.text = Settings.get_label(action)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size", 20)
		grid.add_child(name_label)
		var key_button := Button.new()
		key_button.custom_minimum_size = Vector2(220, 42)
		key_button.pressed.connect(_start_rebind.bind(action))
		grid.add_child(key_button)
		key_buttons[action] = key_button
	var reset := Button.new()
	reset.text = "RESET TO DEFAULT"
	reset.pressed.connect(_on_reset_controls)
	_add_back_button(box, reset)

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

# Catches the next key press while we are waiting for a new binding.
func _input(event):
	if waiting_action == "":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode != KEY_ESCAPE:
			Settings.set_key(waiting_action, event.physical_keycode)
			Sound.play("click")
		waiting_action = ""
		_refresh_keys()
		get_viewport().set_input_as_handled()

# ---------------- music and sound panel ----------------

func _build_audio_panel():
	var box := _make_panel("MUSIC AND SOUND")
	music_value_label = _add_slider(box, "Music", "MusicSlider", Settings.music_volume, _on_music_changed, _on_music_mute)
	sfx_value_label = _add_slider(box, "Sound effects", "SfxSlider", Settings.sfx_volume, _on_sfx_changed, _on_sfx_mute)
	_refresh_mute_buttons()
	_add_back_button(box)

func _add_slider(box: VBoxContainer, label_text: String, slider_name: String, start: float, on_change: Callable, on_mute: Callable) -> Label:
	var name_label := Label.new()
	name_label.text = label_text
	name_label.add_theme_font_size_override("font_size", 20)
	box.add_child(name_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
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
	var turning_on: bool = Settings.sfx_muted   # was muted, so this click turns sound back on
	Settings.set_sfx_muted(not Settings.sfx_muted)
	if turning_on:
		Sound.play("click")   # you only hear this when sound is coming back on
	_refresh_mute_buttons()

func _on_music_changed(value: float):
	if Settings.music_muted and value > 0:
		Settings.set_music_muted(false)   # moving the slider turns music back on
		_refresh_mute_buttons()
	Settings.set_music_volume(value / 100.0)
	music_value_label.text = "%d%%" % int(value)

func _on_sfx_changed(value: float):
	if Settings.sfx_muted and value > 0:
		Settings.set_sfx_muted(false)   # moving the slider turns sound effects back on
		_refresh_mute_buttons()
	Settings.set_sfx_volume(value / 100.0)
	sfx_value_label.text = "%d%%" % int(value)
	Sound.play("coin")   # quick preview so you can hear the new level

func _on_quit():
	Sound.play("click")
	get_tree().quit()
