class_name Sala
extends Node2D
## A sala em que o Zé está e o fluxo da ronda:
## CAPA -> QUARTINHO -> MEMORANDO -> EXPLORAR -> LUTA -> EXPLORAR (prêmio e portas) -> outra sala ... -> FIM
## EXPLORAR é andar pela sala sem inimigos. Dali se abrem PREPARAR (arrumar as
## peças antes da luta), MAQUINA, OCORRENCIA e as telas de prêmio, numa fila.

signal estado_mudou(estado: Estado)
## Letreiro grande: nome do andar, do chefe, da sala.
signal anunciou(titulo: String, frase: String)
## A cortina tapa a tela enquanto a sala é montada. "demora" pede o aviso de carga.
signal cortina_fechou(demora: bool)
signal cortina_abriu

enum Estado { CAPA, PREPARAR, LUTA, PREMIO, PECA, OCORRENCIA, MAQUINA, FIM, QUARTINHO, MEMORANDO, EXPLORAR }

const VISTA := Vector2(1200, 700)
## A luta começa quando ele se afasta tanto da entrada, arremessa ou espera isto.
const DISTANCIA_DA_ENTRADA := 210.0
const ESPERA_DA_LUTA := 6.0
const PASTA_HEROIS := "res://jogo/herois/%s/%s.tscn"
const PASTA_PECAS := "res://jogo/pecas/%s.tscn"
const TIPOS_DE_PECA: Array[StringName] = [&"pilar", &"caldeirao", &"sino", &"estatua", &"portal", &"ralo", &"mola"]
const APAGADO := Color(0.3, 0.29, 0.44)

## A sala em uso. Peças, heróis e projéteis chegam ao cenário por aqui.
static var atual: Sala

var estado := Estado.CAPA
var venceu := false
## Entre uma sala e outra, com a cortina fechada.
var passando := false
## As chapas quentes da sala, para os heróis não procurarem a cada passo.
var chapas: Array[Chapa] = []
## Treino livre: guerreiros sem fim, sem peças. Teclas 1 a 4 mudam quantos.
var treino := false
var treino_guerreiros := 1
## Setor, "oficina", "inicio" ou vazio: de onde saem as etiquetas da vez.
var fonte_da_oferta := &""
var _oferta_da_sala := false
## A sala montada é a de treino, sem ninguém ter mexido nela.
var _sala_intacta := false
var opcoes: Array[DadosMelhoria] = []
var opcoes_peca: Array[StringName] = []
var ocorrencia: DadosOcorrencia
var memorandos: Array = []
## Vales ganhos no fim do turno, linha por linha.
var extrato: Array = []
var apanhou_na_invasao := false
## Ainda vai haver luta nesta sala?
var luta_pendente := false
## A peça que a máquina oferece reformar e o que saiu da última compra.
var peca_da_maquina := &""
var compra_feita := ""
var recado := ""
## Os testes desligam a entrada de heróis.
var entrada_automatica := true

var _grupos: Array[PackedStringArray] = []
var _fila: Array[StringName] = []
var _recados: PackedStringArray = []
var _lanterna := Luz.criar(Color("ffdca0"), 0.0, 430.0)
var _voltando: Array = []
var _tempo_grupo := 0.0
var _espera := 0.0
var _alguem_fugiu := false
var _na_sala := 0.0
var _anotar := 0.0
var _camera_solta := true
var _saidas_prontas := false
var _goteira := Goteira.new()
var _troca := 0.0

@onready var atores: Node2D = %Atores
@onready var zelador: Zelador = %Zelador
@onready var martelo: Martelo = %Martelo
@onready var fogo: Fogo = %Fogo
@onready var preparador: Preparador = %Preparador
@onready var mapa: Mapa = %Mapa
@onready var poeira: CPUParticles2D = $Poeira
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


func _process(dt: float) -> void:
	camera.offset = Efeitos.desvio_camera()
	_mover_camera(dt)


