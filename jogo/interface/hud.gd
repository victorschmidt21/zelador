extends CanvasLayer
## Tudo o que fica por cima do jogo: corações, preparação, capa, prêmio,
## pausa e fim. A disposição está em hud.tscn e o visual, em tema.tres.

const CONTROLES_TECLADO := [["W A S D", "andar"], ["Clique esquerdo", "usar a arma; no martelo, segure para carregar"], ["Clique direito ou E", "segundo golpe; no martelo, chamar de volta"], ["Clique sem martelo", "vassourada, que rebate flechas"], ["Espaço", "esquivar"], ["Enter ou Tab", "arrumar as peças antes da luta"], ["Esc", "pausar"]]
const CONTROLES_CONTROLE := [["Analógico esquerdo", "andar"], ["Analógico direito", "mirar"], ["{rt}", "usar a arma; no martelo, segure para carregar"], ["{lt}", "segundo golpe; no martelo, chamar de volta"], ["{rt} sem martelo", "vassourada, que rebate flechas"], ["{a}", "esquivar"], ["{y}", "arrumar as peças antes da luta"], ["{start}", "pausar"]]
const ICONE := "res://arte/ui/icone_%s.png"
const CORACAO: Texture2D = preload("res://arte/ui/coracao.png")
const CORACAO_VAZIO: Texture2D = preload("res://arte/ui/coracao_vazio.png")
const CURSOR: Texture2D = preload("res://arte/ui/cursor.png")
const MIRA: Texture2D = preload("res://arte/ui/mira.png")
## Botões de menu ignoram apertos logo que a tela aparece: quem estava
## esquivando no fim da luta não escolhe uma melhoria sem querer.
const ESPERA_DOS_BOTOES := 0.45

var _vez_da_tela := 0
var _vendo_controles := false
var _vendo_atualizacao := false
var _barra: Control = null
var _avisou := false
var _susto := 0.0
var _vida_mostrada := 0
var _letreiro := Control.new()
var _tween_letreiro: Tween
var _sala_mostrada := {}
var _gorjetas_mostradas := -1
var _ate_a_dica := 0.0
var _tinha_chefe := false
var _tween_cortina: Tween
var _carregando := Label.new()

@onready var sala: Sala = get_parent()
@onready var perigo: TextureRect = %Perigo
@onready var vinheta: TextureRect = $Vinheta
@onready var topo: Control = %Topo
@onready var coracoes: Control = %Coracoes
@onready var contador: Label = %Contador
@onready var melhorias: BoxContainer = %Melhorias
@onready var barra_chefe: Control = %BarraChefe
@onready var dica: Label = %Dica
@onready var painel: Control = %Painel
@onready var vem_ai: Label = %VemAi
@onready var recado: Label = %Recado
@onready var cobertura: Control = %Cobertura
@onready var capa: Capa = %Capa
@onready var quartinho: Quartinho = %Quartinho
@onready var aviso: Control = %Aviso
@onready var menu_capa: BoxContainer = %MenuCapa
@onready var folha: Control = %Folha
@onready var titulo: Label = %Titulo
@onready var texto: Label = %Texto
@onready var grade: GridContainer = %Grade
@onready var botoes: BoxContainer = %Botoes
@onready var premio: Control = %Premio
@onready var cartas: BoxContainer = %Cartas
@onready var acoes_premio: BoxContainer = %Acoes
@onready var saidas: BoxContainer = %Saidas
@onready var ajustes: BoxContainer = %Ajustes
@onready var gorjetas: Label = %Gorjetas
@onready var cortina: ColorRect = %Cortina


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	coracoes.draw.connect(_desenhar_coracoes)
	barra_chefe.draw.connect(_desenhar_barra)
	(%Abrir as Button).pressed.connect(sala.abrir_porta)
	(%Maquina as Button).visible = false
	_criar_letreiro()
	_carregando.text = "Acendendo as tochas..."
	_carregando.theme_type_variation = &"Dica"
	_carregando.visible = false
	_carregando.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_carregando.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cortina.add_child(_carregando)
	sala.cortina_fechou.connect(_fechar_cortina)
	sala.cortina_abriu.connect(_abrir_cortina)
	sala.anunciou.connect(_anunciar)
	sala.estado_mudou.connect(_ao_mudar_estado)
	Perfil.conquistou.connect(_ao_conquistar)
	Perfil.modelo_novo.connect(_ao_abrir_modelo)
	Entrada.mudou.connect(_ao_trocar_aparelho)
	Input.joy_connection_changed.connect(_ao_conectar_controle)
	Atualizador.mudou.connect(_ao_mudar_atualizacao)
	await sala.ready
	capa.entrar()
	_piscar_cortina()
	sala.zelador.vida_mudou.connect(_ao_mudar_vida)


## Andando pela sala, com ou sem inimigos.
func _em_jogo() -> bool:
	return sala.estado in [Sala.Estado.LUTA, Sala.Estado.EXPLORAR]


## Letreiro grande que anuncia andar e chefe, sem parar o jogo.
func _criar_letreiro() -> void:
	_letreiro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_letreiro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letreiro.modulate.a = 0.0
	add_child(_letreiro)
	move_child(_letreiro, cobertura.get_index())
	for i in 2:
		var l := Label.new()
		l.theme_type_variation = &"Letreiro" if i == 0 else &"Dica"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.set_anchors_preset(Control.PRESET_CENTER_TOP)
		l.grow_horizontal = Control.GROW_DIRECTION_BOTH
		l.position = Vector2(600, 150 if i == 0 else 222)
		_letreiro.add_child(l)


