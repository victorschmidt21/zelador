class_name Quartinho
extends Control
## O quartinho do Zé, entre um turno e outro. Cada objeto é um botão: móveis
## para conquistar, martelos para escolher, o mural de postais, a placa de
## periculosidade e a porta. O papel de baixo explica o que está em foco.

const PASTA := "res://arte/quarto/%s.png"
const MOVEIS := {
	&"cama": Rect2(40, 370, 270, 194), &"cafeteira": Rect2(318, 336, 132, 184), &"radio": Rect2(606, 296, 120, 98),
	&"caixa": Rect2(716, 446, 120, 108), &"ideias": Rect2(842, 318, 132, 216), &"gato": Rect2(610, 462, 134, 98),
}
const PORTA := Rect2(1000, 84, 184, 342)
const MURAL := Rect2(506, 96, 232, 184)
const PLACA := Rect2(780, 104, 170, 160)
## As cinco primeiras são martelos; as outras três armas têm um gancho por
## família, e apertar de novo troca o modelo.
const GANCHOS := 8
const TROFEU := Rect2(737, 222, 60, 82)
const ZE := Vector2(520, 520)
const ESCURO := Color(0.09, 0.05, 0.13, 0.62)

const FALAS_ALGOZ := {
	"guerreiro": "Escudo na frente, Zé. Bata por trás. Quantas vezes?",
	"ladino": "O ladino levou meu relógio. Era de parede.",
	"cleriga": "Perdi para alguém que cura. Que semana.",
	"arqueira": "Tirei três flechas do uniforme. Uma era do almoço.",
	"bardo": "O pior é que a música não sai da cabeça.",
	"mago": "Quem mexeu no meu pilar?",
	"paladino": "Bolha se estoura com vassoura. Anotado.",
	"turista": "Perdi para um turista. Ele tirou foto.",
	"alquimista": "A bota derreteu. Era a bota nova.",
	"brunilda": "Ela gira. Quando para de girar, é a minha vez.",
	"flambado": "O chef disse que eu estava cru.",
	"fiscal": "Ela multou até a minha sombra.",
	"galante": "Ele penteou o cabelo antes de me acertar. Antes!",
	"raio": "Troquei a goteira por um para-raios. Era eu.",
}
const FALAS_VITORIA: Array[String] = ["Piso limpo, heróis fora. Hoje eu durmo.", "O chefe nem vai ficar sabendo. Melhor assim.", "Ganhei. Alguém avisa a minha coluna."]
const FALAS: Array[String] = ["O quartinho é pequeno, mas o aluguel é zero.", "Se o chefe perguntar, eu estava trabalhando.", "Aquela placa ali não é enfeite.", "Um dia eu tiro férias. Um dia."]

var _ze := Boneco.new(&"zelador")
var _focado: Button = null
var _fala := ""
var _tempo_fala := 0.0
var _agrado := 0.0
var _ganchos: Array[Dictionary] = []
var _vivo := Node2D.new()
var _etiquetas := Node2D.new()
## Contorno laranja do que está em foco. Laranja é a cor de escolha do jogo.
var _moldura := Panel.new()
var _miolo := Panel.new()
var _molduras: Array[StyleBoxFlat] = [_estilo_da_moldura(Traco.LARANJA, 7), _estilo_da_moldura(Traco.LARANJA, 7, Color(1.0, 0.92, 0.72, 0.55))]
var _desde_o_desenho := 0.0
var _fonte: Font

## Imagens dos móveis e postais, prontas desde a abertura do jogo.
static var _artes: Dictionary[String, Texture2D] = {}

@onready var sala: Sala = owner.get_parent() if owner else null
@onready var objetos: Control = %Objetos
@onready var desenho: Node2D = %Desenho
@onready var titulo: Label = %TituloObjeto
@onready var texto: Label = %TextoObjeto
@onready var acao: Label = %AcaoObjeto
@onready var vales: Label = %Vales
@onready var balao: Control = %Balao
@onready var fala: Label = %Fala
@onready var album: Control = %Album
@onready var grade: GridContainer = %GradePostais
@onready var postal_nome: Label = %PostalNome
@onready var postal_texto: Label = %PostalTexto


