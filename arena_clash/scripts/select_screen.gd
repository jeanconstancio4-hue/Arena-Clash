extends Node2D

signal start_requested(a: int, b: int, cpu: bool)

const FIGHTER := preload("res://scenes/fighter.tscn")
const MOBILE := preload("res://scripts/mobile_controls.gd")

var roster: Array = []
var cur := [0, 1]
var locked := [false, false]
var cpu := true
var previews: Array = []
var t := 0.0
var done := false

func _toggle_cpu() -> void:
	if locked[0]:
		return
	cpu = not cpu
	locked[1] = false
	cur[1] = -1 if cpu else ((cur[0] + 1) % roster.size())

func _toggle_gamepad() -> void:
	InputSetup.set_gamepad_enabled(not InputSetup.gamepad_enabled)

func _slot(i: int) -> Vector2:
	return Vector2(320.0 + (i % 3) * 320.0, 300.0 + floori(float(i) / 3.0) * 260.0)

func _ready() -> void:
	roster = CharacterData.roster()
	locked = [false, false]
	cur = [0, -1 if cpu else 1]
	var mobile = MOBILE.new()
	add_child(mobile)
	mobile.setup_select(_toggle_cpu, _toggle_gamepad)
	for i in roster.size():
		var f: Fighter = FIGHTER.instantiate()
		f.preview = true
		f.data = roster[i]
		f.position = _slot(i)
		f.scale = Vector2(0.9, 0.9)
		add_child(f)
		previews.append(f)

func _choose_cpu_opponent() -> void:
	cur[1] = (cur[0] + 1) % roster.size()
	locked[1] = true

func _confirm_player(p: int) -> void:
	if done or locked[p]:
		return
	locked[p] = true
	if p == 0:
		if cpu:
			_choose_cpu_opponent()
		elif cur[1] == cur[0]:
			cur[1] = (cur[0] + 1) % roster.size()
	if locked[0] and locked[1]:
		done = true
		start_requested.emit(cur[0], cur[1], cpu)

func _process(delta: float) -> void:
	t += delta
	if done:
		return
	if not locked[0]:
		if Input.is_action_just_pressed("p1_left"):
			cur[0] = (cur[0] + roster.size() - 1) % roster.size()
		if Input.is_action_just_pressed("p1_right"):
			cur[0] = (cur[0] + 1) % roster.size()
		if Input.is_action_just_pressed("p1_punch") or Input.is_action_just_pressed("p1_jump"):
			_confirm_player(0)
	elif not cpu and not locked[1]:
		# Os mesmos botões da tela passam a controlar o segundo jogador.
		if Input.is_action_just_pressed("p1_left") or Input.is_action_just_pressed("p2_left"):
			cur[1] = (cur[1] + roster.size() - 1) % roster.size()
		if Input.is_action_just_pressed("p1_right") or Input.is_action_just_pressed("p2_right"):
			cur[1] = (cur[1] + 1) % roster.size()
		if Input.is_action_just_pressed("p1_punch") or Input.is_action_just_pressed("p1_jump") or Input.is_action_just_pressed("p2_punch") or Input.is_action_just_pressed("p2_jump"):
			_confirm_player(1)
	for i in previews.size():
		var f: Fighter = previews[i]
		f.state = Fighter.S.WIN if (cur[0] == i or cur[1] == i) else Fighter.S.IDLE
	queue_redraw()

func _input(e: InputEvent) -> void:
	if done or not (e is InputEventScreenTouch) or not e.pressed:
		return
	var player := 0
	if locked[0]:
		if cpu or locked[1]:
			return
		player = 1
	var p: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * e.position
	for i in roster.size():
		var c := _slot(i)
		var card := Rect2(c.x - 130.0, c.y - 140.0, 260.0, 200.0)
		if card.has_point(p):
			# Tocar no cartão apenas destaca o lutador; CONFIRMAR trava a escolha.
			cur[player] = i
			get_viewport().set_input_as_handled()
			return

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_C and not locked[0]:
			_toggle_cpu()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("0c0c1c"))
	for i in 18:
		draw_rect(Rect2(0, i * 40 + fmod(t * 20.0, 40.0), 1280, 2), Color("14143a"))
	UiText.txt(self, Vector2(640, 90), "ARENA CLASH", 72, Color("ffd020"), 1)
	var instruction := "ESCOLHA O LUTADOR E TOQUE EM CONFIRMAR"
	if locked[0] and not cpu and not locked[1]:
		instruction = "JOGADOR 2: ESCOLHA O LUTADOR E CONFIRME"
	UiText.txt(self, Vector2(640, 128), instruction, 22, Color("c0c8ff"), 1)
	for i in roster.size():
		var c := _slot(i)
		var r := Rect2(c.x - 130, c.y - 140, 260, 200)
		draw_rect(r, Color("1a1a3a"))
		draw_rect(r, Color("3a3a6a"), false, 3.0)
		if cur[0] == i:
			var col := Color("40a0ff")
			draw_rect(r.grow(5), col, false, 5.0)
			UiText.txt(self, Vector2(c.x, c.y - 114), "P1 OK" if locked[0] else "P1", 20, col, 1)
		if cur[1] == i:
			var col2 := Color("ff4040")
			draw_rect(r.grow(10), col2, false, 4.0)
			UiText.txt(self, Vector2(c.x, c.y + 78), "CPU" if cpu and locked[1] else ("P2 OK" if locked[1] else "P2"), 18, col2, 1)
		UiText.txt(self, Vector2(c.x, c.y + 36), roster[i].name, 26, Color.WHITE, 1)
		UiText.txt(self, Vector2(c.x, c.y + 54), roster[i].title, 14, Color("a0a8d0"), 1)
	UiText.txt(self, Vector2(640, 685), "MODO: %s  ·  CONTROLE BT: %s" % ["CPU" if cpu else "2 JOGADORES", "ATIVO" if InputSetup.gamepad_enabled else "DESATIVADO"], 20, Color("40e0ff"), 1)
