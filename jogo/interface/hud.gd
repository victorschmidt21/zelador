extends CanvasLayer
## Tudo o que fica por cima do jogo: corações, preparação, capa, prêmio,
## pausa e fim. A disposição está em hud.tscn e o visual, em tema.tres.

const CONTROLES_TECLADO := [["W A S D", "andar"], ["Clique esquerdo", "arremessar; segure para carregar"], ["Clique direito ou E", "chamar o martelo de volta"], ["Clique esquerdo sem martelo", "vassourada, que rebate flechas"], ["Espaço", "esquivar"], ["Esc", "pausar"]]
const CONTROLES_CONTROLE := [["Analógico esquerdo", "andar"], ["Analógico direito", "mirar"], ["{rt}", "arremessar; segure para carregar"], ["{lt}", "chamar o martelo de volta"], ["{rt} sem martelo", "vassourada, que rebate flechas"], ["{a}", "esquivar"], ["{start}", "pausar"]]
const ICONE := "res://arte/ui/icone_%s.png"
const ICONE_HEROI := "res://arte/ui/heroi_%s.png"
const CORACAO: Texture2D = preload("res://arte/ui/coracao.png")
const CORACAO_VAZIO: Texture2D = preload("res://arte/ui/coracao_vazio.png")
const CURSOR: Texture2D = preload("res://arte/ui/cursor.png")
const MIRA: Texture2D = preload("res://arte/ui/mira.png")
## Botões de menu ignoram apertos logo que a tela aparece: quem estava
## esquivando no fim da luta não escolhe uma melhoria sem querer.
const ESPERA_DOS_BOTOES := 0.45

var _vez_da_tela := 0
var _vendo_controles := false
var _susto := 0.0
var _vida_mostrada := 0

@onready var sala: Sala = get_parent()
@onready var perigo: TextureRect = %Perigo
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
	(%Maquina as Button).pressed.connect(sala.abrir_maquina)
	sala.estado_mudou.connect(_ao_mudar_estado)
	Perfil.conquistou.connect(_ao_conquistar)
	Entrada.mudou.connect(_ao_trocar_aparelho)
	Input.joy_connection_changed.connect(_ao_conectar_controle)
	await sala.ready
	capa.entrar()
	_piscar_cortina()
	sala.zelador.vida_mudou.connect(_ao_mudar_vida)


func _ao_mudar_vida(atual: int, _maxima: int) -> void:
	if atual < _vida_mostrada:
		_susto = 1.0
	_vida_mostrada = atual
	coracoes.queue_redraw()


func _process(dt: float) -> void:
	gorjetas.text = str(Turno.gorjetas)
	dica.text = _dica_atual()
	dica.visible = dica.text != ""
	# Borda vermelha: forte ao apanhar, pulsando com um coração só.
	_susto = maxf(0.0, _susto - dt * 2.2)
	var pulso := 0.0
	if sala.estado == Sala.Estado.LUTA and Turno.vida == 1:
		pulso = 0.4 + 0.2 * sin(Time.get_ticks_msec() * 0.005)
		coracoes.queue_redraw()
	perigo.modulate.a = maxf(_susto, pulso) * (1.0 if Opcoes.claroes else 0.35)
	barra_chefe.queue_redraw()


func _ao_conectar_controle(_aparelho: int, conectado: bool) -> void:
	if not conectado and Entrada.no_controle and sala.estado == Sala.Estado.LUTA and sala.zelador.vida > 0:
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
	if e.is_action_pressed(&"pausar") and sala.estado == Sala.Estado.LUTA and sala.zelador.vida > 0:
		_pausar(not get_tree().paused)
	elif get_tree().paused and e.is_action_pressed(&"ui_cancel"):
		_pausar(false)
	elif _vendo_controles and e.is_action_pressed(&"ui_cancel"):
		_capa()


