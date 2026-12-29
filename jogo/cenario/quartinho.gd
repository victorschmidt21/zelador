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
	desenho.draw.connect(_desenhar)
	(%Capa2 as Button).pressed.connect(func() -> void: sala.mostrar_capa())
	(%FecharAlbum as Button).pressed.connect(fechar_album)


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
	_objeto("porta", PORTA, "porta", func() -> void: sala.comecar_turno())
	for id: StringName in MOVEIS:
		var b := _objeto(id, MOVEIS[id], id, _usar_movel.bind(id))
		if not Perfil.tem_movel(id):
			(b.get_child(0) as CanvasItem).self_modulate = ESCURO
	for i in GANCHOS:
		var id := Perfil.MARTELOS[i]
		var g := _gancho(i)
		_objeto("martelo_" + id, Rect2(g.x - 25, 74, 50, 186), "", _pegar_martelo.bind(id))
	vales.text = str(Perfil.vales)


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
		t.texture = load(PASTA % arte)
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
		create_tween().tween_property(b, "scale", Vector2.ONE, 0.1))
	objetos.add_child(b)
	return b


func _ao_focar(b: Button) -> void:
	_focado = b
	Som.tocar(&"foco")
	b.modulate = Color(1.25, 1.2, 1.1)
	create_tween().tween_property(b, "scale", Vector2(1.04, 1.04), 0.1)
	_explicar()


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	_agrado = maxf(0.0, _agrado - dt)
	_ze.mover(dt, 0.0, 0.0)
	_tempo_fala += dt
	fala.visible_characters = int(_tempo_fala * 38.0)
	balao.visible = _tempo_fala < 5.0 and not album.visible
	desenho.queue_redraw()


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
	_explicar()


func _trocar_nivel() -> void:
	if Perfil.nivel_liberado == 0:
		Som.tocar(&"desarme")
		return
	Perfil.trocar_nivel()
	Som.tocar(&"carimbo")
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
		t.texture = load(PASTA % ("postal_" + f.id if tem else "postal_vazio"))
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
func _pendurada(i: int, id: StringName, balanco: float) -> Transform2D:
	var g := _gancho(i)
	if i < 5:
		return Transform2D(balanco, Vector2(1.12, 1.12), 0.0, g) * Transform2D(0.0, Vector2(0, 24))
	return Transform2D(balanco + PI / 2, Vector2(1.25, 1.25) if Perfil.dados_martelo(id).familia != &"pregadora" else Vector2(1.5, 1.5), 0.0, g + Vector2(0, 26)) * Transform2D(0.0, Vector2(10, 0))


func _desenhar() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	# Martelos pendurados. Os trancados são só a sombra no painel.
	for i in GANCHOS:
		var base := Perfil.MARTELOS[i]
		var id := Perfil.no_gancho(base)
		var na_mao := id == Perfil.martelo
		if na_mao:
			continue
		var foco := _focado != null and is_instance_valid(_focado) and _focado.name == "martelo_" + base
		var balanco := sin(t * 3.0 + i) * (0.1 if foco else 0.02)
		var cor := Color(1.2, 1.15, 1.05) if foco else Color.WHITE
		if not Perfil.liberado("martelo:" + id):
			cor = Color(0.22, 0.11, 0.08, 0.55)
		Traco.martelo(desenho, _pendurada(i, id, balanco), cor, Perfil.dados_martelo(id).arte)
	desenho.draw_set_transform_matrix(Transform2D.IDENTITY)
	# Número na placa de periculosidade.
	var fonte: Font = titulo.get_theme_font(&"font")
	var s := str(Perfil.nivel) if Perfil.nivel_liberado > 0 else "?"
	desenho.draw_string(fonte, PLACA.position + Vector2(0, 122), s, HORIZONTAL_ALIGNMENT_CENTER, 170, 62, Traco.TINTA)
	# O Zé, com o martelo escolhido.
	var pulo := absf(sin(_agrado * 10.0)) * _agrado * 18.0
	desenho.draw_texture_rect(Traco.mancha(), Rect2(ZE + Vector2(-80, 18), Vector2(160, 52)), false, Color(0.05, 0.02, 0.09, 0.8))
	var raiz := Transform2D(0.0, Vector2(1.95, 1.95), 0.0, ZE - Vector2(0, pulo))
	var tronco := _ze.corpo(desenho, raiz, 0.0)
	_ze.braco(desenho, tronco, 0.85 + sin(t * 1.6) * 0.03, Perfil.dados_martelo(Perfil.martelo).arte, 1.15 if Perfil.dados_martelo(Perfil.martelo).familia == &"martelo" else -0.5, Vector2(0, 9) if Perfil.dados_martelo(Perfil.martelo).familia == &"martelo" else Vector2.ZERO)
	desenho.draw_set_transform_matrix(Transform2D.IDENTITY)
	# Etiqueta de preço nos móveis que faltam.
	for id: StringName in MOVEIS:
		if Perfil.tem_movel(id):
			continue
		var r: Rect2 = MOVEIS[id]
		var c := r.get_center() + Vector2(0, 8)
		var preco := int(Perfil.movel(id).valor)
		var da := Perfil.vales >= preco
		Traco.caixa(desenho, Rect2(c - Vector2(25, 15), Vector2(50, 30)), 6, Color("63c08e") if da else Color("8a83a0"), 4)
		desenho.draw_string(fonte, c + Vector2(-25, 8), str(preco), HORIZONTAL_ALIGNMENT_CENTER, 50, 20, Traco.TINTA)
	# Dorme quem pode: os zês do gato.
	if Perfil.tem_movel(&"gato"):
		for i in 2:
			var k := fposmod(t * 0.35 + i * 0.5, 1.0)
			desenho.draw_string(fonte, MOVEIS[&"gato"].position + Vector2(20 + k * 14, 8 - k * 30), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 + k * 8), Color(1, 1, 1, 0.8 * (1.0 - k)))
