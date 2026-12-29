extends Node
## Robô que joga rondas inteiras, para medir a dificuldade. Uso:
##   godot --headless --fixed-fps 120 --path . res://testes/robo.tscn -- 0.6 20
## (habilidade de 0 a 1, número de rondas, arma, memorando, periculosidade, "tudo" para os móveis)
## Com "chefe:2" no lugar do memorando, começa direto na sala do chefe do andar 2 (de 0 a 3),
## com melhorias proporcionais.

var _sala: Sala
var _habilidade := 0.6
var _reacao := 0.0
var _fuga := Vector2.ZERO
var _pensar := 0.0
var _parado := 0.0
var _antes := Vector2.ZERO
var _desvio := Vector2.ZERO
var _tempo_desvio := 0.0
var _golpes := 0
var _vida := 0
var _na_porta := 0
var _vou_errar := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_habilidade = float(args[0]) if args.size() > 0 else 0.6
	var runs := int(args[1]) if args.size() > 1 else 10
	Efeitos.congelamento_ligado = false
	var memorando := StringName(args[3]) if args.size() > 3 and args[3] != "-" else &""
	var so_chefe := -1
	if String(memorando).begins_with("chefe:"):
		so_chefe = int(String(memorando).trim_prefix("chefe:"))
		memorando = &""
	Turno.salvar_ligado = false
	Perfil.usar_vazio()
	if args.size() > 2 and args[2] != "-":
		Perfil.martelo = StringName(args[2])
	if args.size() > 4:
		Perfil.nivel = int(args[4])
	if args.size() > 5 and args[5] == "tudo":
		Perfil.moveis = [&"cafeteira", &"radio", &"caixa", &"ideias", &"cama", &"gato"]
	_sala = load("res://jogo/sala/sala.tscn").instantiate()
	add_child(_sala)
	_sala.zelador.controle_externo = true
	_sala.zelador.vida_mudou.connect(func(v: int, _m: int) -> void:
		if v < _vida:
			_golpes += 1
		_vida = v)
	var vitorias := 0
	var caiu := {}
	var chefes := {}
	var andares := {}
	var salas := {}
	var melhorias := 0
	var total := 0.0
	var algozes := {}
	for i in runs:
		_sala.novo_turno(memorando)
		if so_chefe >= 0:
			_ir_ao_chefe(so_chefe)
		var inicio := Engine.get_physics_frames()
		var na_sala := 0.0
		var vida := Turno.vida
		var tipo := ""
		var chave := ""
		while _sala.estado != Sala.Estado.FIM:
			_telas()
			var antes := _sala.estado
			await get_tree().physics_frame
			if OS.has_environment("RASTRO") and _sala.estado != antes:
				print("%6.1fs %s a%d p%d %s vida %d herois %d relogio %d" % [(Engine.get_physics_frames() - inicio) / float(Engine.physics_ticks_per_second), Sala.Estado.keys()[_sala.estado], Turno.andar, Turno.passo, Turno.sala.get("planta", ""), Turno.vida, get_tree().get_node_count_in_group(&"herois"), Time.get_ticks_msec() / 1000])
			if OS.has_environment("RASTRO") and Engine.get_physics_frames() % 2400 == 0:
				print("   ... ", _sala.zelador.global_position, _sala.zelador.direcao, " herois ", get_tree().get_nodes_in_group(&"herois").map(func(h: Heroi) -> Array: return [h.tipo, h.global_position.round(), h.vida, h.fuga]), " grupos ", (_sala.get("_grupos") as Array).size(), " portas ", get_tree().get_nodes_in_group(&"saidas").map(func(q: Saida) -> Array: return [q.global_position, q.aberta]))
			if _sala.estado == Sala.Estado.LUTA and antes != Sala.Estado.LUTA:
				na_sala = Turno.tempo
				vida = _golpes
				tipo = Turno.sala.tipo
				chave = "%d:%s" % [Turno.andar, tipo]
			if antes == Sala.Estado.LUTA and _sala.estado != Sala.Estado.LUTA:
				var reg: Dictionary = (chefes if tipo == "chefe" else salas).get_or_add(chave, {n = 0, t = 0.0, v = 0})
				reg.n += 1
				reg.t += Turno.tempo - na_sala
				reg.v += _golpes - vida
				if so_chefe >= 0:
					if _sala.estado != Sala.Estado.FIM:
						vitorias += 1
						_sala.venceu = true
						break
			if _sala.estado in [Sala.Estado.LUTA, Sala.Estado.EXPLORAR]:
				_jogar(1.0 / Engine.physics_ticks_per_second)
			if Engine.get_physics_frames() - inicio > Engine.physics_ticks_per_second * 3600:
				print("PRESO em ", Turno.sala, _sala.estado, _sala.zelador.global_position, get_tree().get_nodes_in_group(&"herois").map(func(h: Heroi) -> Array: return [h.tipo, h.global_position]))
				break
		total += Turno.tempo
		melhorias += Turno.melhorias.size()
		print("  crachá: ", Turno.setores, " ", Turno.melhorias.map(func(m: StringName) -> String: return "%s%d" % [m, int(Turno.niveis.get(m, 1))]))
		if _sala.venceu:
			if so_chefe < 0 or Turno.ultima():
				vitorias += 1
		else:
			var onde := "%s %d (%s)" % [Turno.dados_andar().nome, Turno.passo + 1, Turno.sala.tipo]
			caiu[onde] = caiu.get(onde, 0) + 1
			algozes[Turno.algoz] = algozes.get(Turno.algoz, 0) + 1
		andares[Turno.andar] = andares.get(Turno.andar, 0) + 1
	print("habilidade %.1f, %s: venceu %d de %d; tempo de luta médio %.1f min; melhorias %.1f; vales %.1f" % [_habilidade, Perfil.martelo, vitorias, runs, total / runs / 60.0, float(melhorias) / runs, float(Perfil.vales) / runs])
	print("  caiu: %s | algozes: %s" % [caiu, algozes])
	for r: Dictionary in [salas, chefes]:
		var partes := PackedStringArray()
		for k: String in r:
			partes.append("%s %.0fs %.1f golpes (%d)" % [k, r[k].t / r[k].n, float(r[k].v) / r[k].n, r[k].n])
		print("  ", " | ".join(partes))
	get_tree().quit()


