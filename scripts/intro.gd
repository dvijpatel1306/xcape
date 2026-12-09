extends Control

# Intro screen: moving background, logo slams in with a flash and shine,
# then "press any key" pulses until the player continues.
# Everything is built in code, so the scene file only needs this script.

const BACKGROUND = "res://assets/backgrounds/main_menu_dusk.png"
const SKY_MASK = "res://assets/backgrounds/main_menu_dusk_sky.png"
const LOGO = "res://assets/sprites/xcape logo/xcape_logo.png"
const HIT_SOUND = "res://assets/audio/xcape_audio/audio/intro_hit.ogg"
const GOLD = Color(0.94, 0.79, 0.52)

const SHINE_SHADER = """
shader_type canvas_item;
uniform float sweep = -0.5;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = UV.x + UV.y * 0.35 - sweep;
	float band = smoothstep(0.10, 0.0, abs(d));
	COLOR = vec4(c.rgb + vec3(1.0, 0.93, 0.75) * band * 0.9, c.a);
}
"""

const MOON_SHADER = """
shader_type canvas_item;
render_mode blend_add;
uniform float aspect = 1.78;
uniform vec2 origin = vec2(0.66, 0.2);
uniform sampler2D sky_mask : filter_linear;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 d = (UV - origin) * vec2(aspect, 1.0);
	float r = length(d);
	float pulse = 0.85 + 0.15 * sin(TIME * 0.9);
	float glow = exp(-r * 9.0) * 0.5 * pulse + exp(-r * 3.0) * 0.12;
	float disc = smoothstep(0.034, 0.030, r);
	// soft craters
	float crater = 0.0;
	crater += smoothstep(0.010, 0.004, length(d - vec2(-0.010, -0.008)));
	crater += smoothstep(0.008, 0.003, length(d - vec2(0.012, 0.006)));
	crater += smoothstep(0.006, 0.002, length(d - vec2(-0.004, 0.016)));
	vec3 moon_col = vec3(0.92, 0.94, 1.0) * (1.0 - crater * 0.22);
	float m = texture(sky_mask, UV).r;
	vec3 col = vec3(0.55, 0.68, 1.0) * glow + moon_col * disc;
	COLOR = vec4(col * m, 1.0);
}
"""

const STARS_SHADER = """
shader_type canvas_item;
render_mode blend_add;
uniform float aspect = 1.78;
uniform sampler2D sky_mask : filter_linear;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec2 hash2(vec2 p) { return vec2(hash(p), hash(p + 17.3)); }
float star_layer(vec2 uv, float density, float size, float speed, float t) {
	vec2 p = uv * vec2(aspect, 1.0) * density;
	vec2 cell = floor(p);
	vec2 f = fract(p) - 0.5;
	float h = hash(cell);
	if (h < 0.90) return 0.0;
	vec2 off = (hash2(cell) - 0.5) * 0.6;
	float d = length(f - off);
	float tw = 0.55 + 0.45 * sin(t * speed * (0.6 + h * 2.0) + h * 40.0);
	float core = smoothstep(size, 0.0, d);
	float cross_ = smoothstep(size * 0.25, 0.0, abs(f.x - off.x)) * smoothstep(size * 3.0, 0.0, abs(f.y - off.y))
		+ smoothstep(size * 0.25, 0.0, abs(f.y - off.y)) * smoothstep(size * 3.0, 0.0, abs(f.x - off.x));
	float big = step(0.985, h);
	return (core + cross_ * 0.7 * big) * tw * (0.5 + 0.5 * h);
}
void fragment() {
	float m = texture(sky_mask, UV).r;
	float horizon = smoothstep(0.50, 0.12, UV.y);
	float s = star_layer(UV, 70.0, 0.12, 2.0, TIME) * 0.9 + star_layer(UV + 3.1, 130.0, 0.14, 3.0, TIME) * 0.7 + star_layer(UV + 7.7, 38.0, 0.10, 1.4, TIME) * 1.1;
	vec3 tint = mix(vec3(0.8, 0.88, 1.0), vec3(1.0, 0.92, 0.75), hash(floor(UV * vec2(aspect, 1.0) * 70.0)));
	// shooting star every 9 seconds
	float cyc = TIME / 9.0;
	float k = floor(cyc);
	float ph = fract(cyc) * 9.0;
	vec2 start = vec2(0.15 + hash(vec2(k, 1.0)) * 0.55, 0.04 + hash(vec2(k, 2.0)) * 0.12);
	vec2 dir = normalize(vec2(1.0, 0.45));
	vec2 head = start + dir * ph * 0.35;
	vec2 q = (UV - head) * vec2(aspect, 1.0);
	float along = dot(q, dir);
	float across = abs(q.x * dir.y - q.y * dir.x);
	float streak = smoothstep(0.003, 0.0, across) * step(along, 0.0) * smoothstep(-0.14, 0.0, along) * step(ph, 0.9);
	COLOR = vec4((tint * s + vec3(1.0) * streak * 1.2) * m * horizon, 1.0);
}
"""