func _anunciar(nome: String, frase: String) -> void:
	(_letreiro.get_child(0) as Label).text = nome
	(_letreiro.get_child(1) as Label).text = frase
	for l: Label in _letreiro.get_children():
		l.reset_size()
		l.position.x = 600.0 - l.size.x / 2.0
	if _tween_letreiro:
		_tween_letreiro.kill()
	_letreiro.position.x = -60.0
	_tween_letreiro = create_tween()
	_tween_letreiro.tween_property(_letreiro, "modulate:a", 1.0, 0.25)
	_tween_letreiro.parallel().tween_property(_letreiro, "position:x", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween_letreiro.tween_interval(2.0)
	_tween_letreiro.tween_property(_letreiro, "modulate:a", 0.0, 0.5)


func _ao_mudar_vida(atual: int, _maxima: int) -> void:
	if atual < _vida_mostrada:
		_susto = 1.0
	_vida_mostrada = atual
	coracoes.queue_redraw()


func _process(dt: float) -> void:
	if sala.estado in [Sala.Estado.CAPA, Sala.Estado.QUARTINHO]:
		return
	if Turno.gorjetas != _gorjetas_mostradas:
		_gorjetas_mostradas = Turno.gorjetas
		gorjetas.text = str(Turno.gorjetas)
	_ate_a_dica -= dt
	if _ate_a_dica <= 0.0:
		_ate_a_dica = 0.1
		dica.text = _dica_atual()
		dica.visible = dica.text != ""
	# Borda vermelha: forte ao apanhar, pulsando com um coração só.
	_susto = maxf(0.0, _susto - dt * 2.2)
	var pulso := 0.0
	if _em_jogo() and Turno.vida == 1:
		pulso = 0.4 + 0.2 * sin(Time.get_ticks_msec() * 0.005)
		coracoes.queue_redraw()
	perigo.modulate.a = maxf(_susto, pulso) * (1.0 if Opcoes.claroes else 0.35)
	# A barra só existe na sala do chefe. Um desenho a mais apaga a última.
	var tem_chefe := Turno.no_chefe() and sala.estado == Sala.Estado.LUTA
	if tem_chefe or _tinha_chefe:
		barra_chefe.queue_redraw()
	_tinha_chefe = tem_chefe


func _ao_conectar_controle(_aparelho: int, conectado: bool) -> void:
	if not conectado and Entrada.no_controle and _em_jogo() and sala.zelador.vida > 0:
		_pausar(true)


func _ao_trocar_aparelho() -> void:
	if grade.is_visible_in_tree():
		_listar_controles()
	elif sala.estado == Sala.Estado.PREPARAR:
		_preparar()


## Lista de teclas na folha de papel, no lugar do texto corrido.
func _listar_controles() -> void:
	texto.visible = false
	grade.visible = true
	_esvaziar(grade)
	for linha: Array in (CONTROLES_CONTROLE if Entrada.no_controle else CONTROLES_TECLADO):
		for i in 2:
			var l := Label.new()
			l.text = _com_botoes(linha[i])
			l.theme_type_variation = &"Folha" if i else &"Tecla"
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i else HORIZONTAL_ALIGNMENT_CENTER
			grade.add_child(l)


## Troca {a}, {rt}... pelo nome do botão no controle em uso.
func _com_botoes(s: String) -> String:
	for b: String in ["a", "b", "x", "y", "rt", "lt", "start"]:
		s = s.replace("{%s}" % b, Entrada.botao(b))
	return s


func _exit_tree() -> void:
	get_tree().paused = false


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed(&"pausar") and _em_jogo() and sala.zelador.vida > 0:
		_pausar(not get_tree().paused)
	elif get_tree().paused and e.is_action_pressed(&"ui_cancel"):
		_pausar(false)
	elif _vendo_atualizacao and e.is_action_pressed(&"ui_cancel"):
		_sair_da_atualizacao()
	elif _vendo_controles and e.is_action_pressed(&"ui_cancel"):
		_capa()


func _notification(o_que: int) -> void:
	# No PC chega um aviso; no Switch, com o botão HOME, só o outro.
	if o_que in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and is_node_ready() and not get_tree().paused and _em_jogo() and sala.zelador.vida > 0:
		_pausar(true)


# --- telas

func _ao_mudar_estado(e: Sala.Estado) -> void:
	get_tree().paused = false
	if quartinho.visible != (e == Sala.Estado.QUARTINHO) and e != Sala.Estado.CAPA:
		_piscar_cortina()
	quartinho.visible = e == Sala.Estado.QUARTINHO
	if capa.visible != (e == Sala.Estado.CAPA):
		_piscar_cortina()
		if e == Sala.Estado.CAPA:
			capa.entrar()
	# No menu, nada disto aparece: as duas imagens de tela cheia ficam por baixo.
	var no_menu := e in [Sala.Estado.CAPA, Sala.Estado.QUARTINHO]
	vinheta.visible = not no_menu
	perigo.visible = not no_menu
	if no_menu:
		_susto = 0.0
		perigo.modulate.a = 0.0
		dica.visible = false
		barra_chefe.queue_redraw()
	_vida_mostrada = Turno.vida
	capa.visible = e == Sala.Estado.CAPA
	topo.visible = e not in [Sala.Estado.CAPA, Sala.Estado.QUARTINHO, Sala.Estado.MEMORANDO]
	painel.visible = e == Sala.Estado.PREPARAR
	cobertura.visible = e not in [Sala.Estado.CAPA, Sala.Estado.PREPARAR, Sala.Estado.LUTA, Sala.Estado.EXPLORAR, Sala.Estado.QUARTINHO]
	premio.visible = e in [Sala.Estado.PREMIO, Sala.Estado.PECA, Sala.Estado.MAQUINA, Sala.Estado.MEMORANDO]
	folha.visible = e == Sala.Estado.FIM or e == Sala.Estado.OCORRENCIA
	gorjetas.visible = not sala.treino
	contador.text = "Treino" if sala.treino else "%s %d/%d" % [Turno.dados_andar().nome, Turno.passo + 1, Turno.run.roteiro.size()]
	_mostrar_melhorias()
	coracoes.queue_redraw()
	# Sala nova: a cortina pisca, como quem passa por uma porta.
	if e in [Sala.Estado.EXPLORAR, Sala.Estado.PREMIO] and not is_same(_sala_mostrada, Turno.sala):
		_sala_mostrada = Turno.sala
		_piscar_cortina()
	if Plataforma.switch:
		pass
	elif _em_jogo():
		Input.set_custom_mouse_cursor(MIRA, Input.CURSOR_ARROW, Vector2(24, 24))
	else:
		Input.set_custom_mouse_cursor(CURSOR, Input.CURSOR_ARROW, Vector2(5, 4))
	match e:
		Sala.Estado.CAPA: _capa()
		Sala.Estado.PREPARAR: _preparar()
		Sala.Estado.PREMIO: _premio()
		Sala.Estado.PECA: _peca()
		Sala.Estado.OCORRENCIA: _ocorrencia()
		Sala.Estado.MAQUINA: _maquina()
		Sala.Estado.FIM: _fim()
		Sala.Estado.QUARTINHO: quartinho.entrar()
		Sala.Estado.MEMORANDO: _memorandos()


func _piscar_cortina() -> void:
	if _tween_cortina:
		_tween_cortina.kill()
	cortina.modulate.a = 1.0
	# Atravessando uma porta, quem abre é o fim da montagem.
	if sala.passando:
		return
	_tween_cortina = create_tween()
	_tween_cortina.tween_property(cortina, "modulate:a", 0.0, 0.45)


func _fechar_cortina(demora: bool) -> void:
	_piscar_cortina()
	_carregando.visible = demora


## Os dois primeiros quadros da sala nova são os mais caros: passam no escuro.
func _abrir_cortina() -> void:
	for i in 2:
		await get_tree().process_frame
	_carregando.visible = false
	if not sala.passando:
		_piscar_cortina()


func _mostrar_melhorias() -> void:
	_esvaziar(melhorias)
	# Na ordem do crachá. As principais levam um ponto por nível.
	var ordem: Array = Turno.ESPACOS.keys()
	var ids := Turno.melhorias.duplicate()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return ordem.find(Turno.melhoria(a).espaco) < ordem.find(Turno.melhoria(b).espaco))
	for id: StringName in ids:
		var i := TextureRect.new()
		i.texture = Acervo.imagem(ICONE % id)
		var lado := minf(34.0, 484.0 / ids.size() - 4.0)
		i.custom_minimum_size = Vector2(lado, lado)
		i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		i.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var n := int(Turno.niveis.get(id, 1)) if Turno.melhoria(id).nivel_maximo() > 1 else 0
		i.draw.connect(func() -> void:
			for k in n:
				i.draw_circle(Vector2(lado / 2.0 + (k - (n - 1) / 2.0) * 9.0, lado + 1.0), 4.5, Traco.TINTA)
				i.draw_circle(Vector2(lado / 2.0 + (k - (n - 1) / 2.0) * 9.0, lado + 1.0), 2.8, Traco.AMARELO))
		melhorias.add_child(i)