func _ir_ao_chefe(andar: int) -> void:
	for i in 4 + andar * 4:
		var m := Turno.sortear_melhorias(1)
		if not m.is_empty():
			Turno.ganhar(m[0].id)
	Turno.vida = Turno.vida_maxima
	Turno.andar = andar
	Turno.passo = Turno.run.roteiro.size() - 2
	Turno.sala = {tipo = "copa"}
	Turno.sala = Turno.sortear_portas()[0]
	Turno.passo += 1
	_sala.set("_fila", [] as Array[StringName])
	_sala.entrar_na_sala()


## Passa pelas telas escolhendo ao acaso.
func _telas() -> void:
	match _sala.estado:
		Sala.Estado.PREMIO: _sala.escolher_melhoria(_escolher(_sala.opcoes))
		Sala.Estado.PECA: _sala.escolher_peca(_sala.opcoes_peca.pick_random())
		Sala.Estado.PREPARAR: _sala.abrir_porta()
		Sala.Estado.MAQUINA:
			for id: StringName in [&"cafe", &"cafe", &"surpresa", &"reforma"]:
				_sala.comprar(id)
			_sala.fechar_maquina()
			for m: Movel in get_tree().get_nodes_in_group(&"moveis_da_sala"):
				m.usado = true
		Sala.Estado.OCORRENCIA:
			var livres := range(_sala.ocorrencia.efeitos.size()).filter(func(i: int) -> bool: return _sala.pode_escolher(_sala.ocorrencia.efeitos[i]))
			_sala.resolver_ocorrencia(livres.pick_random())