const AURORA_SHADER = """
shader_type canvas_item;
render_mode blend_add;
uniform float aspect = 1.78;
uniform sampler2D sky_mask : filter_linear;
float layer(vec2 uv, float base_y, float seed, float speed, float t) {
	float x = uv.x * aspect;
	float wave = sin(x * 2.1 + t * speed + sin(x * 0.9 + t * 0.15 + seed) * 1.6 + seed) * 0.07
		+ sin(x * 4.4 - t * speed * 0.8 + seed * 2.0) * 0.025;
	float y0 = base_y + wave;
	float dy = y0 - uv.y;
	float above = exp(-max(dy, 0.0) * 7.0) * smoothstep(-0.015, 0.0, dy);
	float streaks = 0.55 + 0.45 * sin(x * 55.0 + sin(x * 6.0 + t * 0.7 + seed) * 4.0 + t * 0.5);
	float body = 0.5 + 0.5 * sin(x * 3.0 + t * 0.2 + seed * 3.0);
	return above * streaks * (0.45 + 0.55 * body);
}
void fragment() {
	float m = texture(sky_mask, UV).r;
	float a1 = layer(UV, 0.25, 0.0, 0.28, TIME);
	float a2 = layer(UV, 0.33, 2.0, 0.22, TIME);
	float a3 = layer(UV, 0.19, 4.5, 0.34, TIME);
	float height = clamp((0.36 - UV.y) / 0.36, 0.0, 1.0);
	vec3 green = vec3(0.15, 1.0, 0.55);
	vec3 teal = vec3(0.1, 0.8, 0.9);
	vec3 violet = vec3(0.65, 0.3, 1.0);
	vec3 c1 = mix(green, teal, height * 0.6);
	vec3 c2 = mix(green, violet, height * 0.9);
	vec3 c3 = mix(teal, violet, height);
	float breathe = 0.8 + 0.2 * sin(TIME * 0.5);
	vec3 col = (c1 * a1 + c2 * a2 * 0.8 + c3 * a3 * 0.7) * 0.75 * breathe;
	float edge_fade = smoothstep(0.0, 0.05, UV.y) * smoothstep(0.46, 0.30, UV.y);
	COLOR = vec4(col * m * edge_fade, 1.0);
}
"""

const RAYS_SHADER = """
shader_type canvas_item;
render_mode blend_add;
uniform float aspect = 1.78;
uniform vec2 origin = vec2(0.66, 0.2);
void fragment() {
	vec2 d = (UV - origin) * vec2(aspect, 1.0);
	float r = length(d);
	float ang = atan(d.y, d.x);
	float a = 0.5 + 0.5 * sin(ang * 14.0 + TIME * 0.3);
	float b = 0.5 + 0.5 * sin(ang * 27.0 - TIME * 0.2);
	float c = 0.5 + 0.5 * sin(ang * 6.0 + TIME * 0.1);
	float rays = pow(a * b, 1.3) * (0.5 + 0.5 * c);
	float dir = dot(normalize(d + vec2(0.0001)), normalize(vec2(-0.25, 1.0)));
	float mask = smoothstep(0.35, 0.9, dir);
	float fall = exp(-r * 1.4);
	float flicker = 0.85 + 0.15 * sin(TIME * 0.7);
	COLOR = vec4(0.6, 0.72, 1.0, rays * mask * fall * 0.28 * flicker);
}
"""

