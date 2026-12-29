extends Node
## Autoload "Perfil": o que fica de um turno para o outro. Vales, móveis do
## quartinho, feitos, martelo escolhido e periculosidade.
## Regra da casa: o que se libera abre jeitos novos de jogar; poder puro é pouco.

signal conquistou(feito: DadosFeito)
signal modelo_novo(arma: DadosMartelo)

const ARQUIVO := "user://perfil.json"
const RESERVA := "user://perfil.bak"
const MARTELOS: Array[StringName] = [&"padrao", &"borracha", &"bumerangue", &"bigorna", &"gelado", &"rodo", &"pregadora", &"desentupidor",
	&"rodo_vapor", &"rodo_espanador", &"pregadora_rebite", &"pregadora_grampo", &"desentupidor_roda", &"desentupidor_bomba"]
const NIVEL_MAXIMO := 6

var vales := 0
var moveis: Array[StringName] = []
var feitos: Array[StringName] = []
var turnos := 0
var vitorias := 0
var expulsos := 0
var martelo := &"padrao"
var nivel := 0
var nivel_liberado := 0
## Maior periculosidade vencida com cada martelo.
var vitorias_com: Dictionary = {}
## Como terminou o último turno, para o Zé comentar.
var ultimo: Dictionary = {}
## Chefes vencidos com cada família de arma: liberam os outros modelos.
var chefes_com: Dictionary = {}
## O modelo que está no gancho de cada família.
var modelo_de: Dictionary = {}

## Os testes e o robô desligam: não leem nem gravam o perfil de verdade.
var salvar_ligado := true

const ESPERA_PARA_GRAVAR := 0.5
var _grava_em := 0.0
var _feitos: Array[DadosFeito] = []
var _moveis: Dictionary[StringName, DadosMelhoria] = {}


## Fichas das armas, sempre na memória. Sem isto a Godot as solta e relê do
## disco: no Switch, o quartinho relia 29 por quadro.
var _fichas: Dictionary[StringName, DadosMartelo] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	for id in MARTELOS:
		dados_martelo(id)
	for n in ResourceLoader.list_directory("res://dados/feitos/"):
		_feitos.append(load("res://dados/feitos/" + n))
	_feitos.sort_custom(func(a: DadosFeito, b: DadosFeito) -> bool: return a.ordem < b.ordem)
	for n in ResourceLoader.list_directory("res://dados/moveis/"):
		var m: DadosMelhoria = load("res://dados/moveis/" + n)
		_moveis[m.id] = m
	_carregar()


## Perfil em branco, sem tocar no arquivo. Para testes.
func usar_vazio() -> void:
	salvar_ligado = false
	vales = 0
	moveis.clear()
	feitos.clear()
	turnos = 0
	vitorias = 0
	expulsos = 0
	martelo = &"padrao"
	nivel = 0
	nivel_liberado = 0
	vitorias_com = {}
	ultimo = {}
	chefes_com = {}
	modelo_de = {}


# --- consultas

func lista_de_feitos() -> Array[DadosFeito]:
	return _feitos


func movel(id: StringName) -> DadosMelhoria:
	return _moveis[id]


func tem_movel(id: StringName) -> bool:
	return id in moveis


## O feito que libera isto, se ainda faltar cumprir. "o_que" é como "melhoria:vela".
func trancado_por(o_que: String) -> DadosFeito:
	for f in _feitos:
		if o_que in f.libera and f.id not in feitos:
			return f
	return null


func liberado(o_que: String) -> bool:
	if o_que.begins_with("martelo:") and falta_vencer(StringName(o_que.trim_prefix("martelo:"))) > 0:
		return false
	return trancado_por(o_que) == null


## Quantos chefes ainda faltam, com esta família de arma, para liberar o modelo.
func falta_vencer(id: StringName) -> int:
	var d := dados_martelo(id)
	return maxi(0, d.pede_chefes - int(chefes_com.get(String(d.familia), 0)))


func venceu_chefe() -> void:
	var f := Turno.familia()
	var antes := MARTELOS.filter(func(m: StringName) -> bool: return liberado("martelo:" + m))
	chefes_com[f] = int(chefes_com.get(f, 0)) + 1
	for m in MARTELOS:
		if m not in antes and liberado("martelo:" + m):
			modelo_novo.emit(dados_martelo(m))
	salvar()


## Os modelos de uma família, na ordem em que se liberam. O martelo tem um gancho por modelo.
func modelos(familia: StringName) -> Array[StringName]:
	return MARTELOS.filter(func(m: StringName) -> bool: return dados_martelo(m).familia == familia)


## O modelo no gancho de uma arma.
func no_gancho(base: StringName) -> StringName:
	var d := dados_martelo(base)
	return base if d.familia == &"martelo" else StringName(modelo_de.get(String(d.familia), base))


## A ficha é a mesma para todos: quem precisar mudar um número faz uma cópia.
func dados_martelo(id: StringName) -> DadosMartelo:
	if not _fichas.has(id):
		_fichas[id] = load("res://dados/martelo.tres" if id == &"padrao" else "res://dados/martelos/%s.tres" % id)
	return _fichas[id]


# --- feitos

## [quanto já fez, quanto precisa]. Os de um turno só olham o turno atual.
func progresso(id: StringName) -> Array:
	match id:
		&"primeiro": return [turnos, 1]
		&"norma": return [int("fiscal" in Turno.chefes), 1]
		&"combo": return [Turno.melhor_combo, 8]
		&"gorjeta": return [Turno.gorjetas, 50]
		&"armadilha": return [Turno.por_armadilha, 25]
		&"vassoura": return [Turno.por_vassoura, 8]
		&"combinacao": return [int(Turno.melhorias.any(func(m: StringName) -> bool: return Turno.melhoria(m).espaco == &"dupla")), 1]
		&"intacto": return [int(Turno.intacto), 1]
		&"galante": return [vitorias, 1]
		&"risco": return [Turno.riscos_vencidos, 3]
		&"cem": return [expulsos, 150]
		&"perigo": return [maxi(0, vitorias_com.values().max() if not vitorias_com.is_empty() else 0), 3]
	return [0, 1]


