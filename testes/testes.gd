extends Node
## Testes das regras centrais. Rode com testar.bat ou:
##   godot --headless --fixed-fps 120 --path . res://testes/testes.tscn

const CENA_SALA := preload("res://jogo/sala/sala.tscn")

var _falhas := 0
var _sala: Sala


func _ready() -> void:
	Efeitos.congelamento_ligado = false
	Turno.salvar_ligado = false
	Perfil.usar_vazio()
	await _teste("martelo acerta, cai no chão e volta para a mão", _ida_e_volta)
	await _teste("guerreiro apara o martelo pela frente", _escudo)
	await _teste("a volta do martelo acerta o guerreiro pelas costas", _volta_nas_costas)
	await _teste("carregar aumenta o dano", _carga)
	await _teste("bater na parede machuca e atordoa", _parede)
	await _teste("vassourada empurra e só sai sem o martelo", _vassoura)
	await _teste("guerreiro machuca o zelador parado", _guerreiro_ataca)
	await _teste("esquiva evita o golpe", _esquiva)
	await _teste("martelo não sai da sala", _limites)
	await _teste("zelador cai com zero de vida", _queda)
	await _teste("pilar manda o martelo no herói mais próximo", _pilar)
	await _teste("portal leva o martelo para o outro", _portal)
	await _teste("sino atordoa e precisa recarregar", _sino)
	await _teste("caldeirão espalha fogo que queima heróis", _caldeirao)
	await _teste("estátua esmaga e outra martelada a levanta", _estatua)
	await _teste("ladino desarma a peça e o martelo conserta", _desarme)
	await _teste("herói arremessado aciona a peça", _heroi_na_peca)
	await _teste("clériga cura o aliado ferido", _cura)
	await _teste("vassoura rebate a flecha", _rebate)
	await _teste("Sir Galante fica tonto ao investir numa peça", _galante)
	await _teste("melhorias mudam os números", _melhorias)
	await _teste("quem foge volta com rancor", _rancor)
	await _teste("vencer dá melhoria, peça nova e próxima invasão", _fluxo)
	await _teste("peças não podem ficar sobrepostas", _encaixe)
	await _teste("jogo salvo é lido igual", _salvar)
	await _teste("ralo puxa e engole só quem está fraco", _ralo)
	await _teste("mola devolve o martelo e joga heróis longe", _mola)
	await _teste("bardo anima a turma até apanhar", _bardo)
	await _teste("mago troca peças; pancada cancela; tudo volta depois", _mago)
	await _teste("bolha do paladino anula uma pancada", _bolha)
	await _teste("fiscal carimba o chão e interdita peça", _fiscal)
	await _teste("combinação só aparece com as duas metades", _combinacoes)
	await _teste("todas as melhorias juntas funcionam", _todas_melhorias)
	await _teste("mural traz três avisos válidos", _mural)
	await _teste("ocorrências sempre levam à preparação", _ocorrencias)
	await _teste("máquina cobra, entrega e não vende fiado", _maquina)
	await _teste("perfil: salva, lê e sobrevive a arquivo estragado", _perfil)
	await _teste("perfil: fim do turno paga vales e libera nível", _vales)
	await _teste("perfil: feito libera o que promete", _feitos)
	await _teste("turno salvo na versão anterior ainda abre", _salvo_antigo)
	await _teste("martelos: borracha, bumerangue, bigorna e gelado", _martelos)
	await _teste("memorandos: todos rodam uma luta", _todos_memorandos)
	await _teste("periculosidade muda as contas", _periculosidade)
	await _teste("gato leva o último golpe uma vez", _gato)
	await _teste("melhorias novas fazem o que dizem", _melhorias_novas)
	await _teste("quartinho: comprar, escolher martelo e começar no controle", _quartinho)
	await _teste("sons: todo som pedido no código existe", _sons)
	await _teste("música: calma, luta, tensão e chefe", _musica)
	await _teste("opções: mudam, guardam e funcionam no controle", _opcoes)
	await _teste("controle: andar, mirar, arremessar, chamar e esquivar", _controle_luta)
	await _teste("controle: gatilho segurado conta como um aperto só", _controle_gatilho)
	await _teste("controle: mira gruda no herói, mas não em quem apara", _controle_mira)
	await _teste("controle: pegar, soltar e cancelar peça", _controle_pecas)
	await _teste("controle: menus inteiros sem mouse", _controle_menus)
	await _teste("botão apertado cedo não escolhe melhoria", _aperto_cedo)
	print("\n%s" % ("TUDO CERTO" if _falhas == 0 else "%d FALHA(S)" % _falhas))
	get_tree().quit(mini(_falhas, 1))


func _teste(nome: String, f: Callable) -> void:
	_sala = CENA_SALA.instantiate()
	_sala.entrada_automatica = false
	add_child(_sala)
	_sala.treinar()
	_sala.zelador.controle_externo = true
	_sala.zelador.global_position = Vector2(300, 400)
	_mirar(Vector2(900, 400))
	await _esperar(2)
	var ok: bool = await f.call()
	print("%s  %s" % ["ok   " if ok else "FALHA", nome])
	if not ok:
		_falhas += 1
	_sala.free()


func _mirar(p: Vector2) -> void:
	_sala.zelador.mira = p


