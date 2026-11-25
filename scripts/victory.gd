extends Control

func _ready():
	var score: int = GameState.get_score()
	$Center/Panel/VBox/Score.text = "Final score: %d" % score
	var score_color := Color("ffd45c") if score > 0 else Color.WHITE
	if score < 0:
		score_color = Color("ff5c5c")
	$Center/Panel/VBox/Score.add_theme_color_override("font_color", score_color)
	$Center/Panel/VBox/Details.text = "Coins collected: %d\nLives lost: %d" % [GameState.coins, GameState.deaths]
	$Center/Panel/VBox/PlayAgain.pressed.connect(_play_again)
	$Center/Panel/VBox/MainMenu.pressed.connect(_main_menu)
	$Center/Panel/VBox/PlayAgain.grab_focus()
	_confetti()
	_schedule_pops()
	_play_jingle()
	# panel fades in and the title pops
	$Center/Panel.modulate.a = 0.0
	var title: Label = $Center/Panel/VBox/Title
	title.pivot_offset = title.size / 2.0
	title.scale = Vector2(0.6, 0.6)
	var t := create_tween().set_parallel(true)
	t.tween_property($Center/Panel, "modulate:a", 1.0, 0.5)
	t.tween_property(title, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _confetti():
	var vp := get_viewport_rect().size
	var p := CPUParticles2D.new()
	p.position = Vector2(vp.x / 2.0, -10)
	p.emitting = true
	p.amount = 90
	p.lifetime = 5.0
	p.preprocess = 2.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(vp.x / 2.0, 4)
	p.direction = Vector2(0, 1)
	p.spread = 12.0
	p.gravity = Vector2(0, 30)
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 110.0
	p.angular_velocity_min = -180.0
	p.angular_velocity_max = 180.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	var colors := Gradient.new()
	colors.colors = PackedColorArray([Color("ffd45c"), Color("ff6f61"), Color("6fd3ff"), Color("9be564")])
	colors.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	p.color_initial_ramp = colors
	add_child(p)

const POP_SOUND = "res://assets/audio/xcape_audio/audio/confetti_pop.ogg"
const CONFETTI_COLORS = [Color("ffd45c"), Color("ff6f61"), Color("6fd3ff"), Color("9be564"), Color("ffffff")]

# Confetti cannons that pop in time with the fanfare, then a few random ones.
func _schedule_pops():
	var vp := get_viewport_rect().size
	var plan := [
		[0.68, Vector2(40, vp.y - 10), -60.0],
		[0.68, Vector2(vp.x - 40, vp.y - 10), -120.0],
		[2.05, Vector2(vp.x * 0.25, vp.y * 0.35), -90.0],
		[2.05, Vector2(vp.x * 0.75, vp.y * 0.35), -90.0],
		[2.3, Vector2(vp.x * 0.5, vp.y * 0.2), -90.0],
	]
	for i in range(6):
		plan.append([3.2 + i * 1.1, Vector2(randf_range(80, vp.x - 80), randf_range(80, vp.y * 0.5)), -90.0])
	for p in plan:
		get_tree().create_timer(p[0]).timeout.connect(_pop.bind(p[1], p[2]))

func _pop(at: Vector2, angle_deg: float):
	if not is_inside_tree():
		return
	var burst := CPUParticles2D.new()
	burst.position = at
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 60
	burst.lifetime = 2.2
	burst.direction = Vector2.RIGHT.rotated(deg_to_rad(angle_deg))
	burst.spread = 55.0 if at.y > get_viewport_rect().size.y * 0.8 else 180.0
	burst.gravity = Vector2(0, 260)
	burst.initial_velocity_min = 160.0
	burst.initial_velocity_max = 340.0
	burst.damping_min = 60.0
	burst.damping_max = 120.0
	burst.angular_velocity_min = -360.0
	burst.angular_velocity_max = 360.0
	burst.scale_amount_min = 2.0
	burst.scale_amount_max = 4.5
	var g := Gradient.new()
	g.colors = PackedColorArray(CONFETTI_COLORS)
	g.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8])
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	burst.color_initial_ramp = g
	add_child(burst)
	burst.emitting = true
	burst.finished.connect(burst.queue_free)
	# quick white flash where it pops
	var flash := ColorRect.new()
	flash.color = Color(1, 1, 0.85, 0.8)
	flash.size = Vector2(14, 14)
	flash.position = at - Vector2(7, 7)
	flash.pivot_offset = Vector2(7, 7)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	var t := flash.create_tween().set_parallel(true)
	t.tween_property(flash, "scale", Vector2(3, 3), 0.18)
	t.tween_property(flash, "modulate:a", 0.0, 0.18)
	t.chain().tween_callback(flash.queue_free)
	if ResourceLoader.exists(POP_SOUND):
		var s := AudioStreamPlayer.new()
		s.stream = load(POP_SOUND)
		s.volume_db = -4.0 + randf_range(-2.0, 1.0)
		s.pitch_scale = randf_range(0.9, 1.15)
		add_child(s)
		s.play()
		s.finished.connect(s.queue_free)

const JINGLE = "res://assets/audio/xcape_audio/audio/victory.ogg"

# Short victory fanfare. Background music pauses while it plays, then comes back.
func _play_jingle():
	if Settings.music_muted or not ResourceLoader.exists(JINGLE):
		Sound.play("clear")
		return
	Sound.music_player.stream_paused = true
	var p := AudioStreamPlayer.new()
	p.stream = load(JINGLE)
	add_child(p)
	p.bus = "Master"     # counts as music, not a sound effect
	p.volume_db = Sound.MUSIC_BASE_DB + 6.0 + linear_to_db(maxf(Settings.music_volume, 0.001))
	p.finished.connect(_resume_music)
	p.play()

func _resume_music():
	if not Settings.music_muted:
		Sound.music_player.stream_paused = false

func _exit_tree():
	_resume_music()

func _play_again():
	GameState.start_game()

func _main_menu():
	get_tree().change_scene_to_file(GameState.MENU)
