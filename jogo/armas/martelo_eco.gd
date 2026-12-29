class_name MarteloEco
extends Node2D
## Golpe fantasma que voa reto: eco do martelo, lasca de pilar, saída de portal.

var velocidade := Vector2.ZERO
var dano := 0.0
## Lasca de pedra em vez de martelo.
var lasca := false

var _vida := 0.6
var _atingidos: Array[Heroi] = []


static func soltar(de: Vector2, v: Vector2, d: float, pedra := false) -> void:
	var e := MarteloEco.new()
	e.position = de
	e.velocidade = v
	e.dano = d
	e.lasca = pedra
	Sala.atual.atores.add_child(e)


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
	if lasca:
		Traco.poligono(self, [Vector2(-9, 5), Vector2(-4, -9), Vector2(9, -3), Vector2(6, 8)], Color("cfc6b4"), 3)
		return
	modulate.a = 0.6
	Traco.martelo(self, Transform2D(0.0, Vector2(0.8, 0.8), 0.0, Vector2(0, 5)), Color(0.75, 1.4, 1.9))