func _esperar(quadros: int) -> void:
	for i in quadros:
		await get_tree().physics_frame


func _guerreiro(p: Vector2, frente: float, parado := true) -> Guerreiro:
	var g: Guerreiro = _sala.chamar_heroi(&"guerreiro", p)
	g.frente = frente
	g.entrando = 0.0
	if parado:
		g.dados = g.dados.duplicate()
		g.dados.velocidade = 0.0
		g.dados.giro = 0.0
	return g


func _arremessar(segurar := 0) -> void:
	_sala.zelador.apertar_ataque()
	await _esperar(segurar + 1)
	_sala.zelador.soltar_ataque()


func _ida_e_volta() -> bool:
	var g := _guerreiro(Vector2(480, 400), 0.0)
	await _arremessar()
	await _esperar(300)
	var no_chao := _sala.martelo.estado == Martelo.Estado.CHAO
	var feriu := g.vida < g.vida_maxima
	_sala.martelo.chamar()
	await _esperar(180)
	return no_chao and feriu and _sala.martelo.na_mao()


func _escudo() -> bool:
	var g := _guerreiro(Vector2(480, 400), PI)
	await _arremessar()
	await _esperar(60)
	return is_equal_approx(g.vida, g.vida_maxima)


func _volta_nas_costas() -> bool:
	var g := _guerreiro(Vector2(480, 400), PI)
	_mirar(Vector2(700, 300))
	_sala.martelo.global_position = Vector2(700, 400)
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.chamar()
	await _esperar(60)
	return g.vida < g.vida_maxima


func _carga() -> bool:
	var g := _guerreiro(Vector2(480, 400), 0.0)
	await _arremessar()
	await _esperar(30)
	var fraco := g.vida_maxima - g.vida
	g.free()
	_sala.martelo.estado = Martelo.Estado.MAO
	g = _guerreiro(Vector2(480, 400), 0.0)
	await _arremessar(80)
	await _esperar(30)
	return g.vida_maxima - g.vida > fraco * 1.3


func _parede() -> bool:
	var g := _guerreiro(Vector2(1080, 400), PI)
	g.empurrao = Vector2(700, 0)
	await _esperar(20)
	return g.vida < g.vida_maxima and g.atordoado > 0.0


func _vassoura() -> bool:
	var g := _guerreiro(Vector2(370, 400), PI)
	_sala.zelador.apertar_ataque()
	_sala.zelador.carregando = false
	var com_martelo := g.vida == g.vida_maxima
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.global_position = Vector2(900, 200)
	_sala.zelador.apertar_ataque()
	await _esperar(40)
	return com_martelo and g.vida < g.vida_maxima and g.global_position.x > 440


func _guerreiro_ataca() -> bool:
	_guerreiro(Vector2(420, 400), PI, false)
	await _esperar(420)
	return _sala.zelador.vida < Turno.vida_maxima


func _esquiva() -> bool:
	_sala.zelador.direcao = Vector2.LEFT
	_sala.zelador.esquivar()
	_sala.zelador.apanhar(Vector2(330, 400))
	await _esperar(20)
	return _sala.zelador.vida == Turno.vida_maxima and _sala.zelador.global_position.x < 220


func _limites() -> bool:
	for i in 24:
		_sala.martelo.estado = Martelo.Estado.MAO
		_sala.zelador.global_position = Vector2(randf_range(80, 1120), randf_range(150, 630))
		_mirar(_sala.zelador.global_position + Vector2.from_angle(TAU * i / 24.0) * 100)
		await _esperar(2)
		await _arremessar(70)
		for q in 90:
			await get_tree().physics_frame
			if not Sala.AREA.has_point(_sala.martelo.global_position):
				return false
	return true


func _queda() -> bool:
	for i in Turno.vida_maxima:
		_sala.zelador.invencivel = 0.0
		_sala.zelador.apanhar(Vector2.ZERO)
	await _esperar(5)
	return _sala.zelador.vida == 0


# --- etapa 2

func _peca(tipo: StringName, p: Vector2) -> Peca:
	return _sala.criar_peca(tipo, p)


func _pilar() -> bool:
	_peca(&"pilar", Vector2(600, 400))
	var g := _guerreiro(Vector2(600, 200), -PI / 2)
	await _arremessar()
	await _esperar(100)
	return g.vida < g.vida_maxima and _sala.martelo.ricochetes == 1


func _portal() -> bool:
	_peca(&"portal", Vector2(500, 400))
	_peca(&"portal", Vector2(1000, 250))
	await _arremessar()
	await _esperar(60)
	return _sala.martelo.ricochetes == 1 and _sala.martelo.global_position.x > 900


func _sino() -> bool:
	var s := _peca(&"sino", Vector2(500, 400))
	var g := _guerreiro(Vector2(600, 480), 0.0)
	var primeira := s.reagir(Vector2.RIGHT)
	var tonto := g.atordoado > 1.5
	var segunda := s.reagir(Vector2.RIGHT)
	await _esperar(int(s.dados.recarga * 120) + 5)
	return primeira and tonto and not segunda and s.reagir(Vector2.RIGHT)


func _caldeirao() -> bool:
	_peca(&"caldeirao", Vector2(500, 400)).reagir(Vector2.RIGHT)
	var g := _guerreiro(Vector2(620, 400), 0.0)
	await _esperar(120)
	return g.vida <= g.vida_maxima - 16.0