func _ready() -> void:
	_fonte = titulo.get_theme_font(&"font")
	desenho.draw.connect(_desenhar_parado)
	_vivo.draw.connect(_desenhar_vivo)
	_etiquetas.draw.connect(_desenhar_etiquetas)
	_moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_moldura.add_theme_stylebox_override(&"panel", _estilo_da_moldura(Traco.TINTA, 13))
	_moldura.visible = false
	_moldura.show_behind_parent = true
	_miolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miolo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	_moldura.add_child(_miolo)
	desenho.add_child(_vivo)
	desenho.add_child(_etiquetas)
	desenho.add_child(_moldura)
	for nome: String in ["mural", "perigo", "trofeu", "porta", "postal_vazio"] + MOVEIS.keys() + Perfil.lista_de_feitos().map(func(f: DadosFeito) -> String: return "postal_" + f.id):
		_arte(nome)
	(%Capa2 as Button).pressed.connect(func() -> void: sala.mostrar_capa())
	(%FecharAlbum as Button).pressed.connect(fechar_album)


static func _arte(nome: String) -> Texture2D:
	if not _artes.has(nome):
		_artes[nome] = load(PASTA % nome)
	return _artes[nome]


## Laranja entre duas linhas escuras: aparece no painel de madeira e na parede.
func _estilo_da_moldura(cor: Color, linha: int, fundo := Color.TRANSPARENT) -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = fundo
	e.draw_center = fundo.a > 0.0
	e.border_color = cor
	e.set_border_width_all(linha)
	e.set_corner_radius_all(14)
	return e


func entrar() -> void:
	album.visible = false
	_montar()
	_falar(_escolher_fala())
	_liberar_depois()


## Como nos outros menus, os primeiros instantes ignoram apertos.
func _liberar_depois() -> void:
	for b: Button in objetos.get_children():
		b.disabled = true
	await get_tree().create_timer(0.45, true, false, true).timeout
	if not visible or album.visible:
		return
	for b: Button in objetos.get_children():
		b.disabled = false
	_focar("porta")


func _focar(nome: String) -> void:
	var b := objetos.get_node_or_null(nome) as Button
	if b:
		b.grab_focus()


func _montar() -> void:
	for c in objetos.get_children():
		objetos.remove_child(c)
		c.queue_free()
	_objeto("mural", MURAL, "mural", abrir_album)
	_objeto("placa", PLACA, "perigo", _trocar_nivel)
	if &"perigo" in Perfil.feitos:
		_objeto("trofeu", TROFEU, "trofeu", _falar.bind("Funcionário do mês. De todos os meses."))
	_objeto("porta", PORTA, "porta", func() -> void: sala.bater_o_ponto())
	for id: StringName in MOVEIS:
		var b := _objeto(id, MOVEIS[id], id, _usar_movel.bind(id))
		if not Perfil.tem_movel(id):
			(b.get_child(0) as CanvasItem).self_modulate = ESCURO
	for i in GANCHOS:
		var id := Perfil.MARTELOS[i]
		var g := _gancho(i)
		_objeto("martelo_" + id, Rect2(g.x - 25, 74, 50, 186), "", _pegar_martelo.bind(id))
	vales.text = str(Perfil.vales)
	_ligar_vizinhos()
	_atualizar()


## O vizinho que a Godot escolhe sozinha atravessava a tela. Aqui cada direção
## leva para o que está naquela direção. Na borda, o vizinho é o próprio botão:
## vazio, a Godot voltaria a escolher.
func _ligar_vizinhos() -> void:
	var cima: Array[String] = []
	for i in GANCHOS:
		cima.append("martelo_" + Perfil.MARTELOS[i])
	cima.append("mural")
	if objetos.has_node("trofeu"):
		cima.append("trofeu")
	cima.append_array(["placa", "porta"])
	var baixo: Array[String] = ["cama", "cafeteira", "gato", "caixa", "ideias", "porta"]
	var v := {}
	for linha: Array[String] in [baixo, cima]:
		for i in linha.size():
			v[linha[i]] = {esquerda = linha[maxi(0, i - 1)], direita = linha[mini(i + 1, linha.size() - 1)]}
	for i in GANCHOS:
		v["martelo_" + Perfil.MARTELOS[i]].baixo = "cama" if i < 4 else "cafeteira"
	v["radio"] = {cima = "mural", baixo = "gato", esquerda = "cafeteira", direita = "ideias"}
	for par: Array in [["mural", "radio"], ["trofeu", "caixa"], ["placa", "ideias"], ["porta", "ideias"]]:
		if v.has(par[0]):
			v[par[0]].baixo = par[1]
	for par: Array in [["cama", "martelo_" + Perfil.MARTELOS[0]], ["cafeteira", "martelo_rodo"], ["gato", "radio"], ["caixa", "radio"], ["ideias", "placa"]]:
		v[par[0]].cima = par[1]
	for nome: String in v:
		var b := objetos.get_node(nome) as Button
		for lado: Array in [["esquerda", SIDE_LEFT], ["cima", SIDE_TOP], ["direita", SIDE_RIGHT], ["baixo", SIDE_BOTTOM]]:
			b.set_focus_neighbor(lado[1], b.get_path_to(objetos.get_node(String(v[nome].get(lado[0], nome)))))


