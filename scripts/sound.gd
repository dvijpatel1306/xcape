extends Node

const PATH = "res://assets/audio/xcape_audio/audio/"
const SFX = {
	"jump": "jump.wav",
	"death": "death.wav",
	"key": "key.wav",
	"coin": "coin.wav",
	"clear": "clear.wav",
	"warn": "laser_warn.wav",
	"laser": "laser_zap.wav",
	"click": "click.wav",
}

const MUSIC_BASE_DB = -10.0

var streams = {}
var music_player
var sfx_offset_db: float = 0.0   # set by Settings

func _ready():
	for key in SFX:
		var p = PATH + SFX[key]
		if ResourceLoader.exists(p):
			streams[key] = load(p)
		else:
			push_warning("Missing sound: " + p)
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = MUSIC_BASE_DB
	add_child(music_player)
	var m = PATH + "music.ogg"
	if ResourceLoader.exists(m):
		music_player.stream = load(m)
		music_player.play()

func play(sound_name, volume_db = 0.0):
	if not streams.has(sound_name):
		return
	var p = AudioStreamPlayer.new()
	p.stream = streams[sound_name]
	p.volume_db = volume_db + sfx_offset_db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
