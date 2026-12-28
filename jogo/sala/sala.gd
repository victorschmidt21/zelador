class_name Sala
extends Node2D
## A masmorra e o fluxo da run:
## CAPA -> QUARTINHO -> MEMORANDO -> PREPARAR -> LUTA -> prêmios -> MURAL -> PREPARAR ... -> FIM
## Os prêmios são PREMIO (melhoria), PECA e OCORRENCIA, numa fila.
## A MAQUINA abre e fecha dentro da preparação.

signal estado_mudou(estado: Estado)

enum Estado { CAPA, PREPARAR, LUTA, PREMIO, PECA, OCORRENCIA, MURAL, MAQUINA, FIM, QUARTINHO, MEMORANDO }

## Piso jogável, em pixels do mundo.
const AREA := Rect2(50, 120, 1100, 540)
const CENTRO := Vector2(600, 350)
const PORTA := Vector2(600, 138)
const INICIO_ZELADOR := Vector2(600, 430)
const PASTA_HEROIS := "res://jogo/herois/%s/%s.tscn"
const PASTA_PECAS := "res://jogo/pecas/%s.tscn"
const TIPOS_DE_PECA: Array[StringName] = [&"pilar", &"caldeirao", &"sino", &"estatua", &"portal", &"ralo", &"mola"]
const CLARO := Color(0.6, 0.56, 0.72)
const APAGADO := Color(0.3, 0.29, 0.44)

## A sala em uso. Peças, heróis e projéteis chegam ao cenário por aqui.
static var atual: Sala

var estado := Estado.CAPA
var venceu := false
## Treino livre: guerreiros sem fim, sem peças. Teclas 1 a 4 mudam quantos.
var treino := false
var treino_guerreiros := 1
var opcoes: Array[DadosMelhoria] = []
var opcoes_peca: Array[StringName] = []
var avisos: Array[Dictionary] = []
var ocorrencia: DadosOcorrencia
var memorandos: Array = []
## Vales ganhos no fim do turno, linha por linha.
var extrato: Array = []
var apanhou_na_invasao := false
## A peça que a máquina oferece reformar e o que saiu da última compra.
var peca_da_maquina := &""
var compra_feita := ""
var recado := ""
## Os testes desligam a entrada de heróis.
var entrada_automatica := true

var _grupos: Array[PackedStringArray] = []
var _inv: DadosInvasao
var _fila: Array[StringName] = []
var _recados: PackedStringArray = []
var _lanterna := Luz.criar(Color("ffdca0"), 0.0, 430.0)
var _voltando: Array = []
var _tempo_grupo := 0.0
var _espera := 0.0
var _alguem_fugiu := false
var _tween_camera: Tween
var _goteira := Goteira.new()
var _troca := 0.0

@onready var atores: Node2D = %Atores
@onready var zelador: Zelador = %Zelador
@onready var martelo: Martelo = %Martelo
@onready var fogo: Fogo = %Fogo
@onready var preparador: Preparador = %Preparador
@onready var porta: Porta = %Porta
@onready var camera: Camera2D = %Camera
@onready var penumbra: CanvasModulate = $Penumbra
@onready var fonte_corpo: Font = load("res://fontes/rubik.woff2")


func _enter_tree() -> void:
	atual = self


func _ready() -> void:
	Boneco.preparar_todos()
	Efeitos.limpar()
	zelador.caiu.connect(_ao_cair)
	zelador.add_child(_lanterna)
	atores.add_child(_goteira)
	mostrar_capa()


func _process(_dt: float) -> void:
	camera.offset = Efeitos.desvio_camera()


func _mudar(novo: Estado) -> void:
	estado = novo
	atores.process_mode = Node.PROCESS_MODE_INHERIT if novo == Estado.LUTA else Node.PROCESS_MODE_DISABLED
	_iluminar(novo == Estado.LUTA and (Turno.regra(&"apagao", 0.0) > 0.0 or Turno.memorando == &"energia"))
	estado_mudou.emit(novo)


## Com as luzes apagadas, as tochas somem e o zelador leva uma lanterna.
func _iluminar(no_escuro: bool) -> void:
	penumbra.color = APAGADO if no_escuro else CLARO
	_lanterna.forca = 0.9 if no_escuro else 0.0
	for t in get_tree().get_nodes_in_group(&"tochas"):
		t.visible = not no_escuro


# --- fluxo

