class_name Mago
extends Heroi
## Troca duas peças da sala de lugar. Uma pancada cancela o truque.
## Se o zelador chega perto, ele some e aparece do outro lado.

var trocando := 0.0
var par: Array[Peca] = []

var _recarga := randf_range(1.0, 2.0)
var _recarga_troca := randf_range(1.5, 3.0)
var _recarga_sumico := 0.0

@onready var d: DadosMago = dados


func _agir(dt: float) -> void:
	_recarga -= dt
	_recarga_troca -= dt
	_recarga_sumico -= dt
	var ate := alvo.global_position - global_position
	frente = ate.angle()
	if trocando > 0.0:
		if par.any(func(p: Variant) -> bool: return not is_instance_valid(p) or (p as Peca).desarmada):
			_interromper()
			return
		trocando -= dt
		if trocando <= 0.0:
			_trocar()
		return
	if ate.length() < d.distancia_de_fuga and _recarga_sumico <= 0.0:
		_sumir()
		return
	if _recarga_troca <= 0.0 and _escolher_par():
		trocando = d.troca_preparo
		Som.tocar(&"magia")
		return
	if _recarga <= 0.0 and ate.length() < 600.0 and vendo():
		_recarga = d.golpe_recarga
		Projetil.disparar(Projetil.Tipo.LUZ, global_position + Vector2(0, -8), (ate + alvo.velocity * 0.35).normalized() * d.luz_velocidade)
		Som.tocar(&"luz")
	if ate.length() < 260.0:
		afastar_de(alvo.global_position)
	elif ate.length() > 420.0 or not vendo():
		andar_ate(alvo.global_position)


func _escolher_par() -> bool:
	var livres: Array[Peca] = []
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if not p.desarmada:
			livres.append(p)
	livres.shuffle()
	par.clear()
	for i in range(1, livres.size()):
		if livres[i].tipo != livres[0].tipo:
			par = [livres[0], livres[i]]
			return true
	return false


func _trocar() -> void:
	_recarga_troca = d.troca_recarga
	var a := par[0].position
	par[0].position = par[1].position
	par[1].position = a
	for p in par:
		p.balanco = 0.3
		Efeitos.fumaca(p.global_position, 10, Color("b9a0ff"), 34.0)
		Efeitos.faiscas(p.global_position, 12, Color("b9a0ff"))
	par.clear()
	Efeitos.texto(global_position + Vector2(0, -60), "Abracadabra!", Color("cdbcff"), 22)
	Som.tocar(&"portal")


func _sumir() -> void:
	_recarga_sumico = d.sumico_recarga
	Efeitos.fumaca(global_position, 12, Color("b9a0ff"), 34.0)
	var melhor := global_position
	for i in 14:
		var p := Sala.atual.mapa.ponto_solto(alvo.global_position, 260.0, 560.0)
		var livre := true
		for x: Peca in get_tree().get_nodes_in_group(&"pecas"):
			livre = livre and p.distance_to(x.global_position) > 60.0
		if livre and p.distance_to(alvo.global_position) < 600.0 and p.distance_to(alvo.global_position) > melhor.distance_to(alvo.global_position):
			melhor = p
	global_position = melhor
	Efeitos.fumaca(global_position, 12, Color("b9a0ff"), 34.0)
	Som.tocar(&"magia")


func _interromper() -> void:
	if trocando > 0.0:
		trocando = 0.0
		par.clear()
		_recarga_troca = d.troca_recarga * 0.6