func _esvaziar(caixa: Node) -> void:
	for c in caixa.get_children():
		caixa.remove_child(c)
		c.queue_free()


## Folha de papel no centro. Sem corpo, mostra a lista de controles.
func _montar(t: String, corpo: String, acoes: Array) -> void:
	folha.visible = true
	titulo.text = t
	texto.text = corpo
	texto.visible = corpo != ""
	texto.size.y = 250.0
	saidas.visible = false
	ajustes.visible = false
	botoes.visible = true
	grade.visible = false
	if corpo == "":
		_listar_controles()
	_por_botoes(botoes, acoes)
	folha.pivot_offset = folha.size / 2.0
	folha.rotation = -0.05
	folha.scale = Vector2(0.92, 0.92)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(folha, "rotation", -0.008, 0.25)
	tw.tween_property(folha, "scale", Vector2.ONE, 0.25)


func _por_botoes(caixa: BoxContainer, acoes: Array) -> void:
	_esvaziar(caixa)
	for a: Array in acoes:
		var b := Button.new()
		b.text = a[0]
		b.custom_minimum_size = Vector2(280 if caixa == menu_capa else 200, 58)
		if b.text.length() > 16 and caixa == botoes:
			b.custom_minimum_size.x = 270
		if caixa == botoes and acoes.size() > 3:
			# Quatro botões só cabem na folha se encolherem.
			b.custom_minimum_size.x = 142
			b.add_theme_font_size_override(&"font_size", 17)
		b.pressed.connect(a[1])
		caixa.add_child(b)
	_liberar_botoes([caixa])