func mostrar_capa() -> void:
	_esvaziar_sala()
	_mudar(Estado.CAPA)


func ir_ao_quartinho() -> void:
	_esvaziar_sala()
	_mudar(Estado.QUARTINHO)


func _esvaziar_sala() -> void:
	_limpar_luta()
	_remover_pecas()
	Turno.novo()
	treino = false
	martelo.dados = Perfil.dados_martelo(Turno.martelo)
	zelador.preparar(INICIO_ZELADOR)
	martelo.recolher()
	if _tween_camera:
		_tween_camera.kill()
	camera.position = CENTRO
	camera.zoom = Vector2.ONE


## Bater o ponto: do segundo turno em diante, o chefe manda memorandos.
func comecar_turno() -> void:
	if Perfil.turnos == 0:
		novo_turno()
		return
	_esvaziar_sala()
	memorandos = Turno.sortear_memorandos()
	_mudar(Estado.MEMORANDO)


func escolher_memorando(id: StringName) -> void:
	if estado == Estado.MEMORANDO:
		Som.tocar(&"carimbo")
		novo_turno(id)


func novo_turno(memorando := &"") -> void:
	Turno.novo()
	Turno.vestir(memorando)
	treino = false
	martelo.dados = Perfil.dados_martelo(Turno.martelo)
	_montar_pecas()
	_fila.clear()
	_recados.clear()
	_recados.append("Estas são suas peças. Clique ou arraste para mudar de lugar e depois abra a porta.")
	for i in int(Turno.memo(&"estoque", 0.0)) + int(Perfil.tem_movel(&"caixa")):
		var tipos := TIPOS_DE_PECA.filter(func(t: StringName) -> bool: return t != &"portal")
		preparador.colocar_nova(tipos.pick_random())
	guardar_pecas()
	if Turno.memorando == &"estoque":
		reformar()
	for i in (3 if Turno.memorando == &"estagiario" else 0):
		Turno.ganhar(Turno.sortear_melhorias(1)[0].id)
	if Perfil.tem_movel(&"ideias"):
		_fila.append(&"melhoria")
	_proxima_tela()


func continuar() -> void:
	if not Turno.carregar():
		ir_ao_quartinho()
		return
	treino = false
	martelo.dados = Perfil.dados_martelo(Turno.martelo)
	_montar_pecas()
	preparar()


func treinar() -> void:
	Turno.novo()
	treino = true
	Turno.martelo = Perfil.martelo
	martelo.dados = Perfil.dados_martelo(Turno.martelo)
	_limpar_luta()
	_remover_pecas()
	_enquadrar(CENTRO)
	zelador.preparar(INICIO_ZELADOR)
	martelo.recolher()
	_espera = 0.8
	_mudar(Estado.LUTA)


func preparar(mensagem := "Clique ou arraste para mudar as peças de lugar.") -> void:
	recado = mensagem
	_limpar_luta()
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		p.restaurar()
	zelador.preparar(INICIO_ZELADOR)
	martelo.recolher()
	guardar_pecas()
	_sortear_reforma()
	_recados.clear()
	Turno.salvar()
	# A sala sobe um pouco para o painel não cobrir as peças de baixo.
	_enquadrar(CENTRO + Vector2(0, 82))
	_mudar(Estado.PREPARAR)


func abrir_porta() -> void:
	if estado != Estado.PREPARAR:
		return
	preparador.soltar_no_lugar()
	guardar_pecas()
	Turno.salvar()
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		p.lugar = p.position
	_grupos.clear()
	_inv = Turno.invasao_atual()
	for g in _inv.grupos:
		_grupos.append(g.split(" ", false))
	_voltando = Turno.rancorosos.duplicate()
	Turno.rancorosos.clear()
	_alguem_fugiu = false
	apanhou_na_invasao = false
	_goteira.limpar()
	_troca = 12.0
	_espera = 1.0
	_enquadrar(CENTRO)
	_mudar(Estado.LUTA)
	_entrar_grupo()


