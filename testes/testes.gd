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
	await _teste("crachá: limite de espaços, troca e nível", _cracha)
	await _teste("ofertas: setor da porta, oficina e plantão", _ofertas)
	await _teste("setores: principais e combinações agem", _reacoes)
	await _teste("quem foge volta com rancor", _rancor)
	await _teste("sala: lutar, pegar o prêmio e passar pela porta", _fluxo)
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
	await _teste("portas: sempre há caminho e a ficha conta tudo", _mural)
	await _teste("ocorrências sempre levam de volta à sala", _ocorrencias)
	await _teste("máquina cobra, entrega e não vende fiado", _maquina)
	await _teste("perfil: salva, lê e sobrevive a arquivo estragado", _perfil)
	await _teste("perfil: fim do turno paga vales e libera nível", _vales)
	await _teste("perfil: feito libera o que promete", _feitos)
	await _teste("turno salvo no formato antigo é ignorado sem erro", _salvo_antigo)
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
	await _teste("plantas: todas montam e têm caminho para tudo", _plantas)
	await _teste("heróis contornam paredes", _navega)
	await _teste("salas calmas curam e entregam peça", _salas_calmas)
	await _teste("chefe vencido abre a escada para o próximo andar", _escada)
	await _teste("chefes: três fases, nenhum golpe trava", _chefes)
	await _teste("chefe não fica tonto em sequência", _resiste)
	await _teste("barril, estante, lustre e chapa", _objetos)
	await _teste("rodo: o ritmo compensa e clicar sem parar não", _rodo)
	await _teste("pregadora: crava de longe e a marretada enterra", _pregadora)
	await _teste("desentupidor: gruda, arremessa e puxa", _desentupidor)
	await _teste("modelos: liberam com chefes e cada um tem seu poder", _modelos)
	await _teste("fichas das armas ficam na memória", _fichas_na_memoria)
	await _teste("sala some só na capa e no quartinho", _sala_escondida)
	await _teste("quartinho: todo objeto é alcançado pelo direcional", _vizinhos)
	await _teste("menus: segurar repete, tremor do analógico não", _repetidor)
	await _teste("troca de arma é gravada ao sair do quartinho", _gravacao_junta)
	await _teste("acervo: cada arquivo é lido uma vez só", _acervo)
	await _teste("luta não lê arquivo", _luta_sem_ler)
	await _teste("crachá: valores guardados mudam na hora", _valores_na_hora)
	await _teste("mesma semente, mesmas portas e turmas", _mesma_semente)
	await _teste("parado não se redesenha, e mudou aparece", _redesenho)
	await _teste("tochas pintadas: ligam, desligam e respeitam o apagão", _tochas_pintadas)
	await _teste("atualização: versões, ficha e motor", _atualiza_ficha)
	await _teste("atualização: baixa, confere e troca o apontador", _atualiza_troca)
	await _teste("atualização: falha não mexe no que está instalado", _atualiza_falha)
	await _teste("atualização: três aberturas sem confirmar voltam atrás", _atualiza_volta)
	await _teste("atualização: tela no controle, e nada no PC nem na pausa", _atualiza_tela)
	await _teste("switch: botões, HOME, sala pintada e medidor", _switch)
	await _teste("armas novas com todas as melhorias e peças", _armas_completas)
	print("\n%s" % ("TUDO CERTO" if _falhas == 0 else "%d FALHA(S)" % _falhas))
	get_tree().quit(mini(_falhas, 1))


func _teste(nome: String, f: Callable) -> void:
	# "-- palavra" roda só os testes com essa palavra no nome.
	var filtro := OS.get_cmdline_user_args()
	if not filtro.is_empty() and not filtro[0] in nome:
		return
	_sala = CENA_SALA.instantiate()
	_sala.entrada_automatica = false
	add_child(_sala)
	Turno.novo()
	Perfil.martelo = &"padrao"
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
	# Os testes contam em passos de 1/120 s; no Switch são de 1/60.
	quadros = ceili(quadros * Engine.physics_ticks_per_second / 120.0)
	for i in quadros:
		await get_tree().physics_frame
	# Atravessando a cortina: só continua quando a sala nova está montada.
	while is_instance_valid(_sala) and _sala.passando:
		await get_tree().process_frame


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
		_sala.zelador.global_position = Vector2(randf_range(110, 1090), randf_range(190, 610))
		_mirar(_sala.zelador.global_position + Vector2.from_angle(TAU * i / 24.0) * 100)
		await _esperar(2)
		await _arremessar(70)
		for q in 90:
			await get_tree().physics_frame
			if not _sala.mapa.piso.has_point(_sala.martelo.global_position):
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
	g.golpe = &"investida"
	g.set("_faltam", 1)
	g.tempo = 0.3
	await _esperar(110)
	return g.atordoado > 0.5 and _sala.zelador.vida == Turno.vida_maxima


func _melhorias() -> bool:
	Turno.setores = [&"obras", &"frio", &"eletrica"]
	var ok := Turno.valor(&"pesada", 1.0) == 1.0
	for id: StringName in [&"pesada", &"grande", &"marmita"]:
		Turno.ganhar(id)
	ok = ok and is_equal_approx(Turno.valor(&"pesada", 1.0), 1.25) and _sala.martelo.raio() > 25.0 and Turno.vida_maxima == 6
	Turno.ganhar(&"pesada")
	ok = ok and is_equal_approx(Turno.valor(&"pesada", 1.0), 1.4) and Turno.melhorias.size() == 3
	var fora := Turno.sortear_melhorias(99).filter(func(m: DadosMelhoria) -> bool: return not (m.armas.is_empty() or "martelo" in m.armas) or not Perfil.liberado("melhoria:" + m.id) or (m.setor and m.setor not in Turno.setores))
	return ok and fora.is_empty()


## O crachá tem limite: principal nova expulsa a antiga e herda o nível; bolso cheio fecha.
func _cracha() -> bool:
	Turno.setores = [&"eletrica", &"obras", &"frio"]
	Turno.ganhar(&"raio")
	Turno.ganhar(&"raio")
	Turno.ganhar(&"pesada")
	var trocou: bool = Turno.melhorias == [&"pesada"] and Turno.niveis[&"pesada"] == 2
	for id: StringName in [&"cafe", &"manut", &"primeira"]:
		Turno.ganhar(id)
	for i in 40:
		for m in Turno.sortear_melhorias(3):
			if m.espaco == &"bolso":
				return false
	for id: StringName in [&"eco", &"grande"]:
		Turno.ganhar(id)
	var oficina := Turno.sortear_melhorias(3, &"oficina").is_empty()
	# Um turno inteiro pegando tudo nunca passa do tamanho do crachá.
	for i in 120:
		var l := Turno.sortear_melhorias(3, [&"", &"oficina", &"eletrica", &"obras"][i % 4])
		if not l.is_empty():
			Turno.ganhar(l.pick_random().id)
	for e: StringName in Turno.ESPACOS:
		if Turno.usados(e) > Turno.ESPACOS[e]:
			return false
	return trocou and oficina and Turno.melhorias.size() <= 11


## Cada oferta sai do setor da porta, e a do começo traz uma de cada setor de plantão.
func _ofertas() -> bool:
	for i in 40:
		Turno.novo()
		var inicio := Turno.sortear_melhorias(3, &"inicio")
		if Turno.setores.size() != 3 or inicio.map(func(m: DadosMelhoria) -> StringName: return m.setor) != Array(Turno.setores):
			return false
		var s := Turno.setores[i % 3]
		var l := Turno.sortear_melhorias(3, s)
		if l.size() != 3 or l.any(func(m: DadosMelhoria) -> bool: return m.setor != s and m.setor != &""):
			return false
		if Turno.sortear_melhorias(3, &"oficina").any(func(m: DadosMelhoria) -> bool: return m.espaco != &"oficina"):
			return false
	Turno.nivel_da_oferta = 2
	Turno.ganhar(&"raio")
	return Turno.niveis[&"raio"] == 2 and "18" in Turno.descrever(Turno.melhoria(&"raio"), 2) and not "{" in Turno.descrever(Turno.melhoria(&"raio"), 2)