func _liberar_botoes(caixas: Array) -> void:
	_vez_da_tela += 1
	var vez := _vez_da_tela
	var lista: Array[Button] = []
	for caixa: Node in caixas:
		for b: Button in caixa.get_children():
			if not b.has_meta(&"travado"):
				lista.append(b)
	for b: Button in lista:
		b.disabled = true
		# Um destaque só: o do ponteiro e o do controle são o mesmo.
		b.mouse_entered.connect(func() -> void:
			if not b.disabled:
				b.grab_focus())
	await get_tree().create_timer(ESPERA_DOS_BOTOES, true, false, true).timeout
	if vez != _vez_da_tela:
		return
	for b: Button in lista:
		b.disabled = false
	if not lista.is_empty():
		lista[0].grab_focus()
	for b: Button in lista:
		b.focus_entered.connect(Som.tocar.bind(&"foco"))


func _capa() -> void:
	_vendo_controles = false
	_vendo_atualizacao = false
	if Atualizador.aviso and not _avisou:
		_avisou = true
		menu_capa.visible = false
		cobertura.visible = true
		_montar("Atualização", Atualizador.aviso, [["Fechar o jogo", get_tree().quit], ["Depois", _capa]])
		return
	folha.visible = false
	cobertura.visible = false
	menu_capa.visible = true
	var acoes: Array = [["Jogar", sala.ir_ao_quartinho]]
	var salvo := Turno.lugar_salvo()
	if salvo:
		acoes.push_front(["Continuar", sala.ir_continuar])
	acoes.append_array([["Treinar", sala.ir_treinar], ["Opções", _ver_opcoes], ["Controles", _ver_controles], ["Sair", get_tree().quit]])
	_por_botoes(menu_capa, acoes)


func _ver_opcoes() -> void:
	var na_pausa := get_tree().paused
	_vendo_controles = not na_pausa
	menu_capa.visible = false
	cobertura.visible = true
	var acoes: Array = [["Voltar", _pausar.bind(true) if na_pausa else _capa]]
	# Só pela capa: no meio de uma luta não é hora de trocar o jogo.
	if Atualizador.disponivel() and not na_pausa:
		acoes.append(["Procurar atualização", _ver_atualizacao])
	_montar("Opções", " ", acoes)
	if Plataforma.switch:
		titulo.text = "Opções (versão %s)" % Atualizador.instalada()
	texto.visible = false
	ajustes.visible = true
	_esvaziar(ajustes)
	var linhas: Array = [["Volume geral", &"geral"], ["Música", &"musica"], ["Efeitos", &"efeitos"], ["Tremor da tela", &"tremor"], ["Clarões nas pancadas", &"claroes"]]
	if not Plataforma.switch:
		linhas.append(["Tela cheia (F11)", &"tela_cheia"])
	for linha: Array in linhas:
		ajustes.add_child(LinhaOpcao.criar(linha[0], Opcoes.get(linha[1]), func(v: Variant) -> void: Opcoes.mudar(linha[1], v)))
	ajustes.add_child(LinhaOpcao.criar("Vibração do controle", Entrada.vibracao, func(_v: Variant) -> void: Entrada.alternar_vibracao()))
	if Plataforma.switch:
		for linha: Array in [["Tela mais leve", &"tela_leve"], ["Tochas pintadas (teste)", &"tochas_pintadas"], ["Medidor de quadros", &"medidor"]]:
			ajustes.add_child(LinhaOpcao.criar(linha[0], Plataforma.get(linha[1]), func(v: Variant) -> void: Plataforma.mudar(linha[1], v)))
		# Nove linhas: um pouco mais juntas, para não encostar no botão.
		ajustes.add_theme_constant_override(&"separation", 0)
		for l: LinhaOpcao in ajustes.get_children():
			l.custom_minimum_size.y = 30.0
	_liberar_botoes([ajustes, botoes])


## Uma folha só para a atualização. Quem muda o texto é o Atualizador.
func _ver_atualizacao() -> void:
	_vendo_atualizacao = true
	Atualizador.procurar()


func _sair_da_atualizacao() -> void:
	_vendo_atualizacao = false
	Atualizador.cancelar()
	_ver_opcoes()


func _ao_mudar_atualizacao() -> void:
	if not _vendo_atualizacao:
		return
	if Atualizador.estado == Atualizador.Estado.BAIXANDO and _barra:
		_mostrar_progresso()
		return
	_barra = null
	var sair: Array = ["Voltar", _sair_da_atualizacao]
	var cancelar: Array = ["Cancelar", _sair_da_atualizacao]
	var acoes: Array = [sair]
	match Atualizador.estado:
		Atualizador.Estado.PROCURANDO, Atualizador.Estado.BAIXANDO, Atualizador.Estado.CONFERINDO: acoes = [cancelar]
		Atualizador.Estado.NOVA: acoes = [["Baixar", Atualizador.baixar], ["Agora não", _sair_da_atualizacao]]
		Atualizador.Estado.PRONTO: acoes = [["Fechar o jogo", get_tree().quit], ["Depois", _sair_da_atualizacao]]
		Atualizador.Estado.ERRO: acoes = [["Tentar de novo", Atualizador.procurar], sair]
	_montar("Atualização", Atualizador.mensagem if Atualizador.mensagem else " ", acoes)
	if Atualizador.estado == Atualizador.Estado.BAIXANDO:
		_esvaziar(ajustes)
		ajustes.visible = true
		_barra = Control.new()
		_barra.custom_minimum_size = Vector2(560, 210)
		_barra.draw.connect(_desenhar_progresso)
		ajustes.add_child(_barra)
		_mostrar_progresso()


func _mostrar_progresso() -> void:
	texto.text = "Baixando a versão %s: %d de %d MB.\nNão deixe o console dormir." % [Atualizador.ficha.versao, Atualizador.baixados / 1048576, ceili(Atualizador.ficha.tamanho / 1048576.0)]
	_barra.queue_redraw()


