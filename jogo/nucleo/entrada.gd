extends Node
## Autoload "Entrada": sabe se a pessoa está no controle ou no teclado,
## dá o nome certo dos botões e cuida da vibração.

signal mudou

const OPCOES := "user://opcoes.cfg"
const XBOX := {a = "A", b = "B", x = "X", y = "Y", rt = "RT", lt = "LT", start = "Menu"}
const PLAYSTATION := {a = "Cruz", b = "Círculo", x = "Quadrado", y = "Triângulo", rt = "R2", lt = "L2", start = "Options"}
## A posição é a do Xbox; os nomes são os que estão escritos no Joy-Con.
const NINTENDO := {a = "A", b = "B", x = "Y", y = "X", rt = "ZR", lt = "ZL", start = "+"}

var no_controle := Plataforma.switch
var vibracao := true

var _aparelho := 0

## Direcional e analógico nos menus. A Godot não repete quem segura o
## direcional, e repete sem querer quando o analógico treme perto da metade.
const ESPERA_INICIAL := 0.35
const ENTRE_PASSOS := 0.11
const ATIVA := 0.6
const SOLTA := 0.35
const DIRECOES := {JOY_BUTTON_DPAD_LEFT: Vector2i.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2i.RIGHT, JOY_BUTTON_DPAD_UP: Vector2i.UP, JOY_BUTTON_DPAD_DOWN: Vector2i.DOWN}
const ACOES := {Vector2i.LEFT: &"ui_left", Vector2i.RIGHT: &"ui_right", Vector2i.UP: &"ui_up", Vector2i.DOWN: &"ui_down"}

var _alavanca := Vector2.ZERO
var _pela_alavanca := false
var _direcao := Vector2i.ZERO
## Passos pedidos e ainda não dados: um toque rápido não se perde.
var _pedidos := 0
var _pedida := Vector2i.ZERO
var _proximo_passo := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if cfg.load(OPCOES) == OK:
		vibracao = cfg.get_value("controle", "vibracao", true)


func _input(e: InputEvent) -> void:
	if _dirigir_menu(e):
		get_viewport().set_input_as_handled()
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.4):
		_aparelho = e.device
		_trocar(true)
	elif e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 2.0):
		_trocar(false)


## Verdadeiro se o evento era uma direção num menu: a partir daí quem anda é o
## _process, e a Godot não pode andar também.
func _dirigir_menu(e: InputEvent) -> bool:
	if e is InputEventJoypadButton and DIRECOES.has(e.button_index):
		var d: Vector2i = DIRECOES[e.button_index]
		if e.pressed:
			_comecar_direcao(d, false)
		elif d == _direcao and not _pela_alavanca:
			_direcao = Vector2i.ZERO
		return _em_menu()
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		_alavanca[0 if e.axis == JOY_AXIS_LEFT_X else 1] = e.axis_value
		_ler_alavanca()
		return _em_menu()
	return false


func _ler_alavanca() -> void:
	# Só o eixo mais forte vale: na diagonal, o foco não anda para dois lados.
	var eixo := 0 if absf(_alavanca.x) >= absf(_alavanca.y) else 1
	var d := Vector2i.ZERO
	d[eixo] = int(signf(_alavanca[eixo]))
	if absf(_alavanca[eixo]) >= ATIVA and d != _direcao:
		_comecar_direcao(d, true)
	elif _pela_alavanca and _direcao != Vector2i.ZERO and Vector2(_direcao).dot(_alavanca) < SOLTA:
		_direcao = Vector2i.ZERO


func _comecar_direcao(d: Vector2i, pela_alavanca: bool) -> void:
	_direcao = d
	_pedida = d
	_pela_alavanca = pela_alavanca
	_proximo_passo = ESPERA_INICIAL
	# Quem já vinha segurando quando o menu abriu precisa soltar e apertar de novo.
	_pedidos = 1 if _em_menu() else 0
	if _pedidos == 0:
		_proximo_passo = INF


## Há um botão de menu em foco? Na luta não há, e na arrumação das peças o
## direcional é do cursor.
func _em_menu() -> bool:
	if Sala.atual and Sala.atual.estado == Sala.Estado.PREPARAR and not get_tree().paused:
		return false
	return get_viewport().gui_get_focus_owner() is BaseButton


func _process(dt: float) -> void:
	if _direcao == Vector2i.ZERO and _pedidos == 0:
		return
	if not _em_menu():
		_pedidos = 0
		_proximo_passo = INF
		return
	# O tempo do jogo para nas pancadas; o do menu, não.
	_proximo_passo -= dt if Engine.time_scale == 1.0 else 1.0 / 60.0
	if _direcao != Vector2i.ZERO and _proximo_passo <= 0.0:
		_proximo_passo = ENTRE_PASSOS
		_pedidos += 1
	if _pedidos > 0:
		_pedidos = 0
		var a := InputEventAction.new()
		a.action = ACOES[_pedida]
		a.pressed = true
		get_viewport().push_input(a)


func _trocar(controle: bool) -> void:
	if controle == no_controle or Plataforma.switch:
		return
	no_controle = controle
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if controle else Input.MOUSE_MODE_VISIBLE
	mudou.emit()


## Nome do botão no controle em uso: a, b, x, y, rt, lt ou start.
func botao(qual: String) -> String:
	if Plataforma.switch:
		return NINTENDO[qual]
	var nome := Input.get_joy_name(_aparelho).to_lower()
	for marca: String in ["ps3", "ps4", "ps5", "playstation", "dualshock", "dualsense", "sony"]:
		if marca in nome:
			return PLAYSTATION[qual]
	return XBOX[qual]


func vibrar(fraco: float, forte: float, duracao: float) -> void:
	if no_controle and vibracao:
		Input.start_joy_vibration(_aparelho, clampf(fraco, 0, 1), clampf(forte, 0, 1), duracao)


func alternar_vibracao() -> void:
	vibracao = not vibracao
	vibrar(0.5, 0.5, 0.2)
	var cfg := ConfigFile.new()
	cfg.load(OPCOES)
	cfg.set_value("controle", "vibracao", vibracao)
	cfg.save(OPCOES)