func _estatua() -> bool:
	var e: Estatua = _peca(&"estatua", Vector2(500, 400))
	var g := _guerreiro(Vector2(620, 400), PI)
	var atras := _guerreiro(Vector2(380, 520), PI)
	await _arremessar()
	await _esperar(90)
	var caiu := e.tombada and not is_instance_valid(g) and atras.vida == atras.vida_maxima
	_sala.martelo.chamar()
	await _esperar(120)
	return caiu and not e.tombada and e.pronta()


func _desarme() -> bool:
	var p := _peca(&"sino", Vector2(700, 400))
	var l: Ladino = _sala.chamar_heroi(&"ladino", Vector2(760, 400))
	l.entrando = 0.0
	l.set("_vontade", 0.0)
	await _esperar(260)
	var desarmou := p.desarmada
	l.free()
	await _arremessar(80)
	await _esperar(70)
	return desarmou and not p.desarmada


func _heroi_na_peca() -> bool:
	var s := _peca(&"sino", Vector2(700, 400))
	var g := _guerreiro(Vector2(600, 400), PI)
	g.empurrao = Vector2(700, 0)
	await _esperar(40)
	return not s.pronta() and g.vida < g.vida_maxima


func _cura() -> bool:
	var g := _guerreiro(Vector2(900, 400), PI)
	g.vida = 20.0
	var c := _sala.chamar_heroi(&"cleriga", Vector2(980, 400))
	c.entrando = 0.0
	await _esperar(120)
	return g.vida > 27.0 and g.vida < 33.0


func _rebate() -> bool:
	var g := _guerreiro(Vector2(600, 400), PI)
	var f := Projetil.disparar(Projetil.Tipo.FLECHA, Vector2(390, 400), Vector2(-300, 0))
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.global_position = Vector2(900, 200)
	await _esperar(1)
	_sala.zelador.apertar_ataque()
	var rebateu := f.rebatido
	await _esperar(80)
	return rebateu and g.vida < g.vida_maxima and _sala.zelador.vida == Turno.vida_maxima


func _galante() -> bool:
	_peca(&"pilar", Vector2(500, 400))
	var g: Galante = _sala.chamar_heroi(&"galante", Vector2(800, 400))
	g.entrando = 0.0
	g.golpe = Galante.Golpe.MIRA
	g.tempo_golpe = 0.3
	await _esperar(110)
	return g.atordoado > 0.5 and _sala.zelador.vida == Turno.vida_maxima


func _melhorias() -> bool:
	var ok := Turno.valor(&"pesada", 1.0) == 1.0
	for id: StringName in [&"pesada", &"grande", &"marmita"]:
		Turno.ganhar(id)
	ok = ok and is_equal_approx(Turno.valor(&"pesada", 1.0), 1.4) and _sala.martelo.raio() > 25.0 and Turno.vida_maxima == 6
	return ok and Turno.sortear_melhorias(99).size() == 20


func _rancor() -> bool:
	_sala.novo_turno()
	_sala.abrir_porta()
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		h.free()
	var g := _guerreiro(Vector2(600, 260), PI)
	g.nome = "Durval"
	g.fuga = Heroi.Fuga.COM_RANCOR
	await _esperar(120)
	var guardou := Turno.rancorosos == [["guerreiro", "Durval"]]
	Turno.invasao = 1
	_sala.preparar()
	_sala.abrir_porta()
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h.rancoroso and h.nome == "Durval" and h.vida_maxima > 100.0:
			return guardou
	return false


func _fluxo() -> bool:
	_sala.novo_turno()
	var antes := get_tree().get_node_count_in_group(&"pecas")
	_sala.abrir_porta()
	_sala.entrada_automatica = true
	_sala.zelador.global_position = Vector2(100, 600)
	for i in 900:
		await get_tree().physics_frame
		_sala.zelador.invencivel = 1.0
		for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
			h.fuga = Heroi.Fuga.DE_MEDO
			h.machucar(999)
		if _sala.estado == Sala.Estado.PREMIO:
			break
	if _sala.estado != Sala.Estado.PREMIO or _sala.opcoes.size() != 3 or Turno.gorjetas < 6:
		return false
	_sala.escolher_melhoria(_sala.opcoes[0].id)
	if _sala.estado != Sala.Estado.PECA or _sala.opcoes_peca.size() != 3:
		return false
	var tipo := _sala.opcoes_peca[0]
	_sala.escolher_peca(tipo)
	var chegaram := 2 if tipo == &"portal" else 1
	if _sala.estado != Sala.Estado.MURAL or _sala.avisos.size() != 3:
		return false
	_sala.escolher_aviso(2)
	return _sala.estado == Sala.Estado.PREPARAR and Turno.invasao == 1 and Turno.melhorias.size() == 1 and get_tree().get_node_count_in_group(&"pecas") == antes + chegaram and Turno.pecas.size() == antes + chegaram and Turno.riscos().size() == 1


func _encaixe() -> bool:
	_sala.novo_turno()
	var p: Peca = get_tree().get_nodes_in_group(&"pecas")[0]
	var pre := _sala.preparador
	return pre.cabe(p, Vector2(300, 500)) and not pre.cabe(p, Vector2(600, 310)) and not pre.cabe(p, Vector2(600, 430)) and not pre.cabe(p, Vector2(60, 400))


