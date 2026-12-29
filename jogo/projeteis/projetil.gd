class_name Projetil
extends Node2D
## Flecha, luz, multa e o arsenal dos chefes. A vassoura e o rodo rebatem,
## e aí ele machuca heróis.

enum Tipo { FLECHA, LUZ, MULTA, MACHADO, PANELA, FACA }

const DANO_REBATIDO := 26.0

var tipo := Tipo.FLECHA
var velocidade := Vector2.ZERO
var rebatido := false

## Tamanho do perigo, em pixels.
var raio := 9.0
## Quantas paredes ainda aguenta (panela).
var quiques := 0
## O machado volta para a dona.
var volta_para: Heroi = null

var _vida := 4.0
var _t := 0.0
var _voltando := false


static func disparar(t: Tipo, de: Vector2, v: Vector2) -> Projetil:
	var p := Projetil.new()
	p.tipo = t
	p.velocidade = v
	p.position = de
	match t:
		Tipo.MACHADO:
			p.raio = 27.0
			p._vida = 6.0
		Tipo.PANELA:
			p.raio = 17.0
			p.quiques = 3
			p._vida = 7.0
	p.z_index = 5
	p.add_to_group(&"projeteis")
	Sala.atual.atores.add_child(p)
	return p


func _ready() -> void:
	material = Traco.sem_luz()


func rebater(direcao: Vector2) -> void:
	quiques = 0
	velocidade = direcao * velocidade.length() * 1.4
	rebatido = true
	Som.tocar(&"bloqueio")


func _physics_process(dt: float) -> void:
	_t += dt
	position += velocidade * dt
	if tipo == Tipo.MACHADO or tipo == Tipo.PANELA:
		rotation += dt * (15.0 if tipo == Tipo.MACHADO else 7.0)
	else:
		rotation = velocidade.angle()
	if tipo == Tipo.MACHADO and not rebatido:
		_curvar(dt)
	if quiques > 0 and Sala.atual.mapa.solido(position):
		_quicar(dt)
	_vida -= dt
	if rebatido and Turno.tem(&"devolucao"):
		var h := Heroi.mais_perto(get_tree(), position, 700.0)
		if h:
			velocidade = velocidade.lerp(position.direction_to(h.global_position) * velocidade.length(), minf(1.0, dt * 9.0))
	if _vida <= 0.0 or (Sala.atual.mapa.solido(position) and not (tipo == Tipo.MACHADO and _voltando)) or _acertou_algo():
		queue_free()


## Vai perdendo força, para e volta para a mão da dona.
func _curvar(dt: float) -> void:
	if not is_instance_valid(volta_para) or volta_para.vida <= 0.0:
		_vida = 0.0
		return
	if not _voltando:
		velocidade *= exp(-1.5 * dt)
		if velocidade.length() < 170.0 or Sala.atual.mapa.solido(position + velocidade * 0.05):
			_voltando = true
	else:
		var ate := volta_para.global_position - position
		velocidade = velocidade.move_toward(ate.normalized() * 660.0, 1500.0 * dt)
		if ate.length() < 40.0:
			_vida = 0.0


func _quicar(dt: float) -> void:
	quiques -= 1
	var antes := position - velocidade * dt
	var bate_x := Sala.atual.mapa.solido(Vector2(position.x, antes.y))
	var bate_y := Sala.atual.mapa.solido(Vector2(antes.x, position.y))
	if bate_x or not bate_y:
		velocidade.x *= -1.0
	if bate_y or not bate_x:
		velocidade.y *= -1.0
	position = antes
	Som.tocar(&"ricochete")
	Efeitos.faiscas(position, 5, Color("ffd9a0"), 160.0)


func _acertou_algo() -> bool:
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		if o.barra_tiro() and o is not Obstaculo and position.distance_to(o.global_position) < o.raio + raio * 0.4:
			if o is Quebravel or (o is Barril and rebatido):
				o.golpe(velocidade.normalized())
			return tipo not in [Tipo.MACHADO, Tipo.PANELA]
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if tipo not in [Tipo.MACHADO, Tipo.PANELA] and not p.dados.rasteira and not (p is Estatua and p.tombada) and position.distance_to(p.global_position) < p.dados.raio:
			return true
	if rebatido:
		var h := Heroi.mais_perto(get_tree(), position, 60.0)
		if h and position.distance_to(h.global_position) < h.raio + raio:
			h.machucar(DANO_REBATIDO * (1.6 if tipo == Tipo.MACHADO else 1.0) * Turno.valor(&"devolucao", 1.0), velocidade * 0.4)
			return true
		return false
	var z := Sala.atual.zelador
	if z.vida <= 0 or z.invencivel > 0.0 or position.distance_to(z.global_position) >= 13.0 + raio:
		return false
	z.apanhar(position - velocidade, 220.0)
	return tipo != Tipo.MACHADO


func _draw() -> void:
	if tipo == Tipo.FLECHA:
		Traco.caixa(self, Rect2(-20, -2.5, 32, 5), 1, Color("c99a5b"), 2)
		Traco.poligono(self, [Vector2(10, -7), Vector2(23, 0), Vector2(10, 7)], Traco.LARANJA if rebatido else Color("e6ecf2"), 3)
	elif tipo == Tipo.MULTA:
		Traco.caixa(self, Rect2(-11, -8, 22, 16), 2, Traco.LARANJA if rebatido else Traco.PLACA, 3)
		draw_line(Vector2(-6, -3), Vector2(6, -3), Traco.VERMELHO, 2.5)
		draw_line(Vector2(-6, 2), Vector2(3, 2), Color(Traco.TINTA, 0.6), 2)
	elif tipo == Tipo.MACHADO:
		draw_texture_rect(Traco.mancha(), Rect2(-52, -52, 104, 104), false, Color(1, 0.3, 0.3, 0.35))
		ObjetoDesenho.atlas().parte(self, &"machado", Transform2D.IDENTITY)
	elif tipo == Tipo.PANELA:
		draw_texture_rect(Traco.mancha(), Rect2(-40, -40, 80, 80), false, Color(1, 0.4, 0.2, 0.35))
		ObjetoDesenho.atlas().parte(self, &"panela", Transform2D.IDENTITY)
	elif tipo == Tipo.FACA:
		Traco.poligono(self, [Vector2(-3, -5), Vector2(22, -2), Vector2(18, 4), Vector2(-3, 5)], Traco.LARANJA if rebatido else Color("e6ecf2"), 3)
		Traco.caixa(self, Rect2(-15, -4, 13, 8), 2, Color("8a3b4a"), 3)
	else:
		draw_texture_rect(Traco.mancha(), Rect2(-34, -34, 68, 68), false, Color(1, 0.95, 0.6, 0.5))
		Traco.bola(self, Vector2.ZERO, 12, Traco.LARANJA if rebatido else Color("fff3a8"), 3)
		draw_circle(Vector2.ZERO, 6, Color.WHITE)


func _process(_dt: float) -> void:
	if rebatido:
		queue_redraw()
