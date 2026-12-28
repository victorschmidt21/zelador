class_name Fiscal
extends Heroi
## Dona Norma, a chefe do meio da run. Carimba o chão onde o zelador pisa,
## distribui multas em leque e interdita peças. Um carimbo que cai numa peça
## a aciona, e multa devolvida pela vassoura dói nela.

enum Golpe { ANDA, CARIMBA, MULTA, INTERDITA }

var golpe := Golpe.ANDA
var tempo_golpe := 0.0
## Carimbos no ar: {p = lugar, t = segundos até cair}.
var carimbos: Array[Dictionary] = []
var peca_alvo: Peca = null
var chamou_reforco := false

var _faltam := 0
var _recarga := 1.2
var _recarga_interdicao := 5.0
var _ultimo := Golpe.MULTA

@onready var d: DadosFiscal = dados


func fases() -> Array:
	return [d.reforco_em]


func _physics_process(dt: float) -> void:
	# Os carimbos caem mesmo que ela esteja tonta.
	if vida > 0.0:
		for c in carimbos:
			c.t -= dt
			if c.t <= 0.0:
				_cair_carimbo(c.p)
		carimbos = carimbos.filter(func(c: Dictionary) -> bool: return c.t > 0.0)
	super(dt)


func _agir(dt: float) -> void:
	_recarga -= dt
	_recarga_interdicao -= dt
	tempo_golpe -= dt
	if not chamou_reforco and vida < vida_maxima * d.reforco_em:
		chamou_reforco = true
		Efeitos.texto(global_position + Vector2(0, -84), "Vou chamar o supervisor!", Traco.PLACA, 24)
		chamou.emit(&"guerreiro", 2)
	var ate := alvo.global_position - global_position
	match golpe:
		Golpe.ANDA:
			virar_para(ate.angle(), dt)
			if _recarga <= 0.0:
				_escolher()
			elif ate.length() > d.golpe_distancia:
				andar_ate(alvo.global_position)
			elif ate.length() < 130.0:
				afastar_de(alvo.global_position)
		Golpe.CARIMBA:
			frente = ate.angle()
			if tempo_golpe <= 0.0:
				carimbos.append({p = alvo.global_position, t = d.carimbo_queda})
				_faltam -= 1
				tempo_golpe = d.carimbo_intervalo
				if _faltam <= 0:
					_descansar(1.9)
		Golpe.MULTA:
			if tempo_golpe > 0.2:
				frente = ate.angle()
			if tempo_golpe <= 0.0:
				_multar()
		Golpe.INTERDITA:
			_interditar(dt)


func _escolher() -> void:
	peca_alvo = _peca_livre() if _recarga_interdicao <= 0.0 else null
	if peca_alvo:
		golpe = Golpe.INTERDITA
		tempo_golpe = 0.0
		_faltam = 0
		_recarga_interdicao = d.interdicao_recarga
	elif _ultimo == Golpe.MULTA:
		golpe = Golpe.CARIMBA
		_ultimo = golpe
		_faltam = d.carimbo_quantos + (2 if chamou_reforco else 0)
		tempo_golpe = 0.25
	else:
		golpe = Golpe.MULTA
		_ultimo = golpe
		tempo_golpe = d.multa_preparo


func _multar() -> void:
	var n := d.multa_folhas + (2 if chamou_reforco else 0)
	for i in n:
		var a := frente + (float(i) / (n - 1) - 0.5) * d.multa_abertura
		Projetil.disparar(Projetil.Tipo.MULTA, global_position + Vector2.from_angle(a) * 24.0, Vector2.from_angle(a) * d.multa_velocidade)
	Som.tocar(&"flecha")
	Efeitos.texto(global_position + Vector2(0, -80), ["Multa!", "Irregular!", "Sem alvará!"].pick_random(), Traco.PLACA, 22)
	_descansar(1.6)


func _peca_livre() -> Peca:
	var melhor: Peca = null
	var menor := 380.0
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		var dist := global_position.distance_to(p.global_position)
		if not p.desarmada and dist < menor:
			menor = dist
			melhor = p
	return melhor


## Vai até a peça e cola a fita. Uma pancada forte ou o sino interrompe.
func _interditar(dt: float) -> void:
	if not is_instance_valid(peca_alvo) or peca_alvo.desarmada:
		_descansar(0.8)
		return
	if global_position.distance_to(peca_alvo.global_position) > peca_alvo.dados.raio + raio + 16.0:
		andar_ate(peca_alvo.global_position, d.velocidade * 1.4)
		frente = velocity.angle()
		return
	_faltam += 1
	if _faltam * dt > d.interdicao_tempo:
		peca_alvo.desarmar()
		Efeitos.texto(global_position + Vector2(0, -80), "Interditado!", Traco.AMARELO, 24)
		_descansar(1.0)


func _descansar(tempo: float) -> void:
	golpe = Golpe.ANDA
	_faltam = 0
	peca_alvo = null
	_recarga = tempo * (0.7 if chamou_reforco else 1.0)


func _cair_carimbo(p: Vector2) -> void:
	Efeitos.anel(p, d.carimbo_raio, Traco.VERMELHO, 0.3)
	Efeitos.fumaca(p, 8, Color("e0c8b0"), 30.0)
	Efeitos.texto(p, "REPROVADO", Traco.VERMELHO, 22)
	Efeitos.impacto(0.02, 8)
	Som.tocar(&"carimbo")
	if p.distance_to(alvo.global_position) < d.carimbo_raio:
		alvo.apanhar(p + Vector2(0.1, 0), 300.0)
	for x: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if p.distance_to(x.global_position) < d.carimbo_raio:
			x.reagir(p.direction_to(x.global_position) if p != x.global_position else Vector2.DOWN)


func atordoar(tempo: float) -> void:
	super(tempo)
	if golpe == Golpe.INTERDITA or golpe == Golpe.MULTA:
		_descansar(0.8)