## Segue o Zé, olha um pouco para onde ele mira e não mostra o lado de fora.
func _mover_camera(dt: float) -> void:
	var l := mapa.limites
	var quer := zelador.global_position
	var zoom := 1.0
	if estado == Estado.PREPARAR:
		# Mostra a sala inteira, deixando livre a faixa do painel.
		zoom = minf(1.0, minf(VISTA.x / l.size.x, (VISTA.y - 150.0) / l.size.y))
		quer = l.get_center() + Vector2(0, 75.0 / zoom)
	else:
		quer += (zelador.mira - zelador.global_position).limit_length(420.0) * 0.16
		var meia := VISTA / 2.0
		for i in 2:
			quer[i] = l.get_center()[i] if l.size[i] <= VISTA[i] else clampf(quer[i], l.position[i] + meia[i], l.end[i] - meia[i])
	var k := 1.0 if _camera_solta else 1.0 - exp(-7.0 * dt)
	_camera_solta = false
	camera.position = camera.position.lerp(quer, k)
	camera.zoom = camera.zoom.lerp(Vector2(zoom, zoom), k)
	poeira.position = camera.position


func _mudar(novo: Estado) -> void:
	if estado == Estado.QUARTINHO and novo != estado:
		Perfil.gravar_pendente()
	estado = novo
	# Capa e quartinho tapam tudo: a sala por baixo não precisa ser desenhada.
	visible = novo not in [Estado.CAPA, Estado.QUARTINHO]
	atores.process_mode = Node.PROCESS_MODE_INHERIT if novo in [Estado.LUTA, Estado.EXPLORAR] else Node.PROCESS_MODE_DISABLED
	_iluminar(novo in [Estado.LUTA, Estado.EXPLORAR, Estado.PREPARAR] and not Turno.sala.get("tipo", "") in Turno.CALMAS and (Turno.regra(&"apagao", 0.0) > 0.0 or Turno.memorando == &"energia"))
	estado_mudou.emit(novo)


## Refaz a luz da sala, quando muda a opção de teste das tochas.
func reacender() -> void:
	mapa.pintar_tochas(penumbra.color != APAGADO)


## Com as luzes apagadas, as tochas somem e o zelador leva uma lanterna.
func _iluminar(no_escuro: bool) -> void:
	penumbra.color = APAGADO if no_escuro else mapa.andar.ambiente
	_lanterna.forca = 0.9 if no_escuro else 0.0
	for t in get_tree().get_nodes_in_group(&"tochas"):
		t.visible = not no_escuro
	mapa.pintar_tochas(not no_escuro)


# --- fluxo

func mostrar_capa() -> void:
	_esvaziar_sala()
	_mudar(Estado.CAPA)
	Acervo.preparar_o_jogo()


## Montar uma sala trava a tela por um instante. Fecha a cortina, espera ela
## aparecer, carrega o que faltar e só então faz o trabalho.
func passar(trabalho: Callable, precisa: PackedStringArray = []) -> void:
	if passando:
		return
	passando = true
	atores.process_mode = Node.PROCESS_MODE_DISABLED
	cortina_fechou.emit(not Acervo.tem_tudo(precisa))
	Acervo.pedir(precisa, true)
	for i in 2:
		await get_tree().process_frame
	while Acervo.falta_ler(precisa):
		await get_tree().process_frame
	var t := Plataforma.agora()
	trabalho.call()
	Plataforma.etapa("entrar na sala", t)
	passando = false
	cortina_abriu.emit()


func bater_o_ponto() -> void:
	passar(comecar_turno, Acervo.da_primeira_sala())


func ir_treinar() -> void:
	passar(treinar, Acervo.da_primeira_sala())


func ir_continuar() -> void:
	passar(continuar, Acervo.da_primeira_sala() + Acervo.do_andar(Turno.andar_salvo()))


func aceitar_memorando(id: StringName) -> void:
	if estado == Estado.MEMORANDO:
		passar(escolher_memorando.bind(id), Acervo.da_primeira_sala())


## Com a cortina fechada, botão nenhum responde.
func _input(_e: InputEvent) -> void:
	if passando:
		get_viewport().set_input_as_handled()


func ir_ao_quartinho() -> void:
	_esvaziar_sala()
	_mudar(Estado.QUARTINHO)


## Tira tudo da sala. Nos menus ela fica escondida, e quem começa a jogar monta
## a sua: refazer o cenário a cada ida e volta só travava a tela. Com
## "a_vista", monta a sala de treino, que aparece atrás dos memorandos.
func _esvaziar_sala(a_vista := false) -> void:
	_limpar_luta()
	_remover_pecas()
	Turno.novo()
	treino = false
	luta_pendente = false
	zelador.empunhar(Turno.martelo)
	if not _sala_intacta and (a_vista or mapa.andar == null):
		_montar_mapa(Turno.planta("treino"), Turno.dados_andar(0), false, 7)
		_sala_intacta = true
	elif not _sala_intacta:
		_tirar_objetos()
	_camera_solta = true
	zelador.preparar(mapa.entrada)