## Fim da invasão: junta o que ela rendeu e abre as telas em sequência.
func _vencer() -> void:
	if Turno.invasao >= 2 and not apanhou_na_invasao:
		Turno.intacto = true
	if not Turno.riscos().is_empty():
		Turno.riscos_vencidos += 1
	Turno.trocas_gratis = int(Perfil.tem_movel(&"radio"))
	Perfil.conferir()
	if Turno.ultima():
		venceu = true
		_encerrar()
		return
	# Peças que o mago tirou do lugar voltam antes de chegar outra.
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		p.restaurar()
	var inv := Turno.invasao_atual()
	Turno.curar(1)
	_fila = [&"melhoria"]
	if Turno.memorando == &"atacado":
		_fila.append(&"melhoria")
	_recados.clear()
	for b in inv.bonus:
		match b:
			"dupla": _fila.append(&"melhoria")
			"peca": _fila.append(&"peca")
			"cafe": Turno.curar(int(Turno.bonus(&"cafe").valor))
			"gorjeta": Turno.gorjetas += int(Turno.bonus(&"gorjeta").valor)
			"reforma": reformar()
	if Turno.invasao in Turno.run.ocorrencias_depois_de:
		_fila.append(&"ocorrencia")
	Turno.invasao += 1
	Turno.limpar_proxima()
	_proxima_tela()


func _proxima_tela() -> void:
	if _fila.is_empty():
		if not Turno.fixa() and Turno.proxima.is_empty():
			avisos = Turno.sortear_avisos()
			_mudar(Estado.MURAL)
		else:
			preparar(" ".join(_recados) if _recados else "Clique ou arraste para mudar as peças de lugar.")
		return
	match _fila.pop_front():
		&"melhoria":
			opcoes = Turno.sortear_melhorias()
			if opcoes.is_empty():
				_proxima_tela()
			else:
				_mudar(Estado.PREMIO)
		&"peca":
			_sortear_pecas()
			_mudar(Estado.PECA)
		&"ocorrencia":
			ocorrencia = Turno.sortear_ocorrencia()
			_mudar(Estado.OCORRENCIA)


func escolher_melhoria(id: StringName) -> void:
	if estado != Estado.PREMIO:
		return
	Turno.ganhar(id)
	Perfil.conferir()
	Som.tocar(&"melhoria", 0.0)
	_proxima_tela()


## Paga para sortear outras três etiquetas.
func trocar_etiquetas() -> void:
	if estado == Estado.PREMIO and Turno.pagar(&"troca"):
		Som.tocar(&"compra", 0.0)
		opcoes = Turno.sortear_melhorias()
		_mudar(Estado.PREMIO)


func _sortear_pecas() -> void:
	var tipos := TIPOS_DE_PECA.duplicate()
	if Turno.pecas.any(func(p: Array) -> bool: return p[0] == "portal") or Turno.pecas.size() + 2 > Turno.run.limite_de_pecas:
		tipos.erase(&"portal")
	tipos.shuffle()
	opcoes_peca.assign(tipos.slice(0, 3))


func escolher_peca(tipo: StringName) -> void:
	if estado != Estado.PECA:
		return
	var nova: Peca
	for i in (2 if tipo == &"portal" else 1):
		nova = preparador.colocar_nova(tipo)
	guardar_pecas()
	_recados.append("Chegou %s: %s." % ["um par de portais" if tipo == &"portal" else "mais uma peça, " + nova.dados.nome.to_lower(), nova.dados.descricao])
	Som.tocar(&"melhoria", 0.0)
	_proxima_tela()


func escolher_aviso(i: int) -> void:
	if estado != Estado.MURAL:
		return
	Turno.proxima = avisos[i]
	Som.tocar(&"pousar")
	_proxima_tela()


## Dá para pagar esta saída da ocorrência?
func pode_escolher(efeitos: String) -> bool:
	for par in _ler_efeitos(efeitos):
		match par[0]:
			"vida":
				if Turno.vida + par[1] < 1:
					return false
			"gorjeta":
				if Turno.gorjetas + par[1] < 0:
					return false
			"perde_peca":
				if Turno.pecas.size() < 2:
					return false
			"perde_melhoria":
				if Turno.melhorias.is_empty():
					return false
			"reforma":
				if Turno.tipos_sem_reforma().is_empty():
					return false
			"peca":
				if Turno.pecas.size() >= Turno.run.limite_de_pecas:
					return false
	return true


func _ler_efeitos(efeitos: String) -> Array:
	var lista := []
	for e in efeitos.split(" ", false):
		var p := e.split(":")
		lista.append([p[0], int(p[1])])
	return lista


