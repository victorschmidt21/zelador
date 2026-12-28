extends Node
## Autoload "Turno": o estado da run atual. Salva sozinho a cada preparação.

const ARQUIVO := "user://turno.json"
const PECAS_INICIAIS := [["pilar", 380, 330], ["pilar", 820, 330], ["caldeirao", 600, 300], ["sino", 600, 520]]
const NOMES := {
	"guerreiro": ["Brutus", "Durval", "Aço Neto", "Magnus", "Osvaldo"],
	"ladino": ["Mãozinha", "Sombra", "Gato", "Tico", "Vulto"],
	"cleriga": ["Irmã Dores", "Luzia", "Glória", "Benta"],
	"arqueira": ["Flecha", "Celina", "Pontaria", "Íris"],
	"bardo": ["Refrão", "Zé Alaúde", "Dó Maior", "Serenata"],
	"mago": ["Alcides", "Bartô", "Merlindo", "Presto"],
	"paladino": ["Dom Áureo", "Justo", "Clemente", "Vitório"],
	"fiscal": ["Dona Norma"],
	"galante": ["Sir Galante"],
}
const HEROIS_POR_VIDA := 6

var invasao := 0
var vida := 5
var vida_maxima := 5
var melhorias: Array[StringName] = []
## Cada peça: [tipo, x, y].
var pecas: Array = []
## Heróis que fugiram e voltam na próxima invasão: [tipo, nome].
var rancorosos: Array = []

## Dinheiro da run, gasto na máquina durante a preparação.
var gorjetas := 0
## Quantas vezes comprou cada coisa. O preço sobe.
var compras: Dictionary = {}
## Tipos de peça reformados.
var reformas: Array[StringName] = []
## O rádio dá uma por invasão.
var trocas_gratis := 0
## A invasão escolhida no mural: {tema, frase, grupos, condicao, bonus}.
var proxima: Dictionary = {}
## O que as ocorrências trouxeram para a próxima invasão.
var condicao_extra := &""
var convidados: Array = []
var ocorrencias_vistas: Array = []

## O que o turno leva do quartinho.
var martelo := &"padrao"
var memorando := &""
var nivel := 0
## O gato ainda pode levar um golpe?
var gato := false

var chefes: Array = []
var por_vassoura := 0
var riscos_vencidos := 0
## Venceu alguma invasão, da 3ª em diante, sem apanhar?
var intacto := false
var algoz := ""
var feitos_novos: Array = []

var expulsos := 0
var por_armadilha := 0
var melhor_combo := 0
var tempo := 0.0

## Os testes desligam para não tocar no jogo salvo.
var salvar_ligado := true

var _catalogo: Dictionary[StringName, DadosMelhoria] = {}
var _fixas: Dictionary[int, DadosInvasao] = {}
var _temas: Array[DadosTema] = []
var _condicoes: Dictionary[StringName, DadosMelhoria] = {}
var _bonus: Dictionary[StringName, DadosMelhoria] = {}
var _maquina: Dictionary[StringName, DadosMelhoria] = {}
var _ocorrencias: Dictionary[String, DadosOcorrencia] = {}
var _memorandos: Dictionary[StringName, DadosMelhoria] = {}

@onready var run: DadosRun = load("res://dados/run.tres")


func _ready() -> void:
	for d: DadosMelhoria in _carregar_pasta("res://dados/melhorias/"):
		_catalogo[d.id] = d
	for d: DadosInvasao in _carregar_pasta("res://dados/invasoes/"):
		_fixas[d.posicao] = d
	for d: DadosTema in _carregar_pasta("res://dados/temas/"):
		_temas.append(d)
	for par: Array in [["condicoes", _condicoes], ["bonus", _bonus], ["maquina", _maquina], ["memorandos", _memorandos]]:
		for d: DadosMelhoria in _carregar_pasta("res://dados/%s/" % par[0]):
			par[1][d.id] = d
	for d: DadosOcorrencia in _carregar_pasta("res://dados/ocorrencias/"):
		_ocorrencias[d.resource_path.get_file().get_basename()] = d
	novo()


func _carregar_pasta(pasta: String) -> Array[Resource]:
	var lista: Array[Resource] = []
	# ResourceLoader também enxerga os arquivos no jogo exportado.
	var nomes := ResourceLoader.list_directory(pasta)
	nomes.sort()
	for n in nomes:
		lista.append(load(pasta + n))
	return lista