## Prefere combinação, depois nível, depois espaço vazio. Quem não é bom escolhe ao acaso.
func _escolher(lista: Array[DadosMelhoria]) -> StringName:
	if randf() > _habilidade:
		return lista.pick_random().id
	var melhor := lista[0]
	var nota := -1.0
	for m in lista:
		var n := randf() + (4.0 if m.espaco == &"dupla" else 0.0) + (2.0 if Turno.abriria(m.id) else 0.0) + (1.0 if Turno.tem(m.id) else 0.0) - (1.0 if Turno.substitui(m) else 0.0)
		if n > nota:
			nota = n
			melhor = m
	return melhor.id


func _andar_para(p: Vector2) -> void:
	var z := _sala.zelador
	var de := z.global_position
	var dir := de.direction_to(_sala.mapa.rumo(de, p, 20.0))
	z.direcao = dir.normalized()


func _jogar(dt: float) -> void:
	var z := _sala.zelador
	# Travado num canto ou numa peça: anda de lado por um instante.
	_parado = _parado + dt if z.global_position.distance_to(_antes) < 60.0 * dt and z.direcao != Vector2.ZERO else 0.0
	_antes = z.global_position
	_tempo_desvio -= dt
	if _parado > 0.25:
		_parado = 0.0
		_tempo_desvio = 0.35
		_desvio = z.direcao.orthogonal() * [-1.0, 1.0].pick_random()
	if _sala.estado == Sala.Estado.EXPLORAR:
		_explorar()
	else:
		_lutar(dt)
	if _tempo_desvio > 0.0:
		z.direcao = (_desvio + z.direcao * 0.3).normalized()


func _explorar() -> void:
	var z := _sala.zelador
	z.mira = z.global_position + Vector2(0, -100)
	z.soltar_ataque()
	for m: Movel in get_tree().get_nodes_in_group(&"moveis_da_sala"):
		if not m.usado:
			_andar_para(m.global_position + Vector2(0, 52))
			if z.global_position.distance_to(m.global_position + Vector2(0, 52)) < 14.0:
				_andar_para(m.global_position)
			return
	var premios := get_tree().get_nodes_in_group(&"premios")
	if not premios.is_empty():
		_andar_para((premios[0] as Node2D).global_position)
		return
	if _sala.luta_pendente:
		_na_porta = 0
		_andar_para(_sala.mapa.premio)
		return
	var portas := get_tree().get_nodes_in_group(&"saidas").filter(func(s: Saida) -> bool: return s.aberta)
	if portas.is_empty():
		z.direcao = Vector2.ZERO
		return
	# Com pouca vida, procura cura; senão, a primeira melhoria.
	portas.sort_custom(func(a: Saida, b: Saida) -> bool: return _nota(a.destino) > _nota(b.destino))
	var s: Saida = portas[0]
	# Preso atrás de uma peça por tempo demais: não é isso que o robô mede.
	_na_porta += 1
	if _na_porta > 1500:
		_na_porta = 0
		z.global_position = s.global_position + Vector2(0, 30)
	_andar_para(s.global_position + Vector2(0, 16))


func _nota(d: Dictionary) -> float:
	var ferido := Turno.vida <= Turno.vida_maxima / 2
	if d.tipo == "enfermaria":
		return 5.0 if ferido else 0.0
	if d.tipo == "copa":
		return 3.0 if Turno.gorjetas >= 12 else 0.5
	if d.get("premio", "") in ["cafe", "coracao"] and ferido:
		return 4.0
	if d.get("risco", ""):
		return 2.2 if Turno.vida > 3 else 0.2
	return 2.5 if d.get("premio", "") == "melhoria" else 1.5


