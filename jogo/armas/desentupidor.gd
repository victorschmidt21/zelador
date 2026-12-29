class_name Desentupidor
extends Arma
## Desentupidor com cabo de aço. Lance a ventosa; se grudar num herói, aperte
## de novo e ele voa para onde você mira, derrubando os outros. O segundo
## botão puxa o Zé até a ventosa, seja num herói ou na parede.
## No modelo industrial, o herói gira em volta do Zé antes de voar; no de
## pressão, a ventosa estoura onde grudou.

enum Estado { MAO, VOA, HEROI, PAREDE, VOLTA, RODA }

var estado := Estado.MAO
var ventosa := Vector2.ZERO
var preso: Heroi = null

var _v := Vector2.ZERO
var _tempo := 0.0
var _recarga := 0.0
var _voltou_de := 0.0
var _tocadas: Array = []
var _puxando := 0.0
var _giro := 0.0
var _roda := 0.0
var _angulo_roda := 0.0
var _rodados: Array[Heroi] = []
var _desenho := Node2D.new()

@onready var d: DadosDesentupidor = dados


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	_desenho.top_level = true
	_desenho.z_index = 5
	Traco.destacar(_desenho)
	_desenho.draw.connect(_desenhar)
	add_child(_desenho)


func na_mao() -> bool:
	return estado == Estado.MAO


func recolher() -> void:
	estado = Estado.MAO
	preso = null
	_puxando = 0.0
	_recarga = 0.0
	combo = 0


func apertar() -> void:
	match estado:
		Estado.MAO:
			if _recarga <= 0.0:
				_lancar()
		Estado.HEROI:
			if d.jeito == &"bomba":
				_estourar()
			elif d.jeito == &"roda" and is_instance_valid(preso) and preso.dados.leveza >= 0.35:
				_comecar_roda()
			else:
				_arremessar()
		Estado.PAREDE:
			if d.jeito == &"bomba":
				_estourar()
			else:
				_soltar_ventosa()
		Estado.RODA: pass
		_: dono.varrer()


func soltar() -> void:
	pass


func segundo() -> void:
	if estado == Estado.HEROI or estado == Estado.PAREDE:
		_puxar()
	elif estado == Estado.MAO:
		dono.varrer()
	elif estado != Estado.RODA:
		_soltar_ventosa()


## Modelo de pressão: todo mundo em volta da ventosa voa para fora.
func _estourar() -> void:
	var p := ventosa
	_soltar_ventosa()
	Efeitos.anel(p, d.estouro_raio + 15.0, Color("ff9a8a"), 0.35)
	Efeitos.clarao(p, 90.0)
	Efeitos.impacto(0.05, 11)
	Som.tocar(&"explosao")
	Som.tocar(&"ploc")
	var k := Turno.valor(&"d_guerra", 1.0)
	for h in Reacao.perto(get_tree(), p, d.estouro_raio):
		var dir := p.direction_to(h.global_position)
		if p.distance_to(h.global_position) < 20.0:
			dir = dono.global_position.direction_to(h.global_position)
		ferir(h, dir, d.estouro_dano * k, 200.0, &"volta")
		if h.vida > 0.0 and h.dados.leveza >= 0.35:
			h.virar_bola(dir * d.arremesso * 0.8, d.dano_do_atropelo * k * bonus(h, &"volta"), Turno.valor(&"d_corda", 0.0))
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		if x.global_position.distance_to(p) < d.estouro_raio:
			if x is Peca:
				(x as Peca).golpeada(p.direction_to(x.global_position))
			else:
				(x as Objeto).golpe(p.direction_to(x.global_position))


## Modelo industrial: uma volta e meia com o herói na ponta do cabo.
func _comecar_roda() -> void:
	estado = Estado.RODA
	_roda = d.roda_tempo
	_angulo_roda = dono.global_position.angle_to_point(preso.global_position)
	_rodados.clear()
	Som.tocar(&"mola")


