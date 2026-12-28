class_name MarteloEco
extends Node2D
## Cópia fantasma do martelo, da melhoria "Martelo fantasma".

var velocidade := Vector2.ZERO
var dano := 0.0

var _vida := 0.6
var _atingidos: Array[Heroi] = []


func _ready() -> void:
	add_to_group(&"ecos")


func _physics_process(dt: float) -> void:
	_vida -= dt
	position += velocidade * dt
	rotation += dt * 24.0
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h not in _atingidos and global_position.distance_to(h.global_position) < h.raio + 15.0:
			_atingidos.append(h)
			h.machucar(dano, velocidade * 0.25)
			Som.tocar(&"pancada")
	if _vida <= 0.0:
		queue_free()


func _draw() -> void:
	modulate.a = 0.6
	Traco.martelo(self, Transform2D(0.0, Vector2(0.8, 0.8), 0.0, Vector2(0, 5)), Color(0.75, 1.4, 1.9))