func _lutar(dt: float) -> void:
	var z := _sala.zelador
	var h: Heroi = null
	var melhor := INF
	for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var d := z.global_position.distance_to(o.global_position) + (0.0 if _sala.mapa.visao(z.global_position, o.global_position) else 500.0)
		if d < melhor and not o.intocavel():
			melhor = d
			h = o
	if z.vida <= 0:
		z.direcao = Vector2.ZERO
		return
	_mover(dt, h)
	if h == null:
		z.soltar_ataque()
		return
	_reacao -= dt
	z.mira = h.global_position + Vector2(randf() - 0.5, randf() - 0.5) * 70.0 * (1.0 - _habilidade)
	z.angulo = z.global_position.angle_to_point(z.mira)
	if randf() < _habilidade * dt * 26.0 and _em_perigo():
		z.esquivar()
	if _reacao > 0.0:
		return
	_reacao = 0.12 + (1.0 - _habilidade) * 0.35
	match String(z.arma.dados.familia):
		"rodo": _com_rodo(h)
		"pregadora": _com_pregadora(h)
		"desentupidor": _com_desentupidor(h)
		_: _com_martelo(h)


func _com_martelo(h: Heroi) -> void:
	var z := _sala.zelador
	var m := _sala.martelo
	if m.na_mao():
		if _sala.mapa.visao(z.global_position, h.global_position) and z.global_position.distance_to(h.global_position) < 620.0:
			z.carregando = true
			z.carga = randf_range(0.2, 0.55)
			z.soltar_ataque()
	elif z.global_position.distance_to(h.global_position) < 95.0:
		z.varrer()
	elif m.estado == Martelo.Estado.CHAO or randf() < 0.15:
		m.chamar()


## Quem é bom acerta o tempo quase sempre; quem não é, clica cedo ou tarde.
func _com_rodo(h: Heroi) -> void:
	var z := _sala.zelador
	var r: Rodo = z.arma
	var d := z.global_position.distance_to(h.global_position)
	_reacao = 0.0
	if r.baldes >= 2 and r.na_mao() and d < 330.0 and d > 120.0 and _sala.mapa.visao(z.global_position, h.global_position):
		r.segundo()
		_reacao = 0.2
		return
	if d > r.alcance() + h.raio:
		return
	if r.golpeando > 0.0:
		if _vou_errar and r.golpeando < 0.12:
			r.apertar()
			_vou_errar = false
		return
	if r.golpe < 2 and r.no_tempo() or r.get("_tropeco") <= 0.0:
		r.apertar()
		_vou_errar = randf() > 0.45 + _habilidade * 0.5


func _com_pregadora(h: Heroi) -> void:
	var z := _sala.zelador
	var p: Pregadora = z.arma
	var d := z.global_position.distance_to(h.global_position)
	if d < p.d.alcance + h.raio - 10.0 and (h.pregos >= 3 or d < 95.0):
		p.soltar()
		p.segundo()
	elif _sala.mapa.visao(z.global_position, h.global_position) and d < 560.0 and h.pregos < 6:
		p.apertar()
	else:
		p.soltar()


func _com_desentupidor(h: Heroi) -> void:
	var z := _sala.zelador
	var g: Desentupidor = z.arma
	match g.estado:
		Desentupidor.Estado.MAO:
			if _sala.mapa.visao(z.global_position, h.global_position) and z.global_position.distance_to(h.global_position) < 500.0:
				g.apertar()
		Desentupidor.Estado.HEROI:
			var outro := Heroi.mais_perto(get_tree(), g.preso.global_position, 500.0, g.preso) if is_instance_valid(g.preso) else null
			if outro:
				z.mira = outro.global_position
			g.apertar()
		Desentupidor.Estado.PAREDE: g.apertar()
		_:
			if z.global_position.distance_to(h.global_position) < 95.0:
				z.varrer()