func resolver_ocorrencia(i: int) -> void:
	if estado != Estado.OCORRENCIA or not pode_escolher(ocorrencia.efeitos[i]):
		return
	for par in _ler_efeitos(ocorrencia.efeitos[i]):
		var n: int = par[1]
		match par[0]:
			"vida": Turno.vida = clampi(Turno.vida + n, 1, Turno.vida_maxima)
			"gorjeta": Turno.gorjetas += n
			"melhoria":
				for k in n:
					_fila.push_front(&"melhoria")
			"peca": _fila.push_front(&"peca")
			"reforma": reformar()
			"perde_peca": _perder_peca()
			"perde_melhoria":
				var id: StringName = Turno.melhorias.pick_random()
				Turno.melhorias.erase(id)
				_recados.append("%s foi embora com o vendedor." % Turno.melhoria(id).nome)
			_:
				if Turno.condicao(StringName(par[0])):
					Turno.condicao_extra = StringName(par[0])
				else:
					for k in n:
						Turno.convidados.append(par[0])
	Som.tocar(&"compra", 0.0)
	_proxima_tela()


func _perder_peca() -> void:
	var todas := get_tree().get_nodes_in_group(&"pecas")
	var p: Peca = todas.pick_random()
	# Meio par de portais não serve para nada: vão os dois.
	for x: Peca in todas:
		if x == p or (x is Portal and p is Portal):
			x.remove_from_group(&"pecas")
			x.queue_free()
	_recados.append("A planta comeu: %s." % p.dados.nome.to_lower())
	guardar_pecas()


## Reforma um tipo de peça. Sem dizer qual, sorteia entre as que faltam.
func reformar(tipo := &"") -> void:
	var livres := Turno.tipos_sem_reforma()
	if livres.is_empty():
		return
	if tipo == &"":
		tipo = livres.pick_random()
	Turno.reformas.append(tipo)
	_recados.append("Reforma pronta: %s." % (load("res://dados/pecas/%s.tres" % tipo) as DadosPeca).nome.to_lower())


# --- máquina

func abrir_maquina() -> void:
	if estado != Estado.PREPARAR or Turno.memorando == &"estoque":
		return
	preparador.soltar_no_lugar()
	compra_feita = ""
	_mudar(Estado.MAQUINA)


func fechar_maquina() -> void:
	if estado != Estado.MAQUINA:
		return
	guardar_pecas()
	Turno.salvar()
	_mudar(Estado.PREPARAR)


## Por que não dá para comprar, ou vazio se der.
func impedimento(id: StringName) -> String:
	if id == &"cafe" and Turno.vida >= Turno.vida_maxima:
		return "Você já está inteiro"
	if id == &"reforma" and peca_da_maquina == &"":
		return "Esgotado"
	if id == &"surpresa" and Turno.sortear_melhorias(1).is_empty():
		return "Esgotado"
	return "" if Turno.gorjetas >= Turno.preco(id) else "Falta gorjeta"


func comprar(id: StringName) -> void:
	if estado != Estado.MAQUINA or impedimento(id) or not Turno.pagar(id):
		return
	Som.tocar(&"compra", 0.0)
	match id:
		&"cafe":
			Turno.curar(1)
			zelador.vida = Turno.vida
			compra_feita = "Forte, sem açúcar e sem elogio."
		&"reforma":
			reformar(peca_da_maquina)
			compra_feita = "%s: como nova. Melhor que nova." % (load("res://dados/pecas/%s.tres" % peca_da_maquina) as DadosPeca).nome
			_sortear_reforma()
		&"surpresa":
			var m: DadosMelhoria = Turno.sortear_melhorias(1)[0]
			Turno.ganhar(m.id)
			zelador.vida = Turno.vida
			compra_feita = "Caiu: %s. %s" % [m.nome, m.descricao]
	_mudar(Estado.MAQUINA)


func _sortear_reforma() -> void:
	var livres := Turno.tipos_sem_reforma()
	peca_da_maquina = &"" if livres.is_empty() else livres.pick_random()


func _ao_cair() -> void:
	venceu = false
	var h := Heroi.mais_perto(get_tree(), zelador.global_position, INF)
	Turno.algoz = String(h.tipo) if h else "raio"
	if not treino:
		Turno.apagar_salvo()
	await get_tree().create_timer(0.9).timeout
	if estado == Estado.LUTA and zelador.vida <= 0:
		_encerrar()