## Cada principal e cada combinação de setores faz o que diz.
func _reacoes() -> bool:
	var ruins: Array = []
	var novo := func(p := Vector2(600, 400)) -> Guerreiro:
		var g := _guerreiro(p, 0.0)
		g.vida = 900.0
		g.vida_maxima = 900.0
		return g
	var arma := _sala.zelador.arma
	var a: Guerreiro = novo.call()
	var b: Guerreiro = novo.call(Vector2(690, 400))
	Turno.ganhar(&"raio")
	arma.ferir(a, Vector2.RIGHT, 1.0, 0.0)
	if b.vida != 900.0 - 12.0: ruins.append("raio")
	Turno.ganhar(&"c_ferro")
	arma.ferir(a, Vector2.RIGHT, 1.0, 0.0)
	if not a.em_chamas(): ruins.append("ferro")
	Turno.melhorias.append(&"x_gas")
	Turno.refazer_valores()
	b.vida = 900.0
	a.levar_raio(5.0, Vector2.ZERO)
	if b.vida > 880.0: ruins.append("gas")
	Turno.novo()
	Turno.ganhar(&"g_dedo")
	for i in 3:
		arma.ferir(b, Vector2.RIGHT, 1.0, 0.0)
	if not b.gelado() or b.atordoado < 0.5: ruins.append("dedo")
	Turno.melhorias.append(&"x_choque")
	Turno.refazer_valores()
	var v := b.vida
	b.set("_espera_choque", 0.0)
	b.incendiar(1.0)
	if b.vida > v - 30.0 or b.gelado(): ruins.append("choque")
	Turno.novo()
	Turno.ganhar(&"g_quebra")
	a.vida = 900.0
	arma.ferir(b, Vector2.RIGHT, 1.0, 0.0, &"volta")
	arma.ferir(b, Vector2.RIGHT, 1.0, 0.0, &"volta")
	if b.gelado(): ruins.append("quebra")
	Turno.ganhar(&"o_trinca")
	arma.ferir(a, Vector2.RIGHT, 1.0, 0.0, &"volta")
	v = a.vida
	a.machucar(100.0)
	if not is_equal_approx(v - a.vida, 130.0): ruins.append("trinca %s" % (v - a.vida))
	Turno.ganhar(&"f_rodada")
	arma.ferir(a, Vector2.RIGHT, 1.0, 0.0, &"volta")
	if not a.em_bola(): ruins.append("rodada")
	a.free()
	b.free()
	# Peças
	var sino := _peca(&"pilar", Vector2(700, 300))
	for par: Array in [[&"e_tomada", "raio"], [&"g_camara", "gelo"], [&"f_balde", "onda"], [&"c_fogo", "fogo"]]:
		Turno.novo()
		Turno.ganhar(par[0])
		var g: Guerreiro = novo.call(Vector2(780, 300))
		sino.recarregando = 0.0
		Reacao.peca_reagiu(sino)
		var ok: bool = {"raio": g.vida < 900.0, "gelo": g.gelado(), "onda": g.empurrao.x > 200.0, "fogo": _sala.fogo.queima(Vector2(700, 300) + Vector2.from_angle(0.3) * (sino.dados.raio + 46.0))}[par[1]]
		if not ok: ruins.append(par[0])
		g.free()
	# Esquiva
	for id: StringName in [&"e_estatica", &"g_porta", &"o_estaca"]:
		Turno.novo()
		Turno.ganhar(id)
		_sala.zelador.global_position = Vector2(400, 400)
		_sala.zelador.direcao = Vector2.RIGHT
		_sala.zelador.set("_recarga_esquiva", 0.0)
		var g: Guerreiro = novo.call(Vector2(470, 440))
		_sala.zelador.esquivar()
		await _esperar(40)
		if g.vida >= 900.0: ruins.append(id)
		g.free()
	# Capacete: um por andar
	Turno.novo()
	Turno.ganhar(&"o_capacete")
	_sala.zelador.invencivel = 0.0
	_sala.zelador.apanhar(Vector2.ZERO)
	var inteiro := _sala.zelador.vida == Turno.vida_maxima
	_sala.zelador.invencivel = 0.0
	_sala.zelador.apanhar(Vector2.ZERO)
	if not inteiro or _sala.zelador.vida == Turno.vida_maxima: ruins.append("capacete")
	if ruins:
		print("  ", ruins)
	return ruins.is_empty()


func _rancor() -> bool:
	_sala.novo_turno()
	_sala.comecar_luta()
	_limpar()
	var g := _guerreiro(_sala.mapa.chegadas[0] + Vector2(60, 0), PI)
	g.nome = "Durval"
	g.fuga = Heroi.Fuga.COM_RANCOR
	await _esperar(120)
	var guardou := Turno.rancorosos == [["guerreiro", "Durval"]]
	Turno.passo = 1
	Turno.sala = Turno.criar_luta("melhoria", "")
	_sala.entrar_na_sala()
	_sala.comecar_luta()
	await _esperar(260)
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h.rancoroso and h.nome == "Durval" and h.vida_maxima > 100.0:
			return guardou
	return false


## Tira heróis e avisos de chegada da sala.
func _limpar() -> void:
	for g: StringName in [&"herois", &"chegadas"]:
		for n in get_tree().get_nodes_in_group(g):
			n.free()


func _fluxo() -> bool:
	_sala.novo_turno()
	var z := _sala.zelador
	z.imune = true
	_sala.entrada_automatica = true
	if _sala.estado != Sala.Estado.EXPLORAR or not _sala.luta_pendente or get_tree().get_node_count_in_group(&"pecas") != 4:
		return false
	z.global_position = _sala.mapa.premio
	await _esperar(5)
	if _sala.estado != Sala.Estado.LUTA:
		return false
	for i in 2400:
		await get_tree().physics_frame
		for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
			h.fuga = Heroi.Fuga.DE_MEDO
			h.machucar(999)
		if _sala.estado == Sala.Estado.PREMIO:
			break
	if _sala.estado != Sala.Estado.PREMIO or _sala.opcoes.size() != 3 or Turno.salas_vencidas != 1:
		return false
	_sala.escolher_melhoria(_sala.opcoes[0].id)
	var portas := _portas()
	if _sala.estado != Sala.Estado.EXPLORAR or portas.size() < 2:
		return false
	var antiga: Dictionary = Turno.sala
	z.global_position = portas[0].global_position + Vector2(0, 24)
	await _esperar(5)
	return Turno.passo == 1 and not is_same(Turno.sala, antiga) and _sala.estado == Sala.Estado.EXPLORAR and z.global_position.distance_to(_sala.mapa.entrada) < 5.0


func _portas() -> Array:
	return get_tree().get_nodes_in_group(&"saidas").filter(func(s: Saida) -> bool: return s.aberta)


func _encaixe() -> bool:
	_sala.novo_turno()
	var p: Peca = get_tree().get_nodes_in_group(&"pecas")[0]
	var outra: Peca = get_tree().get_nodes_in_group(&"pecas")[1]
	var pre := _sala.preparador
	return pre.cabe(p, _sala.mapa.premio) and not pre.cabe(p, outra.position + Vector2(10, 10)) and not pre.cabe(p, _sala.mapa.entrada) and not pre.cabe(p, Vector2(20, 400))


func _salvar() -> bool:
	# Guarda o jogo salvo de verdade, se houver, e devolve no fim.
	var guardado := FileAccess.get_file_as_string(Turno.ARQUIVO) if FileAccess.file_exists(Turno.ARQUIVO) else ""
	Turno.salvar_ligado = true
	_sala.novo_turno()
	Turno.andar = 1
	Turno.passo = 2
	Turno.vida = 3
	Turno.ganhar(&"eco")
	Turno.rancorosos = [["ladino", "Tico"]]
	Turno.gorjetas = 13
	Turno.reformas = [&"sino"]
	Turno.sala = Turno.criar_luta("dupla", "pressa")
	var aviso := JSON.stringify(JSON.parse_string(JSON.stringify(Turno.sala)))
	Turno.salvar()
	var pecas := Turno.pecas.size()
	Turno.novo()
	var ok := Turno.carregar() and Turno.andar == 1 and Turno.passo == 2 and Turno.vida == 3 and Turno.tem(&"eco") and Turno.rancorosos == [["ladino", "Tico"]] and Turno.pecas.size() == pecas and Turno.gorjetas == 13 and Turno.reformas == [&"sino"] and JSON.stringify(Turno.sala) == aviso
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
	f.golpe = &"carimbos"
	f.set("_faltam", 1)
	await _esperar(160)
	var carimbou := _sala.zelador.vida < Turno.vida_maxima and sino.recarregando > 0.0
	f.peca_alvo = sino
	f.position = sino.position + Vector2(80, 0)
	f.golpe = &"interdita"
	f.tempo = 6.0
	f.set("_faltam", 0)
	f.atordoado = 0.0
	await _esperar(260)
	return carimbou and sino.desarmada


func _combinacoes() -> bool:
	Turno.setores = [&"eletrica", &"caldeira", &"obras"]
	var tem := func(id: StringName, fonte := &"") -> bool:
		for i in 40:
			if Turno.sortear_melhorias(3, fonte).any(func(m: DadosMelhoria) -> bool: return m.id == id):
				return true
		return false
	Turno.ganhar(&"raio")
	var cedo: bool = tem.call(&"x_gas")
	var avisa := Turno.abriria(&"brasa") != null and Turno.abriria(&"brasa").id == &"x_gas"
	Turno.ganhar(&"brasa")
	var abre: bool = tem.call(&"x_gas")
	Turno.ganhar(&"x_gas")
	# Só cabe uma combinação, e perder uma metade desfaz a que ele tem.
	Turno.ganhar(&"o_estaca")
	var uma: bool = not tem.call(&"x_para")
	Turno.perder(&"raio")
	var caiu := not Turno.tem(&"x_gas")
	Turno.ganhar(&"eco")
	Turno.ganhar(&"volta")
	Turno.perder(&"brasa")
	var coro: bool = tem.call(&"coro", &"oficina")
	Turno.ganhar(&"coro")
	_sala.martelo.estado = Martelo.Estado.CHAO
	_sala.martelo.global_position = Vector2(900, 400)
	_sala.martelo.chamar()
	return not cedo and avisa and abre and uma and caiu and coro and get_tree().get_node_count_in_group(&"ecos") == 2


func _todas_melhorias() -> bool:
	# Sem o limite do crachá, para todas agirem ao mesmo tempo.
	Turno.melhorias.assign((Turno.get("_catalogo") as Dictionary).keys())
	Turno.refazer_valores()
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
	for andar in Turno.total_andares():
		for passo in Turno.run.roteiro.size() - 1:
			for i in 12:
				Turno.andar = andar
				Turno.passo = passo
				Turno.vida = 1 + i % 5
				Turno.sala = Turno.criar_luta("melhoria", "")
				var portas := Turno.sortear_portas()
				var proxima := Turno.run.roteiro[passo + 1]
				if portas.size() != {"chefe": 1, "copa": 2}.get(proxima, portas.size()) or portas.size() < 1 or (proxima == "escolha" and portas.size() != 3):
					return false
				for d in portas:
					var ficha := Turno.descrever_porta(d)
					if ficha.size() < 2 or not Turno.get("_plantas").has(d.planta) or (d.get("risco", "") != "" and ficha.size() < 3):
						return false
					for g: String in d.get("grupos", []):
						for t in g.split(" "):
							if not ResourceLoader.exists("res://dados/herois/%s.tres" % t):
								return false
	return true


