extends Node
## Autoload "Som": toca os efeitos de sons/. Cada nome tem várias gravações
## (nome_0.ogg, nome_1.ogg...): nunca repete a mesma duas vezes seguidas.
## Para trocar um som, substitua os arquivos com o mesmo nome.

const PASTA := "res://sons/"
const VOZES := 20
## O mesmo som não toca duas vezes neste intervalo: seis pancadas juntas
## viram uma pancada forte, não um estrondo.
const INTERVALO_MINIMO := 0.035
## Ajuste fino, em decibéis.
const VOLUMES := {&"foco": -4.0, &"moeda": -3.0, &"parede": -4.0, &"vassoura": -2.0, &"esquiva": -2.0, &"pancada": 1.0, &"pancada_forte": 3.0, &"estatua": 2.0, &"dano": 2.0}

var _sons: Dictionary[StringName, Array] = {}
var _ultima: Dictionary[StringName, int] = {}
var _quando: Dictionary[StringName, float] = {}
var _tocadores: Array[AudioStreamPlayer] = []
var _proximo := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOZES:
		var t := AudioStreamPlayer.new()
		t.bus = &"Efeitos"
		add_child(t)
		_tocadores.append(t)
	var nomes := ResourceLoader.list_directory(PASTA)
	nomes.sort()
	for arquivo in nomes:
		if arquivo.ends_with(".ogg"):
			var nome := StringName(arquivo.substr(0, arquivo.rfind("_")))
			if not _sons.has(nome):
				_sons[nome] = []
			_sons[nome].append(load(PASTA + arquivo))


func tem(nome: StringName) -> bool:
	return _sons.has(nome)


## "variacao" muda um pouco a altura do som a cada vez. 0 = sempre igual.
func tocar(nome: StringName, variacao := 0.06, tom := 1.0) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	if not _sons.has(nome) or agora - float(_quando.get(nome, -1.0)) < INTERVALO_MINIMO:
		return
	_quando[nome] = agora
	var lista := _sons[nome]
	var i := randi() % lista.size()
	if i == int(_ultima.get(nome, -1)):
		i = (i + 1) % lista.size()
	_ultima[nome] = i
	var t := _tocadores[_proximo]
	_proximo = (_proximo + 1) % _tocadores.size()
	# Para antes de ajustar: mudar o volume com o som tocando pode derrubar a
	# Godot 4.7.2.
	t.stop()
	t.stream = lista[i]
	t.pitch_scale = tom * randf_range(1.0 - variacao, 1.0 + variacao)
	t.volume_db = -3.0 + float(VOLUMES.get(nome, 0.0))
	t.play()
