class_name Luz
extends PointLight2D
## Luz redonda que pode tremular como chama. Use Luz.criar() no código.

const TEXTURA: Texture2D = preload("res://arte/sala/luz.png")

@export var forca := 1.0:
	set(v):
		forca = v
		if tremula <= 0.0:
			_por(v)
## 0 = firme, 0.2 = vela no vento.
@export var tremula := 0.0

var _fase := randf() * 100.0


## "tamanho" é o diâmetro iluminado, em pixels.
static func criar(cor: Color, intensidade: float, tamanho: float, tremor := 0.0, so_no_chao := false) -> Luz:
	var l := Luz.new()
	l.color = cor
	l.forca = intensidade
	l.tremula = tremor
	l.texture_scale = tamanho / 256.0
	# Camada 1: cenário. Camada 2: personagens e peças.
	l.range_item_cull_mask = 1 if so_no_chao else 3
	return l


func _ready() -> void:
	add_to_group(&"luzes")
	texture = TEXTURA
	height = 70.0
	_por(forca)
	set_process(tremula > 0.0)
	process_mode = Node.PROCESS_MODE_ALWAYS


## Só a luz que tremula precisa de um passo por quadro.
func _process(_dt: float) -> void:
	if not is_visible_in_tree():
		return
	var t := Time.get_ticks_msec() / 1000.0 + _fase
	_por(forca * (1.0 + tremula * (sin(t * 7.3) * 0.5 + sin(t * 13.1) * 0.3 + sin(t * 23.7) * 0.2)))


func _por(v: float) -> void:
	energy = v
	# Luz apagada não gasta uma das 16 vagas por objeto.
	enabled = v > 0.01