const SEARCHLIGHT_SHADER = """
shader_type canvas_item;
render_mode blend_add;
uniform float aspect = 1.78;
uniform vec2 origin = vec2(0.25, 0.19);
void fragment() {
	vec2 d = (UV - origin) * vec2(aspect, 1.0);
	float base = 0.95;
	float angle = base + sin(TIME * 0.55) * 0.55;
	vec2 dir = vec2(cos(angle), sin(angle));
	float along = dot(d, dir);
	float across = abs(d.x * dir.y - d.y * dir.x);
	float width = 0.012 + max(along, 0.0) * 0.16;
	float beam = smoothstep(width, 0.0, across) * step(0.0, along) * exp(-along * 1.5);
	float lamp = exp(-length(d) * 40.0);
	COLOR = vec4(0.75, 0.88, 1.0, beam * 0.42 + lamp * 0.8);
}
"""

const MIST_SHADER = """
shader_type canvas_item;
uniform float aspect = 1.78;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += noise(p) * a;
		p *= 2.0;
		a *= 0.5;
	}
	return v;
}
void fragment() {
	vec2 p = vec2(UV.x * aspect, UV.y);
	float n1 = fbm(p * vec2(2.2, 5.0) + vec2(TIME * 0.035, 0.0));
	float n2 = fbm(p * vec2(3.5, 7.0) + vec2(-TIME * 0.05, 3.0));
	float mist = (n1 * 0.6 + n2 * 0.4);
	float mask = smoothstep(0.52, 1.0, UV.y);
	COLOR = vec4(0.5, 0.58, 0.85, clamp((mist - 0.25) * 1.4, 0.0, 1.0) * mask * 0.4);
}
"""

const GLOW_SHADER = """
shader_type canvas_item;
render_mode blend_add;
uniform sampler2D logo_tex : filter_nearest;
uniform float aspect = 2.65;
uniform float radius = 0.008;
float tap(vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return 0.0;
	}
	return texture(logo_tex, uv).a;
}
void fragment() {
	vec2 uv = UV * 1.3 - 0.15;
	float a = tap(uv) * 0.2;
	for (int i = 0; i < 16; i++) {
		float ang = float(i) * 0.3926991;
		vec2 dir = vec2(cos(ang), sin(ang) * aspect);
		a += tap(uv + dir * radius) * 0.5 + tap(uv + dir * radius * 2.0) * 0.25;
	}
	a = clamp(a / 10.0, 0.0, 1.0);
	COLOR = vec4(1.0, 0.8, 0.4, a);
}
"""

const VIGNETTE_SHADER = """
shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5));
	COLOR = vec4(0.0, 0.0, 0.0, smoothstep(0.30, 0.85, d) * 0.75);
}
"""

var stage: Control
var background: TextureRect
var logo: TextureRect
var glow: TextureRect
var glow_pad_y: float = 0.0
var tagline: Label
var prompt: Label
var flash: ColorRect
var fade: ColorRect
var warm_light: ColorRect
var shine_material: ShaderMaterial
var hit_player: AudioStreamPlayer

var time_alive: float = 0.0
var logo_rest_y: float = 0.0
var logo_landed: bool = false
var can_continue: bool = false
var leaving: bool = false

func _ready():
	var vp: Vector2 = get_viewport_rect().size
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var base := ColorRect.new()
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	base.color = Color.BLACK
	add_child(base)

	stage = Control.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(stage)

	_build_background(vp)
	_build_particles(vp)
	_build_vignette()
	_build_logo(vp)
	_build_texts(vp)

	flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(1, 0.95, 0.85, 0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash)

	fade = ColorRect.new()
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.color = Color.BLACK
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)

	_play_sequence()

# ---------------- building ----------------

