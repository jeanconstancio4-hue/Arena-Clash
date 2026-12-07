extends Node2D

signal start_requested(a: int, b: int, cpu: bool)

const FIGHTER := preload("res://scenes/fighter.tscn")
var roster: Array = []
var cur := [0, 1]
var locked := [false, false]
var cpu := true
var previews: Array = []
var t := 0.0
var done := false
const MOBILE := preload("res://scripts/mobile_controls.gd")

func _toggle_cpu() -> void:
	cpu = not cpu
	locked[1] = cpu

func _toggle_gamepad() -> void:
	InputSetup.set_gamepad_enabled(not InputSetup.gamepad_enabled)

func _slot(i: int) -> Vector2:
	return Vector2(320.0 + (i % 3) * 320.0, 300.0 + (i / 3) * 260.0)

func _ready() -> void:
	roster = CharacterData.roster()
	locked[1] = true if cpu else false
	var mobile = MOBILE.new()
	add_child(mobile)
	mobile.setup_select(_toggle_cpu, _toggle_gamepad)
	for i in 6:
		var f: Fighter = FIGHTER.instantiate()
		f.preview = true
		f.data = roster[i]
		f.position = _slot(i)
		f.scale = Vector2(0.9, 0.9)
		add_child(f)
		previews.append(f)

func _process(delta: float) -> void:
	t += delta
	if done:
		return
	for p in 2:
		var pre := "p1_" if p == 0 else "p2_"
		if not locked[p]:
			if Input.is_action_just_pressed(pre + "left"):
				cur[p] = (cur[p] + 5) % 6
			if Input.is_action_just_pressed(pre + "right"):
				cur[p] = (cur[p] + 1) % 6
			if Input.is_action_just_pressed(pre + "jump") or Input.is_action_just_pressed(pre + "block"):
				cur[p] = (cur[p] + 3) % 6
			if Input.is_action_just_pressed(pre + "punch"):
				locked[p] = true
		elif Input.is_action_just_pressed(pre + "kick"):
			locked[p] = false
	for i in 6:
		var f: Fighter = previews[i]
		f.state = Fighter.S.WIN if (cur[0] == i or cur[1] == i) else Fighter.S.IDLE
	if locked[0] and locked[1]:
		done = true
		start_requested.emit(cur[0], cur[1], cpu)
	queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_C:
		cpu = not cpu

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("0c0c1c"))
	for i in 18:
		draw_rect(Rect2(0, i * 40 + fmod(t * 20.0, 40.0), 1280, 2), Color("14143a"))
	UiText.txt(self, Vector2(640, 90), "ARENA CLASH", 72, Color("ffd020"), 1)
	UiText.txt(self, Vector2(640, 128), "ESCOLHA SEU LUTADOR", 22, Color("c0c8ff"), 1)
	for i in 6:
		var c := _slot(i)
		var r := Rect2(c.x - 130, c.y - 140, 260, 200)
		draw_rect(r, Color("1a1a3a"))
		draw_rect(r, Color("3a3a6a"), false, 3.0)
		for p in 2:
			var col := Color("40a0ff") if p == 0 else Color("ff4040")
			if cur[p] == i:
				var m := 0.0 if p == 0 else 6.0
				draw_rect(Rect2(r.position + Vector2(-m, -m), r.size + Vector2(2 * m, 2 * m)), col, false, 5.0)
				if locked[p]:
					draw_rect(r, Color(col, 0.18))
					UiText.txt(self, Vector2(c.x - 118 if p == 0 else c.x + 118, c.y - 114), "P%d OK" % (p + 1), 20, col, 0 if p == 0 else 2)
				else:
					UiText.txt(self, Vector2(c.x - 118 if p == 0 else c.x + 118, c.y - 114), "P%d" % (p + 1), 20, col, 0 if p == 0 else 2)
		UiText.txt(self, Vector2(c.x, c.y + 36), roster[i].name, 26, Color.WHITE, 1)
		UiText.txt(self, Vector2(c.x, c.y + 54), roster[i].title, 14, Color("a0a8d0"), 1)
	UiText.txt(self, Vector2(640, 650), "P1: A/D escolher · F confirmar · G voltar     P2: ←/→ escolher · J confirmar · K voltar", 18, Color.WHITE, 1)
	UiText.txt(self, Vector2(640, 685), "[C] P2 = %s  ·  CONTROLE BT: %s" % ["CPU" if cpu else "HUMANO", "ATIVO" if InputSetup.gamepad_enabled else "DESATIVADO"], 22, Color("40e0ff"), 1)
