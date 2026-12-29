class_name Obstaculo
extends Objeto
## Coluna, fogão, armário, armadura: não quebra, e o martelo ricocheteia.


func _init() -> void:
	raio = 38.0


func _ready() -> void:
	super()
	Sala.atual.mapa.ocupar(Rect2(position - Vector2(40, 40), Vector2(80, 80)))


func _camada() -> int:
	return 1


func golpe(_direcao: Vector2) -> void:
	balanco = 0.2