## Onde cada arma pende no painel.
func _gancho(i: int) -> Vector2:
	return Vector2(80.0 + i * 51.0 if i < 5 else 334.0 + (i - 5) * 52.0, 98)


func _objeto(nome: String, r: Rect2, arte: String, f: Callable) -> Button:
	var b := Button.new()
	b.name = nome
	b.theme_type_variation = &"Objeto"
	b.position = r.position
	b.size = r.size
	b.pivot_offset = r.size * Vector2(0.5, 1.0)
	if arte:
		var t := TextureRect.new()
		t.texture = _arte(arte)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.size = r.size
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
	b.pressed.connect(f)
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			b.grab_focus())
	b.focus_entered.connect(_ao_focar.bind(b))
	b.focus_exited.connect(func() -> void:
		b.modulate = Color.WHITE
		_moldura.visible = false
		if _focado == b:
			_focado = null
			desenho.queue_redraw()
		create_tween().tween_property(b, "scale", Vector2.ONE, 0.1))
	objetos.add_child(b)
	return b


func _ao_focar(b: Button) -> void:
	_focado = b
	Som.tocar(&"foco")
	b.modulate = Color(1.25, 1.2, 1.1)
	# Arma é mais larga que o gancho: a moldura vai por trás dela, com um fundo
	# claro. O resto leva a moldura por cima, livre da sombra dos cantos.
	var arma := b.name.begins_with("martelo_")
	var folga := Vector2(18, 6) if arma else Vector2(9, 9)
	_moldura.position = b.position - folga
	_moldura.size = b.size + folga * 2.0
	_moldura.z_index = 0 if arma else 1
	_miolo.add_theme_stylebox_override(&"panel", _molduras[int(arma)])
	_moldura.visible = true
	desenho.queue_redraw()
	_vivo.queue_redraw()
	create_tween().tween_property(b, "scale", Vector2(1.04, 1.04), 0.1)
	_explicar()


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	_agrado = maxf(0.0, _agrado - dt)
	_ze.mover(dt, 0.0, 0.0)
	_tempo_fala += dt
	balao.visible = _tempo_fala < 5.0 and not album.visible
	var letras := mini(int(_tempo_fala * 38.0), _fala.length())
	if fala.visible_characters != letras:
		fala.visible_characters = letras
	# Um boneco respirando não precisa de 60 desenhos por segundo no console.
	_desde_o_desenho += dt
	if not Plataforma.switch or _desde_o_desenho > 0.03:
		_desde_o_desenho = 0.0
		_vivo.queue_redraw()


# --- o que cada coisa diz e faz