func _notification(o_que: int) -> void:
	if o_que == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and sala.estado == Sala.Estado.LUTA and sala.zelador.vida > 0:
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
	_vida_mostrada = Turno.vida
	capa.visible = e == Sala.Estado.CAPA
	topo.visible = e not in [Sala.Estado.CAPA, Sala.Estado.QUARTINHO, Sala.Estado.MEMORANDO]
	painel.visible = e == Sala.Estado.PREPARAR
	cobertura.visible = e not in [Sala.Estado.CAPA, Sala.Estado.PREPARAR, Sala.Estado.LUTA, Sala.Estado.QUARTINHO]
	premio.visible = e in [Sala.Estado.PREMIO, Sala.Estado.PECA, Sala.Estado.MURAL, Sala.Estado.MAQUINA, Sala.Estado.MEMORANDO]
	folha.visible = e == Sala.Estado.FIM or e == Sala.Estado.OCORRENCIA
	gorjetas.visible = not sala.treino
	contador.text = "Treino" if sala.treino else "Invasão %d de %d" % [Turno.invasao + 1, Turno.total_invasoes()]
	_mostrar_melhorias()
	coracoes.queue_redraw()
	if e == Sala.Estado.LUTA:
		Input.set_custom_mouse_cursor(MIRA, Input.CURSOR_ARROW, Vector2(24, 24))
	else:
		Input.set_custom_mouse_cursor(CURSOR, Input.CURSOR_ARROW, Vector2(5, 4))
	match e:
		Sala.Estado.CAPA: _capa()
		Sala.Estado.PREPARAR: _preparar()
		Sala.Estado.PREMIO: _premio()
		Sala.Estado.PECA: _peca()
		Sala.Estado.OCORRENCIA: _ocorrencia()
		Sala.Estado.MURAL: _mural()
		Sala.Estado.MAQUINA: _maquina()
		Sala.Estado.FIM: _fim()
		Sala.Estado.QUARTINHO: quartinho.entrar()
		Sala.Estado.MEMORANDO: _memorandos()


func _piscar_cortina() -> void:
	cortina.modulate.a = 1.0
	create_tween().tween_property(cortina, "modulate:a", 0.0, 0.45)


func _mostrar_melhorias() -> void:
	_esvaziar(melhorias)
	for id in Turno.melhorias:
		var i := TextureRect.new()
		i.texture = load(ICONE % id)
		# Com muitas melhorias, os ícones encolhem para caber na faixa.
		var lado := minf(34.0, 484.0 / Turno.melhorias.size() - 4.0)
		i.custom_minimum_size = Vector2(lado, lado)
		i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		i.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	folha.visible = false
	cobertura.visible = false
	menu_capa.visible = true
	var acoes: Array = [["Jogar", sala.ir_ao_quartinho]]
	var salva := Turno.invasao_salva()
	if salva >= 0:
		acoes.push_front(["Continuar (invasão %d)" % (salva + 1), sala.continuar])
	acoes.append_array([["Treinar", sala.treinar], ["Opções", _ver_opcoes], ["Controles", _ver_controles], ["Sair", get_tree().quit]])
	_por_botoes(menu_capa, acoes)


func _ver_opcoes() -> void:
	var na_pausa := get_tree().paused
	_vendo_controles = not na_pausa
	menu_capa.visible = false
	cobertura.visible = true
	_montar("Opções", " ", [["Voltar", _pausar.bind(true) if na_pausa else _capa]])
	texto.visible = false
	ajustes.visible = true
	_esvaziar(ajustes)
	for linha: Array in [["Volume geral", &"geral"], ["Música", &"musica"], ["Efeitos", &"efeitos"], ["Tremor da tela", &"tremor"], ["Clarões nas pancadas", &"claroes"], ["Tela cheia (F11)", &"tela_cheia"]]:
		ajustes.add_child(LinhaOpcao.criar(linha[0], Opcoes.get(linha[1]), func(v: Variant) -> void: Opcoes.mudar(linha[1], v)))
	ajustes.add_child(LinhaOpcao.criar("Vibração do controle", Entrada.vibracao, func(_v: Variant) -> void: Entrada.alternar_vibracao()))
	_liberar_botoes([ajustes, botoes])


func _ver_controles() -> void:
	_vendo_controles = true
	menu_capa.visible = false
	cobertura.visible = true
	_montar("Controles", "", [["Voltar", _capa]])