func _tirar_objetos() -> void:
	chapas.clear()
	for grupo: StringName in [&"objetos", &"saidas", &"premios", &"moveis_da_sala"]:
		for n in get_tree().get_nodes_in_group(grupo):
			n.remove_from_group(grupo)
			n.queue_free()


## Troca o cenário inteiro. Nada da sala anterior sobra.
func _montar_mapa(planta: DadosPlanta, andar: DadosAndar, espelhada: bool, semente: int) -> void:
	var hora := Plataforma.agora()
	_tirar_objetos()
	_sala_intacta = false
	mapa.montar(planta, andar, espelhada, semente)
	Plataforma.etapa("montar o mapa", hora)
	poeira.color = andar.poeira
	_camera_solta = true
	_saidas_prontas = false
	for p in mapa.saidas:
		var s := Saida.new()
		s.position = p
		add_child(s)
	var t := mapa.tamanho()
	for y in t.y:
		for x in t.x:
			var c := Vector2i(x, y)
			var qual: StringName = {"b": andar.quebravel, "B": &"barril", "x": andar.perigo, "o": andar.obstaculo}.get(mapa.letra(c), &"")
			if qual:
				atores.add_child(Objeto.criar(qual, mapa.meio(c)))
	for par: Array in [[&"maquina", mapa.maquina], [&"bebedouro", mapa.bebedouro], [&"papel", mapa.papel]]:
		if par[1] != Vector2.INF:
			var m := Movel.new()
			m.id = par[0]
			m.position = par[1]
			atores.add_child(m)


## Bater o ponto: do segundo turno em diante, o chefe manda memorandos.
func comecar_turno() -> void:
	if Perfil.turnos == 0:
		novo_turno()
		return
	_esvaziar_sala(true)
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
	zelador.empunhar(Turno.martelo)
	_fila.clear()
	_recados.clear()
	Turno.trocas_gratis = int(Perfil.tem_movel(&"radio"))
	for i in int(Turno.memo(&"estoque", 0.0)) + int(Perfil.tem_movel(&"caixa")):
		var tipos := TIPOS_DE_PECA.filter(func(t: StringName) -> bool: return t != &"portal")
		Turno.pecas.append([String(tipos.pick_random()), 0, 0])
	if Turno.memorando == &"estoque":
		reformar()
	while Turno.memorando == &"estagiario" and Turno.melhorias.size() < 3:
		Turno.ganhar(Turno.sortear_melhorias(1)[0].id)
	Turno.sala = Turno.primeira_sala()
	Turno.plantas_vistas.append(Turno.sala.planta)
	if Perfil.tem_movel(&"ideias"):
		_fila.append(&"melhoria")
	entrar_na_sala()
	anunciou.emit(mapa.andar.nome, mapa.andar.frase)


func continuar() -> void:
	if not Turno.carregar():
		ir_ao_quartinho()
		return
	treino = false
	zelador.empunhar(Turno.martelo)
	_fila.clear()
	entrar_na_sala()
	anunciou.emit(mapa.andar.nome, mapa.andar.frase)


func treinar() -> void:
	Turno.novo()
	treino = true
	Turno.martelo = Perfil.martelo
	zelador.empunhar(Turno.martelo)
	_limpar_luta()
	_remover_pecas()
	_montar_mapa(Turno.planta("treino"), Turno.dados_andar(0), false, 7)
	zelador.preparar(mapa.entrada)
	luta_pendente = false
	_espera = 0.8
	_mudar(Estado.LUTA)


## Monta a sala que está em Turno.sala e põe o Zé na entrada.
func entrar_na_sala() -> void:
	_oferta_da_sala = false
	var d := Turno.sala
	_limpar_luta()
	_remover_pecas()
	_montar_mapa(Turno.planta(d.planta), Turno.dados_andar(), d.espelhada, int(d.semente))
	zelador.preparar(mapa.entrada)
	luta_pendente = d.tipo in ["luta", "chefe"]
	_na_sala = 0.0
	_recados.clear()
	recado = "Clique ou arraste para mudar as peças de lugar."
	if luta_pendente:
		_montar_pecas()
	else:
		_abrir_saidas()
		if d.tipo == "almoxarifado":
			_por_premio(&"peca")
	var t := Plataforma.agora()
	Turno.salvar()
	Plataforma.etapa("gravar o turno", t)
	# O andar de cima começa a chegar nas salas calmas, antes do chefe.
	if Turno.passo >= 4 and Turno.andar + 1 < Turno.total_andares():
		Acervo.pedir(Acervo.do_andar(Turno.andar + 1), true)
	_proxima_tela()


