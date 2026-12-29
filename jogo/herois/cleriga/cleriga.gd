class_name Cleriga
extends Heroi
## Fica longe e cura o aliado mais ferido. Sem ninguém para curar, atira luz.

var curando: Heroi = null

var _recarga := randf_range(0.8, 1.8)

@onready var d: DadosCleriga = dados


func _agir(dt: float) -> void:
	_recarga -= dt
	var ate := alvo.global_position - global_position
	frente = ate.angle()
	curando = _mais_ferido()
	if curando:
		var ritmo := d.cura_no_chefe if curando.dados.chefe else d.cura_por_segundo
		curando.vida = minf(curando.vida_maxima, curando.vida + ritmo * dt)
	elif _recarga <= 0.0 and ate.length() < 560.0 and vendo():
		_recarga = d.golpe_recarga
		Projetil.disparar(Projetil.Tipo.LUZ, global_position + Vector2(0, -8), (ate + alvo.velocity * 0.35).normalized() * d.luz_velocidade)
		Som.tocar(&"luz")
	if ate.length() < d.distancia_segura:
		afastar_de(alvo.global_position)
	else:
		var amigo := Heroi.mais_perto(get_tree(), global_position, 900.0, self)
		if amigo and global_position.distance_to(amigo.global_position) > 170.0:
			andar_ate(amigo.global_position)
		elif amigo == null and (ate.length() > 460.0 or not vendo()):
			andar_ate(alvo.global_position)


func _mais_ferido() -> Heroi:
	var pior: Heroi = null
	var menor := 1.0
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var k := h.vida / h.vida_maxima
		if h != self and k < menor and global_position.distance_to(h.global_position) < d.alcance_cura:
			menor = k
			pior = h
	return pior


func _interromper() -> void:
	curando = null