func conferir() -> void:
	for f in _feitos:
		if f.id in feitos:
			continue
		var p := progresso(f.id)
		if p[0] >= p[1]:
			feitos.append(f.id)
			vales += f.vales
			Turno.feitos_novos.append(String(f.id))
			conquistou.emit(f)
			salvar_logo()


# --- fim do turno e compras

## Paga os vales do turno e devolve o extrato: [texto, vales] por linha.
func fechar_turno(venceu: bool) -> Array:
	var run := Turno.run
	var vencidas := Turno.salas_vencidas
	var extrato := []
	if vencidas > 0:
		extrato.append(["%d %s" % [vencidas, "sala limpa" if vencidas == 1 else "salas limpas"], vencidas * run.vales_por_sala])
	if not Turno.chefes.is_empty():
		extrato.append(["Chefes", Turno.chefes.size() * run.vales_por_chefe])
	if venceu:
		extrato.append(["Turno completo", run.vales_por_vitoria])
	var soma := 0
	for linha: Array in extrato:
		soma += linha[1]
	if Turno.nivel > 0 and soma > 0:
		var extra := ceili(soma * 0.15 * Turno.nivel)
		extrato.append(["Periculosidade %d" % Turno.nivel, extra])
		soma += extra
	vales += soma
	turnos += 1
	expulsos += Turno.expulsos
	ultimo = {venceu = venceu, andar = Turno.andar, algoz = Turno.algoz, martelo = String(Turno.martelo), memorando = String(Turno.memorando)}
	if venceu:
		vitorias += 1
		vitorias_com[String(Turno.martelo)] = maxi(int(vitorias_com.get(String(Turno.martelo), 0)), Turno.nivel)
		nivel_liberado = mini(NIVEL_MAXIMO, maxi(nivel_liberado, Turno.nivel + 1))
	conferir()
	salvar()
	return extrato


func comprar_movel(id: StringName) -> bool:
	var preco := int(_moveis[id].valor)
	if tem_movel(id) or vales < preco:
		return false
	vales -= preco
	moveis.append(id)
	salvar()
	return true


func equipar(id: StringName) -> bool:
	if not liberado("martelo:" + id):
		return false
	martelo = id
	modelo_de[String(dados_martelo(id).familia)] = String(id)
	salvar_logo()
	return true


func trocar_nivel() -> void:
	nivel = (nivel + 1) % (nivel_liberado + 1)
	salvar_logo()


# --- arquivo

## Para o que se troca várias vezes seguidas, como a arma: junta as mudanças e
## grava uma vez só. No cartão SD, gravar trava a tela.
func salvar_logo() -> void:
	_grava_em = ESPERA_PARA_GRAVAR
	set_process(true)


func gravar_pendente() -> void:
	if _grava_em > 0.0:
		salvar()


func _process(dt: float) -> void:
	_grava_em = maxf(0.001, _grava_em - dt)
	# Feito conquistado no meio da luta espera ela acabar: gravar trava a tela.
	if _grava_em <= 0.001 and not (Sala.atual and Sala.atual.estado == Sala.Estado.LUTA and not get_tree().paused):
		salvar()


## HOME, trocar de janela ou fechar: não dá para esperar.
func _notification(o_que: int) -> void:
	if o_que in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_EXIT_TREE]:
		gravar_pendente()


func salvar() -> void:
	_grava_em = 0.0
	set_process(false)
	if not salvar_ligado:
		return
	# Guarda a versão anterior: se faltar luz no meio da gravação, ela vale.
	if not _ler(ARQUIVO).is_empty():
		DirAccess.copy_absolute(ARQUIVO, RESERVA)
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({vales = vales, moveis = moveis, feitos = feitos, turnos = turnos, vitorias = vitorias, expulsos = expulsos, martelo = martelo, nivel = nivel, nivel_liberado = nivel_liberado, vitorias_com = vitorias_com, ultimo = ultimo, chefes_com = chefes_com, modelo_de = modelo_de}, "\t"))


func _ler(caminho: String) -> Dictionary:
	if not FileAccess.file_exists(caminho):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(caminho)) != OK:
		return {}
	return j.data if j.data is Dictionary else {}


func _carregar() -> void:
	var d := _ler(ARQUIVO)
	if d.is_empty():
		d = _ler(RESERVA)
	vales = int(d.get("vales", 0))
	for id: String in d.get("moveis", []):
		if _moveis.has(id):
			moveis.append(StringName(id))
	for id: String in d.get("feitos", []):
		feitos.append(StringName(id))
	turnos = int(d.get("turnos", 0))
	vitorias = int(d.get("vitorias", 0))
	expulsos = int(d.get("expulsos", 0))
	nivel_liberado = clampi(int(d.get("nivel_liberado", 0)), 0, NIVEL_MAXIMO)
	nivel = clampi(int(d.get("nivel", 0)), 0, nivel_liberado)
	vitorias_com = d.get("vitorias_com", {})
	ultimo = d.get("ultimo", {})
	chefes_com = d.get("chefes_com", {})
	for f: String in d.get("modelo_de", {}):
		if StringName(d.modelo_de[f]) in MARTELOS:
			modelo_de[f] = d.modelo_de[f]
	martelo = StringName(d.get("martelo", "padrao"))
	if martelo not in MARTELOS or not liberado("martelo:" + martelo):
		martelo = &"padrao"