## Escolhe a melhor de 16 direções: longe do perigo e na distância que a arma pede.
func _mover(dt: float, h: Heroi) -> void:
	var z := _sala.zelador
	_pensar -= dt
	if _pensar > 0.0:
		return
	_pensar = 0.05 + (1.0 - _habilidade) * 0.16
	# Gente se distrai: às vezes segue como estava por mais um instante.
	if randf() < (1.0 - _habilidade) * 0.45:
		_pensar = 0.28
		return
	var percebe := 0.22 + (1.0 - _habilidade) * 0.45
	var de := z.global_position
	var longe := 290.0
	if z.arma is Rodo:
		longe = 85.0 if (z.arma as Rodo).d.jeito != &"estocada" else 150.0
	elif z.arma is Pregadora:
		longe = 95.0 if h and h.pregos >= 3 else (170.0 if (z.arma as Pregadora).d.jeito == &"grampo" else 250.0)
	var alvo := _sala.mapa.rumo(de, h.global_position, 20.0) if h else de
	var melhor := -INF
	var qual := Vector2.ZERO
	for i in 17:
		var dir := Vector2.ZERO if i == 16 else Vector2.from_angle(TAU * i / 16.0)
		var p := de + dir * 62.0
		if dir != Vector2.ZERO and not _sala.mapa.livre(p, 22.0):
			continue
		var nota := randf() * 0.4 * (1.2 - _habilidade)
		if h:
			var d := p.distance_to(h.global_position)
			if _sala.mapa.visao(de, h.global_position):
				nota -= absf(d - longe) / 200.0
			else:
				nota += dir.dot(de.direction_to(alvo)) * 1.4
		for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
			var d := p.distance_to(o.global_position)
			if d < 125.0 and not (longe < 160.0 and o == h):
				nota -= (125.0 - d) / 50.0
			if o is Brunilda and o.golpe == &"rodopio" and d < 230.0:
				nota -= (230.0 - d) / 40.0
		for g: Perigo in get_tree().get_nodes_in_group(&"perigos"):
			if g._t > percebe and g.dentro(p, 16.0):
				nota -= 3.0 * _habilidade + (1.5 if g.falta() < 0.5 else 0.0)
		for q: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
			if not q.rebatido and q._t > percebe * 0.7:
				var ate := p - q.position
				var t := clampf(ate.dot(q.velocidade) / maxf(1.0, q.velocidade.length_squared()), 0.0, 0.7)
				var perto := p.distance_to(q.position + q.velocidade * t)
				if perto < q.raio + 34.0:
					nota -= 2.2 * _habilidade
		for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
			var d := p.distance_to(o.global_position)
			if o is Espinho and d < 58.0 and (o as Espinho).fase() > 0:
				nota -= 3.0 * _habilidade
			elif o is Barril and (o as Barril).aceso >= 0.0 and d < 140.0:
				nota -= 4.0 * _habilidade
		if nota > melhor:
			melhor = nota
			qual = dir
	z.direcao = qual


func _em_perigo() -> bool:
	var p := _sala.zelador.global_position
	for f: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		if not f.rebatido and f.global_position.distance_to(p) < 60.0 + f.raio * 2.0 and f.velocidade.dot(p - f.global_position) > 0.0:
			return true
	for g: Perigo in get_tree().get_nodes_in_group(&"perigos"):
		if g.falta() < 0.16 and g.falta() > 0.0 and g.dentro(p, 6.0):
			return true
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var d := h.global_position.distance_to(p)
		if d < 110.0 and ((h is Guerreiro and h.preparando > 0.0 and h.preparando < 0.16) or (h is Turista and h.preparando > 0.0 and h.preparando < 0.14)):
			return true
		if d < 170.0 and h is Ladino and (h.preparando > 0.0 and h.preparando < 0.1):
			return true
		if h is Galante and h.golpe == &"investida" and h.etapa == 1 and d < 190.0:
			return true
		if h is Brunilda and h.golpe == &"rodopio" and h.etapa == 1 and d < 105.0:
			return true
	return false
