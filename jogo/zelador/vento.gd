class_name Vento
extends Node2D
## Lufada da melhoria Vendaval: sai da vassoura e empurra quem encontra.

const RASTRO: Texture2D = preload("res://arte/particulas/slash_04.png")

var direcao := Vector2.RIGHT
## Dano próprio, para a onda do rodo. 0 = o da melhoria Vendaval.
var dano := 0.0

var _t := 0.0
var _pegos: Array[Heroi] = []


func _ready() -> void:
	add_to_group(&"ecos")
	material = Traco.sem_luz()
	rotation = direcao.angle() + PI / 2


func _physics_process(dt: float) -> void:
	_t += dt
	position += direcao * 640.0 * dt
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h not in _pegos and position.distance_to(h.position) < h.raio + 44.0:
			_pegos.append(h)
			h.varrido = dano <= 0.0
			h.machucar(dano if dano > 0.0 else Turno.valor(&"vento", 0.0) * Turno.memo(&"vassoura", 1.0), direcao * 430.0)
	for p: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		if not p.rebatido and p.position.distance_to(position) < 50.0:
			p.rebater(direcao)
	queue_redraw()
	if _t > 0.5:
		queue_free()


func _draw() -> void:
	draw_texture_rect(RASTRO, Rect2(-90, -120, 180, 180), false, Color(0.75, 0.95, 1.0, 0.75 * (1.0 - _t / 0.5)))
