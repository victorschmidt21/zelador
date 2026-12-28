class_name Ladino
extends Heroi
## Rápido e frágil. Desarma as peças ou dá um bote com a adaga.

var desarmando := 0.0
var preparando := 0.0
var furando := 0.0

var _recarga := randf_range(0.8, 1.8)
var _vontade := randf()

@onready var d: DadosLadino = dados


func _agir(dt: float) -> void:
	_recarga -= dt
	var peca := _peca_mais_perto() if _vontade < d.chance_desarmar else null
	if peca:
		_ir_desarmar(peca, dt)
	else:
		desarmando = 0.0
		_atacar(dt)


func _peca_mais_perto() -> Peca:
	var melhor: Peca = null
	var menor := INF
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		var dist := global_position.distance_to(p.global_position)
		if not p.desarmada and dist < menor:
			menor = dist
			melhor = p
	return melhor


func _ir_desarmar(peca: Peca, dt: float) -> void:
	if global_position.distance_to(peca.global_position) > peca.dados.raio + 26.0:
		desarmando = 0.0
		andar_ate(peca.global_position)
		# Vai direto à peça: contornar o próprio alvo não ajuda.
		frente = velocity.angle()
		return
	desarmando += dt
	frente = global_position.angle_to_point(peca.global_position)
	if desarmando > d.tempo_desarme:
		desarmando = 0.0
		_vontade += 0.25
		peca.desarmar()


func _atacar(dt: float) -> void:
	var ate := alvo.global_position - global_position
	frente = ate.angle()
	if furando > 0.0:
		furando -= dt
		if ate.length() < 38.0:
			alvo.apanhar(global_position)
		if furando <= 0.0:
			_recarga = d.golpe_recarga
	elif preparando > 0.0:
		preparando -= dt
		if preparando <= 0.0:
			empurrao = ate.normalized() * d.bote_velocidade
			furando = 0.25
			Som.tocar(&"golpe")
	elif _recarga > 0.0:
		if ate.length() < 150.0:
			afastar_de(alvo.global_position, d.velocidade * 0.6)
		else:
			andar_ate(alvo.global_position)
	elif ate.length() > d.golpe_distancia:
		andar_ate(alvo.global_position)
	else:
		preparando = d.golpe_preparo


func _interromper() -> void:
	desarmando = 0.0
	preparando = 0.0
	furando = 0.0