## Todas as saídas de todas as ocorrências devolvem o controle com as portas abertas.
func _ocorrencias() -> bool:
	for id: String in Turno.get("_ocorrencias"):
		for i in Turno.ocorrencia(id).efeitos.size():
			_sala.novo_turno()
			Turno.sala = {tipo = "ocorrencia", planta = "escritorio", espelhada = false, semente = 1, premio = "", risco = ""}
			_sala.entrar_na_sala()
			Turno.gorjetas = 40
			Turno.vida = 3
			Turno.melhorias = [&"eco"]
			Turno.refazer_valores()
			_sala.ocorrencia = Turno.ocorrencia(id)
			_sala.call("_mudar", Sala.Estado.OCORRENCIA)
			_sala.resolver_ocorrencia(i)
			for passo in 6:
				match _sala.estado:
					Sala.Estado.PREMIO: _sala.escolher_melhoria(_sala.opcoes[0].id)
					Sala.Estado.PECA: _sala.escolher_peca(_sala.opcoes_peca[0])
			if _sala.estado != Sala.Estado.EXPLORAR or _portas().size() < 1:
				return false
	return true


func _maquina() -> bool:
	_calma("copa", "copa")
	var m: Movel = get_tree().get_nodes_in_group(&"moveis_da_sala")[0]
	_sala.zelador.global_position = m.global_position + Vector2(0, 50)
	await _esperar(4)
	if _sala.estado != Sala.Estado.MAQUINA:
		return false
	_sala.comprar(&"reforma")
	var fiado := not Turno.reformas.is_empty()
	Turno.gorjetas = 14 + 18
	_sala.comprar(&"reforma")
	_sala.comprar(&"surpresa")
	_sala.comprar(&"cafe")
	_sala.fechar_maquina()
	return not fiado and Turno.reformas.size() == 1 and Turno.melhorias.size() == 1 and Turno.gorjetas == 0 and Turno.preco(&"reforma") > 14 and _sala.estado == Sala.Estado.EXPLORAR


## Entra numa sala sem luta.
func _calma(tipo: String, planta: String) -> void:
	_sala.novo_turno()
	Turno.passo = 4
	Turno.sala = {tipo = tipo, planta = planta, espelhada = false, semente = 1, premio = "", risco = ""}
	_sala.entrar_na_sala()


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
	# Duas vezes: a reserva guarda a gravação anterior.
	Perfil.salvar()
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
	Turno.andar = 3
	Turno.salas_vencidas = 15
	Turno.sala = {tipo = "chefe", premio = "", risco = "", planta = "arena_salao"}
	Turno.chefes = ["fiscal", "galante"]
	_sala.call("_vencer")
	var ok: bool = _sala.estado == Sala.Estado.FIM and Perfil.turnos == 1 and Perfil.nivel_liberado == 1 and Perfil.vales == 16 + 6 + 8 + Perfil.lista_de_feitos().filter(func(f: DadosFeito) -> bool: return f.id in Perfil.feitos).reduce(func(t: int, f: DadosFeito) -> int: return t + f.vales, 0)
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
	Turno.salvar()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Turno.ARQUIVO))
	# O formato de antes da ronda não tem andar: é ignorado, sem quebrar.
	d.erase("andar")
	d["invasao"] = 3
	FileAccess.open(Turno.ARQUIVO, FileAccess.WRITE).store_string(JSON.stringify(d))
	var ok := Turno.lugar_salvo() == ""
	_sala.continuar()
	ok = ok and _sala.estado == Sala.Estado.QUARTINHO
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
		_sala.zelador.imune = true
		if Turno.memorando != id or _sala.estado != Sala.Estado.EXPLORAR:
			return false
		if id == &"estagiario" and (Turno.vida_maxima != 3 + int(Turno.tem(&"marmita")) or Turno.melhorias.size() < 3):
			return false
		if id == &"estoque" and Turno.pecas.size() != 7:
			return false
		_sala.comecar_luta()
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
	var ok := na_porta and comprou and not fiado and pegou and album and memorando and _sala.estado == Sala.Estado.EXPLORAR and Turno.gorjetas == 8 and Turno.memorando != &""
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
	_sala.comecar_luta()
	_limpar()
	Musica.call("_decidir")
	var luta := Musica.alvo[1] == 0.0 and Musica.alvo[2] == Musica.MUDO
	for i in 5:
		_sala.chamar_heroi(&"ladino", _sala.mapa.premio + Vector2(i * 40, 0))
	Musica.call("_decidir")
	var tensao := Musica.alvo[2] == 0.0
	var f := _sala.chamar_heroi(&"fiscal", _sala.mapa.premio)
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
	# "A" aqui é o botão que confirma; no Switch ele fica no outro lugar.
	if Plataforma.switch and b <= JOY_BUTTON_B:
		b = (JOY_BUTTON_B if b == JOY_BUTTON_A else JOY_BUTTON_A) as JoyButton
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
	await _esperar(3)
	_eixo(JOY_AXIS_LEFT_X, 0.5)
	_eixo(JOY_AXIS_LEFT_X, 0.0)
	await _tocar(JOY_BUTTON_Y)
	if _sala.estado != Sala.Estado.PREPARAR:
		return false
	var pre := _sala.preparador
	var p: Peca = get_tree().get_nodes_in_group(&"pecas")[0]
	var livre := _sala.mapa.premio
	pre.cursor = p.position
	await _tocar(JOY_BUTTON_A)
	var pegou := pre.na_mao == p
	pre.cursor = livre
	await _esperar(3)
	await _tocar(JOY_BUTTON_A)
	var soltou := pre.na_mao == null and p.position.is_equal_approx(livre)
	await _tocar(JOY_BUTTON_A)
	pre.cursor = livre + Vector2(90, 0)
	await _esperar(3)
	await _tocar(JOY_BUTTON_B)
	var voltou := pre.na_mao == null and p.position.is_equal_approx(livre)
	await _tocar(JOY_BUTTON_Y)
	return pegou and soltou and voltou and _sala.estado == Sala.Estado.LUTA


func _controle_menus() -> bool:
	_sala.mostrar_capa()
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	if _sala.estado != Sala.Estado.QUARTINHO:
		return false
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	var entrou := _sala.estado == Sala.Estado.EXPLORAR
	await _tocar(JOY_BUTTON_START)
	var pausou := get_tree().paused
	await _esperar(80)
	await _tocar(JOY_BUTTON_START)
	var voltou := not get_tree().paused
	_sala.comecar_luta()
	_limpar()
	_sala.call("_vencer")
	_sala.pegar_premio(&"melhoria")
	await _esperar(80)
	await _tocar(JOY_BUTTON_DPAD_RIGHT)
	var segunda := _sala.opcoes[1].id
	await _tocar(JOY_BUTTON_A)
	var ganhou := Turno.melhorias.size() == 1 and Turno.tem(segunda)
	_calma("copa", "copa")
	Turno.gorjetas = 50
	Turno.vida = 2
	_sala.usar_movel(get_tree().get_nodes_in_group(&"moveis_da_sala")[0])
	await _esperar(80)
	await _tocar(JOY_BUTTON_A)
	var comprou := Turno.vida == 3 and Turno.gorjetas == 42
	await _tocar(JOY_BUTTON_B)
	return entrou and pausou and voltou and ganhou and comprou and _sala.estado == Sala.Estado.EXPLORAR


func _aperto_cedo() -> bool:
	_sala.novo_turno()
	_sala.pegar_premio(&"melhoria")
	await _esperar(5)
	await _tocar(JOY_BUTTON_A)
	return _sala.estado == Sala.Estado.PREMIO


# --- a ronda

## Toda planta monta nos andares em que aparece, e dá para ir da entrada a tudo.
func _plantas() -> bool:
	for id: String in Turno.get("_plantas"):
		var p := Turno.planta(id)
		for andar in Turno.total_andares():
			if not p.andares.is_empty() and andar not in p.andares:
				continue
			for espelhada: bool in [false, true]:
				_sala.call("_montar_mapa", p, Turno.dados_andar(andar), espelhada, 3)
				await get_tree().physics_frame
				var m := _sala.mapa
				for alvo: Vector2 in m.chegadas + m.vagas + [m.premio] + m.saidas.map(func(s: Vector2) -> Vector2: return s + Vector2(0, 40)):
					var de := m.entrada
					for i in 90:
						if de.distance_to(alvo) < 30.0:
							break
						de = de.move_toward(m.rumo(de, alvo, 14.0), 60.0)
					if de.distance_to(alvo) >= 30.0:
						print("  %s, andar %d: sem caminho até %s" % [id, andar, alvo])
						return false
	return true


func _navega() -> bool:
	_sala.call("_montar_mapa", Turno.planta("duas_colunas"), Turno.dados_andar(0), false, 1)
	_sala.zelador.global_position = _sala.mapa.meio(Vector2i(2, 5))
	var g := _guerreiro(_sala.mapa.meio(Vector2i(8, 5)), PI, false)
	await _esperar(900)
	return g.global_position.distance_to(_sala.zelador.global_position) < 90.0 or _sala.zelador.vida < Turno.vida_maxima