## Chamado pela porta quando o Zé passa por ela.
func entrar_na_porta(s: Saida) -> void:
	if estado != Estado.EXPLORAR or passando:
		return
	passar(_atravessar.bind(s.destino), Acervo.da_sala(s.destino))


func _atravessar(destino: Dictionary) -> void:
	var andar := Turno.andar
	Turno.avancar(destino)
	entrar_na_sala()
	if Turno.andar != andar:
		anunciou.emit(mapa.andar.nome, mapa.andar.frase)


func _abrir_saidas() -> void:
	if _saidas_prontas:
		return
	_saidas_prontas = true
	var t := Plataforma.agora()
	var portas := Turno.sortear_portas()
	var nos := get_tree().get_nodes_in_group(&"saidas")
	nos.sort_custom(func(a: Saida, b: Saida) -> bool: return a.position.x < b.position.x)
	# Com menos destinos que portas, as do meio têm preferência.
	if portas.size() == 1 and nos.size() == 3:
		nos = [nos[1]]
	elif portas.size() == 2 and nos.size() == 3:
		nos = [nos[0], nos[2]]
	for i in mini(portas.size(), nos.size()):
		(nos[i] as Saida).abrir(portas[i])
	Plataforma.etapa("abrir as portas", t)


## Arrumar as peças antes de a luta começar.
func preparar() -> void:
	if estado != Estado.EXPLORAR or not luta_pendente:
		return
	zelador.recolher_arma()
	_mudar(Estado.PREPARAR)


## Termina a arrumação e volta para a sala.
func abrir_porta() -> void:
	if estado != Estado.PREPARAR:
		return
	preparador.soltar_no_lugar()
	guardar_pecas()
	_mudar(Estado.EXPLORAR)
	comecar_luta()


func comecar_luta() -> void:
	if not luta_pendente or estado not in [Estado.EXPLORAR, Estado.PREPARAR]:
		return
	luta_pendente = false
	guardar_pecas()
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		p.lugar = p.position
	_grupos = Turno.grupos_da_sala()
	_voltando = Turno.rancorosos.duplicate()
	Turno.rancorosos.clear()
	_alguem_fugiu = false
	apanhou_na_invasao = false
	_goteira.limpar()
	_troca = 12.0
	_espera = 0.9
	_mudar(Estado.LUTA)
	if Turno.no_chefe():
		_grupos.clear()
		var h := chamar_heroi(StringName(Turno.dados_andar().chefe), mapa.chefe)
		h.cair_do_teto()
		anunciou.emit(h.dados.nome, Turno.dados_andar().frase_chefe)
	else:
		_entrar_grupo()


## Fim da luta: o prêmio aparece no meio da sala. As portas abrem depois dele.
func _vencer() -> void:
	Turno.salas_vencidas += 1
	if Turno.andar >= 1 and not apanhou_na_invasao:
		Turno.intacto = true
	if not Turno.riscos().is_empty():
		Turno.riscos_vencidos += 1
	Perfil.conferir()
	if Turno.ultima():
		venceu = true
		_encerrar()
		return
	# Peças que o mago tirou do lugar voltam antes da próxima sala.
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		p.restaurar()
	for grupo: StringName in [&"projeteis", &"perigos"]:
		for n in get_tree().get_nodes_in_group(grupo):
			n.queue_free()
	if Turno.no_chefe():
		zelador.curar(Turno.run.cura_do_chefe)
	var premio := StringName(Turno.sala.premio)
	Turno.limpar_proxima()
	Turno.sala.risco = ""
	_mudar(Estado.EXPLORAR)
	_por_premio(premio)


func _por_premio(id: StringName) -> void:
	var p := Premio.new()
	p.id = id
	p.position = mapa.premio
	atores.add_child.call_deferred(p)