func _salvar() -> bool:
	# Guarda o jogo salvo de verdade, se houver, e devolve no fim.
	var guardado := FileAccess.get_file_as_string(Turno.ARQUIVO) if FileAccess.file_exists(Turno.ARQUIVO) else ""
	Turno.salvar_ligado = true
	_sala.novo_turno()
	Turno.invasao = 2
	Turno.vida = 3
	Turno.ganhar(&"eco")
	Turno.rancorosos = [["ladino", "Tico"]]
	Turno.gorjetas = 13
	Turno.reformas = [&"sino"]
	Turno.proxima = Turno.sortear_avisos()[2]
	var aviso := JSON.stringify(Turno.proxima)
	Turno.salvar()
	var pecas := Turno.pecas.size()
	Turno.novo()
	var ok := Turno.carregar() and Turno.invasao == 2 and Turno.vida == 3 and Turno.tem(&"eco") and Turno.rancorosos == [["ladino", "Tico"]] and Turno.pecas.size() == pecas and Turno.gorjetas == 13 and Turno.reformas == [&"sino"] and JSON.stringify(Turno.proxima) == aviso
	Turno.apagar_salvo()
	if guardado:
		var f := FileAccess.open(Turno.ARQUIVO, FileAccess.WRITE)
		f.store_string(guardado)
	Turno.salvar_ligado = false
	return ok


# --- etapa 3

func _ralo() -> bool:
	var r := _peca(&"ralo", Vector2(600, 400))
	var fraco := _guerreiro(Vector2(700, 400), 0.0)
	fraco.vida = 10.0
	var forte := _guerreiro(Vector2(600, 540), 0.0)
	r.reagir(Vector2.RIGHT)
	await _esperar(180)
	return not is_instance_valid(fraco) and is_instance_valid(forte) and forte.vida > 0.0 and forte.position.distance_to(r.position) < 90.0


func _mola() -> bool:
	_peca(&"mola", Vector2(700, 400))
	var g := _guerreiro(Vector2(760, 400), 0.0)
	await _arremessar()
	await _esperar(150)
	return _sala.martelo.na_mao() and g.position.x > 800.0


func _bardo() -> bool:
	var g := _guerreiro(Vector2(900, 300), PI, false)
	var b: Bardo = _sala.chamar_heroi(&"bardo", Vector2(950, 300))
	b.entrando = 0.0
	await _esperar(30)
	var animou := g.animado()
	b.machucar(1.0, Vector2(400, 0))
	await _esperar(40)
	return animou and not g.animado()


func _mago() -> bool:
	var a := _peca(&"pilar", Vector2(400, 250))
	var b := _peca(&"sino", Vector2(800, 250))
	a.lugar = a.position
	var m: Mago = _sala.chamar_heroi(&"mago", Vector2(1000, 400))
	m.entrando = 0.0
	m.set("_recarga_troca", 0.0)
	await _esperar(30)
	m.machucar(1.0, Vector2(400, 0))
	await _esperar(230)
	var cancelou := a.position == Vector2(400, 250)
	m.set("_recarga_troca", 0.0)
	await _esperar(240)
	var trocou := a.position == Vector2(800, 250) and b.position == Vector2(400, 250)
	a.restaurar()
	return cancelou and trocou and a.position == Vector2(400, 250)


func _bolha() -> bool:
	var g := _guerreiro(Vector2(800, 300), 0.0)
	var p: Paladino = _sala.chamar_heroi(&"paladino", Vector2(900, 300))
	p.entrando = 0.0
	await _esperar(150)
	var protegeu := g.bolha
	g.machucar(50.0)
	var anulou := g.vida == g.vida_maxima and not g.bolha
	g.machucar(5.0)
	return protegeu and anulou and g.vida < g.vida_maxima


func _fiscal() -> bool:
	var sino := _peca(&"sino", Vector2(300, 470))
	var f: Fiscal = _sala.chamar_heroi(&"fiscal", Vector2(700, 400))
	f.entrando = 0.0
	f.golpe = Fiscal.Golpe.CARIMBA
	f.set("_faltam", 1)
	await _esperar(140)
	var carimbou := _sala.zelador.vida < Turno.vida_maxima and sino.recarregando > 0.0
	f.peca_alvo = sino
	f.position = sino.position + Vector2(80, 0)
	f.golpe = Fiscal.Golpe.INTERDITA
	f.set("_faltam", 0)
	f.atordoado = 0.0
	await _esperar(260)
	return carimbou and sino.desarmada


func _combinacoes() -> bool:
	for id: StringName in [&"eco", &"volta"]:
		if Turno.sortear_melhorias(99).any(func(m: DadosMelhoria) -> bool: return m.id == &"coro"):
			return false
		Turno.ganhar(id)
	var abre := false
	for i in 30:
		abre = abre or Turno.sortear_melhorias().any(func(m: DadosMelhoria) -> bool: return m.id == &"coro")
	Turno.ganhar(&"coro")
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.global_position = Vector2(900, 400)
	_sala.martelo.chamar()
	return abre and get_tree().get_node_count_in_group(&"ecos") == 2 and Turno.abriria(&"pote") == null


