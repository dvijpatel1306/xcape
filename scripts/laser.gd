extends Area2D

@export var length = 96.0       # how long the beam is, in pixels
@export var warn_time = 0.6
@export var on_time = 1.5
@export var off_time = 1.5
@export var start_delay = 0.0
@export var hear_distance = 300.0   # how close you need to be to hear it

var warn_sound
var zap_sound

func _ready():
	body_entered.connect(_on_body_entered)
	warn_sound = make_sound("warn", -4.0)
	zap_sound = make_sound("laser", -2.0)
	$Beam.scale.y = length / 32.0
	$Impact.position = Vector2(0, 8 + length - 4)
	var shape = RectangleShape2D.new()
	shape.size = Vector2(8, length)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(0, 8 + length / 2.0)
	set_state("off")
	if start_delay > 0:
		await get_tree().create_timer(start_delay).timeout
		if not is_inside_tree():
			return
	# the loop stops as soon as the laser leaves the scene (level change, restart)
	while is_inside_tree():
		set_state("warn")
		await get_tree().create_timer(warn_time).timeout
		if not is_inside_tree():
			return
		set_state("on")
		await get_tree().physics_frame
		if not is_inside_tree():
			return
		# catch anyone standing in the beam when it fires
		for b in get_overlapping_bodies():
			_on_body_entered(b)
		await get_tree().create_timer(on_time).timeout
		if not is_inside_tree():
			return
		set_state("off")
		await get_tree().create_timer(off_time).timeout

func make_sound(sound_name, volume):
	var p = AudioStreamPlayer2D.new()
	p.stream = Sound.streams.get(sound_name)
	p.set_meta("base_db", volume)
	p.volume_db = volume + Sound.sfx_offset_db
	p.max_distance = hear_distance
	p.attenuation = 2.0
	p.position = Vector2(0, 8 + length / 2.0)   # sound comes from the middle of the beam
	add_child(p)
	return p

# laser sounds follow the sound effects volume and mute from the pause menu
func _play_sfx(p):
	p.volume_db = p.get_meta("base_db") + Sound.sfx_offset_db
	p.play()

func set_state(s):
	$Emitter.play(s)
	$Beam.visible = (s != "off")
	if s != "off":
		$Beam.play(s)
	$Impact.visible = (s == "on")
	if s == "on":
		$Impact.play()
		_play_sfx(zap_sound)
	elif s == "warn":
		_play_sfx(warn_sound)
	$CollisionShape2D.set_deferred("disabled", s != "on")

func _on_body_entered(body):
	if body.has_method("die"):
		body.die()