func _desenhar_progresso() -> void:
	var cheios := 20.0 * Atualizador.baixados / float(Atualizador.ficha.tamanho)
	for i in 20:
		Traco.caixa(_barra, Rect2(4 + i * 28, 176, 22, 26), 4, Traco.LARANJA if i < int(cheios) else Color("c9b99a"), 3)


func _ver_controles() -> void:
	_vendo_controles = true
	menu_capa.visible = false
	cobertura.visible = true
	_montar("Controles", "", [["Voltar", _capa]])


func _preparar() -> void:
	var grupos := []
	for g in Turno.grupos_da_sala():
		grupos.append(" ".join(g))
	var conta := _contar(grupos)
	var partes := PackedStringArray()
	for tipo: String in conta:
		var d: DadosHeroi = Acervo.ficha_heroi(tipo)
		partes.append(d.nome if d.chefe else "%d %s" % [conta[tipo], (d.nome if conta[tipo] == 1 else d.plural).to_lower()])
	vem_ai.text = "%s: %s" % [Turno.sala.get("tema", "Chefe do andar"), ", ".join(partes)]
	# Encolhe a letra até a lista caber numa linha.
	var tamanho := 22
	while tamanho > 11 and vem_ai.get_theme_font(&"font").get_string_size(vem_ai.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x > vem_ai.size.x:
		tamanho -= 1
	vem_ai.add_theme_font_size_override(&"font_size", tamanho)
	var volta := ""
	if not Turno.rancorosos.is_empty():
		volta = " E %s volta com rancor." % " e ".join(Turno.rancorosos.map(func(r: Array) -> String: return r[1]))
	if Turno.memorando:
		volta += " Memorando: %s." % Turno.dados_memorando(Turno.memorando).nome.to_lower()
	for risco in Turno.riscos():
		volta += " %s: %s" % [risco.nome, risco.descricao]
	recado.text = "%s%s\nCartão-postal: “%s”" % [_recado(), volta, Turno.dados_andar().postal]
	var letra := 15
	while letra > 12 and recado.get_theme_font(&"font").get_multiline_string_size(recado.text, HORIZONTAL_ALIGNMENT_LEFT, recado.size.x, letra).y > recado.size.y - 14.0:
		letra -= 1
	recado.add_theme_font_size_override(&"font_size", letra)
	(%Abrir as Button).text = ("%s: pronto" % Entrada.botao("y")) if Entrada.no_controle else "Pronto"


func _recado() -> String:
	if not Entrada.no_controle:
		return sala.recado
	return sala.recado.replace("Clique ou arraste", _com_botoes("Use o analógico e {a}"))


func _contar(grupos: Array) -> Dictionary:
	var conta := {}
	for g: String in grupos:
		for tipo in g.split(" ", false):
			conta[tipo] = conta.get(tipo, 0) + 1
	return conta


func _premio() -> void:
	var fonte := sala.fonte_da_oferta
	var nome := "Achados e perdidos"
	var frase := "Os heróis largaram coisas na saída. Fique com uma."
	if fonte == &"inicio":
		nome = "Plantão de hoje"
		frase = "%s. Só estes setores atendem neste turno." % Turno.nomes_dos_setores()
	elif fonte == &"oficina":
		nome = "Oficina"
		frase = "Cabem duas mudanças na arma por turno. Você já fez %d." % Turno.usados(&"oficina")
	elif fonte != &"":
		nome = "Setor: %s" % Turno.setor(fonte).nome
		frase = Turno.setor(fonte).descricao
	elif Turno.nivel_da_oferta > 1:
		frase = "Coisa de chefe: já vem no nível %d." % Turno.nivel_da_oferta
	_mostrar_cartas(nome, frase, sala.opcoes.map(_carta_de_melhoria))
	_acao("Trocar etiquetas (%s)" % (str(Turno.preco(&"troca")) if Turno.preco(&"troca") else "grátis"), sala.trocar_etiquetas, Turno.gorjetas >= Turno.preco(&"troca"))


## Setor na fita, espaço do crachá, nível, e o que ela troca ou completa.
func _carta_de_melhoria(m: DadosMelhoria) -> Button:
	var n := Turno.nivel_se_pegar(m)
	var sai := Turno.substitui(m)
	var par := Turno.abriria(m.id)
	var rodape := ""
	if sai:
		rodape = "Troca: %s" % sai.nome
	elif par:
		rodape = "Abre: %s" % par.nome
	elif Turno.tem(m.id):
		rodape = "Sobe do nível %d" % (n - 1 if Turno.nivel_da_oferta == 1 else int(Turno.niveis.get(m.id, 1)))
	var f := m.duplicate() as DadosMelhoria
	var s := Turno.setor(m.setor)
	f.nome = m.nome + ([""," 2"," 3"][clampi(n - 1, 0, 2)] if m.nivel_maximo() > 1 else "")
	f.categoria = Turno.nome_do_espaco(m.espaco) + (" · " + s.nome if s else "")
	f.descricao = Turno.descrever(m, n)
	var b := _carta(f, sala.escolher_melhoria.bind(m.id), rodape)
	if sai:
		(b.get_child(b.get_child_count() - 1) as Label).add_theme_color_override(&"font_color", Color("b3202e"))
	if s:
		var fita := ColorRect.new()
		fita.color = s.cor
		fita.position = Vector2(60, 226)
		fita.size = Vector2(180, 4)
		fita.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(fita)
		b.move_child(fita, 0)
	return b


## O crachá: tudo o que o Zé carrega, espaço por espaço, e o que ainda cabe.
func _ver_cracha() -> void:
	_montar("Crachá do Zé", " ", [["Voltar", _pausar.bind(true)]])
	texto.visible = false
	ajustes.visible = true
	_esvaziar(ajustes)
	var topo_ := Label.new()
	topo_.text = "De plantão: %s" % Turno.nomes_dos_setores()
	topo_.add_theme_font_size_override(&"font_size", 17)
	topo_.add_theme_color_override(&"font_color", Color("b3202e"))
	ajustes.add_child(topo_)
	for e: StringName in Turno.ESPACOS:
		var ids := Turno.melhorias.filter(func(m: StringName) -> bool: return Turno.melhoria(m).espaco == e)
		var nomes := PackedStringArray()
		for id: StringName in ids:
			var d := Turno.melhoria(id)
			nomes.append(d.nome + (" %d" % int(Turno.niveis.get(id, 1)) if d.nivel_maximo() > 1 else ""))
		var vagas: int = Turno.ESPACOS[e] - ids.size()
		if vagas > 0:
			nomes.append("livre" if vagas == 1 else "%d livres" % vagas)
		var l := Label.new()
		l.text = "%s: %s" % [Turno.nome_do_espaco(e), ", ".join(nomes)]
		if ids.size() == 1 and Turno.ESPACOS[e] == 1:
			l.text += ". " + Turno.descrever(Turno.melhoria(ids[0]), int(Turno.niveis.get(ids[0], 1)))
		l.add_theme_font_size_override(&"font_size", 15)
		l.add_theme_color_override(&"font_color", Traco.TINTA)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(590, 0)
		ajustes.add_child(l)


func _memorandos() -> void:
	_mostrar_cartas("Memorando do chefe", "Uma regra para o turno inteiro. Ruim em cima, bom embaixo.", sala.memorandos.map(func(m: DadosMelhoria) -> Button:
		var b := _base_da_carta(&"Memo", sala.aceitar_memorando.bind(m.id))
		var partes := m.descricao.split("|")
		_por_icone(b, ICONE % ("memo_" + m.id), Rect2(112, 36, 76, 76))
		_por_texto(b, m.nome, &"CartaNome", Rect2(24, 118, 252, 30))
		_por_texto(b, partes[0], &"CartaTexto", Rect2(28, 160, 244, 66)).add_theme_color_override(&"font_color", Color("b3202e"))
		_por_texto(b, partes[1], &"CartaTexto", Rect2(28, 246, 244, 66)).add_theme_color_override(&"font_color", Color("2f6b45"))
		return b))
	_acao("Turno comum", sala.aceitar_memorando.bind(&""))


## Papelzinho que desce quando um feito é cumprido, mesmo no meio da luta.
func _ao_conquistar(f: DadosFeito) -> void:
	(%TextoAviso as Label).text = "Feito: %s!\n+%d vales. Chegou um postal no quartinho." % [f.nome, f.vales]
	Musica.vinheta("feito")
	_descer_aviso()


func _ao_abrir_modelo(d: DadosMartelo) -> void:
	(%TextoAviso as Label).text = "Modelo novo: %s!\nEstá no gancho, no quartinho." % d.nome
	Musica.vinheta("feito")
	_descer_aviso()


func _descer_aviso() -> void:
	aviso.visible = true
	aviso.position.y = -80.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK)
	tw.tween_property(aviso, "position:y", 56.0, 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.2)
	tw.tween_property(aviso, "position:y", -80.0, 0.3).set_ease(Tween.EASE_IN)
	tw.tween_callback(aviso.hide)