func _todas_melhorias() -> bool:
	for id: StringName in Turno.get("_catalogo"):
		Turno.ganhar(id)
	Turno.gorjetas = 30
	_peca(&"pilar", Vector2(600, 250))
	_peca(&"mola", Vector2(700, 500))
	for i in 6:
		var h := _sala.chamar_heroi([&"guerreiro", &"ladino", &"bardo", &"mago", &"paladino", &"arqueira"][i], Vector2(400 + i * 90, 300))
		h.entrando = 0.0
	for i in 8:
		_sala.zelador.invencivel = 9.0
		_mirar(Vector2(500 + i * 60, 300))
		await _arremessar(70)
		await _esperar(70)
		_sala.martelo.chamar()
		_sala.zelador.esquivar()
		await _esperar(70)
	return _sala.martelo.na_mao() and get_tree().get_node_count_in_group(&"herois") < 6


func _mural() -> bool:
	for k: int in [1, 2, 4, 5, 6]:
		Turno.invasao = k
		for i in 40:
			var a := Turno.sortear_avisos()
			if a.size() != 3 or a[0].condicao != "" or a[2].condicao == "" or a[0].tema == a[1].tema:
				return false
			for x in a:
				if x.grupos.size() != Turno.run.grupos[k] or x.bonus.is_empty():
					return false
				for g: String in x.grupos:
					for t in g.split(" "):
						if (load("res://dados/herois/%s.tres" % t) as DadosHeroi).desde > k:
							return false
	return true


## Todas as saídas de todas as ocorrências levam de volta à preparação.
func _ocorrencias() -> bool:
	for id: String in Turno.get("_ocorrencias"):
		for i in Turno.ocorrencia(id).efeitos.size():
			_sala.novo_turno()
			Turno.gorjetas = 40
			Turno.vida = 3
			Turno.ganhar(&"eco")
			Turno.invasao = 2
			_sala.ocorrencia = Turno.ocorrencia(id)
			_sala.get("_fila").clear()
			_sala.call("_mudar", Sala.Estado.OCORRENCIA)
			_sala.resolver_ocorrencia(i)
			for passo in 6:
				match _sala.estado:
					Sala.Estado.PREMIO: _sala.escolher_melhoria(_sala.opcoes[0].id)
					Sala.Estado.PECA: _sala.escolher_peca(_sala.opcoes_peca[0])
					Sala.Estado.MURAL: _sala.escolher_aviso(0)
			if _sala.estado != Sala.Estado.PREPARAR:
				return false
	return true


func _maquina() -> bool:
	_sala.novo_turno()
	_sala.abrir_maquina()
	_sala.comprar(&"reforma")
	var fiado := not Turno.reformas.is_empty()
	Turno.gorjetas = 14 + 18
	_sala.comprar(&"reforma")
	_sala.comprar(&"surpresa")
	_sala.comprar(&"cafe")
	_sala.fechar_maquina()
	return not fiado and Turno.reformas.size() == 1 and Turno.melhorias.size() == 1 and Turno.gorjetas == 0 and Turno.preco(&"reforma") > 14 and _sala.estado == Sala.Estado.PREPARAR


# --- etapa 4

func _perfil() -> bool:
	var guardado := {}
	for c: String in [Perfil.ARQUIVO, Perfil.RESERVA]:
		guardado[c] = FileAccess.get_file_as_string(c) if FileAccess.file_exists(c) else ""
	Perfil.usar_vazio()
	Perfil.salvar_ligado = true
	Perfil.vales = 21
	Perfil.moveis.append(&"radio")
	Perfil.feitos.append(&"primeiro")
	Perfil.equipar(&"borracha")
	Perfil.salvar()
	Perfil.usar_vazio()
	Perfil.call("_carregar")
	var leu := Perfil.vales == 21 and Perfil.tem_movel(&"radio") and Perfil.martelo == &"borracha"
	FileAccess.open(Perfil.ARQUIVO, FileAccess.WRITE).store_string("{ quebrado")
	Perfil.usar_vazio()
	Perfil.call("_carregar")
	var recuperou := &"primeiro" in Perfil.feitos
	for c: String in guardado:
		if guardado[c]:
			FileAccess.open(c, FileAccess.WRITE).store_string(guardado[c])
		elif FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
	Perfil.usar_vazio()
	return leu and recuperou


func _vales() -> bool:
	_sala.novo_turno()
	Turno.invasao = 7
	Turno.chefes = ["fiscal", "galante"]
	_sala.call("_vencer")
	var ok := _sala.estado == Sala.Estado.FIM and Perfil.turnos == 1 and Perfil.nivel_liberado == 1 and Perfil.vales >= 16 + 6 + 8
	Perfil.trocar_nivel()
	ok = ok and Perfil.nivel == 1
	Perfil.usar_vazio()
	return ok


