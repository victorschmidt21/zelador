class_name Martelo
extends CharacterBody2D
## O martelo tem quatro estados: na mão, voando, no chão e voltando.
## O corpo só colide com as paredes. Os heróis são atravessados e atingidos
## uma vez por trecho; as peças decidem o que fazer com ele.

signal acertou(heroi: Heroi, combo: int)

enum Estado { MAO, VOA, CHAO, VOLTA }

const MAXIMO_RICOCHETES := 8

@export var dados: DadosMartelo
@export var dono: Zelador

var estado := Estado.MAO
var combo := 0
var multiplicador := 1.0
var ricochetes := 0
var giro := 0.0
## Arremesso com a carga completa.
var carregado := false

var _atingidos: Array[Heroi] = []
var _pecas_da_volta: Array[Peca] = []
var _ultima_peca: Peca = null
var _rapidez_volta := 0.0
var _espera_peca := 0.0
var _espera_brasa := 0.0
var _acertos_na_volta := 0
var _tempo_no_ar := 0.0


func na_mao() -> bool:
	return estado == Estado.MAO


func raio() -> float:
	return dados.raio * Turno.valor(&"grande", 1.0)


func recolher() -> void:
	estado = Estado.MAO
	velocity = Vector2.ZERO
	global_position = dono.global_position


func arremessar(de: Vector2, direcao: Vector2, tempo_segurado: float) -> void:
	if not na_mao():
		return
	var k := clampf(tempo_segurado / dados.tempo_carga, 0.0, 1.0)
	global_position = de
	velocity = direcao * (dados.velocidade + k * dados.velocidade_carga)
	multiplicador = dados.multiplicador_base + k * dados.multiplicador_carga
	carregado = k >= 1.0
	_tempo_no_ar = 0.0
	combo = 0
	ricochetes = 0
	_espera_peca = 0.0
	_ultima_peca = null
	_atingidos.clear()
	estado = Estado.VOA
	Som.tocar(&"arremesso")
	if Turno.tem(&"eco"):
		_soltar_ecos(velocity, dados.dano * multiplicador * Turno.valor(&"eco", 0.5))


func _soltar_ecos(v: Vector2, dano: float) -> void:
	for lado: float in [-0.32, 0.32]:
		var e := MarteloEco.new()
		e.velocidade = v.rotated(lado)
		e.dano = dano * Turno.valor(&"pesada", 1.0)
		e.position = global_position
		get_parent().add_child(e)


func chamar() -> void:
	if estado != Estado.VOA and estado != Estado.CHAO:
		return
	estado = Estado.VOLTA
	_rapidez_volta = dados.volta_velocidade_inicial
	multiplicador = maxf(1.0, multiplicador * 0.95)
	_atingidos.clear()
	_pecas_da_volta.clear()
	_acertos_na_volta = 0
	Som.tocar(&"chamar")
	if Turno.tem(&"coro"):
		_soltar_ecos(global_position.direction_to(dono.global_position) * 900.0, dados.dano_volta * Turno.valor(&"coro", 0.0))


func pode_ricochetear() -> bool:
	return ricochetes < MAXIMO_RICOCHETES


## Novo rumo dado por uma peça ou parede. Pode acertar os mesmos heróis de novo.
func redirecionar(nova: Vector2, fator := 1.0, espera := 0.12) -> void:
	velocity = nova
	multiplicador *= fator
	ricochetes += 1
	_espera_peca = espera
	_tempo_no_ar = 0.0
	_atingidos.clear()
	_curto_circuito()


func _physics_process(dt: float) -> void:
	_espera_peca -= dt
	match estado:
		Estado.MAO:
			global_position = dono.global_position
		Estado.VOA:
			_voar(dt)
		Estado.VOLTA:
			_voltar(dt)