func _salas_calmas() -> bool:
	_calma("enfermaria", "enfermaria")
	Turno.vida = 1
	_sala.zelador.vida = 1
	_sala.usar_movel(get_tree().get_nodes_in_group(&"moveis_da_sala")[0])
	var curou := Turno.vida == 1 + Turno.run.cura_do_bebedouro and _portas().size() == 2
	_calma("almoxarifado", "almoxarifado")
	var antes := Turno.pecas.size()
	await _esperar(3)
	_sala.zelador.global_position = _sala.mapa.premio
	await _esperar(80)
	if _sala.estado != Sala.Estado.PECA:
		return false
	_sala.escolher_peca(&"mola")
	return curou and Turno.pecas.size() == antes + 1 and _sala.estado == Sala.Estado.EXPLORAR and _portas().size() >= 1


func _escada() -> bool:
	_sala.novo_turno()
	Turno.passo = 6
	Turno.sala = {tipo = "chefe", chefe = "brunilda", planta = "arena_masmorra", espelhada = false, semente = 1, premio = "melhoria", risco = "", grupos = ["brunilda"]}
	_sala.entrar_na_sala()
	_sala.comecar_luta()
	await _esperar(80)
	var b: Brunilda = get_tree().get_nodes_in_group(&"herois")[0]
	b.free()
	_sala.call("_vencer")
	_sala.pegar_premio(&"melhoria")
	_sala.escolher_melhoria(_sala.opcoes[0].id)
	var portas := _portas()
	if portas.size() != 1 or portas[0].destino.tipo != "escada":
		return false
	_sala.entrar_na_porta(portas[0])
	var fechou := _sala.passando and Turno.andar == 0
	while _sala.passando:
		await get_tree().process_frame
	return fechou and Turno.andar == 1 and Turno.passo == 0 and _sala.luta_pendente and _sala.mapa.andar.arte == &"cozinha"


## Cada chefe passa pelas três fases, usa todos os golpes e sai.
func _chefes() -> bool:
	for andar in Turno.total_andares():
		_sala.novo_turno()
		_sala.zelador.imune = true
		Turno.andar = andar
		var tipo := String(Turno.dados_andar().chefe)
		Turno.sala = {tipo = "chefe", chefe = tipo, planta = ["arena_masmorra", "arena_cozinha", "arena_arquivo", "arena_salao"][andar], espelhada = false, semente = 1, premio = "melhoria", risco = "", grupos = [tipo]}
		_sala.entrar_na_sala()
		_sala.comecar_luta()
		await _esperar(80)
		var c: Chefe = get_tree().get_nodes_in_group(&"herois")[0]
		for fase in 3:
			if c.fase != fase:
				print("  %s ficou na fase %d" % [tipo, c.fase])
				return false
			for g: StringName in c.call("_golpes"):
				c.terminar()
				c.atordoado = 0.0
				c.golpe = g
				c.etapa = 0
				c.call("_comecar", g)
				for i in 900:
					await get_tree().physics_frame
					if c.golpe != g:
						break
				if c.golpe == g:
					print("  %s travou em %s" % [tipo, g])
					return false
			# Um golpe enorme não pula fase, e no grito ele não apanha.
			c.machucar(99999.0)
			if fase < 2:
				var v := c.vida
				c.machucar(50.0)
				if c.vida != v or v <= 0.0:
					return false
				await _esperar(200)
		if c.vida > 0.0:
			return false
		await _esperar(3)
		_limpar()
	return true


func _resiste() -> bool:
	var b: Brunilda = _sala.chamar_heroi(&"brunilda", Vector2(800, 400))
	b.entrando = 0.0
	b.atordoar(2.0)
	var tonteou := b.atordoado > 0.5
	b.atordoado = 0.0
	b.atordoar(2.0)
	return tonteou and b.atordoado <= 0.0


func _objetos() -> bool:
	var barril := Objeto.criar(&"barril", Vector2(700, 400))
	_sala.atores.add_child(barril)
	var g := _guerreiro(Vector2(820, 400), 0.0)
	barril.golpe(Vector2.RIGHT)
	await _esperar(90)
	var explodiu := not is_instance_valid(barril) and g.vida < g.vida_maxima
	var e := Objeto.criar(&"estante", Vector2(500, 300)) as Estante
	_sala.atores.add_child(e)
	var alvo := _guerreiro(Vector2(600, 300), 0.0)
	e.golpe(Vector2(1, 0.2))
	var tombou := e.tombada and alvo.vida < alvo.vida_maxima
	var l := Objeto.criar(&"lustre", Vector2(400, 350)) as Lustre
	_sala.atores.add_child(l)
	var em_baixo := _guerreiro(l.position + l.alvo, 0.0)
	l.golpe(Vector2.RIGHT)
	await _esperar(60)
	var caiu := not is_instance_valid(em_baixo) or em_baixo.vida < em_baixo.vida_maxima
	_sala.mapa.andar = Turno.dados_andar(1)
	var c := Objeto.criar(&"chapa", Vector2(900, 560)) as Chapa
	_sala.atores.add_child(c)
	c.tempo = Chapa.FRIA + 0.5
	var assado := _guerreiro(Vector2(900, 560), 0.0)
	await _esperar(100)
	return explodiu and tombou and caiu and assado.vida < assado.vida_maxima


# --- armas

func _empunhar(id: StringName) -> void:
	_sala.zelador.empunhar(id)
	await _esperar(2)


func _rodo() -> bool:
	await _empunhar(&"rodo")
	var r: Rodo = _sala.zelador.arma
	var g := _guerreiro(Vector2(370, 400), 0.0)
	g.dados.leveza = 0.0
	g.vida = 900.0
	g.vida_maxima = 900.0
	# No tempo: três golpes, cada um mais forte, e o balde enche.
	r.apertar()
	var primeiro := g.vida_maxima - g.vida
	for i in 2:
		while r.golpeando > 0.0:
			await get_tree().physics_frame
		await _esperar(6)
		if not r.no_tempo():
			return false
		r.apertar()
	await _esperar(60)
	var com_ritmo := g.vida_maxima - g.vida
	var cheio := r.baldes
	# Clicando sem parar pelo mesmo tempo, só sai o golpe fraco.
	r.recolher()
	g.vida = 900.0
	for i in 17:
		r.apertar()
		await _esperar(6)
	var na_pressa := g.vida_maxima - g.vida
	var sem_ganho := r.baldes == 1
	await _esperar(90)
	# Segurar não repete.
	g.vida = 900.0
	r.apertar()
	await _esperar(120)
	var segurou := g.vida_maxima - g.vida
	g.free()
	r.baldes = 3
	var h := _guerreiro(Vector2(420, 400), 0.0)
	r.segundo()
	await _esperar(60)
	var levou := h.position.x > 560.0 and r.baldes == 0
	r.segundo()
	var ok := primeiro > 0.0 and com_ritmo > primeiro * 4.5 and cheio == 3 and na_pressa < com_ritmo * 0.75 and sem_ganho and segurou <= primeiro + 1.0 and levou and r.investindo <= 0.0
	if not ok:
		print("  ", [primeiro, com_ritmo, cheio, na_pressa, sem_ganho, segurou, levou])
	return ok


func _fichas_na_memoria() -> bool:
	return Perfil.MARTELOS.all(func(m: StringName) -> bool: return is_same(Perfil.dados_martelo(m), Perfil.dados_martelo(m))) and (Perfil.get("_fichas") as Dictionary).size() == Perfil.MARTELOS.size()


func _sala_escondida() -> bool:
	for e: int in Sala.Estado.values():
		if e in [Sala.Estado.PREMIO, Sala.Estado.PECA, Sala.Estado.OCORRENCIA, Sala.Estado.MAQUINA, Sala.Estado.MEMORANDO, Sala.Estado.FIM]:
			_sala.opcoes = Turno.sortear_melhorias()
			_sala.ocorrencia = Turno.sortear_ocorrencia()
			_sala.memorandos = Turno.sortear_memorandos()
		_sala.call("_mudar", e)
		if _sala.visible != (e not in [Sala.Estado.CAPA, Sala.Estado.QUARTINHO]):
			print("  estado ", e)
			return false
	# Do meio de uma luta para o menu nada sobra, e o menu não remonta o cenário.
	_sala.novo_turno()
	_sala.comecar_luta()
	await _esperar(4)
	_sala.mostrar_capa()
	await _esperar(4)
	var limpa := true
	for g: StringName in [&"herois", &"objetos", &"saidas", &"premios", &"pecas", &"chegadas"]:
		limpa = limpa and get_tree().get_node_count_in_group(g) == 0
		if get_tree().get_node_count_in_group(g) > 0:
			print("  sobrou ", g, get_tree().get_nodes_in_group(g))
	# Atrás dos memorandos aparece a sala de treino, inteira.
	Perfil.turnos = 1
	_sala.comecar_turno()
	var a_vista: bool = _sala.visible and _sala.get("_sala_intacta")
	Perfil.usar_vazio()
	if not (limpa and a_vista):
		print("  ", [limpa, a_vista, _sala.estado])
	return limpa and a_vista


func _acervo() -> bool:
	var ok := true
	for tipo: String in Turno.NOMES:
		ok = ok and is_same(Acervo.ficha_heroi(tipo), Acervo.ficha_heroi(tipo)) and is_same(Acervo.cena(Sala.PASTA_HEROIS % [tipo, tipo]), Acervo.cena(Sala.PASTA_HEROIS % [tipo, tipo]))
		# A ficha guardada é a mesma que o herói usa: alterar pede duplicate().
		var h := _sala.chamar_heroi(StringName(tipo), Vector2(500, 400))
		ok = ok and is_same(h.dados, Acervo.ficha_heroi(tipo))
		h.queue_free()
	var antes := Acervo.leituras
	Acervo.ficha_heroi("guerreiro")
	# A fila de fundo entrega o mesmo objeto, sem contar como leitura na hora.
	for c in Acervo.do_andar(3):
		if not ResourceLoader.exists(c):
			print("  não existe ", c)
			ok = false
	Acervo.pedir(Acervo.do_andar(3), true)
	_sala.mostrar_capa()
	while Acervo.falta_ler(Acervo.do_andar(3)):
		await get_tree().process_frame
	return ok and Acervo.tem_tudo(Acervo.do_andar(3)) and Acervo.leituras == antes