func _build_background(vp: Vector2):
	background = TextureRect.new()
	background.texture = load(BACKGROUND)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.pivot_offset = vp / 2.0
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # keeps pixel art crisp
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(background)
	# slow camera drift that goes back and forth forever
	var drift := create_tween().set_loops()
	drift.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	drift.tween_property(background, "scale", Vector2(1.1, 1.1), 14.0)
	drift.tween_property(background, "scale", Vector2(1.02, 1.02), 14.0)
	var pan := create_tween().set_loops()
	pan.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pan.tween_property(background, "position:x", -vp.x * 0.025, 11.0)
	pan.tween_property(background, "position:x", vp.x * 0.025, 11.0)

	# cool night light that slowly breathes
	warm_light = ColorRect.new()
	warm_light.set_anchors_preset(Control.PRESET_FULL_RECT)
	warm_light.color = Color(0.35, 0.4, 1.0, 0.0)
	warm_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(warm_light)

	# light and weather effects that sit on the picture and move with it
	var aspect: float = vp.x / vp.y
	_add_fx(STARS_SHADER, aspect)
	_add_fx(AURORA_SHADER, aspect)
	_add_fx(MOON_SHADER, aspect)
	_add_fx(RAYS_SHADER, aspect)
	_add_fx(SEARCHLIGHT_SHADER, aspect)
	_add_fx(MIST_SHADER, aspect)

func _add_fx(code: String, aspect: float):
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = code
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("aspect", aspect)
	if ResourceLoader.exists(SKY_MASK):
		mat.set_shader_parameter("sky_mask", load(SKY_MASK))
	r.material = mat
	background.add_child(r)

func _build_particles(vp: Vector2):
	var dust := CPUParticles2D.new()
	dust.position = vp / 2.0
	dust.amount = 70
	dust.lifetime = 9.0
	dust.preprocess = 9.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = vp / 2.0
	dust.direction = Vector2(0.4, -1)
	dust.spread = 40.0
	dust.gravity = Vector2.ZERO
	dust.initial_velocity_min = 6.0
	dust.initial_velocity_max = 22.0
	dust.scale_amount_min = 1.5
	dust.scale_amount_max = 3.5
	dust.color = Color(0.75, 0.85, 1.0, 0.5)
	stage.add_child(dust)

	# glowing fireflies that fade in and out
	var flies := CPUParticles2D.new()
	flies.position = Vector2(vp.x * 0.5, vp.y * 0.72)
	flies.amount = 26
	flies.lifetime = 5.0
	flies.preprocess = 5.0
	flies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	flies.emission_rect_extents = Vector2(vp.x * 0.5, vp.y * 0.22)
	flies.direction = Vector2(0, -1)
	flies.spread = 180.0
	flies.gravity = Vector2.ZERO
	flies.initial_velocity_min = 4.0
	flies.initial_velocity_max = 14.0
	flies.tangential_accel_min = -12.0
	flies.tangential_accel_max = 12.0
	flies.scale_amount_min = 2.0
	flies.scale_amount_max = 4.5
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	ramp.colors = PackedColorArray([
		Color(1.0, 0.92, 0.5, 0.0), Color(1.0, 0.92, 0.5, 0.9),
		Color(1.0, 0.85, 0.4, 0.2), Color(1.0, 0.92, 0.5, 0.9),
		Color(1.0, 0.92, 0.5, 0.0)])
	flies.color_ramp = ramp
	var fly_mat := CanvasItemMaterial.new()
	fly_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flies.material = fly_mat
	stage.add_child(flies)

	# birds fly across the sky every now and then
	var bird_timer := Timer.new()
	bird_timer.wait_time = 6.0
	bird_timer.autostart = true
	bird_timer.timeout.connect(_spawn_birds)
	add_child(bird_timer)

func _build_vignette():
	var v := ColorRect.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = VIGNETTE_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	v.material = mat
	stage.add_child(v)