func _peca() -> void:
	_mostrar_cartas("Entrega da firma", "Escolha uma peça para a sala. Você decide onde ela fica.", sala.opcoes_peca.map(func(tipo: StringName) -> Button:
		var d: DadosPeca = Acervo.ficha_peca(tipo)
		return _carta(_ficha("peca_" + tipo, "Par de portais" if tipo == &"portal" else d.nome, "Peça", d.descricao[0].to_upper() + d.descricao.substr(1) + "."), sala.escolher_peca.bind(tipo))))


func _ficha(id: String, nome: String, categoria: String, descricao: String) -> DadosMelhoria:
	var m := DadosMelhoria.new()
	m.id = StringName(id)
	m.nome = nome
	m.categoria = categoria
	m.descricao = descricao
	return m


func _maquina() -> void:
	var lista: Array = []
	for id: StringName in [&"cafe", &"reforma", &"surpresa"]:
		var item := Turno.item(id)
		var m := _ficha("loja_" + id, item.nome, "%d gorjetas" % Turno.preco(id), item.descricao)
		if id == &"reforma" and sala.peca_da_maquina:
			m.id = StringName("peca_" + sala.peca_da_maquina)
			m.nome = "Reformar " + Acervo.ficha_peca(sala.peca_da_maquina).nome.to_lower()
			m.descricao = "Mais alcance, mais força e recarga mais rápida."
		var trava := sala.impedimento(id)
		var c := _carta(m, sala.comprar.bind(id), trava)
		if trava:
			c.set_meta(&"travado", true)
			c.disabled = true
			c.modulate = Color(0.62, 0.58, 0.66)
		lista.append(c)
	_mostrar_cartas("Máquina da copa", sala.compra_feita if sala.compra_feita else "Aceita gorjeta. Não dá troco nem conselho.", lista, sala.compra_feita == "")
	_acao("Voltar", sala.fechar_maquina)