## Depois da carga, uma sala inteira de cada andar roda sem tocar no disco.
func _luta_sem_ler() -> bool:
	Acervo.preparar_o_jogo()
	Acervo.pedir(Acervo.do_andar(0) + Acervo.do_andar(1) + Acervo.do_andar(2) + Acervo.do_andar(3) + (Acervo.call("_icones") as PackedStringArray))
	_sala.mostrar_capa()
	while not (Acervo.get("_fila") as PackedStringArray).is_empty() or Acervo.get("_lendo"):
		await get_tree().process_frame
	var antes := Acervo.leituras
	for a in Turno.total_andares():
		_sala.novo_turno()
		Turno.andar = a
		Turno.passo = 3
		Turno.sala = Turno.criar_luta("gorjeta", "")
		_sala.entrar_na_sala()
		_sala.zelador.imune = true
		_sala.comecar_luta()
		await _esperar(200)
		for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
			h.machucar(9999.0)
		await _esperar(20)
		_sala.call("_vencer")
		await _esperar(6)
		for p: Premio in get_tree().get_nodes_in_group(&"premios"):
			_sala.pegar_premio(p.id)
			p.remove_from_group(&"premios")
			p.queue_free()
		_sala.call("_abrir_saidas")
		await _esperar(30)
	if Acervo.leituras != antes:
		print("  leu ", Acervo.leituras - antes)
	return Acervo.leituras == antes


func _valores_na_hora() -> bool:
	Turno.novo()
	var vazio := not Turno.tem(&"pesada") and Turno.valor(&"pesada", 1.0) == 1.0
	Turno.ganhar(&"pesada")
	var um := Turno.valor(&"pesada", 1.0)
	Turno.ganhar(&"pesada")
	var subiu := Turno.tem(&"pesada") and Turno.valor(&"pesada", 1.0) > um and um > 1.0
	# Trocar: entra uma principal do mesmo espaço, e a antiga sai com o valor dela.
	var principais := (Turno.get("_catalogo") as Dictionary).values().filter(func(m: DadosMelhoria) -> bool: return m.espaco == &"golpe")
	Turno.ganhar(principais[0].id)
	Turno.ganhar(principais[1].id)
	var trocou := not Turno.tem(principais[0].id) and Turno.valor(principais[0].id, -7.0) == -7.0 and Turno.valor(principais[1].id, -7.0) != -7.0
	# Carregar traz tudo de volta.
	var guardado := FileAccess.get_file_as_string(Turno.ARQUIVO) if FileAccess.file_exists(Turno.ARQUIVO) else ""
	Turno.salvar_ligado = true
	_sala.novo_turno()
	Turno.ganhar(&"pesada")
	Turno.ganhar(&"pesada")
	var antes := Turno.valor(&"pesada", 1.0)
	Turno.salvar()
	Turno.novo()
	var limpou := not Turno.tem(&"pesada")
	var leu := Turno.carregar() and Turno.valor(&"pesada", 1.0) == antes
	Turno.apagar_salvo()
	if guardado:
		_por_arquivo(Turno.ARQUIVO, guardado)
	Turno.salvar_ligado = false
	Turno.perder(&"pesada")
	var perdeu := not Turno.tem(&"pesada") and Turno.valor(&"pesada", 1.0) == 1.0
	# O risco da porta vale assim que o texto muda.
	Turno.sala.risco = "greve"
	var risco := Turno.regra(&"greve", 1.0) != 1.0
	Turno.sala.risco = ""
	risco = risco and Turno.regra(&"greve", 1.0) == 1.0
	return vazio and subiu and trocou and limpou and leu and perdeu and risco


func _mesma_semente() -> bool:
	var vezes := []
	for i in 2:
		seed(4242)
		Turno.novo()
		Turno.passo = 2
		Turno.sala = Turno.criar_luta("melhoria", "")
		vezes.append(var_to_str([Turno.sala, Turno.sortear_portas(), Turno.sortear_portas()]))
	randomize()
	return vezes[0] == vezes[1]


func _redesenho() -> bool:
	_sala.novo_turno()
	_sala.entrada_automatica = false
	_sala.zelador.global_position = _sala.mapa.premio
	var conta := {}
	var vigiar := func(nome: String, n: CanvasItem) -> void:
		conta[nome] = 0
		n.draw.connect(func() -> void: conta[nome] += 1)
	var perto := _sala.mapa.premio
	var caixote := Objeto.criar(&"caixote", perto + Vector2(90, 0))
	var estante := Objeto.criar(&"estante", perto + Vector2(-90, 0))
	_sala.atores.add_child(caixote)
	_sala.atores.add_child(estante)
	var pilar := _sala.criar_peca(&"pilar", perto + Vector2(0, 90))
	var estatua := _sala.criar_peca(&"estatua", perto + Vector2(0, -90))
	var desenho := func(n: Node) -> CanvasItem: return n.get_children().filter(func(f: Node) -> bool: return f.has_method("se_mexe"))[0]
	vigiar.call("caixote", desenho.call(caixote))
	vigiar.call("estante", desenho.call(estante))
	vigiar.call("pilar", desenho.call(pilar))
	vigiar.call("estatua", desenho.call(estatua))
	var porta: Saida = get_tree().get_nodes_in_group(&"saidas")[0]
	vigiar.call("porta", porta)
	await _esperar(30)
	for n: String in conta:
		conta[n] = 0
	await _esperar(60)
	var parados := conta.values().all(func(v: int) -> bool: return v == 0)
	if not parados:
		print("  parados ", conta)
	caixote.balanco = 0.1
	pilar.balanco = 0.1
	estante.golpe(Vector2.RIGHT)
	estatua.desarmada = true
	porta.abrir({tipo = "copa", premio = "", risco = ""})
	await _esperar(90)
	var mudaram := conta.values().all(func(v: int) -> bool: return v > 0)
	if not mudaram:
		print("  mudaram ", conta)
	# E param de novo quando a porta termina de abrir.
	for n: String in conta:
		conta[n] = 0
	await _esperar(40)
	var pararam := conta.values().all(func(v: int) -> bool: return v == 0)
	if not pararam:
		print("  pararam ", conta)
	return parados and mudaram and pararam


func _tochas_pintadas() -> bool:
	var era := Plataforma.switch
	Plataforma.switch = true
	Plataforma.tochas_pintadas = true
	_sala.novo_turno()
	var tocha: Tocha = get_tree().get_nodes_in_group(&"tochas")[0]
	var ligou := tocha.luz.range_item_cull_mask == 2
	Turno.sala.risco = "apagao"
	_sala.call("_mudar", Sala.Estado.EXPLORAR)
	var apagou := tocha.luz.range_item_cull_mask == 3 and not tocha.visible
	Turno.sala.risco = ""
	_sala.call("_mudar", Sala.Estado.EXPLORAR)
	var voltou := tocha.luz.range_item_cull_mask == 2 and tocha.visible
	Plataforma.tochas_pintadas = false
	_sala.reacender()
	var desligou := tocha.luz.range_item_cull_mask == 3
	Plataforma.switch = era
	return ligou and apagou and voltou and desligou


# --- atualização: uma pasta de mentira no lugar do cartão, sem internet

const MOTOR := "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"

var _livro := {}
var _pacote := PackedByteArray()
var _pedidos: Array[String] = []
var _resposta := [HTTPRequest.RESULT_SUCCESS, 200]


## Fora de user://, que tem espaço no nome.
func _cartao() -> String:
	return OS.get_temp_dir().path_join("zelador_teste_cartao")


func _apagar_pasta(p: String) -> void:
	for n in DirAccess.get_files_at(p):
		DirAccess.remove_absolute(p.path_join(n))
	for n in DirAccess.get_directories_at(p):
		_apagar_pasta(p.path_join(n))
	DirAccess.remove_absolute(p)


func _montar_cartao() -> String:
	var p := _cartao()
	if DirAccess.dir_exists_absolute(p):
		_apagar_pasta(p)
	DirAccess.make_dir_recursive_absolute(p.path_join("data"))
	_por_arquivo(p.path_join("motor.txt"), MOTOR + "\r\n")
	_por_arquivo(p.path_join("args.txt"), "# usado pela atualizacao\n")
	_por_arquivo(p.path_join("o-zelador.pck"), "de sempre")
	_pacote.resize(1300000)
	_pacote.fill(7)
	_livro = _ficha_boa("99.0.0")
	_resposta = [HTTPRequest.RESULT_SUCCESS, 200]
	_pedidos.clear()
	Plataforma.switch = true
	Atualizador.rede = _rede_de_mentira
	Atualizador.abrir(p)
	return p


func _desmontar_cartao(era_switch: bool) -> void:
	Atualizador.cancelar()
	_apagar_pasta(_cartao())
	Atualizador.set("_pasta", "")
	Atualizador.rede = Callable(Atualizador, "_pedir")
	Atualizador.estado = Atualizador.Estado.PARADO
	Atualizador.aviso = ""
	Plataforma.switch = era_switch


func _ficha_boa(versao: String) -> Dictionary:
	var conta := HashingContext.new()
	conta.start(HashingContext.HASH_SHA256)
	conta.update(_pacote)
	return {versao = versao, motor = MOTOR, tamanho = _pacote.size(), sha256 = conta.finish().hex_encode(), pck = "https://github.com/victorschmidt21/zelador/releases/download/v%s/o-zelador.pck" % versao, novidades = "Teste."}


