extends Node2D

signal start_requested(a: int, b: int, cpu: bool)

const FIGHTER := preload("res://scenes/fighter.tscn")
const MOBILE := preload("res://scripts/mobile_controls.gd")
const PAGE_SIZE := 5
const CARD_W := 204.0
const CARD_H := 286.0

var roster: Array = []
var cur := [0, 1]
var locked := [false, false]
var cpu := true
var previews: Array = []
var t := 0.0
var done := false
var page := 0

func _toggle_cpu() -> void:
	if locked[0]:
		return
	cpu = not cpu
	locked[1] = false
	cur[1] = -1 if cpu else _next_on_page(cur[0])
	if not cpu:
		page = int(cur[1] / PAGE_SIZE)
	_update_preview_positions()
	queue_redraw()

func _toggle_gamepad() -> void:
	InputSetup.set_gamepad_enabled(not InputSetup.gamepad_enabled)

func _page_count() -> int:
	return maxi(1, ceili(float(roster.size()) / float(PAGE_SIZE)))

func _next_on_page(index: int) -> int:
	var start := page * PAGE_SIZE
	return start + ((index - start + 1) % mini(PAGE_SIZE, roster.size() - start))

func _change_page(direction: int) -> void:
	if done:
		return
	page = posmod(page + direction, _page_count())
	var player := 0 if not locked[0] else 1
	if player == 1 and (cpu or locked[1]):
		_update_preview_positions()
		queue_redraw()
		return
	var start := page * PAGE_SIZE
	var end := mini(start + PAGE_SIZE, roster.size())
	if cur[player] < start or cur[player] >= end:
		cur[player] = start
	_update_preview_positions()
	queue_redraw()

func _previous_page() -> void:
	_change_page(-1)

func _next_page() -> void:
	_change_page(1)

func _slot(local_index: int) -> Vector2:
	return Vector2(162.0 + float(local_index) * 239.0, 390.0)

func _ready() -> void:
	roster = CharacterData.roster()
	locked = [false, false]
	cur = [0, -1 if cpu else 1]
	var mobile = MOBILE.new()
	add_child(mobile)
	mobile.setup_select(_toggle_cpu, _toggle_gamepad, _previous_page, _next_page)
	for i in roster.size():
		var f: Fighter = FIGHTER.instantiate()
		f.preview = true
		f.data = roster[i]
		f.position = Vector2(0, 0)
		f.scale = Vector2(0.72, 0.72)
		add_child(f)
		previews.append(f)
	_update_preview_positions()

func _update_preview_positions() -> void:
	var start := page * PAGE_SIZE
	for i in previews.size():
		var f: Fighter = previews[i]
		var visible_on_page := i >= start and i < mini(start + PAGE_SIZE, roster.size())
		f.visible = visible_on_page
		if visible_on_page:
			f.position = _slot(i - start) + Vector2(0, 42)

func _choose_cpu_opponent() -> void:
	cur[1] = _next_on_page(cur[0])
	locked[1] = true

func _confirm_player(p: int) -> void:
	if done or locked[p]:
		return
	locked[p] = true
	if p == 0:
		if cpu:
			_choose_cpu_opponent()
		elif cur[1] == cur[0]:
			cur[1] = _next_on_page(cur[0])
	if locked[0] and locked[1]:
		done = true
		start_requested.emit(cur[0], cur[1], cpu)

func _move_selection(player: int, direction: int) -> void:
	var next_index := posmod(cur[player] + direction, roster.size())
	cur[player] = next_index
	page = int(next_index / PAGE_SIZE)
	_update_preview_positions()

func _process(delta: float) -> void:
	t += delta
	if done:
		return
	if not locked[0]:
		if Input.is_action_just_pressed("p1_left"):
			_move_selection(0, -1)
		if Input.is_action_just_pressed("p1_right"):
			_move_selection(0, 1)
		if Input.is_action_just_pressed("p1_punch") or Input.is_action_just_pressed("p1_jump"):
			_confirm_player(0)
	elif not cpu and not locked[1]:
		if Input.is_action_just_pressed("p1_left") or Input.is_action_just_pressed("p2_left"):
			_move_selection(1, -1)
		if Input.is_action_just_pressed("p1_right") or Input.is_action_just_pressed("p2_right"):
			_move_selection(1, 1)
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
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
	var start := page * PAGE_SIZE
	for local_index in mini(PAGE_SIZE, roster.size() - start):
		var c := _slot(local_index)
		var card := Rect2(c.x - CARD_W * 0.5, 232.0, CARD_W, CARD_H)
		if card.has_point(p):
			cur[player] = start + local_index
			get_viewport().set_input_as_handled()
			return

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_C and not locked[0]:
			_toggle_cpu()
		elif e.keycode == KEY_PAGEUP:
			_previous_page()
		elif e.keycode == KEY_PAGEDOWN:
			_next_page()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("0c0c1c"))
	for i in 18:
		draw_rect(Rect2(0, i * 40 + fmod(t * 20.0, 40.0), 1280, 2), Color("14143a"))
	UiText.txt(self, Vector2(640, 76), "ARENA CLASH", 64, Color("ffd020"), 1)
	var instruction := "ESCOLHA UM LUTADOR  •  USE AS SETAS LATERAIS"
	if locked[0] and not cpu and not locked[1]:
		instruction = "JOGADOR 2: ESCOLHA SEU LUTADOR E CONFIRME"
	UiText.txt(self, Vector2(640, 126), instruction, 21, Color("c0c8ff"), 1)
	UiText.txt(self, Vector2(640, 178), "PÁGINA %d / %d" % [page + 1, _page_count()], 20, Color("40e0ff"), 1)
	var start := page * PAGE_SIZE
	for local_index in mini(PAGE_SIZE, roster.size() - start):
		var i := start + local_index
		var c := _slot(local_index)
		var r := Rect2(c.x - CARD_W * 0.5, 232.0, CARD_W, CARD_H)
		draw_rect(r, Color("1a1a3a"))
		draw_rect(r, Color("3a3a6a"), false, 3.0)
		if cur[0] == i:
			draw_rect(r.grow(5), Color("40a0ff"), false, 5.0)
			UiText.txt(self, Vector2(c.x, 257), "P1 OK" if locked[0] else "P1", 19, Color("40a0ff"), 1)
		if cur[1] == i:
			draw_rect(r.grow(10), Color("ff4040"), false, 4.0)
			UiText.txt(self, Vector2(c.x, 520), "CPU" if cpu and locked[1] else ("P2 OK" if locked[1] else "P2"), 18, Color("ff6060"), 1)
		UiText.txt(self, Vector2(c.x, 486), roster[i].name, 18, Color.WHITE, 1)
		UiText.txt(self, Vector2(c.x, 508), roster[i].title, 13, Color("a0a8d0"), 1)
	UiText.txt(self, Vector2(640, 700), "MODO: %s  ·  CONTROLE BT: %s" % ["CPU" if cpu else "2 JOGADORES", "ATIVO" if InputSetup.gamepad_enabled else "DESATIVADO"], 17, Color("40e0ff"), 1)