func _ocorrencia() -> void:
	var o := sala.ocorrencia
	_montar(o.titulo, o.texto, [])
	botoes.visible = false
	texto.size.y = 110.0
	saidas.visible = true
	_esvaziar(saidas)
	for i in o.rotulos.size():
		var b := Button.new()
		b.text = "%s  (%s)" % [o.rotulos[i], _explicar(o.efeitos[i])]
		b.add_theme_font_size_override(&"font_size", 16)
		b.custom_minimum_size = Vector2(590, 58)
		b.pressed.connect(sala.resolver_ocorrencia.bind(i))
		if not sala.pode_escolher(o.efeitos[i]):
			b.set_meta(&"travado", true)
			b.disabled = true
		saidas.add_child(b)
	_liberar_botoes([saidas])


## Os efeitos de uma saída, por extenso: nada fica escondido.
func _explicar(efeitos: String) -> String:
	var partes := PackedStringArray()
	for e in efeitos.split(" ", false):
		var p := e.split(":")
		var n := int(p[1])
		match p[0]:
			"vida": partes.append("%+d %s" % [n, "coração" if absi(n) == 1 else "corações"])
			"gorjeta": partes.append("%+d gorjetas" % n)
			"melhoria": partes.append("+%d %s" % [n, "melhoria" if n == 1 else "melhorias"])
			"peca": partes.append("+1 peça")
			"reforma": partes.append("+1 reforma")
			"perde_peca": partes.append("perde uma peça")
			"perde_melhoria": partes.append("perde uma melhoria")
			_:
				var risco := Turno.condicao(StringName(p[0]))
				if risco:
					partes.append("na próxima: %s" % risco.nome.to_lower())
				else:
					var d: DadosHeroi = Acervo.ficha_heroi(p[0])
					partes.append("na próxima: +%d %s" % [n, (d.nome if n == 1 else d.plural).to_lower()])
	return ", ".join(partes)


## Três cartas penduradas, com título e uma fileira de ações embaixo.
func _mostrar_cartas(nome: String, frase: String, lista: Array, balancar := true) -> void:
	(%Nome as Label).text = nome
	(%Frase as Label).text = frase
	_esvaziar(cartas)
	_esvaziar(acoes_premio)
	for i in lista.size():
		var c: Button = lista[i]
		cartas.add_child(c)
		c.pivot_offset = Vector2(150, 0)
		if not balancar:
			continue
		# Caem penduradas no barbante, uma depois da outra.
		var cor := c.modulate
		c.rotation = 0.5 if i % 2 else -0.5
		c.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(i * 0.09)
		tw.tween_property(c, "modulate", cor, 0.08)
		tw.parallel().tween_property(c, "rotation", (i - 1) * 0.02, 0.75).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_liberar_botoes([cartas, acoes_premio])


## Botão embaixo das cartas.
func _acao(rotulo: String, f: Callable, pode := true) -> void:
	var b := Button.new()
	b.text = rotulo
	b.custom_minimum_size = Vector2(300, 58)
	b.pressed.connect(f)
	if not pode:
		b.set_meta(&"travado", true)
		b.disabled = true
	acoes_premio.add_child(b)
	_liberar_botoes([cartas, acoes_premio])


func _base_da_carta(estilo: StringName, f: Callable) -> Button:
	var b := Button.new()
	b.theme_type_variation = estilo
	b.custom_minimum_size = Vector2(300, 350)
	b.pressed.connect(f)
	b.focus_entered.connect(func() -> void: create_tween().tween_property(b, "scale", Vector2(1.07, 1.07), 0.09))
	b.focus_exited.connect(func() -> void: create_tween().tween_property(b, "scale", Vector2.ONE, 0.09))
	return b


func _por_icone(b: Control, caminho: String, r: Rect2) -> void:
	var i := TextureRect.new()
	i.texture = Acervo.imagem(caminho)
	# O modo vem antes do tamanho, senão o tamanho da textura prevalece.
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.position = r.position
	i.size = r.size
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(i)


func _por_texto(b: Control, t: String, estilo: StringName, r: Rect2) -> Label:
	var l := Label.new()
	l.text = t
	l.theme_type_variation = estilo
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = r.position
	l.size = r.size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Nome comprido encolhe até caber numa linha.
	if estilo == &"CartaNome":
		var tamanho := 22
		while tamanho > 13 and l.get_theme_font(&"font", estilo).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x > r.size.x:
			tamanho -= 1
		l.add_theme_font_size_override(&"font_size", tamanho)
	b.add_child(l)
	return l


func _carta(m: DadosMelhoria, f: Callable, rodape := "") -> Button:
	var b := _base_da_carta(&"Carta", f)
	_por_icone(b, ICONE % m.id, Rect2(106, 78, 88, 88))
	_por_texto(b, m.nome, &"CartaNome", Rect2(30, 177, 240, 30))
	_por_texto(b, m.categoria, &"CartaTipo", Rect2(32, 206, 236, 20))
	_por_texto(b, m.descricao, &"CartaTexto", Rect2(32, 229, 236, 70))
	if rodape:
		_por_texto(b, rodape, &"CartaTipo", Rect2(24, 297, 252, 22))
	return b