func _por_arquivo(arquivo: String, conteudo: String) -> void:
	FileAccess.open(arquivo, FileAccess.WRITE).store_string(conteudo)


func _rede_de_mentira(endereco: String, destino: String) -> Array:
	_pedidos.append(endereco)
	await get_tree().process_frame
	if destino == "":
		return [_resposta[0], _resposta[1], JSON.stringify(_livro).to_utf8_buffer()]
	FileAccess.open(destino, FileAccess.WRITE).store_buffer(_pacote)
	return [_resposta[0], _resposta[1], PackedByteArray()]


func _atualiza_ficha() -> bool:
	var era := Plataforma.switch
	var p := _montar_cartao()
	var a := Atualizador
	var ordem: bool = a.mais_nova("0.10.0", "0.9.0") and a.mais_nova("1.0.0", "0.99.9") and not a.mais_nova("0.9.0", "0.10.0") and not a.mais_nova("0.8.0", "0.8.0")
	var aceita: bool = a.ler_ficha(JSON.stringify(_livro)).get("tamanho", 0) == _pacote.size()
	var recusa := true
	for troca: Array in [["versao", "1.0"], ["versao", "../../1"], ["versao", 1.0], ["tamanho", "1300000"], ["tamanho", -5], ["tamanho", 9.0e12], ["tamanho", 1300000.5], ["sha256", "abc"], ["motor", null], ["novidades", []], ["pck", "https://exemplo.com/o-zelador.pck"], ["pck", "http://github.com/victorschmidt21/zelador/releases/download/v99.0.0/o-zelador.pck"], ["pck", "https://github.com/victorschmidt21/zelador/releases/download/v98.0.0/o-zelador.pck"]]:
		var f := _livro.duplicate()
		f[troca[0]] = troca[1]
		recusa = recusa and a.ler_ficha(JSON.stringify(f)).is_empty()
	for campo: String in _livro:
		var f := _livro.duplicate()
		f.erase(campo)
		recusa = recusa and a.ler_ficha(JSON.stringify(f)).is_empty()
	recusa = recusa and a.ler_ficha("[1, 2").is_empty() and a.ler_ficha("[]").is_empty() and a.ler_ficha("").is_empty()
	# Igual ou mais antiga nunca é oferecida.
	_livro = _ficha_boa(a.instalada())
	await a.procurar()
	var em_dia: bool = a.estado == Atualizador.Estado.EM_DIA
	_livro = _ficha_boa("0.0.1")
	await a.procurar()
	em_dia = em_dia and a.estado == Atualizador.Estado.EM_DIA
	# Outro motor, ou motor sem registro.
	_livro = _ficha_boa("99.0.0")
	_livro.motor = MOTOR.replace("a", "b")
	await a.procurar()
	var motor: bool = a.mensagem == Atualizador.OUTRO_MOTOR
	_livro.motor = MOTOR
	DirAccess.remove_absolute(p.path_join("motor.txt"))
	await a.procurar()
	motor = motor and a.mensagem == Atualizador.OUTRO_MOTOR and a.estado == Atualizador.Estado.ERRO
	var avisos := true
	for caso: Array in [[HTTPRequest.RESULT_CANT_RESOLVE, 0, Atualizador.SEM_INTERNET], [HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR, 0, Atualizador.CERTIFICADO], [HTTPRequest.RESULT_SUCCESS, 404, Atualizador.NADA_PUBLICADO], [HTTPRequest.RESULT_SUCCESS, 503, Atualizador.RESPOSTA_RUIM]]:
		_resposta = [caso[0], caso[1]]
		await a.procurar()
		avisos = avisos and a.mensagem == caso[2]
	# As duas versões escritas no projeto andam juntas.
	var preset := ConfigFile.new()
	preset.load("res://export_presets.cfg")
	var juntas: bool = preset.get_value("preset.1.options", "application/version") == a.instalada()
	_desmontar_cartao(era)
	var ok := ordem and aceita and recusa and em_dia and motor and avisos and juntas
	if not ok:
		print("  ", [ordem, aceita, recusa, em_dia, motor, avisos, juntas])
	return ok


func _atualiza_troca() -> bool:
	var era := Plataforma.switch
	var p := _montar_cartao()
	var a := Atualizador
	_por_arquivo(p.path_join("data/perfil.json"), "progresso")
	await a.procurar()
	var ofereceu: bool = a.estado == Atualizador.Estado.NOVA and "99.0.0" in a.mensagem
	await a.baixar()
	var alvo := p.path_join("data/versoes/o-zelador-99.0.0.pck")
	# O Switch não renomeia arquivo aberto. Aqui o Linux deixa, então conferimos.
	var solto: bool = await a.call("_conferir", alvo, a.get("_vez"))
	if OS.get_name() == "Linux":
		var abertos := []
		OS.execute("ls", ["-l", "/proc/%d/fd" % OS.get_process_id()], abertos)
		solto = solto and ".pck" not in str(abertos).replace("/tmp/pk", "")
	var args := FileAccess.get_file_as_string(p.path_join("args.txt"))
	var trocou: bool = a.estado == Atualizador.Estado.PRONTO and FileAccess.get_file_as_bytes(alvo) == _pacote and a.call("_apontado", args) == alvo and args.ends_with("--main-pack %s\n" % alvo) and " " not in alvo
	var limpo := not FileAccess.file_exists(alvo + ".parte") and not FileAccess.file_exists(p.path_join("args.txt.novo"))
	# Apertar de novo antes de reabrir não baixa outra vez.
	_pedidos.clear()
	await a.procurar()
	var esperou: bool = a.estado == Atualizador.Estado.PRONTO and _pedidos.is_empty()
	# Sem reabrir, o tempo na capa não confirma nada.
	_sala.mostrar_capa()
	a.set("_rodando", 10.0)
	a.set_process(true)
	await _esperar(6)
	esperou = esperou and not a.call("_ler_diario").confirmada and FileAccess.file_exists(alvo)
	# Reabriu, rodou e confirmou. Depois vem outra: a anterior só sai no fim.
	a.abrir(p)
	a.set("_rodando", 10.0)
	await _esperar(6)
	var confirmou: bool = a.call("_ler_diario").confirmada
	_livro = _ficha_boa("99.1.0")
	await a.procurar()
	await a.baixar()
	var guardou := FileAccess.file_exists(alvo)
	a.abrir(p)
	guardou = guardou and FileAccess.file_exists(alvo)
	a.set("_rodando", 10.0)
	await _esperar(6)
	var novo := p.path_join("data/versoes/o-zelador-99.1.0.pck")
	var tirou := not FileAccess.file_exists(alvo) and FileAccess.file_exists(novo)
	var intacto := FileAccess.get_file_as_string(p.path_join("data/perfil.json")) == "progresso" and FileAccess.file_exists(p.path_join("o-zelador.pck"))
	# Instalar por cabo zera o apontador: vale o .pck ao lado do .nro.
	_por_arquivo(p.path_join("args.txt"), "# usado pela atualizacao\n")
	a.abrir(p)
	a.set("_rodando", 10.0)
	await _esperar(6)
	var cabo: bool = a.aviso == "" and not FileAccess.file_exists(novo) and "--main-pack" not in FileAccess.get_file_as_string(p.path_join("args.txt"))
	_desmontar_cartao(era)
	var ok := solto and ofereceu and trocou and limpo and esperou and confirmou and guardou and tirou and intacto and cabo
	if not ok:
		print("  ", [solto, ofereceu, trocou, limpo, esperou, confirmou, guardou, tirou, intacto, cabo])
	return ok


func _atualiza_falha() -> bool:
	var era := Plataforma.switch
	var p := _montar_cartao()
	var a := Atualizador
	var args := FileAccess.get_file_as_string(p.path_join("args.txt"))
	var intacto := func() -> bool: return FileAccess.get_file_as_string(p.path_join("args.txt")) == args and DirAccess.get_files_at(p.path_join("data/versoes")).is_empty() and not FileAccess.file_exists(p.path_join("data/atualizacao.json"))
	var ok := true
	for caso: Array in [["tamanho", _pacote.size() + 1], ["sha256", MOTOR]]:
		_livro = _ficha_boa("99.0.0")
		_livro[caso[0]] = caso[1]
		await a.procurar()
		await a.baixar()
		if a.mensagem != Atualizador.DEFEITO or not intacto.call():
			print("  ", caso[0], " ", a.mensagem)
			ok = false
	# O Wi-Fi cai no meio.
	_livro = _ficha_boa("99.0.0")
	await a.procurar()
	_resposta = [HTTPRequest.RESULT_CONNECTION_ERROR, 0]
	await a.baixar()
	ok = ok and a.mensagem == Atualizador.CAIU and intacto.call()
	# Cancelar enquanto baixa e enquanto confere.
	_resposta = [HTTPRequest.RESULT_SUCCESS, 200]
	for quando: int in [Atualizador.Estado.BAIXANDO, Atualizador.Estado.CONFERINDO]:
		await a.procurar()
		a.baixar()
		for i in 60:
			if a.estado == quando:
				break
			await get_tree().process_frame
		a.cancelar()
		for i in 12:
			await get_tree().process_frame
		if a.estado != Atualizador.Estado.PARADO:
			ok = false
		# A rede de mentira ainda grava depois do cancelamento; a de verdade, não.
		if quando == Atualizador.Estado.CONFERINDO:
			ok = ok and intacto.call()
	_desmontar_cartao(era)
	# Pasta com espaço: o motor não saberia ler o caminho.
	return ok and not a.call("_caminho_vale", "sdmc:/switch/o zelador/data/x.pck") and a.call("_caminho_vale", "sdmc:/switch/o-zelador/data/x.pck")


