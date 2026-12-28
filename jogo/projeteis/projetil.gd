class_name Projetil
extends Node2D
## Flecha, bola de luz ou multa. A vassoura rebate, e aí ele machuca heróis.

enum Tipo { FLECHA, LUZ, MULTA }

const DANO_REBATIDO := 26.0

var tipo := Tipo.FLECHA
var velocidade := Vector2.ZERO
var rebatido := false

var _vida := 4.0


static func disparar(t: Tipo, de: Vector2, v: Vector2) -> Projetil:
	var p := Projetil.new()
	p.tipo = t
	p.velocidade = v
	p.position = de
	p.z_index = 5
	p.add_to_group(&"projeteis")
	Sala.atual.atores.add_child(p)
	return p


func _ready() -> void:
	material = Traco.sem_luz()


func rebater(direcao: Vector2) -> void:
	velocidade = direcao * velocidade.length() * 1.4
	rebatido = true
	Som.tocar(&"bloqueio")


func _physics_process(dt: float) -> void:
	position += velocidade * dt
	rotation = velocidade.angle()
	_vida -= dt
	if rebatido and Turno.tem(&"devolucao"):
		var h := Heroi.mais_perto(get_tree(), position, 700.0)
		if h:
			velocidade = velocidade.lerp(position.direction_to(h.global_position) * velocidade.length(), minf(1.0, dt * 9.0))
	if _vida <= 0.0 or not Sala.AREA.has_point(position) or _acertou_algo():
		queue_free()


func _acertou_algo() -> bool:
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if not p.dados.rasteira and not (p is Estatua and p.tombada) and position.distance_to(p.global_position) < p.dados.raio:
			return true
	if rebatido:
		var h := Heroi.mais_perto(get_tree(), position, 60.0)
		if h and position.distance_to(h.global_position) < h.raio + 8.0:
			h.machucar(DANO_REBATIDO * Turno.valor(&"devolucao", 1.0), velocidade * 0.4)
			return true
		return false
	var z := Sala.atual.zelador
	if z.vida <= 0 or z.invencivel > 0.0 or position.distance_to(z.global_position) >= 22.0:
		return false
	z.apanhar(position - velocidade, 220.0)
	return true


func _draw() -> void:
	if tipo == Tipo.FLECHA:
		Traco.caixa(self, Rect2(-20, -2.5, 32, 5), 1, Color("c99a5b"), 2)
		Traco.poligono(self, [Vector2(10, -7), Vector2(23, 0), Vector2(10, 7)], Traco.LARANJA if rebatido else Color("e6ecf2"), 3)
	elif tipo == Tipo.MULTA:
		Traco.caixa(self, Rect2(-11, -8, 22, 16), 2, Traco.LARANJA if rebatido else Traco.PLACA, 3)
		draw_line(Vector2(-6, -3), Vector2(6, -3), Traco.VERMELHO, 2.5)
		draw_line(Vector2(-6, 2), Vector2(3, 2), Color(Traco.TINTA, 0.6), 2)
	else:
		draw_texture_rect(Traco.mancha(), Rect2(-34, -34, 68, 68), false, Color(1, 0.95, 0.6, 0.5))
		Traco.bola(self, Vector2.ZERO, 12, Traco.LARANJA if rebatido else Color("fff3a8"), 3)
		draw_circle(Vector2.ZERO, 6, Color.WHITE)


func _process(_dt: float) -> void:
	if rebatido:
		queue_redraw()