func _voar(dt: float) -> void:
	giro += dt * 24.0
	velocity *= exp(-dados.atrito * dt)
	var batida := move_and_collide(velocity * dt)
	if batida:
		_bater_na_parede(batida.get_normal())
	Efeitos.rastro(global_position, Color(Traco.LARANJA, 0.5), raio() * 0.8)
	_procurar_herois(dados.dano)
	_procurar_pecas()
	_tempo_no_ar += dt
	if estado == Estado.VOA and dados.volta_sozinho > 0.0 and _tempo_no_ar > dados.volta_sozinho:
		chamar()
		return
	if velocity.length() < dados.velocidade_minima:
		estado = Estado.CHAO
		_tremer()
		Efeitos.fumaca(global_position + Vector2(0, 8), 5)
		Efeitos.impacto(0.0, 2)
		Som.tocar(&"parede")


## Melhoria Queda livre e a combinação com o cabo em brasa.
func _tremer() -> void:
	var dano := dados.onda + Turno.valor(&"tremor", 0.0)
	if dano <= 0.0:
		return
	Efeitos.anel(global_position, 125.0, Traco.LARANJA, 0.3)
	Efeitos.impacto(0.03, 8)
	Som.tocar(&"estatua")
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if global_position.distance_to(h.global_position) < 125.0 + h.raio:
			h.machucar(dano, global_position.direction_to(h.global_position) * 430.0, true)
	if Turno.tem(&"churrasco"):
		for i in 5:
			Sala.atual.fogo.acender(global_position + Vector2.from_angle(TAU * i / 5.0) * 62.0, 36.0, Turno.valor(&"churrasco", 0.0))


func _curto_circuito() -> void:
	if not Turno.tem(&"curto"):
		return
	var h := Heroi.mais_perto(get_tree(), global_position, 420.0)
	if h:
		Efeitos.raio(global_position, h.global_position + Vector2(0, -12))
		Som.tocar(&"raio")
		h.machucar(Turno.valor(&"curto", 0.0), Vector2.ZERO, true)


func _procurar_pecas() -> void:
	var encostada: Peca = null
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if global_position.distance_to(p.global_position) < p.dados.raio + raio():
			encostada = p
			break
	# Só conta de novo depois de desencostar, para um toque valer uma vez.
	if encostada and encostada != _ultima_peca and _espera_peca <= 0.0:
		_ultima_peca = encostada
		encostada.martelada(self)
	elif encostada == null:
		_ultima_peca = null


func _bater_na_parede(n: Vector2) -> void:
	velocity = velocity.bounce(n) * dados.quique_na_parede
	if dados.forca_por_quique > 1.0:
		multiplicador = minf(3.5, multiplicador * dados.forca_por_quique)
		_atingidos.clear()
		Som.tocar(&"mola")
	Som.tocar(&"parede")
	Efeitos.impacto(0.0, 4)
	Efeitos.faiscas(global_position, 7, Color("ffd9a0"))
	Efeitos.fumaca(global_position, 3)
	if Turno.tem(&"parede") and pode_ricochetear():
		var alvo := Heroi.mais_perto(get_tree(), global_position, Turno.valor(&"parede", 0.0))
		if alvo:
			redirecionar(global_position.direction_to(alvo.global_position) * maxf(700.0, velocity.length()))
			return
	_curto_circuito()


