extends Node
## Robô que joga runs inteiras, para medir a dificuldade. Uso:
##   godot --headless --fixed-fps 120 --path . res://testes/robo.tscn -- 0.6 20
## (habilidade de 0 a 1, número de runs, martelo, memorando, periculosidade, "tudo" para os móveis)

var _sala: Sala
var _habilidade := 0.6
var _reacao := 0.0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_habilidade = float(args[0]) if args.size() > 0 else 0.6
	var runs := int(args[1]) if args.size() > 1 else 10
	Efeitos.congelamento_ligado = false
	var memorando := StringName(args[3]) if args.size() > 3 and args[3] != "-" else &""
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
	var vitorias := 0
	var total := Turno.total_invasoes()
	var caiu := []
	var tempos := []
	var vezes := []
	var vidas := []
	for lista: Array in [caiu, tempos, vezes, vidas]:
		lista.resize(total)
		lista.fill(0)
	var ganhas := 0
	var riscos := {}
	var armadilhas := 0
	var expulsos := 0
	for i in runs:
		_sala.novo_turno(memorando)
		_escolher_premios()
		while _sala.estado != Sala.Estado.FIM:
			_gastar()
			for r in Turno.riscos():
				riscos[r.id] = riscos.get(r.id, 0) + 1
			_sala.abrir_porta()
			var onda := Turno.invasao
			var antes := Turno.tempo
			while _sala.estado == Sala.Estado.LUTA:
				await get_tree().physics_frame
				_jogar(1.0 / 120.0)
			tempos[onda] += Turno.tempo - antes
			vezes[onda] += 1
			if _sala.estado == Sala.Estado.FIM and not _sala.venceu:
				for r in Turno.riscos():
					riscos["caiu com " + r.id] = riscos.get("caiu com " + r.id, 0) + 1
			vidas[onda] += Turno.vida
			_escolher_premios()
		ganhas += Turno.gorjetas
		if _sala.venceu:
			vitorias += 1
		else:
			caiu[Turno.invasao] += 1
		armadilhas += Turno.por_armadilha
		expulsos += Turno.expulsos
	var medias := range(total).map(func(k: int) -> int: return roundi(tempos[k] / maxi(1, vezes[k])))
	print("habilidade %.1f: venceu %d de %d; caiu por invasão %s; segundos por invasão %s; por armadilha %d%%" % [_habilidade, vitorias, runs, caiu, medias, 100 * armadilhas / maxi(1, expulsos)])
	print("vales por run %.1f; feitos: %s" % [float(Perfil.vales) / runs, Perfil.feitos])
	print("corações ao fim de cada invasão %s; gorjetas que sobraram %d por run; riscos %s" % [range(total).map(func(k: int) -> float: return snappedf(float(vidas[k]) / maxi(1, vezes[k]), 0.1)), ganhas / runs, riscos])
	get_tree().quit()


## Passa pelas telas entre invasões escolhendo ao acaso.
func _escolher_premios() -> void:
	while true:
		match _sala.estado:
			Sala.Estado.PREMIO: _sala.escolher_melhoria(_sala.opcoes.pick_random().id)
			Sala.Estado.PECA: _sala.escolher_peca(_sala.opcoes_peca.pick_random())
			Sala.Estado.MURAL: _sala.escolher_aviso(randi() % 3)
			Sala.Estado.OCORRENCIA:
				var livres := range(_sala.ocorrencia.efeitos.size()).filter(func(i: int) -> bool: return _sala.pode_escolher(_sala.ocorrencia.efeitos[i]))
				_sala.resolver_ocorrencia(livres.pick_random())
			_: return


func _gastar() -> void:
	_sala.abrir_maquina()
	for id: StringName in [&"cafe", &"reforma", &"surpresa"]:
		_sala.comprar(id)
	_sala.fechar_maquina()


func _jogar(dt: float) -> void:
	var z := _sala.zelador
	var m := _sala.martelo
	var h := Heroi.mais_perto(get_tree(), z.global_position, INF)
	if h == null or z.vida <= 0:
		z.direcao = Vector2.ZERO
		return
	if randf() < _habilidade:
		var fuga := (Vector2(600, 400) - z.global_position) / Vector2(350, 230)
		for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
			var d := z.global_position.distance_to(o.global_position)
			if d < 210.0:
				fuga += (z.global_position - o.global_position) / maxf(d, 1.0)
		z.direcao = Vector2(signf(fuga.x) if absf(fuga.x) > 0.25 else 0.0, signf(fuga.y) if absf(fuga.y) > 0.25 else 0.0).normalized()
	_reacao -= dt
	if _reacao > 0.0:
		return
	_reacao = 0.12 + (1.0 - _habilidade) * 0.35
	z.mira = h.global_position + Vector2(randf() - 0.5, randf() - 0.5) * 90.0 * (1.0 - _habilidade)
	z.angulo = z.global_position.angle_to_point(z.mira)
	if m.na_mao():
		z.carregando = true
		z.carga = randf_range(0.2, 0.55)
		z.soltar_ataque()
	elif z.global_position.distance_to(h.global_position) < 95.0:
		z.varrer()
	elif m.estado == Martelo.Estado.CHAO or randf() < 0.15:
		m.chamar()
	if randf() < _habilidade and _em_perigo():
		z.esquivar()


func _em_perigo() -> bool:
	var p := _sala.zelador.global_position
	for f: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		if not f.rebatido and f.global_position.distance_to(p) < 120.0:
			return true
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h is Fiscal and h.carimbos.any(func(c: Dictionary) -> bool: return c.t < 0.3 and p.distance_to(c.p) < 80.0):
			return true
		if h.global_position.distance_to(p) < 150.0 and ((h is Guerreiro and h.preparando > 0.0) or (h is Ladino and h.preparando > 0.0) or (h is Galante and h.golpe in [Galante.Golpe.CORRE, Galante.Golpe.SALTA])):
			return true
	return false