func _build_logo(vp: Vector2):
	var tex: Texture2D = load(LOGO)
	var width: float = minf(vp.x * 0.62, 760.0)
	var size := Vector2(width, width * tex.get_height() / float(tex.get_width()))
	var pos := Vector2((vp.x - size.x) / 2.0, vp.y * 0.16)
	logo_rest_y = pos.y

	glow = TextureRect.new()
	glow.texture = tex
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	var glow_pad := size * 0.15
	glow_pad_y = glow_pad.y
	glow.size = size + glow_pad * 2.0
	glow.position = pos - glow_pad
	glow.modulate = Color(1.0, 0.75, 0.3, 0.0)
	var glow_shader := Shader.new()
	glow_shader.code = GLOW_SHADER
	var glow_mat := ShaderMaterial.new()
	glow_mat.shader = glow_shader
	glow_mat.set_shader_parameter("logo_tex", tex)
	glow_mat.set_shader_parameter("aspect", size.x / size.y)
	glow.material = glow_mat
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(glow)

	logo = TextureRect.new()
	logo.texture = tex
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_SCALE
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	logo.size = size
	logo.position = pos
	logo.pivot_offset = size / 2.0
	logo.scale = Vector2(3.2, 3.2)
	logo.modulate.a = 0.0
	var sh := Shader.new()
	sh.code = SHINE_SHADER
	shine_material = ShaderMaterial.new()
	shine_material.shader = sh
	shine_material.set_shader_parameter("sweep", -0.6)
	logo.material = shine_material
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(logo)

func _build_texts(vp: Vector2):
	tagline = Label.new()
	tagline.text = "FIVE LEVELS.  ONE WAY OUT."
	tagline.add_theme_font_size_override("font_size", 22)
	tagline.add_theme_color_override("font_color", GOLD)
	tagline.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	tagline.add_theme_constant_override("outline_size", 5)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.anchor_left = 0.0
	tagline.anchor_right = 1.0
	tagline.anchor_top = 0.62
	tagline.anchor_bottom = 0.62
	tagline.modulate.a = 0.0
	tagline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(tagline)

	prompt = Label.new()
	prompt.text = "PRESS ANY KEY TO CONTINUE"
	prompt.add_theme_font_size_override("font_size", 19)
	prompt.add_theme_color_override("font_color", Color(0.95, 0.93, 0.85))
	prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	prompt.add_theme_constant_override("outline_size", 4)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.anchor_left = 0.0
	prompt.anchor_right = 1.0
	prompt.anchor_top = 0.88
	prompt.anchor_bottom = 0.88
	prompt.modulate.a = 0.0
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(prompt)

func _spawn_birds():
	var vp: Vector2 = get_viewport_rect().size
	var count := randi_range(2, 3)
	var start_y := randf_range(vp.y * 0.08, vp.y * 0.3)
	var flip := randf() < 0.5
	for i in range(count):
		var bird := Node2D.new()
		var wing := Line2D.new()
		wing.points = PackedVector2Array([Vector2(-8, -3), Vector2(0, 2), Vector2(8, -3)])
		wing.width = 2.5
		wing.default_color = Color(0.62, 0.68, 0.9, 0.75)
		bird.add_child(wing)
		var y := start_y + i * 14.0 + randf_range(-6.0, 6.0)
		var x_from := -40.0 - i * 40.0
		var x_to := vp.x + 40.0
		if flip:
			x_from = vp.x + 40.0 + i * 40.0
			x_to = -40.0
		bird.position = Vector2(x_from, y)
		stage.add_child(bird)
		stage.move_child(bird, glow.get_index())   # keeps birds behind the logo
		var flap := create_tween().set_loops()
		flap.tween_property(bird, "scale:y", -0.5, 0.28).set_trans(Tween.TRANS_SINE)
		flap.tween_property(bird, "scale:y", 1.0, 0.28).set_trans(Tween.TRANS_SINE)
		var fly := create_tween()
		fly.tween_property(bird, "position:x", x_to, randf_range(11.0, 15.0))
		fly.parallel().tween_property(bird, "position:y", y + randf_range(-30.0, 30.0), 12.0).set_trans(Tween.TRANS_SINE)
		fly.tween_callback(bird.queue_free)

# ---------------- animation ----------------

func _play_sequence():
	if ResourceLoader.exists(HIT_SOUND):
		hit_player = AudioStreamPlayer.new()
		hit_player.stream = load(HIT_SOUND)
		hit_player.volume_db = -4.0 + Sound.sfx_offset_db
		add_child(hit_player)

	# fade in from black
	create_tween().tween_property(fade, "color:a", 0.0, 1.3)
	# the riser sound starts, and the hit lands as the logo slams in
	get_tree().create_timer(0.3).timeout.connect(_start_hit_sound)

	var t := create_tween()
	t.tween_interval(0.6)
	t.tween_callback(_slam_logo)