func _fim() -> void:
	if sala.treino:
		_montar("Fim do treino", "Você expulsou %d guerreiros antes de cair." % Turno.expulsos, [["Treinar de novo", sala.ir_treinar], ["Voltar à capa", sala.mostrar_capa]])
		return
	var abre := "Sir Galante saiu pela porta dos fundos, despenteado. O piso ainda está um brinco." if sala.venceu else "Você caiu em: %s, sala %d. Os heróis levaram até o papel higiênico." % [Turno.dados_andar().nome, Turno.passo + 1]
	var s := int(Turno.tempo)
	var recebe := PackedStringArray()
	var total := 0
	for linha: Array in sala.extrato:
		recebe.append("%s: %d" % linha)
		total += linha[1]
	var novos := Turno.feitos_novos.size()
	var numeros := "\n\nSalas limpas: %d\nHeróis expulsos: %d, sendo %d por armadilha, fogo ou parede\nMelhor sequência: %d acertos\nTempo de luta: %d:%02d" % [Turno.salas_vencidas, Turno.expulsos, Turno.por_armadilha, Turno.melhor_combo, s / 60, s % 60]
	numeros += "\n\nVales: +%d (%s)" % [total, ", ".join(recebe)] if total else "\n\nSem vales desta vez."
	if novos:
		numeros += "\n%s" % ("Um feito novo! O postal está no quartinho." if novos == 1 else "%d feitos novos! Os postais estão no quartinho." % novos)
	_montar("Expediente encerrado" if sala.venceu else "Justa causa", abre + numeros, [["Outro turno", sala.bater_o_ponto], ["Quartinho", sala.ir_ao_quartinho], ["Capa", sala.mostrar_capa]])


func _pausar(sim: bool) -> void:
	get_tree().paused = sim
	cobertura.visible = sim
	folha.visible = sim
	if sim:
		sala.zelador.carregando = false
		_montar("Pausa para o café", "", [["Continuar", _pausar.bind(false)], ["Crachá", _ver_cracha], ["Opções", _ver_opcoes], ["Abandonar", sala.mostrar_capa]])


func _dica_atual() -> String:
	if not _em_jogo() or sala.zelador.vida <= 0:
		return ""
	if sala.treino:
		return _com_botoes("Direcional para cima e para baixo: quantos guerreiros (%d)   |   {start}: pausar" % sala.treino_guerreiros) if Entrada.no_controle else "1 a 4: quantos guerreiros entram   |   Esc: pausar"
	if sala.estado == Sala.Estado.EXPLORAR:
		if sala.luta_pendente:
			return _com_botoes("{y}: arrumar as peças   |   ande para começar") if Entrada.no_controle else "Enter ou Tab: arrumar as peças   |   ande para começar"
		if Turno.salas_vencidas <= 1 and Turno.passo == 0 and Turno.andar == 0:
			return "Pegue o prêmio" if get_tree().get_node_count_in_group(&"premios") else "Escolha uma porta: chegue perto para ver o que há do outro lado"
		return ""
	if Turno.salas_vencidas > 0 or Turno.tempo > 45.0 or Turno.no_chefe():
		return ""
	return _dica_da_arma()


func _dica_da_arma() -> String:
	match String(sala.zelador.arma.dados.familia):
		"rodo":
			return _com_botoes("{rt}: golpear, e de novo quando o anel ficar laranja   |   {lt}: gastar o balde") if Entrada.no_controle else "Clique: golpear, e de novo quando o anel ficar laranja   |   Clique direito ou E: gastar o balde"
		"pregadora":
			return _com_botoes("Segure {rt}: cravar pregos   |   {lt}, de perto: marretada que enterra todos") if Entrada.no_controle else "Segure o clique: cravar pregos   |   Clique direito ou E, de perto: marretada que enterra todos"
		"desentupidor":
			return _com_botoes("{rt}: grudar, e de novo para arremessar   |   {lt}: puxar você até lá") if Entrada.no_controle else "Clique: grudar, e de novo para arremessar   |   Clique direito ou E: puxar você até lá"
	if sala.martelo.estado == Martelo.Estado.CHAO:
		return _com_botoes("{lt}: chamar o martelo de volta") if Entrada.no_controle else "Clique direito ou E: chamar o martelo de volta"
	if sala.martelo.na_mao() and Turno.expulsos == 0:
		return _com_botoes("Segure e solte {rt} para arremessar") if Entrada.no_controle else "Segure e solte o clique esquerdo para arremessar"
	if Turno.tempo > 9.0:
		return "O guerreiro apara de frente: acerte na volta do martelo"
	return ""


# --- desenhos

func _desenhar_coracoes() -> void:
	for i in Turno.vida_maxima:
		var cheio := i < Turno.vida
		var t := 34.0
		if cheio and Turno.vida == 1:
			t += 4.0 * absf(sin(Time.get_ticks_msec() * 0.006))
		var centro := Vector2(17 + i * 33, 17)
		coracoes.draw_texture_rect(CORACAO if cheio else CORACAO_VAZIO, Rect2(centro - Vector2(t, t) / 2.0, Vector2(t, t)), false)


func _desenhar_barra() -> void:
	if sala.estado != Sala.Estado.LUTA:
		return
	for h: Heroi in Heroi.todos:
		if h.dados.chefe:
			var k := clampf(h.vida / h.vida_maxima, 0.0, 1.0)
			Traco.caixa(barra_chefe, Rect2(0, 0, 520, 20), 6, Color("3a2440"), 4)
			if k > 0.02:
				Traco.caixa(barra_chefe, Rect2(3, 3, 514 * k, 14), 4, Color("f2b430"), 0)
			for fase: float in h.fases():
				barra_chefe.draw_line(Vector2(520 * fase, 2), Vector2(520 * fase, 18), Traco.TINTA, 3)
			var f := contador.get_theme_font(&"font")
			barra_chefe.draw_string_outline(f, Vector2(0, 16), h.dados.nome, HORIZONTAL_ALIGNMENT_CENTER, 520, 16, 8, Traco.TINTA)
			barra_chefe.draw_string(f, Vector2(0, 16), h.dados.nome, HORIZONTAL_ALIGNMENT_CENTER, 520, 16, Traco.PLACA)