func pegar_premio(id: StringName) -> void:
	_oferta_da_sala = id in [&"melhoria", &"inicio", &"oficina", &"dupla"]
	_recados.clear()
	var aviso := ""
	match id:
		&"melhoria", &"inicio", &"oficina": _fila = [&"melhoria"]
		&"dupla": _fila = [&"melhoria", &"melhoria"]
		&"peca": _fila = [&"peca"]
		&"cafe":
			zelador.curar(int(Turno.bonus(id).valor))
			aviso = "Café quente"
		&"coracao":
			Turno.vida_maxima += 1
			zelador.curar(1)
			aviso = "+1 coração"
		&"gorjeta":
			Turno.gorjetas += int(Turno.bonus(id).valor)
			aviso = "+%d gorjetas" % int(Turno.bonus(id).valor)
		&"vales":
			Perfil.vales += int(Turno.bonus(id).valor)
			Perfil.salvar()
			aviso = "+%d vales" % int(Turno.bonus(id).valor)
		&"reforma":
			reformar()
			aviso = _recados[-1] if _recados else ""
	if Turno.memorando == &"atacado" and Turno.sala.tipo == "luta":
		_fila.append(&"melhoria")
	if aviso:
		Efeitos.texto(zelador.global_position + Vector2(0, -80), aviso, Traco.AMARELO, 26)
		Som.tocar(&"compra", 0.0)
	Perfil.conferir()
	_proxima_tela()


## Encostou na máquina, no bebedouro ou no papel.
func usar_movel(m: Movel) -> void:
	match m.id:
		&"maquina":
			if Turno.memorando == &"estoque":
				Efeitos.texto(m.global_position + Vector2(0, -90), "Quebrada. Fale com o almoxarifado.", Traco.PLACA, 20)
				return
			_sortear_reforma()
			compra_feita = ""
			_mudar(Estado.MAQUINA)
		&"bebedouro":
			m.usado = true
			zelador.curar(Turno.run.cura_do_bebedouro)
			Som.tocar(&"compra", 0.0)
			Efeitos.anel(zelador.global_position, 90.0, Color("7fd6e8"), 0.5)
			Efeitos.texto(zelador.global_position + Vector2(0, -80), "Água gelada. Vida nova.", Color("bfe9ff"), 24)
			Turno.salvar()
		&"papel":
			m.usado = true
			ocorrencia = Turno.sortear_ocorrencia()
			_mudar(Estado.OCORRENCIA)


func _proxima_tela() -> void:
	if _fila.is_empty():
		_mudar(Estado.EXPLORAR)
		if not _recados.is_empty():
			Efeitos.texto(zelador.global_position + Vector2(0, -84), _recados[-1], Traco.PLACA, 19)
			_recados.clear()
		if not luta_pendente and get_tree().get_node_count_in_group(&"premios") == 0:
			_abrir_saidas()
		return
	match _fila.pop_front():
		&"melhoria":
			_preparar_oferta()
			opcoes = Turno.sortear_melhorias(3, fonte_da_oferta)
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


## De onde vêm as etiquetas: do setor da porta, da oficina ou de qualquer lugar.
func _preparar_oferta() -> void:
	fonte_da_oferta = &""
	Turno.nivel_da_oferta = 1
	if not _oferta_da_sala:
		if Turno.melhorias.is_empty():
			fonte_da_oferta = &"inicio"
		return
	match Turno.sala.get("premio", ""):
		"inicio": fonte_da_oferta = &"inicio" if Turno.usados(&"golpe") + Turno.usados(&"volta") < 2 else &""
		"oficina": fonte_da_oferta = &"oficina"
		"melhoria", "dupla": fonte_da_oferta = StringName(Turno.sala.get("setor", ""))
	if Turno.no_chefe():
		Turno.nivel_da_oferta = 2


func escolher_melhoria(id: StringName) -> void:
	if estado != Estado.PREMIO:
		return
	Turno.ganhar(id)
	Turno.nivel_da_oferta = 1
	Perfil.conferir()
	Som.tocar(&"melhoria", 0.0)
	_proxima_tela()


## Paga para sortear outras três etiquetas.
func trocar_etiquetas() -> void:
	if estado == Estado.PREMIO and Turno.pagar(&"troca"):
		Som.tocar(&"compra", 0.0)
		opcoes = Turno.sortear_melhorias(3, fonte_da_oferta)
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
	for i in (2 if tipo == &"portal" else 1):
		Turno.pecas.append([String(tipo), 0, 0])
	_recados.append("%s vai com você para as próximas salas." % ("O par de portais" if tipo == &"portal" else Acervo.ficha_peca(tipo).nome))
	Som.tocar(&"melhoria", 0.0)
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
			"vida":
				Turno.vida = clampi(Turno.vida + n, 1, Turno.vida_maxima)
				zelador.vida = Turno.vida
			"gorjeta": Turno.gorjetas += n
			"melhoria":
				for k in n:
					_fila.push_front(&"melhoria")
			"peca": _fila.push_front(&"peca")
			"reforma": reformar()
			"perde_peca": _perder_peca()
			"perde_melhoria":
				var id: StringName = Turno.melhorias.pick_random()
				Turno.perder(id)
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
	var p: Array = Turno.pecas.pick_random()
	# Meio par de portais não serve para nada: vão os dois.
	Turno.pecas = Turno.pecas.filter(func(x: Array) -> bool: return not is_same(x, p) and not (x[0] == "portal" and p[0] == "portal"))
	_recados.append("A planta comeu: %s." % Acervo.ficha_peca(p[0]).nome.to_lower())