## Acabou o turno: paga os vales e mostra o resultado.
func _encerrar() -> void:
	extrato = []
	if not treino:
		Turno.apagar_salvo()
		extrato = Perfil.fechar_turno(venceu)
	Musica.vinheta("vitoria" if venceu else "derrota")
	_mudar(Estado.FIM)


# --- luta

func _physics_process(dt: float) -> void:
	if estado != Estado.LUTA or not entrada_automatica or zelador.vida <= 0:
		return
	Turno.tempo += dt
	var restam := get_tree().get_node_count_in_group(&"herois")
	if treino:
		if restam == 0:
			_espera -= dt
			if _espera <= 0.0:
				_espera = 1.0
				var g := PackedStringArray()
				g.resize(treino_guerreiros)
				g.fill("guerreiro")
				_grupos = [g]
				_entrar_grupo()
		return
	_tempo_grupo += dt
	if Turno.memorando == &"inquietas":
		_troca -= dt
		if _troca <= 0.0:
			_troca = 12.0
			_trocar_duas_pecas()
	var inv := _inv
	if not _grupos.is_empty():
		if restam <= inv.restantes_para_proximo + int(Turno.nivel >= 5) or _tempo_grupo > inv.espera_maxima * (0.7 if Turno.nivel >= 5 else 1.0):
			_entrar_grupo()
	elif restam == 0:
		_espera -= dt
		if _espera <= 0.0:
			_vencer()


func _trocar_duas_pecas() -> void:
	var lista := get_tree().get_nodes_in_group(&"pecas")
	if lista.size() < 2:
		return
	lista.shuffle()
	var a: Vector2 = lista[0].position
	lista[0].position = lista[1].position
	lista[1].position = a
	for p: Peca in [lista[0], lista[1]]:
		p.balanco = 0.3
		Efeitos.fumaca(p.position, 10, Color("b9a0ff"), 34.0)
	Som.tocar(&"magia")


func _entrar_grupo() -> void:
	var g: PackedStringArray = _grupos.pop_front()
	_tempo_grupo = 0.0
	var n := g.size() + _voltando.size()
	for i in g.size():
		chamar_heroi(StringName(g[i]), _vaga(i, n), "", i == 0 and Turno.regra(&"vip", 0.0) > 0.0)
	for i in _voltando.size():
		chamar_heroi(StringName(_voltando[i][0]), _vaga(g.size() + i, n), _voltando[i][1])
	_voltando.clear()
	porta.abrir()
	Som.tocar(&"porta")
	Efeitos.impacto(0.0, 5)


func _vaga(i: int, n: int) -> Vector2:
	return PORTA + Vector2((i - (n - 1) / 2.0) * 46, -(i % 2) * 6)


## Com "volta_de", o herói é um fugitivo rancoroso com esse nome.
func chamar_heroi(tipo: StringName, onde: Vector2, volta_de := "", vip := false) -> Heroi:
	var h: Heroi = (load(PASTA_HEROIS % [tipo, tipo]) as PackedScene).instantiate()
	h.alvo = zelador
	h.position = onde
	h.rancoroso = volta_de != ""
	h.vip = vip and not h.dados.chefe
	h.nome = volta_de if volta_de else Turno.NOMES[String(tipo)].pick_random()
	h.expulso.connect(_ao_expulsar)
	h.fugiu.connect(_ao_fugir)
	h.chamou.connect(func(quem: StringName, quantos: int) -> void:
		porta.abrir()
		for i in quantos:
			chamar_heroi(quem, _vaga(i, quantos)))
	atores.add_child(h)
	return h


func _ao_expulsar(h: Heroi) -> void:
	if Turno.tem(&"extra") and Turno.expulsos % Turno.HEROIS_POR_VIDA == 0:
		zelador.curar(1)
	if not treino:
		_dar_gorjeta(h)
	if h.dados.chefe:
		if not treino:
			Turno.chefes.append(String(h.tipo))
		_grupos.clear()
		for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
			o.fuga = Heroi.Fuga.DE_MEDO
	var acabou := _grupos.is_empty()
	for o: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if o.fuga != Heroi.Fuga.DE_MEDO:
			acabou = false
	if not treino:
		Perfil.conferir()
	if acabou and not treino:
		Efeitos.camera_lenta(0.7)
		Efeitos.impacto(0.12, 12)