func _preparar() -> void:
	var conta := {}
	var inv := Turno.invasao_atual()
	conta = _contar(inv.grupos)
	var partes := PackedStringArray()
	for tipo: String in conta:
		var d: DadosHeroi = load("res://dados/herois/%s.tres" % tipo)
		partes.append(d.nome if d.chefe else "%d %s" % [conta[tipo], (d.nome if conta[tipo] == 1 else d.plural).to_lower()])
	vem_ai.text = "%s: %s" % [inv.nome, ", ".join(partes)]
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
	recado.text = "%s%s\nCartão-postal: “%s”" % [_recado(), volta, Turno.run.cartoes[Turno.invasao]]
	var letra := 15
	while letra > 12 and recado.get_theme_font(&"font").get_multiline_string_size(recado.text, HORIZONTAL_ALIGNMENT_LEFT, recado.size.x, letra).y > recado.size.y - 14.0:
		letra -= 1
	recado.add_theme_font_size_override(&"font_size", letra)
	(%Abrir as Button).text = ("%s: abrir" % Entrada.botao("y")) if Entrada.no_controle else "Abrir a porta"
	(%Maquina as Button).visible = Turno.memorando != &"estoque"
	(%Maquina as Button).text = ("%s: máquina" % Entrada.botao("x")) if Entrada.no_controle else "Máquina"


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
	var comeco := Turno.invasao == 0
	_mostrar_cartas("Caderno de ideias" if comeco else "Achados e perdidos", "Uma ideia para começar o turno." if comeco else "Os heróis largaram coisas na saída. Fique com uma.", sala.opcoes.map(func(m: DadosMelhoria) -> Button:
		var par := Turno.abriria(m.id)
		return _carta(m, sala.escolher_melhoria.bind(m.id), "Combina: %s" % par.nome if par else "")))
	_acao("Trocar etiquetas (%s)" % (str(Turno.preco(&"troca")) if Turno.preco(&"troca") else "grátis"), sala.trocar_etiquetas, Turno.gorjetas >= Turno.preco(&"troca"))


func _memorandos() -> void:
	_mostrar_cartas("Memorando do chefe", "Uma regra para o turno inteiro. Ruim em cima, bom embaixo.", sala.memorandos.map(func(m: DadosMelhoria) -> Button:
		var b := _base_da_carta(&"Memo", sala.escolher_memorando.bind(m.id))
		var partes := m.descricao.split("|")
		_por_icone(b, ICONE % ("memo_" + m.id), Rect2(112, 36, 76, 76))
		_por_texto(b, m.nome, &"CartaNome", Rect2(24, 118, 252, 30))
		_por_texto(b, partes[0], &"CartaTexto", Rect2(28, 160, 244, 66)).add_theme_color_override(&"font_color", Color("b3202e"))
		_por_texto(b, partes[1], &"CartaTexto", Rect2(28, 246, 244, 66)).add_theme_color_override(&"font_color", Color("2f6b45"))
		return b))
	_acao("Turno comum", sala.escolher_memorando.bind(&""))


## Papelzinho que desce quando um feito é cumprido, mesmo no meio da luta.
func _ao_conquistar(f: DadosFeito) -> void:
	(%TextoAviso as Label).text = "Feito: %s!\n+%d vales. Chegou um postal no quartinho." % [f.nome, f.vales]
	Musica.vinheta("feito")
	aviso.visible = true
	aviso.position.y = -80.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK)
	tw.tween_property(aviso, "position:y", 56.0, 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.2)
	tw.tween_property(aviso, "position:y", -80.0, 0.3).set_ease(Tween.EASE_IN)
	tw.tween_callback(aviso.hide)


