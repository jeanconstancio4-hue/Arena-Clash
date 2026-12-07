extends CanvasLayer

var root: Control
var actions: Array[String] = []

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
	b.add_theme_font_size_override("font_size", 24)
	b.modulate = Color(1, 1, 1, 0.78)
	b.button_down.connect(func(): Input.action_press(action))
	b.button_up.connect(func(): Input.action_release(action))
	root.add_child(b)
	actions.append(action)

func add_callback_button(label: String, callback: Callable, pos: Vector2, size: Vector2 = Vector2(110, 66)) -> void:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.modulate = Color(1, 1, 1, 0.82)
	b.pressed.connect(callback)
	root.add_child(b)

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

func _exit_tree() -> void:
	for action in actions:
		Input.action_release(action)
