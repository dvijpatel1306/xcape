extends SceneTree

var failed: bool = false

func _initialize():
	_run.call_deferred()

func _check(condition: bool, message: String):
	if not condition:
		push_error(message)
		failed = true

func _settle():
	await process_frame
	await process_frame
	await process_frame

func _run():
	_check(root.content_scale_size == Vector2i(1152, 648), "Game must use a fixed design resolution for automatic scaling.")
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	for resolution in [Vector2i(1152,648), Vector2i(1920,1080), Vector2i(2560,1440), Vector2i(1600,1200)]:
		root.size = resolution
		await _settle()
		var logical_size: Vector2 = root.get_visible_rect().size
		_check(menu.get_node("Background").size.is_equal_approx(logical_size), "Menu background must cover the full viewport at %s." % resolution)
		_check(root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS, "Menus and gameplay must scale with the window.")
		_check(root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_EXPAND, "Non-widescreen windows must remain filled.")
		print("Window %s uses logical viewport %s." % [resolution, logical_size])
	menu.free()
	var level = load("res://scenes/level_3.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	for resolution in [Vector2i(1152,648), Vector2i(1920,1080)]:
		root.size = resolution
		await _settle()
		var background = level.get_node("Background/PrisonCourtyard")
		var drawn_size: Vector2 = background.texture.get_size() * background.scale
		var logical_size: Vector2 = root.get_visible_rect().size
		_check(drawn_size.x >= logical_size.x - 1.0 and drawn_size.y >= logical_size.y - 1.0, "Gameplay background must fill the resized viewport.")
	if not failed:
		print("PASS: automatic menu/game scaling and full background coverage at standard, maximized and taller window sizes.")
	quit(1 if failed else 0)