## Reforma um tipo de peça. Sem dizer qual, sorteia entre as que faltam.
func reformar(tipo := &"") -> void:
	var livres := Turno.tipos_sem_reforma()
	if livres.is_empty():
		return
	if tipo == &"":
		tipo = livres.pick_random()
	Turno.reformas.append(tipo)
	_recados.append("Reforma pronta: %s." % Acervo.ficha_peca(tipo).nome.to_lower())


# --- máquina

func fechar_maquina() -> void:
	if estado != Estado.MAQUINA:
		return
	Turno.salvar()
	_mudar(Estado.EXPLORAR)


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
			compra_feita = "%s: como nova. Melhor que nova." % Acervo.ficha_peca(peca_da_maquina).nome
			_sortear_reforma()
		&"surpresa":
			var m: DadosMelhoria = Turno.sortear_melhorias(1)[0]
			Turno.ganhar(m.id)
			zelador.vida = Turno.vida
			compra_feita = "Caiu: %s. %s" % [m.nome, Turno.descrever(m, int(Turno.niveis.get(m.id, 1)))]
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
	_anotar -= dt
	if _anotar <= 0.0 and estado in [Estado.LUTA, Estado.EXPLORAR]:
		_anotar = 0.4
		_anotar_estorvos()
	if estado == Estado.EXPLORAR and luta_pendente and entrada_automatica:
		_na_sala += dt
		if _na_sala > ESPERA_DA_LUTA or zelador.global_position.distance_to(mapa.entrada) > DISTANCIA_DA_ENTRADA or not zelador.arma.na_mao():
			comecar_luta()
		return
	if estado != Estado.LUTA or not entrada_automatica or zelador.vida <= 0:
		return
	Turno.tempo += dt
	var restam := get_tree().get_node_count_in_group(&"herois") + get_tree().get_node_count_in_group(&"chegadas")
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
	if not _grupos.is_empty():
		if restam <= Turno.run.restantes_para_proximo + int(Turno.nivel >= 5) or _tempo_grupo > Turno.run.espera_maxima * (0.7 if Turno.nivel >= 5 else 1.0):
			_entrar_grupo()
	elif restam == 0:
		_espera -= dt
		if _espera <= 0.0:
			_vencer()


func _anotar_estorvos() -> void:
	var lista := []
	for p: Peca in get_tree().get_nodes_in_group(&"pecas"):
		if not p.dados.rasteira and not (p is Estatua and p.tombada):
			lista.append([p.global_position, p.dados.raio])
	for o: Objeto in get_tree().get_nodes_in_group(&"objetos"):
		if not o.rasteiro and o is not Obstaculo:
			lista.append([o.global_position, o.raio])
	for m: Movel in get_tree().get_nodes_in_group(&"moveis_da_sala"):
		lista.append([m.global_position, 28.0])
	mapa.anotar_estorvos(lista)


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


## O grupo cai do teto em volta do Zé, em um ou dois pontos da sala.
func _entrar_grupo() -> void:
	var g: PackedStringArray = _grupos.pop_front()
	_tempo_grupo = 0.0
	var pontos := _pontos_de_chegada(2 if g.size() > 3 else 1)
	for i in g.size():
		anunciar_chegada(StringName(g[i]), pontos[i % pontos.size()], i, "", i == 0 and Turno.regra(&"vip", 0.0) > 0.0)
	for i in _voltando.size():
		anunciar_chegada(StringName(_voltando[i][0]), pontos[0], g.size() + i, _voltando[i][1])
	_voltando.clear()
	Som.tocar(&"porta")