func _atualiza_volta() -> bool:
	var era := Plataforma.switch
	var p := _montar_cartao()
	var a := Atualizador
	await a.procurar()
	await a.baixar()
	var alvo := p.path_join("data/versoes/o-zelador-99.0.0.pck")
	var apontado := func() -> String: return a.call("_apontado", FileAccess.get_file_as_string(p.path_join("args.txt")))
	a.abrir(p)
	a.abrir(p)
	var tentou: bool = apontado.call() == alvo and a.aviso == ""
	a.abrir(p)
	# Está em uso: só sai do cartão na abertura seguinte.
	_sala.mostrar_capa()
	a.set("_rodando", 10.0)
	await _esperar(6)
	var voltou: bool = apontado.call() == "" and "99.0.0" in a.aviso and FileAccess.file_exists(alvo)
	a.abrir(p)
	a.set("_rodando", 10.0)
	await _esperar(6)
	var limpou: bool = not FileAccess.file_exists(alvo) and a.aviso == ""
	await a.procurar()
	var avisou: bool = "já falhou" in a.mensagem
	_desmontar_cartao(era)
	var ok := tentou and voltou and limpou and avisou
	if not ok:
		print("  ", [tentou, voltou, limpou, avisou])
	return ok


func _atualiza_tela() -> bool:
	var era := Plataforma.switch
	var hud := _sala.get_node("Hud")
	var textos := func() -> Array: return (hud.get("botoes") as Node).get_children().map(func(b: Button) -> String: return b.text)
	# No PC nada muda e nada é consultado, nem com a pasta montada.
	_montar_cartao()
	Plataforma.switch = false
	_sala.mostrar_capa()
	hud.call("_ver_opcoes")
	await Atualizador.procurar()
	var no_pc: bool = textos.call() == ["Voltar"] and _pedidos.is_empty()
	Plataforma.switch = true
	# Na pausa também não.
	_sala.novo_turno()
	_sala.comecar_luta()
	hud.call("_pausar", true)
	hud.call("_ver_opcoes")
	var na_pausa: bool = textos.call() == ["Voltar"]
	hud.call("_pausar", false)
	_sala.mostrar_capa()
	hud.call("_ver_opcoes")
	var tem: bool = textos.call().size() == 2 and _pedidos.is_empty()
	await _esperar(80)
	((hud.get("botoes") as Node).get_child(1) as Button).grab_focus()
	if not era:
		Plataforma.call("_trocar_a_e_b")
	await _tocar(JOY_BUTTON_A)
	await _esperar(80)
	var nova: bool = textos.call() == ["Baixar", "Agora não"]
	await _tocar(JOY_BUTTON_A)
	for i in 200:
		if Atualizador.estado == Atualizador.Estado.PRONTO:
			break
		await _esperar(2)
	var pronto: bool = textos.call() == ["Fechar o jogo", "Depois"]
	await _esperar(80)
	await _tocar(JOY_BUTTON_B)
	if not era:
		Plataforma.call("_trocar_a_e_b")
	var saiu: bool = not hud.get("_vendo_atualizacao") and textos.call().size() == 2
	_sala.mostrar_capa()
	_desmontar_cartao(era)
	var ok := no_pc and na_pausa and tem and nova and pronto and saiu
	if not ok:
		print("  ", [no_pc, na_pausa, tem, nova, pronto, saiu], textos.call())
	return ok


func _abrir_quartinho() -> Quartinho:
	Perfil.feitos.append(&"perigo")
	_sala.ir_ao_quartinho()
	await _esperar(80)
	return _sala.get_node("Hud").get("quartinho")


func _vizinhos() -> bool:
	var q: Quartinho = await _abrir_quartinho()
	var todos := q.objetos.get_children()
	var vistos: Array[Node] = [q.objetos.get_node("porta")]
	var i := 0
	while i < vistos.size():
		for lado: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			var caminho := (vistos[i] as Control).get_focus_neighbor(lado)
			if caminho.is_empty():
				return false
			var v := vistos[i].get_node(caminho)
			if v not in vistos:
				vistos.append(v)
		i += 1
	# Os casos que estavam errados, com o botão de verdade.
	var certos := true
	for caso: Array in [["radio", JOY_BUTTON_DPAD_RIGHT, "ideias"], ["gato", JOY_BUTTON_DPAD_DOWN, "gato"], ["placa", JOY_BUTTON_DPAD_DOWN, "ideias"], ["porta", JOY_BUTTON_DPAD_LEFT, "placa"], ["martelo_padrao", JOY_BUTTON_DPAD_UP, "martelo_padrao"]]:
		(q.objetos.get_node(caso[0]) as Button).grab_focus()
		await _tocar(caso[1])
		if get_viewport().gui_get_focus_owner().name != caso[2]:
			print("  ", caso, get_viewport().gui_get_focus_owner().name)
			certos = false
	Perfil.usar_vazio()
	return certos and vistos.size() == todos.size()


func _repetidor() -> bool:
	var q: Quartinho = await _abrir_quartinho()
	var passos := [0]
	var conta := func(_c: Control) -> void: passos[0] += 1
	(q.objetos.get_node("martelo_padrao") as Button).grab_focus()
	await _esperar(2)
	get_viewport().gui_focus_changed.connect(conta)
	# Toque rápido, que aperta e solta no mesmo quadro: um passo.
	_botao(JOY_BUTTON_DPAD_RIGHT, true)
	_botao(JOY_BUTTON_DPAD_RIGHT, false)
	await _esperar(80)
	var toque: int = passos[0]
	# Segurar 0,8 s: um na hora e os outros depois da espera.
	passos[0] = 0
	_botao(JOY_BUTTON_DPAD_RIGHT, true)
	await _esperar(96)
	_botao(JOY_BUTTON_DPAD_RIGHT, false)
	var segurou: int = passos[0]
	await _esperar(60)
	var parou: bool = passos[0] == segurou
	# Analógico tremendo perto da metade não anda; passando de 0,6 anda uma vez.
	passos[0] = 0
	for i in 12:
		_eixo(JOY_AXIS_LEFT_X, -0.45 if i % 2 else -0.55)
		await _esperar(4)
	var tremeu: int = passos[0]
	for v: float in [-0.7, -0.5, -0.65, -0.45, -0.62]:
		_eixo(JOY_AXIS_LEFT_X, v)
		await _esperar(4)
	var uma_vez: int = passos[0]
	# Na diagonal vale o eixo mais forte.
	_eixo(JOY_AXIS_LEFT_X, 0.0)
	await _esperar(4)
	passos[0] = 0
	_eixo(JOY_AXIS_LEFT_X, -0.9)
	_eixo(JOY_AXIS_LEFT_Y, 0.7)
	await _esperar(8)
	var diagonal: int = passos[0]
	_eixo(JOY_AXIS_LEFT_X, 0.0)
	_eixo(JOY_AXIS_LEFT_Y, 0.0)
	await _esperar(4)
	get_viewport().gui_focus_changed.disconnect(conta)
	# Nas opções, esquerda e direita mudam o valor.
	var antes := Opcoes.musica
	_sala.mostrar_capa()
	_sala.get_node("Hud").call("_ver_opcoes")
	await _esperar(80)
	await _tocar(JOY_BUTTON_DPAD_DOWN)
	await _tocar(JOY_BUTTON_DPAD_LEFT)
	var linha := get_viewport().gui_get_focus_owner() as LinhaOpcao
	var mudou: bool = linha != null and Opcoes.musica == antes - 1
	Opcoes.mudar(&"musica", antes)
	# Arrumando as peças, o direcional é do cursor.
	_sala.novo_turno()
	_sala.preparar()
	await _esperar(80)
	var livre: bool = not Entrada.call("_em_menu")
	Perfil.usar_vazio()
	var ok := toque == 1 and segurou >= 4 and segurou <= 6 and parou and tremeu == 0 and uma_vez == 1 and diagonal == 1 and mudou and livre
	if not ok:
		print("  ", {toque = toque, segurou = segurou, parou = parou, tremeu = tremeu, uma_vez = uma_vez, diagonal = diagonal, mudou = mudou, livre = livre})
	return ok


func _gravacao_junta() -> bool:
	var guardado := {}
	for c: String in [Perfil.ARQUIVO, Perfil.RESERVA]:
		guardado[c] = FileAccess.get_file_as_string(c) if FileAccess.file_exists(c) else ""
	Perfil.feitos.append(&"primeiro")
	Perfil.salvar_ligado = true
	Perfil.salvar()
	_sala.ir_ao_quartinho()
	Perfil.equipar(&"rodo")
	Perfil.equipar(&"borracha")
	var no_arquivo := func() -> String: return JSON.parse_string(FileAccess.get_file_as_string(Perfil.ARQUIVO)).martelo
	var esperou: bool = no_arquivo.call() == "padrao"
	_sala.mostrar_capa()
	var gravou: bool = no_arquivo.call() == "borracha"
	# Sem sair, grava sozinho meio segundo depois. E o HOME não espera.
	Perfil.equipar(&"rodo")
	await _esperar(90)
	var sozinho: bool = no_arquivo.call() == "rodo"
	Perfil.equipar(&"borracha")
	Perfil.notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	var no_home: bool = no_arquivo.call() == "borracha"
	Perfil.usar_vazio()
	for c: String in guardado:
		if guardado[c]:
			FileAccess.open(c, FileAccess.WRITE).store_string(guardado[c])
		elif FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
	return esperou and gravou and sozinho and no_home