func _peca() -> void:
	_mostrar_cartas("Entrega da firma", "Escolha uma peça para a sala. Você decide onde ela fica.", sala.opcoes_peca.map(func(tipo: StringName) -> Button:
		var d: DadosPeca = load("res://dados/pecas/%s.tres" % tipo)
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
			m.nome = "Reformar " + (load("res://dados/pecas/%s.tres" % sala.peca_da_maquina) as DadosPeca).nome.to_lower()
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


func _mural() -> void:
	_mostrar_cartas("Mural de avisos", "Quem vem na próxima? Mais risco, melhor prêmio.", range(sala.avisos.size()).map(func(i: int) -> Button: return _aviso(sala.avisos[i], sala.escolher_aviso.bind(i))))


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
					var d: DadosHeroi = load("res://dados/herois/%s.tres" % p[0])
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
	i.texture = load(caminho)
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


## Folha do mural: a turma, o risco e o prêmio, tudo à vista.
func _aviso(a: Dictionary, f: Callable) -> Button:
	var b := _base_da_carta(&"Aviso", f)
	_por_texto(b, a.tema, &"CartaNome", Rect2(22, 34, 256, 30))
	_por_texto(b, a.frase, &"CartaTexto", Rect2(26, 62, 248, 44)).add_theme_font_size_override(&"font_size", 14)
	var conta := _contar(a.grupos)
	var largura := minf(62.0, 252.0 / conta.size())
	var x := 150.0 - largura * conta.size() / 2.0
	for tipo: String in conta:
		_por_icone(b, ICONE_HEROI % tipo, Rect2(x, 102, largura, 62))
		_por_texto(b, "%d×" % conta[tipo], &"CartaNome", Rect2(x, 161, largura, 24)).add_theme_font_size_override(&"font_size", 17)
		x += largura
	var risco := Turno.condicao(StringName(a.condicao))
	_por_texto(b, "Risco: " + risco.nome if risco else "Sem risco extra", &"CartaTipo", Rect2(20, 194, 260, 20)).add_theme_color_override(&"font_color", Color("b3202e") if risco else Color("3d6b45"))
	_por_texto(b, risco.descricao if risco else "Só a turma mesmo.", &"CartaTexto", Rect2(24, 212, 252, 42)).add_theme_font_size_override(&"font_size", 14)
	var n: int = a.bonus.size()
	for i in n:
		var premio := Turno.bonus(StringName(a.bonus[i]))
		var y := 262.0 + i * 36.0 + (18.0 if n == 1 else 0.0)
		_por_icone(b, ICONE % ("bonus_" + premio.id), Rect2(40, y, 36, 36))
		var l := _por_texto(b, premio.nome, &"CartaNome", Rect2(82, y + 4, 180, 28))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.add_theme_font_size_override(&"font_size", 17)
	return b


func _fim() -> void:
	if sala.treino:
		_montar("Fim do treino", "Você expulsou %d guerreiros antes de cair." % Turno.expulsos, [["Treinar de novo", sala.treinar], ["Voltar à capa", sala.mostrar_capa]])
		return
	var abre := "Sir Galante saiu pela porta dos fundos, despenteado. O piso ainda está um brinco." if sala.venceu else "Você caiu na invasão %d. Os heróis levaram até o papel higiênico." % (Turno.invasao + 1)
	var s := int(Turno.tempo)
	var recebe := PackedStringArray()
	var total := 0
	for linha: Array in sala.extrato:
		recebe.append("%s: %d" % linha)
		total += linha[1]
	var novos := Turno.feitos_novos.size()
	var numeros := "\n\nHeróis expulsos: %d, sendo %d por armadilha, fogo ou parede\nMelhor arremesso: %d acertos\nTempo de luta: %d:%02d" % [Turno.expulsos, Turno.por_armadilha, Turno.melhor_combo, s / 60, s % 60]
	numeros += "\n\nVales: +%d (%s)" % [total, ", ".join(recebe)] if total else "\n\nSem vales desta vez."
	if novos:
		numeros += "\n%s" % ("Um feito novo! O postal está no quartinho." if novos == 1 else "%d feitos novos! Os postais estão no quartinho." % novos)
	_montar("Expediente encerrado" if sala.venceu else "Justa causa", abre + numeros, [["Outro turno", sala.comecar_turno], ["Quartinho", sala.ir_ao_quartinho], ["Capa", sala.mostrar_capa]])


func _pausar(sim: bool) -> void:
	get_tree().paused = sim
	cobertura.visible = sim
	folha.visible = sim
	if sim:
		sala.zelador.carregando = false
		_montar("Pausa para o café", "", [["Continuar", _pausar.bind(false)], ["Opções", _ver_opcoes], ["Abandonar", sala.mostrar_capa]])


func _dica_atual() -> String:
	if sala.estado != Sala.Estado.LUTA or sala.zelador.vida <= 0:
		return ""
	if sala.treino:
		return _com_botoes("Direcional para cima e para baixo: quantos guerreiros (%d)   |   {start}: pausar" % sala.treino_guerreiros) if Entrada.no_controle else "1 a 4: quantos guerreiros entram   |   Esc: pausar"
	if Turno.invasao > 0 or Turno.tempo > 45.0:
		return ""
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
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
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