func novo() -> void:
	invasao = 0
	vida_maxima = (load("res://dados/zelador.tres") as DadosZelador).vida
	vida = vida_maxima
	melhorias.clear()
	pecas = PECAS_INICIAIS.duplicate(true)
	rancorosos.clear()
	gorjetas = 0
	trocas_gratis = 0
	compras.clear()
	reformas.clear()
	limpar_proxima()
	ocorrencias_vistas.clear()
	martelo = &"padrao"
	memorando = &""
	nivel = 0
	gato = false
	chefes.clear()
	por_vassoura = 0
	riscos_vencidos = 0
	intacto = false
	algoz = ""
	feitos_novos.clear()
	expulsos = 0
	por_armadilha = 0
	melhor_combo = 0
	tempo = 0.0


## Veste o turno novo com o que está no quartinho.
func vestir(novo_memorando := &"") -> void:
	martelo = Perfil.martelo
	nivel = Perfil.nivel
	memorando = novo_memorando
	if Perfil.tem_movel(&"cama"):
		vida_maxima += 1
	if nivel >= 6:
		vida_maxima -= 1
	vida_maxima = maxi(1, vida_maxima - int(memo(&"estagiario", 0.0)))
	vida = vida_maxima
	if Perfil.tem_movel(&"cafeteira"):
		gorjetas = 8
	gato = Perfil.tem_movel(&"gato")


## Número do memorando do turno, ou o padrão se for outro.
func memo(id: StringName, padrao: float) -> float:
	return _memorandos[id].valor if memorando == id else padrao


func dados_memorando(id: StringName) -> DadosMelhoria:
	return _memorandos[id]


func sortear_memorandos() -> Array:
	var livres := _memorandos.values().filter(func(m: DadosMelhoria) -> bool: return Perfil.liberado("memorando:" + m.id))
	livres.shuffle()
	return livres.slice(0, 3)


## A invasão que vem, já com quem as ocorrências convidaram.
func invasao_atual() -> DadosInvasao:
	var d: DadosInvasao
	if fixa():
		d = _fixas[invasao].duplicate()
	else:
		if proxima.is_empty():
			proxima = sortear_avisos()[0]
		d = DadosInvasao.new()
		d.nome = proxima.tema
		d.grupos = PackedStringArray(proxima.grupos)
		d.condicao = StringName(proxima.condicao)
		d.bonus = PackedStringArray(proxima.bonus)
	for tipo: String in convidados:
		var g := d.grupos.duplicate()
		g[0] += " " + tipo
		d.grupos = g
	return d


## Invasão de lugar marcado: a primeira e os chefes.
func fixa() -> bool:
	return _fixas.has(invasao)


func total_invasoes() -> int:
	return run.grupos.size()


func ultima() -> bool:
	return invasao == total_invasoes() - 1


func limpar_proxima() -> void:
	proxima = {}
	condicao_extra = &""
	convidados.clear()


## Os riscos ligados agora: o do mural e o da ocorrência.
func riscos() -> Array[DadosMelhoria]:
	var lista: Array[DadosMelhoria] = []
	for id in _condicoes:
		if id == condicao_extra or id == StringName(proxima.get("condicao", "")):
			lista.append(_condicoes[id])
	return lista


## Número do risco, ou o padrão se ele não estiver valendo.
func regra(id: StringName, padrao: float) -> float:
	return _condicoes[id].valor if id == condicao_extra or id == StringName(proxima.get("condicao", "")) else padrao


func condicao(id: StringName) -> DadosMelhoria:
	return _condicoes.get(id)


func bonus(id: StringName) -> DadosMelhoria:
	return _bonus[id]


# --- mural de avisos

