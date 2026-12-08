extends CanvasLayer

const DESIGN_SIZE := Vector2(1280.0, 720.0)

var root: Control
var actions: Array[String] = []
var touch_actions: Dictionary = {}
var control_regions: Array[Dictionary] = []
var mouse_action := ""
var game_over_buttons: Array[Button] = []

func _ready() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	root.position = Vector2.ZERO
	root.size = DESIGN_SIZE
	root.pivot_offset = Vector2.ZERO
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	_fit_root()
	get_viewport().size_changed.connect(_fit_root)

func _fit_root() -> void:
	if root == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	root.position = Vector2.ZERO
	root.size = DESIGN_SIZE
	root.scale = viewport_size / DESIGN_SIZE

func _transparent_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.06, 0.1, 0.22)
	style.border_color = Color(1, 1, 1, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	return style

func add_action_button(label: String, action: String, pos: Vector2, size: Vector2 = Vector2(88, 76)) -> void:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_font_size_override("font_size", 24)
	b.modulate = Color(1, 1, 1, 0.55)
	b.add_theme_stylebox_override("normal", _transparent_style())
	b.add_theme_stylebox_override("hover", _transparent_style())
	b.add_theme_stylebox_override("pressed", _transparent_style())
	root.add_child(b)
	actions.append(action)
	control_regions.append({"action": action, "rect": Rect2(pos, size)})

func add_callback_button(label: String, callback: Callable, pos: Vector2, size: Vector2 = Vector2(110, 66)) -> Button:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 22)
	b.modulate = Color(1, 1, 1, 0.92)
	b.add_theme_stylebox_override("normal", _transparent_style())
	b.add_theme_stylebox_override("hover", _transparent_style())
	b.add_theme_stylebox_override("pressed", _transparent_style())
	b.pressed.connect(callback)
	root.add_child(b)
	return b

func setup_fight() -> void:
	add_action_button("◀", "p1_left", Vector2(42, 548), Vector2(112, 112))
	add_action_button("▶", "p1_right", Vector2(170, 548), Vector2(112, 112))
	add_action_button("SOCO", "p1_punch", Vector2(878, 550), Vector2(104, 104))
	add_action_button("CHUTE", "p1_kick", Vector2(1000, 550), Vector2(104, 104))
	add_action_button("ESPECIAL", "p1_special", Vector2(1122, 550), Vector2(118, 104))
	add_action_button("OUTRO", "p1_block", Vector2(1000, 432), Vector2(104, 96))

func setup_select(on_cpu_toggle: Callable, on_gamepad_toggle: Callable, on_previous_page: Callable, on_next_page: Callable) -> void:
	var previous := add_callback_button("◀", on_previous_page, Vector2(18, 320), Vector2(104, 116))
	previous.add_theme_font_size_override("font_size", 54)
	previous.tooltip_text = "Página anterior"
	var next := add_callback_button("▶", on_next_page, Vector2(1158, 320), Vector2(104, 116))
	next.add_theme_font_size_override("font_size", 54)
	next.tooltip_text = "Próxima página"
	add_callback_button("CPU: ON/OFF", on_cpu_toggle, Vector2(24, 150), Vector2(190, 62))
	add_callback_button("CONTROLE BT", on_gamepad_toggle, Vector2(236, 150), Vector2(210, 62))
	add_action_button("CONFIRMAR", "p1_punch", Vector2(520, 610), Vector2(240, 66))

func show_game_over(on_rematch: Callable, on_back: Callable) -> void:
	for b in game_over_buttons:
		b.queue_free()
	game_over_buttons.clear()
	game_over_buttons.append(add_callback_button("REVANCHE", on_rematch, Vector2(430, 485), Vector2(190, 72)))
	game_over_buttons.append(add_callback_button("SELEÇÃO", on_back, Vector2(650, 485), Vector2(190, 72)))

func _to_design_position(screen_position: Vector2) -> Vector2:
	return root.get_global_transform_with_canvas().affine_inverse() * screen_position

func _action_at(screen_position: Vector2) -> String:
	var p := _to_design_position(screen_position)
	for region in control_regions:
		if region["rect"].has_point(p):
			return region["action"]
	return ""

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var action := _action_at(event.position)
			if action != "":
				touch_actions[event.index] = action
				Input.action_press(action)
				get_viewport().set_input_as_handled()
		else:
			if touch_actions.has(event.index):
				var action: String = touch_actions[event.index]
				touch_actions.erase(event.index)
				_release_if_unused(action)
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and not OS.has_feature("mobile") and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			mouse_action = _action_at(event.position)
			if mouse_action != "":
				Input.action_press(mouse_action)
		else:
			if mouse_action != "":
				var action := mouse_action
				mouse_action = ""
				_release_if_unused(action)

func _release_if_unused(action: String) -> void:
	if mouse_action == action:
		return
	for held in touch_actions.values():
		if held == action:
			return
	Input.action_release(action)

func _exit_tree() -> void:
	for action in actions:
		Input.action_release(action)
	for action in touch_actions.values():
		Input.action_release(action)
	if mouse_action != "":
		Input.action_release(mouse_action)
