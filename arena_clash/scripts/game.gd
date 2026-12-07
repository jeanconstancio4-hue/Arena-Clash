extends Node2D

signal rematch
signal back_to_select

const FIGHTER := preload("res://scenes/fighter.tscn")
const ARENA := preload("res://scenes/arena.tscn")
const HUD := preload("res://scenes/hud.tscn")
const MOBILE := preload("res://scripts/mobile_controls.gd")

var idx1 := 0
var idx2 := 1
var cpu := true
var p1: Fighter
var p2: Fighter
var hud
var mobile_controls
var time_left := 60.0
var phase := "intro"
var phase_t := 0.0
var over_banner := "K.O."
var result_text := ""
var roster: Array = []

func setup(a: int, b: int, c: bool) -> void:
	idx1 = a
	idx2 = b
	cpu = c

func _ready() -> void:
	roster = CharacterData.roster()
	add_child(ARENA.instantiate())
	p1 = FIGHTER.instantiate()
	p1.data = roster[idx1]
	p1.pre = "p1_"
	p1.facing = 1
	p1.position = Vector2(420, Fighter.GROUND_Y)
	p2 = FIGHTER.instantiate()
	p2.data = roster[idx2]
	p2.pre = "p2_"
	p2.is_cpu = cpu
	p2.facing = -1
	p2.position = Vector2(860, Fighter.GROUND_Y)
	p1.opponent = p2
	p2.opponent = p1
	p1.ko.connect(_on_ko)
	p2.ko.connect(_on_ko)
	add_child(p1)
	add_child(p2)
	hud = HUD.instantiate()
	hud.game = self
	add_child(hud)
	mobile_controls = MOBILE.new()
	add_child(mobile_controls)
	mobile_controls.setup_fight()

func _physics_process(delta: float) -> void:
	phase_t += delta
	if phase == "intro" and phase_t > 1.3:
		phase = "fight"
		phase_t = 0.0
		p1.active = true
		p2.active = true
	elif phase == "fight":
		time_left -= delta
		if time_left <= 0.0:
			_time_over()
	var dx := p2.position.x - p1.position.x
	if absf(dx) < 40.0 and absf(p1.position.y - p2.position.y) < 60.0:
		var s := 1.0 if dx >= 0.0 else -1.0
		var push := (40.0 - absf(dx)) / 2.0 * s
		p1.position.x -= push
		p2.position.x += push

func banner() -> String:
	if phase == "intro":
		return "ROUND 1"
	if phase == "fight" and phase_t < 0.7:
		return "FIGHT!"
	if phase == "over" and phase_t < 1.6:
		return over_banner
	return ""

func _on_ko(loser) -> void:
	if phase == "over":
		return
	over_banner = "K.O."
	var w: Fighter = p2 if loser == p1 else p1
	_finish(w)

func _time_over() -> void:
	over_banner = "TEMPO!"
	if p1.hp > p2.hp:
		p2.force_ko()
		_finish(p1)
	elif p2.hp > p1.hp:
		p1.force_ko()
		_finish(p2)
	else:
		_finish(null)

func _finish(w: Fighter) -> void:
	phase = "over"
	phase_t = 0.0
	p1.active = false
	p2.active = false
	if w == null:
		result_text = "EMPATE"
	else:
		w.set_win()
		result_text = ("P1 · " if w == p1 else "P2 · ") + w.data.name + " VENCEU!"
	if mobile_controls != null:
		mobile_controls.show_game_over(func(): rematch.emit(), func(): back_to_select.emit())

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			back_to_select.emit()
		elif phase == "over" and phase_t > 1.0 and (e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER):
			rematch.emit()