func _feitos() -> bool:
	_sala.novo_turno()
	var antes := Perfil.liberado("melhoria:bolada")
	Turno.gorjetas = 49
	Perfil.conferir()
	var ainda := Perfil.feitos.is_empty()
	Turno.gorjetas = 50
	Perfil.conferir()
	Perfil.conferir()
	var ok := not antes and ainda and Perfil.feitos == [&"gorjeta"] and Perfil.liberado("melhoria:bolada") and Perfil.vales == 4
	for f in Perfil.lista_de_feitos():
		for l in f.libera:
			var p := l.split(":")
			if (p[0] == "melhoria" and Turno.melhoria(StringName(p[1])) == null) or (p[0] == "memorando" and Turno.dados_memorando(StringName(p[1])) == null) or (p[0] == "martelo" and StringName(p[1]) not in Perfil.MARTELOS):
				ok = false
	Perfil.usar_vazio()
	return ok


func _salvo_antigo() -> bool:
	var guardado := FileAccess.get_file_as_string(Turno.ARQUIVO) if FileAccess.file_exists(Turno.ARQUIVO) else ""
	Turno.salvar_ligado = true
	_sala.novo_turno()
	Turno.invasao = 3
	Turno.salvar()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Turno.ARQUIVO))
	for k: String in ["martelo", "memorando", "nivel", "gato", "chefes", "por_vassoura", "riscos_vencidos", "intacto", "feitos_novos"]:
		d.erase(k)
	FileAccess.open(Turno.ARQUIVO, FileAccess.WRITE).store_string(JSON.stringify(d))
	_sala.continuar()
	var ok := _sala.estado == Sala.Estado.PREPARAR and Turno.invasao == 3 and Turno.martelo == &"padrao"
	Turno.apagar_salvo()
	if guardado:
		FileAccess.open(Turno.ARQUIVO, FileAccess.WRITE).store_string(guardado)
	Turno.salvar_ligado = false
	return ok


func _com_martelo(id: StringName) -> void:
	_sala.martelo.recolher()
	_sala.martelo.dados = Perfil.dados_martelo(id)


func _martelos() -> bool:
	_com_martelo(&"borracha")
	_mirar(Vector2(100, 400))
	await _arremessar(80)
	var antes := _sala.martelo.multiplicador
	await _esperar(60)
	var quicou := _sala.martelo.multiplicador > antes and _sala.martelo.velocity.x > 0.0
	_com_martelo(&"bumerangue")
	_mirar(Vector2(900, 400))
	await _arremessar()
	await _esperar(170)
	var voltou := _sala.martelo.na_mao()
	_com_martelo(&"bigorna")
	var g := _guerreiro(Vector2(470, 480), PI / 2)
	await _arremessar()
	await _esperar(200)
	var tremeu := _sala.martelo.estado == Martelo.Estado.CHAO and g.vida < g.vida_maxima
	g.free()
	_com_martelo(&"gelado")
	g = _guerreiro(Vector2(480, 400), 0.0)
	await _arremessar()
	await _esperar(30)
	return quicou and voltou and tremeu and g.gelado()


func _todos_memorandos() -> bool:
	for id: StringName in Turno.get("_memorandos"):
		_sala.novo_turno(id)
		if Turno.memorando != id or _sala.estado != Sala.Estado.PREPARAR:
			return false
		if id == &"estagiario" and (Turno.vida_maxima != 3 or Turno.melhorias.size() < 3):
			return false
		if id == &"estoque" and Turno.pecas.size() != 7:
			return false
		_sala.abrir_porta()
		_sala.entrada_automatica = true
		for i in 420 if id != &"inquietas" else 1500:
			_sala.zelador.invencivel = 1.0
			_sala.zelador.direcao = Vector2.from_angle(i * 0.02)
			await get_tree().physics_frame
		_sala.entrada_automatica = false
	return true


func _periculosidade() -> bool:
	_sala.novo_turno()
	var preco := Turno.preco(&"cafe")
	var h := _sala.chamar_heroi(&"guerreiro", Vector2(600, 200))
	var vida := h.vida_maxima
	Perfil.nivel_liberado = 6
	Perfil.nivel = 6
	_sala.novo_turno()
	h = _sala.chamar_heroi(&"guerreiro", Vector2(600, 200))
	var ok := Turno.preco(&"cafe") > preco and h.vida_maxima > vida and Turno.vida_maxima == 4
	Perfil.usar_vazio()
	return ok


func _gato() -> bool:
	Turno.gato = true
	_sala.zelador.vida = 1
	_sala.zelador.apanhar(Vector2.ZERO)
	var salvou := _sala.zelador.vida == 1 and not Turno.gato
	_sala.zelador.invencivel = 0.0
	_sala.zelador.apanhar(Vector2.ZERO)
	return salvou and _sala.zelador.vida == 0


func _melhorias_novas() -> bool:
	Turno.ganhar(&"corrente")
	var sino := _peca(&"sino", Vector2(700, 250))
	var caldeirao := _peca(&"caldeirao", Vector2(900, 250))
	sino.reagir(Vector2.RIGHT)
	var juntas := caldeirao.recarregando > 0.0
	Turno.ganhar(&"plantao")
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.global_position = Vector2(800, 400)
	_sala.zelador.esquivar()
	await _esperar(60)
	var trocou := _sala.martelo.na_mao() and _sala.zelador.global_position.x > 450.0
	Turno.ganhar(&"vento")
	var g := _guerreiro(_sala.zelador.global_position + Vector2(260, 0), 0.0)
	_mirar(g.global_position)
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.global_position = Vector2(100, 200)
	await _esperar(60)
	_sala.zelador.varrer()
	await _esperar(50)
	var soprou := g.vida < g.vida_maxima
	Turno.ganhar(&"vela")
	g.set("_queimando", 0.2)
	g.machucar(999)
	return juntas and trocou and soprou and _sala.fogo.queima(g.global_position)