## Uma por herói, mais uma por armadilha e uma por arremesso caprichado.
func _dar_gorjeta(h: Heroi) -> void:
	var run := Turno.run
	var n := run.gorjeta_chefe if h.dados.chefe else 1
	if h.saiu_por_armadilha:
		n += 1
	if martelo.combo >= run.acertos_para_gorjeta and not martelo.na_mao():
		n += 1
	if h.vip:
		n += run.gorjeta_vip
	n += int(Turno.valor(&"pote", 0.0))
	n *= int(Turno.memo(&"energia", 1.0))
	Turno.gorjetas += n
	var perto: Array = get_tree().get_nodes_in_group(&"herois") if Turno.tem(&"bolada") else []
	perto.sort_custom(func(a: Heroi, b: Heroi) -> bool: return a.position.distance_squared_to(h.position) < b.position.distance_squared_to(h.position))
	for i in mini(n, 8):
		var m := Moeda.new()
		m.position = h.position
		m.dono = zelador
		if not perto.is_empty():
			m.alvo = perto[i % perto.size()]
		atores.add_child.call_deferred(m)


## Chamado quando um herói apanha e sobrevive: talvez ele fuja para se vingar.
func talvez_fugir(h: Heroi) -> void:
	if treino or not entrada_automatica or _alguem_fugiu or h.dados.chefe or h.rancoroso or h.fuga != Heroi.Fuga.NAO:
		return
	# Só um por invasão, e só se houver uma próxima antes do chefe final.
	if Turno.ultima() or h.vida > h.vida_maxima * 0.28 or randf() > 0.4:
		return
	_alguem_fugiu = true
	h.fuga = Heroi.Fuga.COM_RANCOR
	Efeitos.texto(h.global_position + Vector2(0, -70), "Eu volto!", Color("ffb3a0"), 22)


func _ao_fugir(h: Heroi) -> void:
	if h.fuga == Heroi.Fuga.COM_RANCOR:
		Turno.rancorosos.append([String(h.tipo), h.nome])
		Efeitos.texto(PORTA + Vector2(0, 40), "%s fugiu e vai voltar!" % h.nome, Color("ffb3a0"), 24)
		Som.tocar(&"fuga")


func _limpar_luta() -> void:
	for grupo: StringName in [&"herois", &"projeteis", &"ecos"]:
		for n in get_tree().get_nodes_in_group(grupo):
			n.remove_from_group(grupo)
			n.queue_free()
	_grupos.clear()
	fogo.apagar()
	Efeitos.limpar()


# --- peças

func criar_peca(tipo: StringName, onde: Vector2) -> Peca:
	var p: Peca = (load(PASTA_PECAS % tipo) as PackedScene).instantiate()
	p.position = onde
	atores.add_child(p)
	return p


func guardar_pecas() -> void:
	if treino:
		return
	Turno.pecas = get_tree().get_nodes_in_group(&"pecas").map(func(p: Peca) -> Array: return [String(p.tipo), p.position.x, p.position.y])


func _montar_pecas() -> void:
	_remover_pecas()
	for d: Array in Turno.pecas:
		criar_peca(StringName(d[0]), Vector2(d[1], d[2]))


func _remover_pecas() -> void:
	for p in get_tree().get_nodes_in_group(&"pecas"):
		p.remove_from_group(&"pecas")
		p.queue_free()


func _enquadrar(centro: Vector2) -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(camera, "position", centro, 0.4)
	if _tween_camera:
		_tween_camera.kill()
	_tween_camera = t


func _unhandled_input(e: InputEvent) -> void:
	if estado == Estado.PREPARAR and e.is_action_pressed(&"confirmar"):
		abrir_porta()
	elif estado == Estado.PREPARAR and e.is_action_pressed(&"maquina"):
		get_viewport().set_input_as_handled()
		abrir_maquina()
	elif estado == Estado.MAQUINA and (e.is_action_pressed(&"maquina") or e.is_action_pressed(&"ui_cancel")):
		fechar_maquina()
	elif treino and estado == Estado.LUTA and e is InputEventKey and e.pressed and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		treino_guerreiros = e.physical_keycode - KEY_0
	elif treino and estado == Estado.LUTA and e.is_action_pressed(&"treino_mais"):
		treino_guerreiros = mini(4, treino_guerreiros + 1)
	elif treino and estado == Estado.LUTA and e.is_action_pressed(&"treino_menos"):
		treino_guerreiros = maxi(1, treino_guerreiros - 1)
