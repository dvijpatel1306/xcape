extends Control

# Each topic is [button label, detail text]. Edit the text here any time.
const TOPICS = [
	["MISSION", "[color=#efca84][b]YOUR MISSION[/b][/color]\n\nEscape through five increasingly difficult levels.\n\nFind the golden key in each level, then touch the exit door to open it and move on. The door stays locked until you have the key.\n\nCompleting Level 5 returns you to the main menu."],
	["CONTROLS", "[color=#efca84][b]CONTROLS[/b][/color]\n\n[b]Left / Right Arrow:[/b] move left or right.\n\n[b]Space or Up Arrow:[/b] jump while standing on a platform. You cannot jump again in midair.\n\n[b]F:[/b] punch in the direction you face. Get close to the guard and land 5 punches to beat them. You can punch again after a short cooldown.\n\n[b]J:[/b] shoot in the direction you face after you pick up the gun.\n\n[b]Hold Z:[/b] zoom out to look at the route ahead. Let go of Z to go back to the normal view."],
	["KEYS AND COINS", "[color=#efca84][b]GOLDEN KEYS AND COINS[/b][/color]\n\nTouch the golden key to collect it. Every level needs its own key.\n\nTouch the spinning gold coins to collect them. Each coin is worth 100 points, so 5 coins give you 500 points. Coins are optional, but the key is required to escape.\n\nLater levels have more coins, from 24 in Level 1 up to 64 in Level 5. The extra coins are usually on high arcs, narrow ledges, moving platforms and timed hazard crossings. They give more points but they are riskier."],
	["SCORE AND LIVES", "[color=#efca84][b]SCORE AND LIVES[/b][/color]\n\nYour score carries from level to level. Starting a new game resets it to zero.\n\nYou start with [b]3 lives[/b], shown as player faces at the top right. A face dims each time you lose a life.\n\nEvery death costs 1 life and exactly 500 points. Your score can go below zero. Lives carry between levels.\n\nReach 10,000 points to earn an extra life, then another at 20,000, 30,000 and every 10,000 after that. Each milestone only pays out once per game, even if you lose points and pass it again. Extra lives show up as extra faces."],
	["ENERGY", "[color=#efca84][b]ENERGY AND BATTERIES[/b][/color]\n\nIn Levels 1, 3, 4 and 5, walking slowly uses energy and every jump uses a little more. Standing still or riding a moving platform does not use energy, but it does not fill it back up either.\n\nIf your energy hits zero you lose 1 life and 500 points.\n\nEach of those levels has one glowing green battery near the middle. Grab it to get back 25 energy, up to a max of 100. Batteries come back when you retry the level. Every level and retry starts with full energy.\n\nLevel 2 is different. It uses a five-punch health system, so moving and jumping do not drain anything and there are no batteries."],
	["PLATFORMS", "[color=#efca84][b]PLATFORMS AND JUMPS[/b][/color]\n\nLine up your jumps and aim for the middle of each landing spot.\n\nRide the moving platforms across wide gaps, then jump onto solid ground. If a platform is too far away, wait somewhere safe until it comes back.\n\nIn Level 5 the wooden platforms have a bright top edge and metal straps so you can see where to land."],
	["GUN", "[color=#efca84][b]GUN PICKUP[/b][/color]\n\nThe gun is on a high ledge near the start of Level 3. Use the two small stone ledges to climb up to it, then touch it to pick it up.\n\nPress J to fire in the direction you face. Shots stop at walls and can hurt guards.\n\nYou keep the gun after normal deaths and into later levels. Finishing Level 3 also saves the gun with your checkpoint. A new game starts without a gun."],
	["SECURITY GUARD", "[color=#efca84][b]SECURITY GUARD[/b][/color]\n\nA guard patrols near the Level 2 exit. Face them and press F to punch.\n\nThe guard flashes red before they strike. Move or jump away, or interrupt them with a punch.\n\nYou can take 5 guard punches per life. The green PLAYER bar at the top is your health and the red GUARD bar is the guard's health. Each punch you land takes 1 health off the guard, and they get a short break from damage after being hit.\n\nThe fifth punch on you costs 1 life and 500 points, and then you restart with full health if you still have lives. Beat the guard and grab the golden key to use the exit."],
	["TRAPS", "[color=#efca84][b]TRAPS AND HAZARDS[/b][/color]\n\n[b]Spikes:[/b] touching them is fatal. Jump over them or find a safe way around.\n\n[b]Lasers:[/b] watch the warning, then cross while the beam is off. An active beam is fatal, even if it turns on while you are standing in it.\n\n[b]Fire vents (Level 5):[/b] sparks warn you that flames are about to rise. Wait for them to stop or jump clear.\n\n[b]Water pools (Level 5):[/b] falling in is fatal. Use the platforms to cross.\n\n[b]Water jet (Level 5):[/b] a warning spray shows up before it fires. Cross during the quiet part or jump clear of the spray.\n\nFalling off the level or touching a kill zone also restarts the level."],
	["WHEN YOU DIE", "[color=#efca84][b]WHEN YOU DIE[/b][/color]\n\nIf you still have lives, you restart the current level from the beginning after losing 1 life and 500 points. Platforms, hazards and the golden key reset, so you need to collect the key again. Your score carries on, and coins you already picked up stay picked up, so each coin only pays once per level.\n\nWhen all your lives (including bonus lives) are gone, the Game Over screen shows your final score.\n\n[b]Checkpoint:[/b] finishing Level 3 unlocks a checkpoint at the start of Level 3. A normal death in Level 4 or 5 just restarts that same level. You only go back to the checkpoint after losing all your lives and choosing Continue on the Game Over screen. Continue gives you 3 lives, full energy and a score of zero. Before you reach the checkpoint, Try Again restarts at Level 1.\n\nStarting a new game from the menu clears the checkpoint and begins at Level 1."],
	["TIPS", "[color=#efca84][b]TIPS FOR A SUCCESSFUL ESCAPE[/b][/color]\n\n- Hold Z to plan your next few jumps.\n- Watch a full hazard cycle before you move.\n- Stop on safe platforms between obstacles.\n- Get to the exit first. Only chase risky coins if you feel good about it.\n- There is no countdown timer, so take your time."],
]
const ICON_NAMES = ["mission", "controls", "keys", "score", "energy", "platforms", "gun", "guard", "traps", "die", "tips"]
const ICON_FOLDER = "res://assets/ui/icons/"
var topic_buttons: Array[Button] = []
var detail_label: RichTextLabel
var detail_scroll: ScrollContainer

func _ready():
	$VBox/StartButton.pressed.connect(_on_start)
	$VBox/HowButton.pressed.connect(_on_how)
	$VBox/QuitButton.pressed.connect(_on_quit)
	$HowPanel/VBox/BackButton.pressed.connect(_on_back)
	_build_how_to_play()
	$VBox/StartButton.grab_focus()
	$VBox.modulate.a = 0.0
	$MenuCard.modulate.a = 0.0
	var intro := create_tween().set_parallel(true)
	intro.tween_property($VBox, "modulate:a", 1.0, 0.35)
	intro.tween_property($MenuCard, "modulate:a", 1.0, 0.35)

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
	$MenuCard.visible = true
	$HowPanel.visible = false
	$VBox.visible = true
	$VBox/HowButton.grab_focus()

func _unhandled_input(event):
	if $HowPanel.visible and event.is_action_pressed("ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()

func _on_quit():
	Sound.play("click")
	get_tree().quit()