func _explicar() -> void:
	if _focado == null or not is_instance_valid(_focado):
		return
	var id := String(_focado.name)
	var tecla := ("%s: " % Entrada.botao("a")) if Entrada.no_controle else "Clique: "
	if id == "porta":
		var no_meio := Turno.lugar_salvo()
		_papel("Bater o ponto", "Começa um turno. Na mão: %s%s.%s" % [Perfil.dados_martelo(Perfil.martelo).nome.to_lower(), ", periculosidade %d" % Perfil.nivel if Perfil.nivel else "", " O turno parado em %s será descartado." % no_meio if no_meio else ""], tecla + "começar")
	elif id == "mural":
		_papel("Postais do chefe", "Cada feito traz um postal das férias, vales e alguma coisa nova. Você tem %d de %d." % [Perfil.feitos.size(), Perfil.lista_de_feitos().size()], tecla + "ver todos")
	elif id == "placa":
		if Perfil.nivel_liberado == 0:
			_papel("Placa de periculosidade", "Está em branco. Vença um turno para liberar o nível 1: mais perigo, mais vales.", "Trancada")
		else:
			var regras := Turno.run.periculosidade.slice(0, Perfil.nivel)
			_papel("Periculosidade %d de %d" % [Perfil.nivel, Perfil.nivel_liberado], " ".join(regras) + " Vales: +%d%%." % (Perfil.nivel * 15) if Perfil.nivel else "Turno normal. Cada nível soma uma dificuldade e rende 15% mais vales.", tecla + "mudar")
	elif id == "trofeu":
		_papel("Troféu", "Prova de que alguém venceu com periculosidade 3. Está escrito “Zé” a caneta.", "")
	elif id.begins_with("martelo_"):
		_explicar_martelo(StringName(id.trim_prefix("martelo_")), tecla)
	else:
		var m := Perfil.movel(StringName(id))
		if Perfil.tem_movel(m.id):
			_papel(m.nome, m.descricao, "É seu")
		else:
			var falta := int(m.valor) - Perfil.vales
			_papel(m.nome, m.descricao, tecla + "comprar por %d vales" % int(m.valor) if falta <= 0 else "%d vales. Faltam %d" % [int(m.valor), falta])


func _explicar_martelo(base: StringName, tecla: String) -> void:
	var feito := Perfil.trancado_por("martelo:" + base)
	if feito:
		_papel("Gancho vazio", "Para ganhar esta arma: %s" % feito.condicao, "Trancado")
		return
	var id := Perfil.no_gancho(base)
	var d := Perfil.dados_martelo(id)
	var marca := ""
	if Perfil.vitorias_com.has(String(id)):
		var n := int(Perfil.vitorias_com[String(id)])
		marca = " Já venceu com ela%s." % (", na periculosidade %d" % n if n else "")
	if d.familia == &"martelo":
		_papel(d.nome, d.descricao + marca, "Na sua mão" if Perfil.martelo == id else tecla + "pegar")
		return
	var lista := Perfil.modelos(d.familia)
	var livres := lista.filter(func(m: StringName) -> bool: return Perfil.liberado("martelo:" + m))
	for m in lista:
		var falta := Perfil.falta_vencer(m)
		if falta > 0:
			marca += " Próximo modelo: vença mais %d %s com esta arma." % [falta, "chefe" if falta == 1 else "chefes"]
			break
	var acao_ := tecla + "pegar"
	if Perfil.martelo == id:
		acao_ = tecla + "trocar (%d de %d)" % [livres.find(id) + 1, livres.size()] if livres.size() > 1 else "Na sua mão"
	_papel(d.nome, d.descricao + marca, acao_)


func _papel(t: String, corpo: String, o_que: String) -> void:
	titulo.text = t
	texto.text = corpo
	acao.text = o_que


