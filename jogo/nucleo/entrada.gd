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


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if cfg.load(OPCOES) == OK:
		vibracao = cfg.get_value("controle", "vibracao", true)


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.4):
		_aparelho = e.device
		_trocar(true)
	elif e is InputEventKey or e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 2.0):
		_trocar(false)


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