func _quartinho() -> bool:
	Perfil.turnos = 1
	Perfil.vales = 9
	Perfil.feitos.append(&"primeiro")
	_sala.ir_ao_quartinho()
	var q: Quartinho = _sala.get_node("Hud").get("quartinho")
	await _esperar(80)
	var na_porta := get_viewport().gui_get_focus_owner() == q.objetos.get_node("porta")
	(q.objetos.get_node("cafeteira") as Button).grab_focus()
	await _tocar(JOY_BUTTON_A)
	var comprou := Perfil.tem_movel(&"cafeteira") and Perfil.vales == 1
	(q.objetos.get_node("gato") as Button).grab_focus()
	await _tocar(JOY_BUTTON_A)
	var fiado := Perfil.tem_movel(&"gato")
	(q.objetos.get_node("martelo_borracha") as Button).grab_focus()
	await _tocar(JOY_BUTTON_A)
	(q.objetos.get_node("martelo_bigorna") as Button).grab_focus()
	await _tocar(JOY_BUTTON_A)
	var pegou := Perfil.martelo == &"borracha"
	(q.objetos.get_node("mural") as Button).grab_focus()
	await _tocar(JOY_BUTTON_A)
	var album := q.album.visible
	await _tocar(JOY_BUTTON_B)
	album = album and not q.album.visible and _sala.estado == Sala.Estado.QUARTINHO
	(q.objetos.get_node("porta") as Button).grab_focus()
	await _tocar(JOY_BUTTON_A)
	var memorando := _sala.estado == Sala.Estado.MEMORANDO and _sala.memorandos.size() == 3
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	var ok := na_porta and comprou and not fiado and pegou and album and memorando and _sala.estado == Sala.Estado.PREPARAR and Turno.gorjetas == 8 and Turno.memorando != &""
	if not ok:
		print([na_porta, comprou, fiado, pegou, album, memorando, _sala.estado, Turno.gorjetas])
	Perfil.usar_vazio()
	return ok


# --- etapa 5

func _sons() -> bool:
	var achados := RegEx.create_from_string("tocar\\(&\"([a-z_]+)\"")
	var pastas: Array[String] = ["res://jogo/"]
	var vistos := 0
	while not pastas.is_empty():
		var pasta: String = pastas.pop_back()
		for sub in DirAccess.get_directories_at(pasta):
			pastas.append(pasta + sub + "/")
		for arquivo in DirAccess.get_files_at(pasta):
			if arquivo.ends_with(".gd"):
				for m in achados.search_all(FileAccess.get_file_as_string(pasta + arquivo)):
					vistos += 1
					if not Som.tem(StringName(m.get_string(1))) and pasta != "res://jogo/nucleo/":
						print("falta o som ", m.get_string(1))
						return false
	return vistos > 40


func _musica() -> bool:
	_sala.novo_turno()
	Musica.call("_decidir")
	var calma := Musica.faixa == &"masmorra" and Musica.alvo[1] == Musica.MUDO
	_sala.abrir_porta()
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		h.free()
	Musica.call("_decidir")
	var luta := Musica.alvo[1] == 0.0 and Musica.alvo[2] == Musica.MUDO
	for i in 5:
		_sala.chamar_heroi(&"ladino", Vector2(300 + i * 100, 200))
	Musica.call("_decidir")
	var tensao := Musica.alvo[2] == 0.0
	var f := _sala.chamar_heroi(&"fiscal", Vector2(600, 300))
	Musica.call("_decidir")
	var chefe := Musica.faixa == &"chefe" and Musica.alvo[1] < 0.0
	f.vida = 10.0
	Musica.call("_decidir")
	return calma and luta and tensao and chefe and Musica.alvo[1] == 0.0


func _opcoes() -> bool:
	var guardado := FileAccess.get_file_as_string(Opcoes.ARQUIVO) if FileAccess.file_exists(Opcoes.ARQUIVO) else ""
	var antes := Opcoes.musica
	_sala.mostrar_capa()
	var hud := _sala.get_node("Hud")
	hud.call("_ver_opcoes")
	await _esperar(80)
	Opcoes.musica = 5
	var linha: LinhaOpcao = hud.get("ajustes").get_child(1)
	linha.valor = 5
	await _tocar(JOY_BUTTON_DPAD_DOWN)
	await _tocar(JOY_BUTTON_DPAD_LEFT)
	var i := AudioServer.get_bus_index(&"Musica")
	var baixou := Opcoes.musica == 4 and linha.has_focus()
	Opcoes.mudar(&"musica", 0)
	var mudo := AudioServer.is_bus_mute(i)
	var cfg := ConfigFile.new()
	cfg.load(Opcoes.ARQUIVO)
	var gravou: bool = cfg.get_value("jogo", "musica", -1) == 0
	Opcoes.mudar(&"musica", antes)
	if guardado:
		FileAccess.open(Opcoes.ARQUIVO, FileAccess.WRITE).store_string(guardado)
	else:
		DirAccess.remove_absolute(Opcoes.ARQUIVO)
	return baixou and mudo and gravou