func _start_hit_sound():
	if hit_player:
		hit_player.play()

func _slam_logo():
	var t := create_tween().set_parallel(true)
	t.tween_property(logo, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_property(logo, "modulate:a", 1.0, 0.45)
	t.chain().tween_callback(_on_logo_landed)

func _on_logo_landed():
	logo_landed = true
	# white flash
	flash.color.a = 0.8
	create_tween().tween_property(flash, "color:a", 0.0, 0.55)
	# screen shake
	var shake := create_tween()
	for i in range(8):
		var strength := 14.0 * (1.0 - i / 8.0)
		shake.tween_property(stage, "position", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.04)
	shake.tween_property(stage, "position", Vector2.ZERO, 0.05)
	# little squash bounce
	var bounce := create_tween()
	bounce.tween_property(logo, "scale", Vector2(1.06, 0.94), 0.08)
	bounce.tween_property(logo, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	# the glow lights up
	create_tween().tween_property(glow, "modulate:a", 0.9, 0.4)
	# shine sweep now and every few seconds
	_shine()
	var loop := create_tween().set_loops()
	loop.tween_interval(4.5)
	loop.tween_callback(_shine)
	# tagline, then the prompt
	var seq := create_tween()
	seq.tween_interval(0.7)
	seq.tween_property(tagline, "modulate:a", 1.0, 0.8)
	seq.tween_interval(0.5)
	seq.tween_callback(_show_prompt)

func _shine():
	shine_material.set_shader_parameter("sweep", -0.6)
	create_tween().tween_property(shine_material, "shader_parameter/sweep", 1.7, 1.1)

func _show_prompt():
	can_continue = true
	create_tween().tween_property(prompt, "modulate:a", 1.0, 0.6)

func _process(delta):
	time_alive += delta
	# cool night light breathing
	warm_light.color.a = 0.04 + 0.03 * sin(time_alive * 0.9)
	# keep the logo centred even if the window or browser changes size after start
	var vp_now: Vector2 = get_viewport_rect().size
	logo.position.x = (vp_now.x - logo.size.x) / 2.0
	glow.position.x = logo.position.x - (glow.size.x - logo.size.x) / 2.0
	logo_rest_y = vp_now.y * 0.16
	if not logo_landed:
		logo.position.y = logo_rest_y
		glow.position.y = logo_rest_y - glow_pad_y
	if logo_landed:
		# logo floats gently, glow pulses
		var bob: float = sin(time_alive * 1.6) * 5.0
		logo.position.y = logo_rest_y + bob
		glow.position.y = logo_rest_y - glow_pad_y + bob
		glow.modulate.a = 0.7 + 0.25 * sin(time_alive * 2.2)
		tagline.position.y = get_viewport_rect().size.y * 0.62 + bob * 0.4
	if can_continue and not leaving:
		# prompt pulses and drifts a little
		prompt.modulate.a = 0.55 + 0.45 * (0.5 + 0.5 * sin(time_alive * 3.0))
		prompt.position.y = get_viewport_rect().size.y * 0.88 + sin(time_alive * 2.0) * 3.0

# ---------------- continuing ----------------

func _input(event):
	if leaving or not can_continue:
		return
	var pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		pressed = true
	elif event is InputEventMouseButton and event.pressed:
		pressed = true
	elif event is InputEventJoypadButton and event.pressed:
		pressed = true
	if pressed:
		_go_to_menu()

func _go_to_menu():
	leaving = true
	Sound.play("click")
	# prompt flashes bright, then the screen fades out
	prompt.modulate = Color(1, 1, 1, 1)
	var t := create_tween()
	t.tween_property(logo, "scale", Vector2(1.08, 1.08), 0.35).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(fade, "color:a", 1.0, 0.5)
	t.tween_callback(func(): get_tree().change_scene_to_file(GameState.MENU))