## Liga o modo do Switch no meio do teste e confere o que ele muda.
func _switch() -> bool:
	var era := Plataforma.switch
	var primeiro := func(acao: StringName) -> int:
		for e in InputMap.action_get_events(acao):
			if e is InputEventJoypadButton:
				return (e as InputEventJoypadButton).button_index
		return -1
	Plataforma.switch = true
	if not era:
		Plataforma.call("_trocar_a_e_b")
	# O A do Joy-Con chega como "B" do Xbox: é ele que confirma.
	var botoes: bool = primeiro.call(&"ui_accept") == JOY_BUTTON_B and primeiro.call(&"ui_cancel") == JOY_BUTTON_A and primeiro.call(&"pegar_peca") == JOY_BUTTON_B
	var nomes := Entrada.botao("rt") == "ZR" and Entrada.botao("y") == "X" and Entrada.botao("a") == "A"
	_sala.novo_turno()
	await _esperar(4)
	var forno := _sala.mapa.find_children("*", "SubViewport", true, false).size() == 1
	_sala.comecar_luta()
	_sala.get_node("Hud").notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	var pausou := get_tree().paused
	get_tree().paused = false
	Plataforma.medidor = true
	Plataforma.call("_aplicar")
	for i in 3:
		await get_tree().process_frame
	_sala.mostrar_capa()
	for i in 8:
		await get_tree().process_frame
	Plataforma.set("_tempo", 2500.0)
	for i in 3:
		await get_tree().process_frame
	_sala.ir_ao_quartinho()
	for i in 8:
		await get_tree().process_frame
	var medicao := FileAccess.get_file_as_string(Plataforma.MEDICAO)
	var mediu := "capa | " in medicao and "troca de capa para quartinho" in medicao
	Plataforma.medidor = false
	Plataforma.call("_aplicar")
	if not era:
		Plataforma.call("_trocar_a_e_b")
	Plataforma.switch = era
	var ok := botoes and nomes and forno and pausou and mediu
	if not ok:
		print("  ", [botoes, nomes, forno, pausou, mediu])
	return ok


func _pregadora() -> bool:
	await _empunhar(&"pregadora")
	var a: Pregadora = _sala.zelador.arma
	var g := _guerreiro(Vector2(430, 400), 0.0)
	g.vida = 900.0
	g.vida_maxima = 900.0
	a.segundo()
	var seca := 900.0 - g.vida
	g.position = Vector2(430, 400)
	g.empurrao = Vector2.ZERO
	_sala.zelador.global_position = Vector2(300, 400)
	await _esperar(80)
	g.position = _sala.zelador.global_position + Vector2(120, 0)
	g.empurrao = Vector2.ZERO
	a.apertar()
	await _esperar(130)
	a.soltar()
	var cravou := g.pregos
	var gastou := a.pente() - a.no_pente
	g.position = _sala.zelador.global_position + Vector2(110, 0)
	g.empurrao = Vector2.ZERO
	var v := g.vida
	a.segundo()
	var cheia := v - g.vida
	var ok := cravou >= 5 and gastou >= 5 and cheia > seca * 4.0 and g.pregos == 0 and a.pente() - a.no_pente < gastou and g.empurrao.x > 500.0
	# Pente vazio recarrega sozinho, devagar.
	a.no_pente = 0
	await _esperar(60)
	ok = ok and a.no_pente == 0
	await _esperar(120)
	if not ok:
		print("  ", [seca, cravou, gastou, cheia, g.empurrao])
	return ok and a.no_pente == a.pente()


func _modelos() -> bool:
	# Liberam-se vencendo chefes com a família.
	Turno.martelo = &"rodo"
	var antes := Perfil.liberado("martelo:rodo_vapor")
	Perfil.venceu_chefe()
	var um := Perfil.liberado("martelo:rodo_vapor") and not Perfil.liberado("martelo:rodo_espanador") and not Perfil.liberado("martelo:pregadora_rebite")
	Perfil.equipar(&"rodo_vapor")
	var gancho := Perfil.no_gancho(&"rodo") == &"rodo_vapor" and Perfil.no_gancho(&"pregadora") == &"pregadora"
	Perfil.usar_vazio()
	# Espanador: fura a fila, não pega ao lado.
	await _empunhar(&"rodo_espanador")
	var fila: Array[Guerreiro] = [_guerreiro(Vector2(370, 400), 0.0), _guerreiro(Vector2(450, 400), 0.0)]
	var lado := _guerreiro(Vector2(310, 480), 0.0)
	_sala.zelador.arma.apertar()
	var fura := fila.all(func(g: Guerreiro) -> bool: return g.vida < g.vida_maxima) and lado.vida == lado.vida_maxima
	_limpar()
	# Vapor: o terceiro golpe deixa a nuvem.
	await _empunhar(&"rodo_vapor")
	var r: Rodo = _sala.zelador.arma
	r.golpe = 2
	r.call("_golpear")
	var nuvem := get_tree().get_node_count_in_group(&"ecos") == 1
	# Rebitadeira: um tiro vale três pregos e atravessa.
	await _empunhar(&"pregadora_rebite")
	fila = [_guerreiro(Vector2(400, 400), 0.0), _guerreiro(Vector2(480, 400), 0.0)]
	_sala.zelador.arma.apertar()
	await _esperar(20)
	_sala.zelador.arma.soltar()
	var rebite := fila.all(func(g: Guerreiro) -> bool: return g.pregos == 3)
	_limpar()
	# Grampeador: cinco de uma vez.
	await _empunhar(&"pregadora_grampo")
	var perto := _guerreiro(Vector2(360, 400), 0.0)
	perto.vida = 500.0
	_sala.zelador.arma.apertar()
	await _esperar(14)
	_sala.zelador.arma.soltar()
	var grampo := perto.pregos >= 3
	_limpar()
	# Industrial: roda e atropela quem está em volta.
	await _empunhar(&"desentupidor_roda")
	_sala.zelador.global_position = Vector2(600, 400)
	_mirar(Vector2(900, 400))
	await _esperar(2)
	var a: Desentupidor = _sala.zelador.arma
	var preso := _guerreiro(Vector2(740, 400), 0.0)
	var outro := _guerreiro(Vector2(600, 520), 0.0)
	a.apertar()
	await _esperar(25)
	a.apertar()
	var rodou := a.estado == Desentupidor.Estado.RODA
	await _esperar(110)
	rodou = rodou and a.estado != Desentupidor.Estado.RODA and outro.vida < outro.vida_maxima and preso.vida < preso.vida_maxima
	_limpar()
	# Pressão: estoura na parede e pega quem está perto.
	await _empunhar(&"desentupidor_bomba")
	a = _sala.zelador.arma
	_sala.zelador.global_position = Vector2(300, 250)
	_mirar(Vector2(300, 0))
	await _esperar(2)
	a.apertar()
	await _esperar(40)
	var vitima := _guerreiro(a.ventosa + Vector2(60, 40), 0.0)
	a.apertar()
	var bomba := vitima.vida < vitima.vida_maxima and vitima.em_bola()
	var ok := not antes and um and gancho and fura and nuvem and rebite and grampo and rodou and bomba
	if not ok:
		print("  ", {antes = antes, um = um, gancho = gancho, fura = fura, nuvem = nuvem, rebite = rebite, grampo = grampo, rodou = rodou, bomba = bomba})
	return ok


func _desentupidor() -> bool:
	await _empunhar(&"desentupidor")
	var a: Desentupidor = _sala.zelador.arma
	var g := _guerreiro(Vector2(520, 400), PI)
	var outro := _guerreiro(Vector2(520, 580), 0.0)
	a.apertar()
	await _esperar(30)
	var grudou := a.estado == Desentupidor.Estado.HEROI and g.sem_escudo
	_mirar(outro.position)
	await _esperar(2)
	a.apertar()
	await _esperar(40)
	var voou := outro.vida < outro.vida_maxima
	await _esperar(80)
	_mirar(Vector2(300, 100))
	await _esperar(2)
	a.apertar()
	await _esperar(30)
	var parede := a.estado == Desentupidor.Estado.PAREDE
	a.segundo()
	await _esperar(40)
	return grudou and voou and parede and _sala.zelador.position.y < 260.0


## Com todas as melhorias, cada arma nova aguenta uma luta cheia e funciona com as peças.
func _armas_completas() -> bool:
	for id: StringName in Perfil.MARTELOS.slice(5):
		_limpar()
		Turno.novo()
		Turno.martelo = id
		await _empunhar(id)
		for m: StringName in Turno.get("_catalogo"):
			var d := Turno.melhoria(m)
			if d.armas.is_empty() or Turno.familia() in d.armas:
				Turno.melhorias.append(m)
				Turno.refazer_valores()
		var pecas: Array = [&"pilar", &"portal", &"portal", &"sino", &"mola", &"caldeirao"].map(func(t: StringName) -> Peca: return _peca(t, Vector2.ZERO))
		for i in pecas.size():
			pecas[i].position = Vector2(400 + (i % 3) * 180, 260 + (i / 3) * 260)
		for i in 8:
			var h := _sala.chamar_heroi([&"guerreiro", &"ladino", &"turista", &"mago", &"paladino", &"alquimista", &"bardo", &"cleriga"][i], Vector2(420 + i * 80, 400))
			h.entrando = 0.0
		_sala.zelador.imune = true
		for i in 14:
			_mirar(Vector2(500 + (i % 5) * 110, 280 + (i % 3) * 120))
			_sala.zelador.apertar_ataque()
			await _esperar(50)
			_sala.zelador.soltar_ataque()
			_sala.zelador.arma.segundo()
			await _esperar(50)
		for p: Peca in pecas:
			p.recarregando = 0.0
			p.golpeada(Vector2.RIGHT)
		await _esperar(20)
		if get_tree().get_node_count_in_group(&"herois") > 5 or not pecas.any(func(p: Peca) -> bool: return p.recarregando > 0.0):
			print("  %s: sobraram %d" % [id, get_tree().get_node_count_in_group(&"herois")])
			return false
		for p: Peca in pecas:
			p.free()
	return true