func _rodar(dt: float) -> void:
	if not is_instance_valid(preso) or preso.vida <= 0.0:
		_soltar_ventosa()
		return
	_roda -= dt
	_angulo_roda += TAU * 1.5 / d.roda_tempo * dt
	var h := preso
	h.atordoado = maxf(h.atordoado, 0.2)
	h.empurrao = Vector2.ZERO
	var p := dono.global_position + Vector2.from_angle(_angulo_roda) * d.roda_raio
	if not Sala.atual.mapa.solido(p):
		h.global_position = h.global_position.lerp(p, 1.0 - exp(-22.0 * dt))
	ventosa = h.global_position + Vector2(0, -10)
	Efeitos.rastro(h.global_position, Color(Traco.LARANJA, 0.5), h.raio)
	for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if o != h and o not in _rodados and o.global_position.distance_to(h.global_position) < o.raio + h.raio + 14.0:
			_rodados.append(o)
			ferir(o, dono.global_position.direction_to(o.global_position), d.dano_do_atropelo * Turno.valor(&"d_guerra", 1.0), 420.0, &"volta")
	if _roda <= 0.0:
		_arremessar()


func _lancar() -> void:
	estado = Estado.VOA
	_v = Vector2.from_angle(dono.angulo) * d.rapidez
	ventosa = dono.global_position + Vector2(0, -8)
	_giro = dono.angulo
	_tempo = 0.0
	_tocadas.clear()
	Som.tocar(&"arremesso", 0.06, 1.2)


func _soltar_ventosa() -> void:
	preso = null
	estado = Estado.VOLTA
	_voltou_de = 0.0


func _physics_process(dt: float) -> void:
	global_position = dono.global_position
	esfriar_combo(dt)
	_recarga -= dt
	_tempo += dt
	_desenho.queue_redraw()
	match estado:
		Estado.VOA: _voar(dt)
		Estado.HEROI:
			if not is_instance_valid(preso) or preso.vida <= 0.0:
				_soltar_ventosa()
				return
			ventosa = preso.global_position + Vector2(0, -10 - preso.altura)
			preso.esfriar(0.1)
			# Cabo esticado: o herói não vai embora.
			var ate := dono.global_position - preso.global_position
			if ate.length() > d.alcance * 0.75:
				preso.empurrao += ate.normalized() * 1500.0 * preso.dados.leveza * dt
			if _tempo > d.segura:
				_soltar_ventosa()
		Estado.PAREDE:
			if _tempo > 5.0:
				_soltar_ventosa()
		Estado.RODA: _rodar(dt)
		Estado.VOLTA:
			_voltou_de += dt
			ventosa = ventosa.move_toward(dono.global_position + Vector2(0, -8), (900.0 + _voltou_de * 2600.0) * dt)
			if ventosa.distance_to(dono.global_position) < 30.0:
				estado = Estado.MAO
				_recarga = d.recarga * 0.5
				Som.tocar(&"pegar", 0.0, 1.2)
	if _puxando > 0.0:
		_puxando -= dt
		_seguir_puxao()


func _voar(dt: float) -> void:
	for i in 2:
		ventosa += _v * dt * 0.5
		if Sala.atual.mapa.solido(ventosa):
			ventosa -= _v * dt * 0.5
			estado = Estado.PAREDE
			_tempo = 0.0
			Som.tocar(&"ploc")
			Efeitos.fumaca(ventosa, 3)
			return
		for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
			if ventosa.distance_to(h.global_position + Vector2(0, -8)) < h.raio + 15.0:
				_grudar(h)
				return
		for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
			var r: float = (x as Peca).dados.raio if x is Peca else (x as Objeto).raio
			if x not in _tocadas and ventosa.distance_to(x.global_position) < r + 12.0:
				_tocadas.append(x)
				if x is Peca:
					(x as Peca).golpeada(_v.normalized())
				else:
					(x as Objeto).golpe(_v.normalized())
	if ventosa.distance_to(dono.global_position) > d.alcance:
		_soltar_ventosa()


func _grudar(h: Heroi) -> void:
	preso = h
	estado = Estado.HEROI
	_tempo = 0.0
	Som.tocar(&"ploc")
	if h is Guerreiro and (h as Guerreiro).perder_escudo():
		Efeitos.texto(h.global_position + Vector2(0, -70), "Lá se foi o escudo!", Traco.AMARELO, 20)
	ferir(h, _v.normalized(), d.dano, d.empurrao)
	h.atordoar(0.25)