# --- controle

func _eixo(eixo: JoyAxis, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = eixo
	e.axis_value = v
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _botao(b: JoyButton, apertado: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = apertado
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _tocar(b: JoyButton) -> void:
	_botao(b, true)
	await _esperar(4)
	_botao(b, false)
	await _esperar(4)


func _controle_luta() -> bool:
	var z := _sala.zelador
	z.controle_externo = false
	_eixo(JOY_AXIS_LEFT_X, 1.0)
	await _esperar(60)
	_eixo(JOY_AXIS_LEFT_X, 0.0)
	await _esperar(2)
	var andou := z.global_position.x > 400.0 and Entrada.no_controle
	_eixo(JOY_AXIS_RIGHT_Y, -1.0)
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _esperar(30)
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_eixo(JOY_AXIS_RIGHT_Y, 0.0)
	await _esperar(10)
	var voou := _sala.martelo.estado == Martelo.Estado.VOA and _sala.martelo.global_position.y < 370.0
	_eixo(JOY_AXIS_TRIGGER_LEFT, 1.0)
	_eixo(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _esperar(60)
	var voltou := _sala.martelo.na_mao()
	_botao(JOY_BUTTON_A, true)
	_botao(JOY_BUTTON_A, false)
	await _esperar(2)
	return andou and voou and voltou and z.esquivando > 0.0


func _controle_gatilho() -> bool:
	var z := _sala.zelador
	z.controle_externo = false
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.global_position = Vector2(1000, 200)
	var golpes := 0
	var antes := 0.0
	for i in 150:
		_eixo(JOY_AXIS_TRIGGER_RIGHT, 0.8 + 0.2 * (i % 2))
		await _esperar(1)
		if z.varrendo > antes:
			golpes += 1
		antes = z.varrendo
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	return golpes == 1


func _controle_mira() -> bool:
	var z := _sala.zelador
	z.controle_externo = false
	var g := _guerreiro(Vector2(600, 430), 0.0)
	_eixo(JOY_AXIS_RIGHT_X, 1.0)
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await _esperar(5)
	var grudou := absf(z.angulo - (g.global_position - z.global_position).angle()) < 0.01
	g.frente = PI
	await _esperar(5)
	var solta := absf(z.angulo) < 0.01
	_eixo(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	_eixo(JOY_AXIS_RIGHT_X, 0.0)
	return grudou and solta


func _controle_pecas() -> bool:
	_sala.novo_turno()
	var pre := _sala.preparador
	var p: Peca = get_tree().get_nodes_in_group(&"pecas")[0]
	_eixo(JOY_AXIS_LEFT_X, 0.5)
	_eixo(JOY_AXIS_LEFT_X, 0.0)
	pre.cursor = p.position
	await _tocar(JOY_BUTTON_A)
	var pegou := pre.na_mao == p
	pre.cursor = Vector2(300, 500)
	await _esperar(3)
	await _tocar(JOY_BUTTON_A)
	var soltou := pre.na_mao == null and p.position.is_equal_approx(Vector2(300, 500))
	await _tocar(JOY_BUTTON_A)
	pre.cursor = Vector2(200, 200)
	await _esperar(3)
	await _tocar(JOY_BUTTON_B)
	return pegou and soltou and pre.na_mao == null and p.position.is_equal_approx(Vector2(300, 500))


func _controle_menus() -> bool:
	_sala.mostrar_capa()
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	if _sala.estado != Sala.Estado.QUARTINHO:
		return false
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	var preparou := _sala.estado == Sala.Estado.PREPARAR
	await _tocar(JOY_BUTTON_Y)
	var abriu := _sala.estado == Sala.Estado.LUTA and not get_tree().paused
	await _tocar(JOY_BUTTON_START)
	var pausou := get_tree().paused
	await _esperar(80)
	await _tocar(JOY_BUTTON_START)
	var voltou := not get_tree().paused
	_sala.call("_vencer")
	await _esperar(80)
	await _tocar(JOY_BUTTON_DPAD_RIGHT)
	var segunda := _sala.opcoes[1].id
	await _tocar(JOY_BUTTON_A)
	var ganhou := Turno.melhorias.size() == 1 and Turno.tem(segunda)
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	var mural := _sala.estado == Sala.Estado.MURAL
	await _esperar(80)
	await _tocar(JOY_BUTTON_DPAD_RIGHT)
	await _tocar(JOY_BUTTON_A)
	var escolheu := _sala.estado == Sala.Estado.PREPARAR and Turno.proxima == _sala.avisos[1]
	Turno.gorjetas = 50
	Turno.vida = 2
	await _tocar(JOY_BUTTON_X)
	var maquina := _sala.estado == Sala.Estado.MAQUINA
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	var comprou := Turno.vida == 3 and Turno.gorjetas == 42
	await _tocar(JOY_BUTTON_B)
	return preparou and abriu and pausou and voltou and ganhou and mural and escolheu and maquina and comprou and _sala.estado == Sala.Estado.PREPARAR


func _aperto_cedo() -> bool:
	_sala.novo_turno()
	_sala.abrir_porta()
	_sala.call("_vencer")
	await _esperar(5)
	await _tocar(JOY_BUTTON_A)
	return _sala.estado == Sala.Estado.PREMIO