func _voltar(dt: float) -> void:
	giro -= dt * 30.0
	_rapidez_volta = minf(dados.volta_velocidade_maxima, _rapidez_volta + dados.volta_aceleracao * dt)
	var ate := dono.global_position - global_position
	velocity = ate.normalized() * _rapidez_volta
	global_position = global_position.move_toward(dono.global_position, _rapidez_volta * dt)
	Efeitos.rastro(global_position, Color(Traco.AMARELO, 0.6), raio() * 0.8)
	if Turno.tem(&"brasa"):
		_espera_brasa -= dt
		if _espera_brasa <= 0.0:
			_espera_brasa = 0.05
			Sala.atual.fogo.acender(global_position, 26.0, Turno.valor(&"brasa", 0.0))
	if Turno.tem(&"ima"):
		for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
			if global_position.distance_to(h.global_position) < 130.0:
				h.empurrao += velocity.normalized() * Turno.valor(&"ima", 0.0) * h.dados.leveza * dt
	_procurar_herois(dados.dano_volta * Turno.valor(&"volta", 1.0))
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if p not in _pecas_da_volta and global_position.distance_to(p.global_position) < p.dados.raio + raio():
			_pecas_da_volta.append(p)
			p.martelada_na_volta(self)
	if global_position.distance_to(dono.global_position) < 26.0:
		estado = Estado.MAO
		dono.pegou_martelo(ate.normalized(), _acertos_na_volta)
		Som.tocar(&"pegar", 0.0)
		Efeitos.impacto(0.0, 3)
		Efeitos.faiscas(dono.global_position + Vector2(0, -10), 7, Traco.LARANJA, 180)


func _procurar_herois(dano: float) -> void:
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h in _atingidos or global_position.distance_to(h.global_position) >= h.raio + raio():
			continue
		_atingidos.append(h)
		var dir := velocity.normalized()
		if estado == Estado.VOA and h.bloqueia(dir):
			velocity = velocity * -0.35 + Vector2(randf_range(-80, 80), randf_range(-80, 80))
			return
		_acertar(h, dir, dano)


## Tudo o que multiplica o dano de uma pancada neste herói.
func _bonus(h: Heroi) -> float:
	var k := Turno.valor(&"pesada", 1.0) * (0.7 if Turno.memorando == &"vassoura" else 1.0)
	if dono.vida <= 2:
		k *= Turno.valor(&"furia", 1.0)
	if h.vida >= h.vida_maxima:
		k *= Turno.valor(&"primeira", 1.0)
	k *= 1.0 + Turno.valor(&"colecao", 0.0) * get_tree().get_node_count_in_group(&"pecas")
	k *= 1.0 + minf(0.4, Turno.valor(&"reserva", 0.0) * Turno.gorjetas)
	return k


func _acertar(h: Heroi, dir: Vector2, dano: float) -> void:
	combo += 1
	if estado == Estado.VOLTA:
		_acertos_na_volta += 1
	Turno.melhor_combo = maxi(Turno.melhor_combo, combo)
	var total := dano * multiplicador * _bonus(h) * (1.0 + minf(1.0, (combo - 1) * dados.bonus_combo))
	h.machucar(total, dir * dados.empurrao)
	if dados.lentidao > 0.0:
		h.esfriar(dados.lentidao)
	if carregado and estado == Estado.VOA and Turno.tem(&"carimbada"):
		h.atordoar(Turno.valor(&"carimbada", 0.0))
	# Cada acerto seguido soa um pouco mais agudo: dá para ouvir o combo.
	Som.tocar(&"pancada_forte" if total > 40.0 else &"pancada", 0.05, 1.0 + minf(0.35, (combo - 1) * 0.04))
	Efeitos.clarao(h.global_position - dir * h.raio * 0.5 + Vector2(0, -8), 30.0 + minf(total, 70.0) * 0.5)
	var forte := total > 40.0
	Efeitos.impacto(0.075 if forte else 0.045, 10 if forte else 6)
	if combo > 1:
		Efeitos.texto(global_position + Vector2(0, -80), "%d×" % combo, Traco.LARANJA, mini(22 + combo * 2, 46))
	if Turno.tem(&"raio"):
		var outro := Heroi.mais_perto(get_tree(), h.global_position, 260.0, h)
		if outro:
			Efeitos.raio(h.global_position + Vector2(0, -12), outro.global_position + Vector2(0, -12))
			outro.machucar(Turno.valor(&"raio", 0.0), Vector2.ZERO, true)
			Som.tocar(&"raio")
	acertou.emit(h, combo)