## Três turmas diferentes. Quanto maior o risco, melhor o prêmio.
func sortear_avisos() -> Array[Dictionary]:
	var temas := _temas.filter(func(t: DadosTema) -> bool: return t.desde <= invasao)
	temas.shuffle()
	var lista: Array[Dictionary] = []
	var ids := _condicoes.keys()
	ids.shuffle()
	for i in 3:
		var t: DadosTema = temas[i % temas.size()]
		var risco := "" if i == 0 or (i == 1 and nivel < 2 and randf() < 0.6) else String(ids[i])
		var premios: Array = [["cafe"], ["gorjeta"]].pick_random() if i == 0 else ([["peca"], ["reforma"]].pick_random() if i == 1 else [["dupla"], ["dupla"], ["peca", "gorjeta"], ["reforma", "cafe"]].pick_random())
		if risco and i == 1:
			premios = premios + ["cafe"]
		premios = premios.map(func(b: String) -> String: return b if _serve(b) else "gorjeta")
		if premios == ["gorjeta", "gorjeta"]:
			premios = ["dupla"]
		var verba := float(run.orcamentos[invasao]) * (_condicoes[&"cheia"].valor if risco == "cheia" else 1.0)
		lista.append({tema = t.nome, frase = t.frase, condicao = risco, bonus = premios, grupos = _montar_grupos(t, roundi(verba))})
	return lista


func _serve(b: String) -> bool:
	if b == "peca":
		return pecas.size() < run.limite_de_pecas
	return b != "reforma" or not tipos_sem_reforma().is_empty()


func _custo(tipo: String) -> int:
	return (load("res://dados/herois/%s.tres" % tipo) as DadosHeroi).custo


func _montar_grupos(t: DadosTema, verba: int) -> Array:
	var n := run.grupos[invasao]
	var tipos := Array(t.tipos).filter(func(x: String) -> bool: return (load("res://dados/herois/%s.tres" % x) as DadosHeroi).desde <= invasao)
	var lista: Array = []
	var sobra := 0
	for i in n:
		var resta := verba / n + (verba % n if i == n - 1 else 0) + sobra
		var g: Array[String] = []
		# Quem dá nome à turma aparece no começo e no fim.
		if i == 0 or i == n - 1:
			for x in t.obrigatorios:
				g.append(x)
				resta -= _custo(x)
		while g.size() < run.maior_grupo:
			var cabem := tipos.filter(func(x: String) -> bool:
				# Apoio demais no mesmo grupo vira muralha.
				return _custo(x) <= resta and (x in ["guerreiro", "ladino", "arqueira"] or g.count(x) == 0))
			if cabem.is_empty():
				break
			var x: String = cabem.pick_random()
			g.append(x)
			resta -= _custo(x)
		sobra = resta
		lista.append(" ".join(g))
	return lista


# --- máquina, reformas e ocorrências

func tipos_sem_reforma() -> Array[StringName]:
	var lista: Array[StringName] = []
	for p: Array in pecas:
		var t := StringName(p[0])
		if t not in lista and t not in reformas:
			lista.append(t)
	return lista


func item(id: StringName) -> DadosMelhoria:
	return _maquina[id]


func preco(id: StringName) -> int:
	var base := run.trocar_etiquetas if id == &"troca" else int(_maquina[id].valor)
	if id == &"troca" and trocas_gratis > 0:
		return 0
	return ceili(base * (1.5 if nivel >= 3 else 1.0)) + int(compras.get(String(id), 0)) * run.aumento_por_compra


func pagar(id: StringName) -> bool:
	var p := preco(id)
	if gorjetas < p:
		return false
	gorjetas -= p
	if id == &"troca" and trocas_gratis > 0:
		trocas_gratis -= 1
		return true
	compras[String(id)] = int(compras.get(String(id), 0)) + 1
	return true


func sortear_ocorrencia() -> DadosOcorrencia:
	var livres := _ocorrencias.keys().filter(func(k: String) -> bool: return k not in ocorrencias_vistas)
	if livres.is_empty():
		livres = _ocorrencias.keys()
	var k: String = livres.pick_random()
	ocorrencias_vistas.append(k)
	return _ocorrencias[k]


func ocorrencia(id: String) -> DadosOcorrencia:
	return _ocorrencias[id]


func melhoria(id: StringName) -> DadosMelhoria:
	return _catalogo[id]


func tem(id: StringName) -> bool:
	return id in melhorias


## Valor da melhoria, ou o padrão se o zelador não a tiver.
func valor(id: StringName, padrao: float) -> float:
	return _catalogo[id].valor if id in melhorias else padrao