## O herói vira bola de demolição na direção da mira.
func _arremessar() -> void:
	var h := preso
	_soltar_ventosa()
	if not is_instance_valid(h):
		return
	var dir := h.global_position.direction_to(dono.mira)
	if h.global_position.distance_to(dono.mira) < 40.0:
		dir = dono.global_position.direction_to(dono.mira)
	var k := Turno.valor(&"d_guerra", 1.0)
	Efeitos.impacto(0.05, 9)
	Som.tocar(&"mola")
	if h.dados.leveza < 0.35:
		ferir(h, dono.global_position.direction_to(h.global_position), d.dano_do_estalo * k, 0.0, &"volta")
		h.atordoar(0.5)
		Efeitos.texto(h.global_position + Vector2(0, -86), "PLOC!", Traco.PLACA, 28)
		return
	var turma: Array[Heroi] = [h]
	if Turno.tem(&"d_dupla"):
		for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
			if o != h and o.dados.leveza >= 0.35 and o.global_position.distance_to(h.global_position) < Turno.valor(&"d_dupla", 0.0):
				turma.append(o)
	for o in turma:
		o.empurrao = Vector2.ZERO
		ferir(o, dir, d.dano_do_arremesso * k, 0.0, &"volta")
		if o.vida > 0.0:
			o.virar_bola(dir * d.arremesso, d.dano_do_atropelo * k * bonus(o, &"volta"), Turno.valor(&"d_corda", 0.0))


## Puxa o Zé até a ventosa.
func _puxar() -> void:
	var ate := ventosa - dono.global_position
	var dist := maxf(0.0, ate.length() - (preso.raio + 30.0 if estado == Estado.HEROI else 26.0))
	_puxando = clampf(dist / d.puxao_rapidez, 0.04, 0.5)
	dono.investir(ate.normalized(), d.puxao_rapidez, _puxando)
	Som.tocar(&"chamar")


func _seguir_puxao() -> void:
	if _puxando > 0.0:
		return
	var alvo := preso
	_soltar_ventosa()
	estado = Estado.MAO
	_recarga = 0.1
	if is_instance_valid(alvo) and alvo.vida > 0.0:
		ferir(alvo, dono.global_position.direction_to(alvo.global_position), d.puxao_dano, 520.0, &"volta")
	if Turno.tem(&"d_ploc"):
		Efeitos.anel(dono.global_position, 130.0, Color("ff9a8a"), 0.35)
		Efeitos.impacto(0.03, 8)
		Som.tocar(&"estatua")
		for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
			if h.global_position.distance_to(dono.global_position) < 130.0 + h.raio:
				h.machucar(Turno.valor(&"d_ploc", 0.0), dono.global_position.direction_to(h.global_position) * 420.0)


func segurar(c: CanvasItem, boneco: Boneco, tronco: Transform2D, mira: float, tinta: Color) -> void:
	if estado == Estado.MAO:
		boneco.braco(c, tronco, mira * 0.6 + 0.35, d.arte, mira * 0.7, Vector2.ZERO, tinta)
	else:
		boneco.braco(c, tronco, mira * 0.9, &"cabo", mira, Vector2.ZERO, tinta)


func _desenhar() -> void:
	if estado == Estado.MAO:
		return
	var mao := dono.global_position + Vector2(0, -6) + Vector2.from_angle(dono.angulo) * 30.0
	var ate := ventosa - mao
	var pts := PackedVector2Array()
	var folga := 10.0 if estado == Estado.VOLTA else 3.0
	for i in 13:
		var k := i / 12.0
		pts.append(mao + ate * k + ate.normalized().orthogonal() * sin(k * PI * 4.0 + _tempo * 20.0) * folga * sin(k * PI))
	_desenho.draw_polyline(pts, Traco.TINTA, 7, true)
	_desenho.draw_polyline(pts, Color("aab3c2"), 3, true)
	if estado not in [Estado.HEROI, Estado.RODA]:
		_giro = _v.angle() if estado != Estado.VOLTA else ate.angle()
	else:
		_giro = ate.angle()
	Traco.martelo(_desenho, Transform2D(_giro, ventosa), Color.WHITE, d.arte_ventosa)
	_desenho.draw_set_transform_matrix(Transform2D.IDENTITY)
	if estado == Estado.HEROI and is_instance_valid(preso):
		# Para onde ele vai voar.
		var p := preso.global_position
		var dir := p.direction_to(dono.mira)
		_desenho.draw_dashed_line(p + dir * 40.0, p + dir * 190.0, Color(Traco.LARANJA, 0.8), 6, 14, true, true)
		_desenho.draw_arc(p, preso.raio + 14.0, 0, TAU * (1.0 - _tempo / d.segura), 32, Traco.LARANJA, 4, true)
