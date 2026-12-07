class_name InputSetup
extends RefCounted

static var gamepad_enabled := true

static func register() -> void:
	var map := {
		"p1_left": KEY_A, "p1_right": KEY_D, "p1_jump": KEY_W, "p1_block": KEY_S,
		"p1_punch": KEY_F, "p1_kick": KEY_G, "p1_special": KEY_H, "p1_dodge": KEY_R,
		"p2_left": KEY_LEFT, "p2_right": KEY_RIGHT, "p2_jump": KEY_UP, "p2_block": KEY_DOWN,
		"p2_punch": KEY_J, "p2_kick": KEY_K, "p2_special": KEY_L, "p2_dodge": KEY_I,
	}
	for a in map:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		var ev := InputEventKey.new()
		ev.physical_keycode = map[a]
		if not InputMap.action_get_events(a).has(ev):
			InputMap.action_add_event(a, ev)
	_refresh_gamepad()

static func set_gamepad_enabled(enabled: bool) -> void:
	gamepad_enabled = enabled
	_refresh_gamepad()

static func _refresh_gamepad() -> void:
	var actions := ["p1_left", "p1_right", "p1_jump", "p1_block", "p1_punch", "p1_kick", "p1_special", "p1_dodge"]
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				InputMap.action_erase_event(action, event)
	if not gamepad_enabled:
		return

	var button_map := {
		"p1_jump": JOY_BUTTON_A,
		"p1_dodge": JOY_BUTTON_B,
		"p1_punch": JOY_BUTTON_X,
		"p1_kick": JOY_BUTTON_Y,
		"p1_block": JOY_BUTTON_LEFT_SHOULDER,
		"p1_special": JOY_BUTTON_RIGHT_SHOULDER,
		"p1_left": JOY_BUTTON_DPAD_LEFT,
		"p1_right": JOY_BUTTON_DPAD_RIGHT,
	}
	for device in [0, 1]:
		for action in button_map:
			var ev := InputEventJoypadButton.new()
			ev.device = device
			ev.button_index = button_map[action]
			InputMap.action_add_event(action, ev)
		for item in [["p1_left", -1.0], ["p1_right", 1.0]]:
			var ev := InputEventJoypadMotion.new()
			ev.device = device
			ev.axis = JOY_AXIS_LEFT_X
			ev.axis_value = item[1]
			InputMap.action_add_event(item[0], ev)