func sortear_melhorias(n := 3) -> Array[DadosMelhoria]:
	var livres: Array[DadosMelhoria] = []
	var duplas: Array[DadosMelhoria] = []
	for id in _catalogo:
		var d := _catalogo[id]
		if tem(id) or not Perfil.liberado("melhoria:" + id):
			continue
		if d.requer.is_empty():
			livres.append(d)
		elif Array(d.requer).all(func(r: String) -> bool: return tem(StringName(r))):
			duplas.append(d)
	livres.shuffle()
	duplas.shuffle()
	var lista := livres.slice(0, n)
	# Combinação liberada quase sempre aparece: é o prêmio de quem planejou.
	if not duplas.is_empty() and randf() < 0.8:
		if lista.size() == n:
			lista.pop_back()
		lista.append(duplas[0])
	return lista


## Combinação que esta melhoria abriria com as que o zelador já tem.
func abriria(id: StringName) -> DadosMelhoria:
	for outra in _catalogo:
		var d := _catalogo[outra]
		if String(id) in d.requer and not tem(outra) and Array(d.requer).all(func(r: String) -> bool: return r == String(id) or tem(StringName(r))):
			return d
	return null


func ganhar(id: StringName) -> void:
	melhorias.append(id)
	if id == &"marmita":
		vida_maxima += 1
		vida = mini(vida_maxima, vida + 2)


func curar(n: int) -> void:
	vida = mini(vida_maxima, vida + n)


func contar_expulso(armadilha: bool) -> void:
	expulsos += 1
	if armadilha:
		por_armadilha += 1


func salvar() -> void:
	if not salvar_ligado:
		return
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			martelo = martelo, memorando = memorando, nivel = nivel, gato = gato, chefes = chefes, por_vassoura = por_vassoura, riscos_vencidos = riscos_vencidos, intacto = intacto, feitos_novos = feitos_novos,
			gorjetas = gorjetas, compras = compras, reformas = reformas, proxima = proxima, condicao_extra = condicao_extra, convidados = convidados, ocorrencias_vistas = ocorrencias_vistas,
			invasao = invasao, vida = vida, vida_maxima = vida_maxima, melhorias = melhorias, pecas = pecas,
			rancorosos = rancorosos, expulsos = expulsos, por_armadilha = por_armadilha, melhor_combo = melhor_combo, tempo = tempo,
		}))


func apagar_salvo() -> void:
	if salvar_ligado and FileAccess.file_exists(ARQUIVO):
		DirAccess.remove_absolute(ARQUIVO)


## Número da invasão salva, ou -1 se não houver jogo salvo utilizável.
func invasao_salva() -> int:
	var d := _ler()
	return int(d.invasao) if d else -1


func carregar() -> bool:
	var d := _ler()
	if not d:
		return false
	novo()
	invasao = int(d.invasao)
	vida = int(d.vida)
	vida_maxima = int(d.vida_maxima)
	for id: String in d.melhorias:
		if _catalogo.has(id):
			melhorias.append(StringName(id))
	pecas = d.pecas
	gorjetas = int(d.gorjetas)
	compras = d.compras
	for t: String in d.reformas:
		reformas.append(StringName(t))
	proxima = d.proxima
	condicao_extra = StringName(d.condicao_extra)
	convidados = d.convidados
	ocorrencias_vistas = d.ocorrencias_vistas
	rancorosos = d.rancorosos
	expulsos = int(d.expulsos)
	por_armadilha = int(d.por_armadilha)
	melhor_combo = int(d.melhor_combo)
	tempo = d.tempo
	# Campos novos têm padrão: um turno salvo antes deles continua valendo.
	martelo = StringName(d.get("martelo", "padrao"))
	memorando = StringName(d.get("memorando", ""))
	nivel = int(d.get("nivel", 0))
	gato = d.get("gato", false)
	chefes = d.get("chefes", [])
	por_vassoura = int(d.get("por_vassoura", 0))
	riscos_vencidos = int(d.get("riscos_vencidos", 0))
	intacto = d.get("intacto", false)
	feitos_novos = d.get("feitos_novos", [])
	return true


func _ler() -> Dictionary:
	if not salvar_ligado or not FileAccess.file_exists(ARQUIVO):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if d is Dictionary and d.has_all(["gorjetas", "compras", "reformas", "proxima", "condicao_extra", "convidados", "ocorrencias_vistas", "invasao", "vida", "vida_maxima", "melhorias", "pecas", "rancorosos", "expulsos", "por_armadilha", "melhor_combo", "tempo"]) and int(d.invasao) < total_invasoes():
		return d
	return {}