## Nem em cima do Zé, nem longe demais para se ver.
func _pontos_de_chegada(n: int) -> Array[Vector2]:
	var z := zelador.global_position
	var lista := mapa.chegadas.duplicate()
	var notas := {}
	for p: Vector2 in lista:
		notas[p] = _nota_da_chegada(p, z)
	lista.sort_custom(func(a: Vector2, b: Vector2) -> bool: return notas[a] < notas[b])
	var escolhidos: Array[Vector2] = []
	for p: Vector2 in lista:
		if escolhidos.size() < n and escolhidos.all(func(o: Vector2) -> bool: return o.distance_to(p) > 260.0):
			escolhidos.append(p)
	if escolhidos.is_empty():
		escolhidos.append(mapa.ponto_solto(z, 300.0, 520.0))
	return escolhidos


func _nota_da_chegada(p: Vector2, z: Vector2) -> float:
	var d := p.distance_to(z)
	return (900.0 - d) if d < 250.0 else absf(d - 430.0) + randf() * 160.0


## Marca o lugar no chão; o herói cai ali um instante depois.
func anunciar_chegada(tipo: StringName, perto: Vector2, i := 0, nome := "", vip := false) -> void:
	var c := Chegada.new()
	c.tipo = tipo
	c.nome = nome
	c.vip = vip
	var a := i * 2.4
	c.position = mapa.prender(perto + Vector2.from_angle(a) * (0.0 if i == 0 else 30.0 + i * 15.0))
	c._t = -i * 0.1
	atores.add_child.call_deferred(c)


## Com "volta_de", o herói é um fugitivo rancoroso com esse nome.
func chamar_heroi(tipo: StringName, onde: Vector2, volta_de := "", vip := false) -> Heroi:
	var t := Plataforma.agora()
	var h: Heroi = Acervo.cena(PASTA_HEROIS % [tipo, tipo]).instantiate()
	h.alvo = zelador
	h.position = onde
	h.rancoroso = volta_de != ""
	h.vip = vip and not h.dados.chefe
	h.nome = volta_de if volta_de else Turno.NOMES[String(tipo)].pick_random()
	h.expulso.connect(_ao_expulsar)
	h.fugiu.connect(_ao_fugir)
	h.chamou.connect(func(quem: StringName, quantos: int) -> void:
		var pontos := _pontos_de_chegada(2)
		for i in quantos:
			anunciar_chegada(quem, pontos[i % pontos.size()], i))
	atores.add_child(h)
	Plataforma.etapa("chegou " + tipo, t)
	return h


func _ao_expulsar(h: Heroi) -> void:
	if Turno.tem(&"extra") and Turno.expulsos % Turno.HEROIS_POR_VIDA == 0:
		zelador.curar(1)
	if not treino:
		_dar_gorjeta(h)
	if h.dados.chefe:
		if not treino:
			Turno.chefes.append(String(h.tipo))
			Perfil.venceu_chefe()
		_grupos.clear()
		for n in get_tree().get_nodes_in_group(&"perigos") + get_tree().get_nodes_in_group(&"projeteis") + get_tree().get_nodes_in_group(&"chegadas"):
			n.remove_from_group(&"chegadas")
			n.queue_free()
		for o: Heroi in Heroi.todos:
			o.fuga = Heroi.Fuga.DE_MEDO
	var acabou := _grupos.is_empty()
	for o: Heroi in Heroi.todos:
		if o.fuga != Heroi.Fuga.DE_MEDO:
			acabou = false
	if not treino:
		Perfil.conferir()
	if acabou and not treino:
		Efeitos.camera_lenta(0.7)
		Efeitos.impacto(0.12, 12)


## Nem todo herói deixa gorjeta. Armadilha e boas sequências ajudam.
func _dar_gorjeta(h: Heroi) -> void:
	var run := Turno.run
	var chance := run.chance_de_gorjeta * (2.0 if Turno.tem(&"pote") else 1.0)
	var n := run.gorjeta_chefe if h.dados.chefe else int(randf() < chance)
	# Armadilha e sequência caprichada tentam a sorte de novo.
	n += int(h.saiu_por_armadilha and randf() < chance)
	n += int(zelador.arma.combo >= run.acertos_para_gorjeta and randf() < chance)
	if h.vip:
		n += run.gorjeta_vip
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


## Caixote quebrado: às vezes tinha gorjeta, raramente um coração.
func quebraram(q: Quebravel) -> void:
	if treino or not entrada_automatica:
		return
	if Turno.vida < Turno.vida_maxima and randf() < Quebravel.CHANCE_DE_CORACAO:
		var c := Moeda.new()
		c.coracao = true
		c.position = q.position
		c.dono = zelador
		atores.add_child.call_deferred(c)
	elif randf() < Quebravel.CHANCE_DE_GORJETA:
		Turno.gorjetas += 1
		var m := Moeda.new()
		m.position = q.position
		m.dono = zelador
		atores.add_child.call_deferred(m)