func _usar_movel(id: StringName) -> void:
	if Perfil.tem_movel(id):
		_falar(Perfil.movel(id).categoria)
		Som.tocar(&"miau" if id == &"gato" else &"pousar")
		_agrado = 0.6
		return
	if not Perfil.comprar_movel(id):
		Som.tocar(&"desarme")
		return
	Som.tocar(&"compra", 0.0)
	_falar(Perfil.movel(id).categoria)
	vales.text = str(Perfil.vales)
	var b := objetos.get_node(String(id)) as Button
	var arte := b.get_child(0) as CanvasItem
	var tw := create_tween()
	tw.tween_property(arte, "self_modulate", Color.WHITE, 0.35)
	b.scale = Vector2(1.2, 0.75)
	tw.parallel().tween_property(b, "scale", Vector2(1.04, 1.04), 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_atualizar()
	_explicar()


func _pegar_martelo(id: StringName) -> void:
	var qual := Perfil.no_gancho(id)
	if Perfil.martelo == qual and Perfil.dados_martelo(id).familia != &"martelo":
		# Já está na mão: passa para o próximo modelo liberado.
		var livres := Perfil.modelos(Perfil.dados_martelo(id).familia).filter(func(m: StringName) -> bool: return Perfil.liberado("martelo:" + m))
		qual = livres[(livres.find(qual) + 1) % livres.size()]
	if Perfil.equipar(qual):
		Som.tocar(&"pegar", 0.0)
	else:
		Som.tocar(&"desarme")
	_atualizar()
	_explicar()


func _trocar_nivel() -> void:
	if Perfil.nivel_liberado == 0:
		Som.tocar(&"desarme")
		return
	Perfil.trocar_nivel()
	Som.tocar(&"carimbo")
	_atualizar()
	_explicar()


func _falar(s: String) -> void:
	_fala = s
	fala.text = s
	_tempo_fala = 0.0


func _escolher_fala() -> String:
	var u := Perfil.ultimo
	if u.is_empty():
		return "Primeiro dia sem o chefe. O que pode dar errado?"
	if Perfil.vales >= 8 and Perfil.moveis.is_empty():
		return "Olha só, vale-refeição. Dá para arrumar este lugar."
	if u.get("venceu", false):
		return FALAS_VITORIA.pick_random()
	return FALAS_ALGOZ.get(u.get("algoz", ""), FALAS[0]) if randf() < 0.75 else FALAS.pick_random()


# --- álbum de postais

func abrir_album() -> void:
	album.visible = true
	for c in grade.get_children():
		grade.remove_child(c)
		c.queue_free()
	var primeiro: Button = null
	for f in Perfil.lista_de_feitos():
		var tem := f.id in Perfil.feitos
		var b := Button.new()
		b.theme_type_variation = &"Objeto"
		b.custom_minimum_size = Vector2(165, 114)
		b.pivot_offset = Vector2(82, 57)
		var t := TextureRect.new()
		t.texture = _arte("postal_" + f.id if tem else "postal_vazio")
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.size = Vector2(165, 114)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
		b.mouse_entered.connect(b.grab_focus)
		b.focus_entered.connect(func() -> void:
			Som.tocar(&"foco")
			create_tween().tween_property(b, "scale", Vector2(1.08, 1.08), 0.09)
			b.z_index = 1
			_ler_postal(f, tem))
		b.focus_exited.connect(func() -> void:
			b.z_index = 0
			create_tween().tween_property(b, "scale", Vector2.ONE, 0.09))
		grade.add_child(b)
		if primeiro == null:
			primeiro = b
	primeiro.grab_focus()


func _ler_postal(f: DadosFeito, tem: bool) -> void:
	postal_nome.text = f.nome
	if tem:
		postal_texto.text = "“%s”\nTrouxe: %s." % [f.postal, _o_que_libera(f)]
	else:
		var p := Perfil.progresso(f.id)
		var conta := " (%d de %d)" % [mini(p[0], p[1]), p[1]] if f.id == &"cem" else ""
		postal_texto.text = "%s%s\nTraz %d vales e %s." % [f.condicao, conta, f.vales, _o_que_libera(f)]


func _o_que_libera(f: DadosFeito) -> String:
	var partes := PackedStringArray()
	for l in f.libera:
		var p := l.split(":")
		match p[0]:
			"martelo": partes.append("a arma “%s”" % Perfil.dados_martelo(StringName(p[1])).nome)
			"melhoria": partes.append("a melhoria " + Turno.melhoria(StringName(p[1])).nome)
			"memorando": partes.append("o memorando " + Turno.dados_memorando(StringName(p[1])).nome)
			"enfeite": partes.append("um troféu para o quartinho")
	return " e ".join(partes)


func fechar_album() -> void:
	album.visible = false
	_focar("mural")


func _unhandled_input(e: InputEvent) -> void:
	if not is_visible_in_tree() or not e.is_action_pressed(&"ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	if album.visible:
		fechar_album()
	else:
		sala.mostrar_capa()


# --- desenho do que se mexe

## Martelo pende pela cabeça; as outras armas, em pé, porque são compridas.
func _pendurada(g: Dictionary, balanco: float) -> Transform2D:
	if g.i < 5:
		return Transform2D(balanco, Vector2(1.12, 1.12), 0.0, g.onde) * Transform2D(0.0, Vector2(0, 24))
	return Transform2D(balanco + PI / 2, Vector2.ONE * g.escala, 0.0, g.onde + Vector2(0, 26)) * Transform2D(0.0, Vector2(10, 0))


func _arma_em_foco() -> StringName:
	if _focado == null or not is_instance_valid(_focado) or not _focado.name.begins_with("martelo_"):
		return &""
	return StringName(String(_focado.name).trim_prefix("martelo_"))


## Refaz as contas do painel. Chamar ao entrar, comprar, trocar de arma ou de nível.
func _atualizar() -> void:
	_ganchos.clear()
	for i in GANCHOS:
		var base := Perfil.MARTELOS[i]
		var id := Perfil.no_gancho(base)
		var d := Perfil.dados_martelo(id)
		_ganchos.append({i = i, base = base, onde = _gancho(i), arte = d.arte, escala = 1.5 if d.familia == &"pregadora" else 1.25, livre = Perfil.liberado("martelo:" + id), na_mao = id == Perfil.martelo})
	desenho.queue_redraw()
	_etiquetas.queue_redraw()
	_vivo.queue_redraw()


## O que está parado: armas no painel e o número da placa. Só é refeito quando
## algo muda, não a cada quadro.
func _desenhar_parado() -> void:
	for g: Dictionary in _ganchos:
		if not g.na_mao and g.base != _arma_em_foco():
			_desenhar_arma(desenho, g, 0.0, false)
	desenho.draw_set_transform_matrix(Transform2D.IDENTITY)
	var s := str(Perfil.nivel) if Perfil.nivel_liberado > 0 else "?"
	desenho.draw_string(_fonte, PLACA.position + Vector2(0, 122), s, HORIZONTAL_ALIGNMENT_CENTER, 170, 62, Traco.TINTA)


## Etiqueta de preço nos móveis que faltam.
func _desenhar_etiquetas() -> void:
	for id: StringName in MOVEIS:
		if Perfil.tem_movel(id):
			continue
		var c := (MOVEIS[id] as Rect2).get_center() + Vector2(0, 8)
		var preco := int(Perfil.movel(id).valor)
		Traco.caixa(_etiquetas, Rect2(c - Vector2(25, 15), Vector2(50, 30)), 6, Color("63c08e") if Perfil.vales >= preco else Color("8a83a0"), 4)
		_etiquetas.draw_string(_fonte, c + Vector2(-25, 8), str(preco), HORIZONTAL_ALIGNMENT_CENTER, 50, 20, Traco.TINTA)


func _desenhar_arma(c: CanvasItem, g: Dictionary, balanco: float, foco: bool) -> void:
	# Trancada é só a sombra no painel.
	var cor := Color(0.22, 0.11, 0.08, 0.55) if not g.livre else (Color(1.2, 1.15, 1.05) if foco else Color.WHITE)
	Traco.martelo(c, _pendurada(g, balanco), cor, g.arte)


## O que se mexe: a arma em foco, o Zé e o sono do gato.
func _desenhar_vivo() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var base := _arma_em_foco()
	for g: Dictionary in _ganchos:
		if g.base == base and not g.na_mao:
			_desenhar_arma(_vivo, g, sin(t * 3.0 + g.i) * 0.1, true)
	_vivo.draw_set_transform_matrix(Transform2D.IDENTITY)
	var pulo := absf(sin(_agrado * 10.0)) * _agrado * 18.0
	_vivo.draw_texture_rect(Traco.mancha(), Rect2(ZE + Vector2(-80, 18), Vector2(160, 52)), false, Color(0.05, 0.02, 0.09, 0.8))
	var raiz := Transform2D(0.0, Vector2(1.95, 1.95), 0.0, ZE - Vector2(0, pulo))
	var tronco := _ze.corpo(_vivo, raiz, 0.0)
	var d := Perfil.dados_martelo(Perfil.martelo)
	var e_martelo := d.familia == &"martelo"
	_ze.braco(_vivo, tronco, 0.85 + sin(t * 1.6) * 0.03, d.arte, 1.15 if e_martelo else -0.5, Vector2(0, 9) if e_martelo else Vector2.ZERO)
	_vivo.draw_set_transform_matrix(Transform2D.IDENTITY)
	if Perfil.tem_movel(&"gato"):
		for i in 2:
			var k := fposmod(t * 0.35 + i * 0.5, 1.0)
			_vivo.draw_string(_fonte, MOVEIS[&"gato"].position + Vector2(20 + k * 14, 8 - k * 30), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 + k * 8), Color(1, 1, 1, 0.8 * (1.0 - k)))
