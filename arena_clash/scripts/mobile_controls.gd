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
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

func add_action_button(label: String, action: String, pos: Vector2, size: Vector2 = Vector2(88, 76)) -> void:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_font_size_override("font_size", 24)
	b.modulate = Color(1, 1, 1, 0.78)
	root.add_child(b)
	actions.append(action)
	control_regions.append({"action": action, "rect": Rect2(pos, size)})

func add_callback_button(label: String, callback: Callable, pos: Vector2, size: Vector2 = Vector2(110, 66)) -> Button:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.modulate = Color(1, 1, 1, 0.9)
	b.pressed.connect(callback)
	root.add_child(b)
	return b

func setup_fight() -> void:
	add_action_button("◀", "p1_left", Vector2(28, 590), Vector2(82, 82))
	add_action_button("▶", "p1_right", Vector2(116, 590), Vector2(82, 82))
	add_action_button("PULO", "p1_jump", Vector2(218, 590), Vector2(88, 82))
	add_action_button("DEF", "p1_block", Vector2(316, 590), Vector2(82, 82))
	add_action_button("SOC", "p1_punch", Vector2(890, 590), Vector2(82, 82))
	add_action_button("CHU", "p1_kick", Vector2(988, 590), Vector2(82, 82))
	add_action_button("ESP", "p1_special", Vector2(1086, 590), Vector2(82, 82))
	add_action_button("ESQ", "p1_dodge", Vector2(1184, 590), Vector2(82, 82))

func setup_select(on_cpu_toggle: Callable, on_gamepad_toggle: Callable) -> void:
	add_action_button("◀", "p1_left", Vector2(300, 580), Vector2(100, 76))
	add_action_button("▶", "p1_right", Vector2(410, 580), Vector2(100, 76))
	add_action_button("CONFIRMAR", "p1_punch", Vector2(770, 580), Vector2(150, 76))
	add_action_button("VOLTAR", "p1_kick", Vector2(930, 580), Vector2(120, 76))
	add_callback_button("CPU ON/OFF", on_cpu_toggle, Vector2(1060, 580), Vector2(190, 76))
	add_callback_button("CONTROLE BT: ON", on_gamepad_toggle, Vector2(24, 150), Vector2(240, 64))

func show_game_over(on_rematch: Callable, on_back: Callable) -> void:
	for b in game_over_buttons:
		b.queue_free()
	game_over_buttons.clear()
	game_over_buttons.append(add_callback_button("REVANCHE", on_rematch, Vector2(430, 485), Vector2(190, 72)))
	game_over_buttons.append(add_callback_button("SELEÇÃO", on_back, Vector2(650, 485), Vector2(190, 72)))

func _to_design_position(screen_position: Vector2) -> Vector2:
	var local := root.get_global_transform_with_canvas().affine_inverse() * screen_position
	var scale_x := DESIGN_SIZE.x / maxf(root.size.x, 1.0)
	var scale_y := DESIGN_SIZE.y / maxf(root.size.y, 1.0)
	return Vector2(local.x * scale_x, local.y * scale_y)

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
		else:
			if touch_actions.has(event.index):
				var action: String = touch_actions[event.index]
				touch_actions.erase(event.index)
				_release_if_unused(action)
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
