class_name Reacao
## O que os setores fazem quando a arma acerta, o Zé esquiva ou uma peça reage.
## As combinações entre setores moram nos estados do herói (raio, fogo, gelo).


## O medidor de golpe ou de volta encheu neste herói.
static func disparar(via: StringName, h: Heroi, dir: Vector2) -> void:
	if via == &"golpe":
		if Turno.tem(&"raio"):
			_raio_no_proximo(h, Turno.valor(&"raio", 0.0))
		if Turno.tem(&"c_ferro"):
			h.incendiar(Turno.valor(&"c_ferro", 0.0))
		if Turno.tem(&"g_dedo"):
			h.gelar_aos_poucos(Turno.valor(&"g_dedo", 0.0))
		if Turno.tem(&"f_sabao"):
			h.ensaboar(Turno.valor(&"f_sabao", 1.0))
		return
	if Turno.tem(&"curto"):
		_corrente_de_raios(h, 3, Turno.valor(&"curto", 0.0))
	if Turno.tem(&"brasa"):
		Sala.atual.fogo.acender(h.global_position + Vector2(0, 8), 34.0, Turno.valor(&"brasa", 0.0))
	if Turno.tem(&"g_quebra"):
		if h.gelado():
			estilhacar(h, Turno.valor(&"g_quebra", 0.0))
		else:
			h.esfriar(2.6)
	if Turno.tem(&"o_trinca"):
		h.rachar(5.0, Turno.valor(&"o_trinca", 1.0))
	if Turno.tem(&"f_rodada") and h.vida > 0.0 and h.dados.leveza > 0.3 and not h.em_bola():
		h.virar_bola(dir * 640.0, Turno.valor(&"f_rodada", 0.0))


static func _raio_no_proximo(h: Heroi, dano: float) -> void:
	var outro := Heroi.mais_perto(h.get_tree(), h.global_position, 280.0, h)
	# Sozinho na sala, como um chefe, ele mesmo leva o choque.
	if outro == null:
		outro = h
	outro.levar_raio(dano, h.global_position + Vector2(0, -12 if outro != h else -190))


static func _corrente_de_raios(h: Heroi, n: int, dano: float) -> void:
	var de := h.global_position + Vector2(0, -190)
	var atual := h
	var pegos: Array[Heroi] = []
	for i in n:
		if atual == null:
			return
		pegos.append(atual)
		var p := atual.global_position
		atual.levar_raio(dano, de)
		de = p + Vector2(0, -12)
		atual = _perto_fora(h.get_tree(), p, 260.0, pegos)


static func _perto_fora(arvore: SceneTree, p: Vector2, alcance: float, fora: Array[Heroi]) -> Heroi:
	var melhor: Heroi = null
	for o: Heroi in arvore.get_nodes_in_group(&"herois"):
		var d := p.distance_to(o.global_position)
		if o not in fora and d < alcance:
			alcance = d
			melhor = o
	return melhor


static func perto(arvore: SceneTree, p: Vector2, alcance: float) -> Array[Heroi]:
	var lista: Array[Heroi] = []
	for h: Heroi in arvore.get_nodes_in_group(&"herois"):
		if h.global_position.distance_to(p) < alcance + h.raio:
			lista.append(h)
	return lista


## O gelo quebra: machuca o herói e quem está em volta, e a lentidão acaba.
static func estilhacar(h: Heroi, dano: float) -> void:
	var p := h.global_position
	h.descongelar()
	Efeitos.anel(p, 95.0, Color("bfefff"), 0.3)
	Efeitos.faiscas(p, 16, Color("d8f7ff"), 340.0)
	Efeitos.impacto(0.03, 6)
	Som.tocar(&"bolha", 0.05, 0.8)
	for o in perto(h.get_tree(), p, 85.0):
		o.machucar(dano, p.direction_to(o.global_position) * 160.0, true)


static func esquivou(z: Zelador) -> void:
	var p := z.global_position
	if Turno.tem(&"e_estatica"):
		_estatica(z)
	if Turno.tem(&"g_porta"):
		Efeitos.anel(p, 135.0, Color("8fe3ff"), 0.4)
		Efeitos.fumaca(p, 10, Color("d8f7ff"), 40.0)
		Som.tocar(&"magia", 0.05, 1.3)
		for h in perto(z.get_tree(), p, 125.0):
			h.machucar(Turno.valor(&"g_porta", 0.0), p.direction_to(h.global_position) * 120.0, true)
			h.esfriar(2.6)


static func acabou_a_esquiva(z: Zelador) -> void:
	var p := z.global_position
	if Turno.tem(&"e_estatica"):
		_estatica(z)
	if Turno.tem(&"o_estaca"):
		Efeitos.anel(p, 115.0, Color("e0b98f"), 0.3)
		Efeitos.fumaca(p, 8, Color("d8c2a8"), 34.0)
		Efeitos.impacto(0.03, 9)
		Som.tocar(&"estatua")
		for h in perto(z.get_tree(), p, 105.0):
			h.machucar(Turno.valor(&"o_estaca", 0.0), p.direction_to(h.global_position) * 260.0, true)
			h.atordoar(0.6)


static func _estatica(z: Zelador) -> void:
	for h in perto(z.get_tree(), z.global_position, 100.0).slice(0, 4):
		h.levar_raio(Turno.valor(&"e_estatica", 0.0), z.global_position + Vector2(0, -10))


static func peca_reagiu(peca: Peca) -> void:
	var p := peca.global_position
	if Turno.tem(&"e_tomada"):
		var pegos: Array[Heroi] = []
		for i in 3:
			var h := _perto_fora(peca.get_tree(), p, 330.0, pegos)
			if h == null:
				break
			pegos.append(h)
			h.levar_raio(Turno.valor(&"e_tomada", 0.0), p + Vector2(0, -20))
	if Turno.tem(&"c_fogo"):
		for i in 5:
			Sala.atual.fogo.acender(p + Vector2.from_angle(TAU * i / 5.0 + 0.3) * (peca.dados.raio + 46.0), 36.0, Turno.valor(&"c_fogo", 0.0))
	if Turno.tem(&"g_camara"):
		Efeitos.anel(p, 150.0, Color("8fe3ff"), 0.45)
		for h in perto(peca.get_tree(), p, 140.0):
			h.esfriar(2.6)
			h.atordoar(Turno.valor(&"g_camara", 0.0))
	if Turno.tem(&"f_balde"):
		Efeitos.anel(p, 170.0, Color("7fd6e8"), 0.45)
		Som.tocar(&"rodo")
		for h in perto(peca.get_tree(), p, 155.0):
			h.machucar(Turno.valor(&"f_balde", 0.0), p.direction_to(h.global_position) * 620.0, true)