## Por onde um herói foge: a corda mais próxima.
func saida_de_fuga(p: Vector2) -> Vector2:
	var melhor := mapa.entrada
	for c in mapa.chegadas:
		if c.distance_squared_to(p) < melhor.distance_squared_to(p):
			melhor = c
	return melhor


func _ao_fugir(h: Heroi) -> void:
	if h.fuga == Heroi.Fuga.COM_RANCOR:
		Turno.rancorosos.append([String(h.tipo), h.nome])
		Efeitos.texto(h.global_position + Vector2(0, -40), "%s fugiu e vai voltar!" % h.nome, Color("ffb3a0"), 24)
		Som.tocar(&"fuga")


func _limpar_luta() -> void:
	for grupo: StringName in [&"herois", &"projeteis", &"ecos", &"perigos", &"chegadas"]:
		for n in get_tree().get_nodes_in_group(grupo):
			if n is Heroi:
				(n as Heroi).sair_da_lista()
			n.remove_from_group(grupo)
			n.queue_free()
	_grupos.clear()
	fogo.apagar()
	Efeitos.limpar()


# --- peças

func criar_peca(tipo: StringName, onde: Vector2) -> Peca:
	var p: Peca = Acervo.cena(PASTA_PECAS % tipo).instantiate()
	p.position = onde
	atores.add_child(p)
	return p


func guardar_pecas() -> void:
	var nos := get_tree().get_nodes_in_group(&"pecas")
	if treino or nos.size() != Turno.pecas.size():
		return
	Turno.pecas = nos.map(func(p: Peca) -> Array: return [String(p.tipo), p.position.x, p.position.y])


## Distribui as peças do Zé pelos lugares da planta. Portais ficam afastados.
func _montar_pecas() -> void:
	_remover_pecas()
	var vagas := mapa.vagas.duplicate()
	vagas.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x + a.y * 0.3 < b.x + b.y * 0.3)
	var usadas: Array[Vector2] = []
	var portais := Turno.pecas.filter(func(p: Array) -> bool: return p[0] == "portal")
	for i in mini(portais.size(), 2):
		var v: Vector2 = vagas.pop_front() if i == 0 else vagas.pop_back()
		criar_peca(&"portal", v)
		usadas.append(v)
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = int(Turno.sala.semente)
	for d: Array in Turno.pecas:
		if d[0] == "portal":
			continue
		var onde := Vector2.INF
		if not vagas.is_empty():
			onde = vagas.pop_at(sorteio.randi() % vagas.size())
		else:
			for t in 60:
				var p := mapa.ponto_solto(mapa.premio, 90.0, 620.0)
				if usadas.all(func(u: Vector2) -> bool: return u.distance_to(p) > 100.0) and p.distance_to(mapa.entrada) > 130.0:
					onde = p
					break
			if onde == Vector2.INF:
				onde = mapa.ponto_solto(mapa.premio, 90.0, 620.0)
		criar_peca(StringName(d[0]), onde)
		usadas.append(onde)


func _remover_pecas() -> void:
	for p in get_tree().get_nodes_in_group(&"pecas"):
		p.remove_from_group(&"pecas")
		p.queue_free()


func _unhandled_input(e: InputEvent) -> void:
	if estado == Estado.PREPARAR and e.is_action_pressed(&"confirmar"):
		abrir_porta()
	elif estado == Estado.EXPLORAR and luta_pendente and e.is_action_pressed(&"confirmar"):
		get_viewport().set_input_as_handled()
		preparar()
	elif estado == Estado.MAQUINA and (e.is_action_pressed(&"maquina") or e.is_action_pressed(&"ui_cancel")):
		fechar_maquina()
	elif treino and estado == Estado.LUTA and e is InputEventKey and e.pressed and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		treino_guerreiros = e.physical_keycode - KEY_0
	elif treino and estado == Estado.LUTA and e.is_action_pressed(&"treino_mais"):
		treino_guerreiros = mini(4, treino_guerreiros + 1)
	elif treino and estado == Estado.LUTA and e.is_action_pressed(&"treino_menos"):
		treino_guerreiros = maxi(1, treino_guerreiros - 1)
