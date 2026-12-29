extends Node
## Autoload "Turno": o estado da run atual. Salva sozinho a cada preparação.

const ARQUIVO := "user://turno.json"
const PECAS_INICIAIS := [["pilar", 0, 0], ["pilar", 0, 0], ["caldeirao", 0, 0], ["sino", 0, 0]]
## Salas em que não há luta.
const CALMAS := ["copa", "enfermaria", "almoxarifado", "ocorrencia"]
const NOMES := {
	"guerreiro": ["Brutus", "Durval", "Aço Neto", "Magnus", "Osvaldo"],
	"ladino": ["Mãozinha", "Sombra", "Gato", "Tico", "Vulto"],
	"cleriga": ["Irmã Dores", "Luzia", "Glória", "Benta"],
	"arqueira": ["Flecha", "Celina", "Pontaria", "Íris"],
	"bardo": ["Refrão", "Zé Alaúde", "Dó Maior", "Serenata"],
	"mago": ["Alcides", "Bartô", "Merlindo", "Presto"],
	"paladino": ["Dom Áureo", "Justo", "Clemente", "Vitório"],
	"turista": ["Cléber", "Sandra", "Família Souza", "Tio Beto", "Neide"],
	"alquimista": ["Frasco", "Dona Retorta", "Bico de Bunsen", "Solvente"],
	"brunilda": ["Brunilda"],
	"flambado": ["Chef Flambado"],
	"fiscal": ["Dona Norma"],
	"galante": ["Sir Galante"],
}
const HEROIS_POR_VIDA := 30
## O crachá do Zé: quantas melhorias cabem em cada espaço. É o que obriga a escolher.
const ESPACOS := {&"golpe": 1, &"volta": 1, &"esquiva": 1, &"pecas": 1, &"bolso": 3, &"oficina": 2, &"dupla": 1}
const PRINCIPAIS: Array[StringName] = [&"golpe", &"volta", &"esquiva", &"pecas"]
const SETORES_DE_PLANTAO := 3
## Como cada arma chama os dois gestos, para os textos das melhorias.
const GESTOS := {
	"martelo": {golpe = "O arremesso", volta = "A volta do martelo", nome_golpe = "Arremesso", nome_volta = "Volta"},
	"rodo": {golpe = "O corte do rodo", volta = "A passada do rodo", nome_golpe = "Corte", nome_volta = "Passada"},
	"pregadora": {golpe = "O tiro", volta = "A marretada", nome_golpe = "Tiro", nome_volta = "Marretada"},
	"desentupidor": {golpe = "A ventosa", volta = "O arremesso do herói", nome_golpe = "Ventosa", nome_volta = "Arremesso"},
}

## Andar da ronda e sala dentro dele, contando do zero.
var andar := 0
var passo := 0
## A sala atual: {tipo, premio, risco, tema, frase, grupos, planta, espelhada, semente}.
var sala: Dictionary = {}
var salas_vencidas := 0
var plantas_vistas: Array = []
var calmas_do_andar: Array = []
var vida := 5
var vida_maxima := 5
var melhorias: Array[StringName] = []
## Nível de cada melhoria que sobe de nível.
var niveis: Dictionary = {}
## Os setores de plantão neste turno. Só eles oferecem melhorias.
var setores: Array[StringName] = []
## Nível com que as melhorias saem na oferta atual. Chefe paga no nível 2.
var nivel_da_oferta := 1
## Andar em que o Capacete de obra já foi gasto.
var capacete_gasto := -1
## Cada peça: [tipo, x, y]. O lugar é escolhido de novo a cada sala.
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
## O que as ocorrências trouxeram para a próxima luta.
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

## Valor de cada melhoria do crachá no nível dela. É o que tem() e valor() leem,
## dezenas de vezes por quadro. Refeito sempre que o crachá muda.
var _valores: Dictionary[StringName, float] = {}
## O risco da porta, já convertido. O texto original continua em "sala".
var _risco_texto := ""
var _risco_id := &""

var _catalogo: Dictionary[StringName, DadosMelhoria] = {}
var _setores: Dictionary[StringName, DadosSetor] = {}
var _andares: Array[DadosAndar] = []
var _plantas: Dictionary[String, DadosPlanta] = {}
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
	for d: DadosSetor in _carregar_pasta("res://dados/setores/"):
		_setores[d.id] = d
	for d: DadosAndar in _carregar_pasta("res://dados/andares/"):
		_andares.append(d)
	for d: DadosPlanta in _carregar_pasta("res://dados/plantas/"):
		_plantas[d.resource_path.get_file().get_basename()] = d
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
		lista.append(Acervo.pegar(pasta + n))
	return lista


func novo() -> void:
	andar = 0
	passo = 0
	sala = {}
	salas_vencidas = 0
	plantas_vistas.clear()
	calmas_do_andar.clear()
	vida_maxima = (Acervo.pegar("res://dados/zelador.tres") as DadosZelador).vida
	vida = vida_maxima
	melhorias.clear()
	niveis.clear()
	refazer_valores()
	nivel_da_oferta = 1
	capacete_gasto = -1
	setores = _setores.keys()
	setores.shuffle()
	setores = setores.slice(0, SETORES_DE_PLANTAO)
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
	var livres := _memorandos.values().filter(func(m: DadosMelhoria) -> bool: return Perfil.liberado("memorando:" + m.id) and not (m.id == &"vassoura" and Perfil.dados_martelo(Perfil.martelo).familia in [&"rodo", &"pregadora"]))
	livres.shuffle()
	return livres.slice(0, 3)


# --- a ronda

func dados_andar(i := andar) -> DadosAndar:
	return _andares[i]


func total_andares() -> int:
	return _andares.size()


func planta(id: String) -> DadosPlanta:
	return _plantas[id]


## Quanto a ronda já avançou, de 0 (primeira sala) a perto de 8 (último chefe).
func peso() -> float:
	return andar * 2.0 + passo / 3.0


func no_chefe() -> bool:
	return sala.get("tipo", "") == "chefe"


func ultima() -> bool:
	return no_chefe() and andar == total_andares() - 1


## Os grupos da sala, já com quem as ocorrências convidaram.
func grupos_da_sala() -> Array[PackedStringArray]:
	var lista: Array[PackedStringArray] = []
	for g: String in sala.get("grupos", []):
		lista.append(g.split(" ", false))
	if not convidados.is_empty() and not lista.is_empty():
		lista[0].append_array(PackedStringArray(convidados))
	return lista


func primeira_sala() -> Dictionary:
	var d := criar_luta("inicio" if andar == 0 else "melhoria", "")
	if andar == 0:
		d.tema = "Primeiro dia"
		d.frase = "Eles acham que a masmorra fechou."
		d.grupos = ["turista ladino turista", "guerreiro turista turista ladino"]
		d.planta = "salinha"
	return d


func avancar(destino: Dictionary) -> void:
	if destino.tipo == "escada":
		andar += 1
		passo = 0
		calmas_do_andar.clear()
		trocas_gratis = int(Perfil.tem_movel(&"radio"))
		sala = primeira_sala()
	else:
		passo += 1
		sala = destino
		if destino.tipo in CALMAS:
			calmas_do_andar.append(destino.tipo)
	if sala.has("planta"):
		plantas_vistas.append(sala.planta)


## As portas que se abrem depois desta sala.
func sortear_portas() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	if no_chefe():
		if not ultima():
			lista.append({tipo = "escada"})
		return lista
	match run.roteiro[mini(passo + 1, run.roteiro.size() - 1)]:
		"chefe":
			lista.append(_com_planta({tipo = "chefe", chefe = String(dados_andar().chefe), premio = "melhoria", risco = "", grupos = [String(dados_andar().chefe)]}))
		"copa":
			lista.append(_com_planta({tipo = "copa", premio = "", risco = ""}))
			lista.append(_com_planta({tipo = "enfermaria", premio = "", risco = ""}))
		"luta":
			var premios := _premios(2, false)
			# No primeiro e no terceiro andar, uma das portas é sempre a oficina.
			if andar % 2 == 0 and "oficina" not in premios and usados(&"oficina") < ESPACOS[&"oficina"]:
				premios[1] = "oficina"
			lista.append(criar_luta(premios[0], ""))
			lista.append(criar_luta(premios[1], ""))
			if nivel >= 2 or randf() < 0.5:
				lista.append(criar_luta("dupla" if randf() < run.chance_de_dupla else _premios(3, false)[-1], _risco()))
		_:
			var premios := _premios(2, false)
			lista.append(criar_luta(premios[0], ""))
			lista.append(criar_luta("dupla" if randf() < run.chance_de_dupla else premios[1], _risco()))
			# Uma porta calma por escolha, sem repetir no mesmo andar.
			var livres := CALMAS.filter(func(c: String) -> bool: return c not in calmas_do_andar and (c != "copa" or gorjetas >= 8) and (c != "enfermaria" or vida < vida_maxima) and (c != "almoxarifado" or pecas.size() < run.limite_de_pecas))
			if livres.is_empty() or randf() > run.chance_de_sala_calma:
				lista.append(criar_luta(premios[0] if premios[0] != "melhoria" else "gorjeta", ""))
			else:
				lista.append(_com_planta({tipo = livres.pick_random(), premio = "", risco = ""}))
	return lista


## Prêmios diferentes. A melhoria aparece em parte das vezes: escolher outra coisa também é jogo.
func _premios(n: int, sempre := true) -> Array:
	var outros := ["peca", "gorjeta", "reforma", "cafe", "coracao", "vales", "oficina"].filter(func(b: String) -> bool: return _serve(b))
	outros.shuffle()
	if sempre or randf() < run.chance_de_melhoria:
		outros.push_front("melhoria")
	return outros.slice(0, n)


func _serve(b: String) -> bool:
	match b:
		"peca": return pecas.size() < run.limite_de_pecas
		"reforma": return not tipos_sem_reforma().is_empty()
		"cafe": return vida < vida_maxima
		"coracao": return randf() < 0.4
		"oficina": return usados(&"oficina") < ESPACOS[&"oficina"] and randf() < 0.3
	return true


func _risco() -> String:
	return String(_condicoes.keys().pick_random())


## A porta diz de que setor vem a melhoria. Setor em que ele já investiu aparece mais.
func _setor_da_porta() -> String:
	var urna: Array[StringName] = []
	for s in setores:
		for i in 2 + mini(2, melhorias.filter(func(m: StringName) -> bool: return _catalogo[m].setor == s).size()):
			urna.append(s)
	return String(urna.pick_random())


## Uma sala de luta completa: quem está lá, o que rende e como é por dentro.
func criar_luta(premio: String, risco: String) -> Dictionary:
	var onde := mini(int(peso() + 0.34), 7)
	var temas := _temas.filter(func(t: DadosTema) -> bool: return t.desde <= onde and t.nome != sala.get("tema", ""))
	if temas.is_empty():
		temas = _temas.filter(func(t: DadosTema) -> bool: return t.desde <= onde)
	var t: DadosTema = temas.pick_random()
	var a := dados_andar()
	var verba := (a.verba + a.verba_por_sala * (passo + 1)) * (_condicoes[&"cheia"].valor if risco == "cheia" else 1.0)
	var n := a.grupos + int(passo >= 3)
	return _com_planta({tipo = "luta", premio = premio, setor = _setor_da_porta() if premio in ["melhoria", "dupla"] else "", risco = risco, tema = t.nome, frase = t.frase, grupos = _montar_grupos(t, roundi(verba), n, onde)})


func _com_planta(d: Dictionary) -> Dictionary:
	# As salas crescem ao longo do andar.
	var maior := 1 if andar == 0 and passo == 0 else (2 if passo < 2 else 3)
	var menor := 1 if passo < 3 and andar < 2 else 2
	var livres := _plantas.keys().filter(func(k: String) -> bool:
		var p := _plantas[k]
		return p.tipo == d.tipo and (p.andares.is_empty() or andar in p.andares) and (d.tipo != "luta" or (p.tamanho <= maior and p.tamanho >= menor)))
	var novas := livres.filter(func(k: String) -> bool: return k not in plantas_vistas.slice(-6))
	d.planta = (novas if not novas.is_empty() else livres).pick_random()
	d.espelhada = randf() < 0.5
	d.semente = randi() % 100000
	return d


## O que a ficha da porta diz. Nada de ruim fica escondido.
func descrever_porta(d: Dictionary) -> PackedStringArray:
	match d.tipo:
		"escada": return ["Escada", "Sobe para: %s" % dados_andar(andar + 1).nome]
		"chefe": return [Acervo.ficha_heroi(d.chefe).nome, "Chefe do andar. Rende uma melhoria de nível 2 e %d corações." % run.cura_do_chefe]
		"copa": return ["Copa", "Sem luta. A máquina vende café, reforma e surpresa."]
		"enfermaria": return ["Enfermaria", "Sem luta. O bebedouro recupera %d corações." % run.cura_do_bebedouro]
		"almoxarifado": return ["Almoxarifado", "Sem luta. Escolha uma peça nova."]
		"ocorrencia": return ["Tem um papel na mesa", "Sem luta. Uma situação para resolver."]
	var rende := _bonus[StringName(d.premio)].nome + ": " + _bonus[StringName(d.premio)].descricao
	if d.get("setor", ""):
		var s := _setores[StringName(d.setor)]
		rende = "%s%s: %s" % [s.nome, ", etiqueta dupla" if d.premio == "dupla" else "", s.descricao]
	var linhas: PackedStringArray = [rende, "%s, %d heróis" % [d.tema, d.grupos.reduce(func(s: int, g: String) -> int: return s + g.split(" ", false).size(), 0)]]
	if d.risco:
		linhas.append("Risco: %s. %s" % [_condicoes[StringName(d.risco)].nome.to_lower(), _condicoes[StringName(d.risco)].descricao])
	return linhas


func limpar_proxima() -> void:
	condicao_extra = &""
	convidados.clear()


## Os riscos ligados agora: o da porta e o da ocorrência.
func riscos() -> Array[DadosMelhoria]:
	var lista: Array[DadosMelhoria] = []
	for id in _condicoes:
		if id == condicao_extra or id == StringName(sala.get("risco", "")):
			lista.append(_condicoes[id])
	return lista


## Número do risco, ou o padrão se ele não estiver valendo.
func regra(id: StringName, padrao: float) -> float:
	var texto: String = sala.get("risco", "")
	if texto != _risco_texto:
		_risco_texto = texto
		_risco_id = StringName(texto)
	return _condicoes[id].valor if id == condicao_extra or id == _risco_id else padrao


func condicao(id: StringName) -> DadosMelhoria:
	return _condicoes.get(id)


func bonus(id: StringName) -> DadosMelhoria:
	return _bonus[id]


# --- turmas

func _custo(tipo: String) -> int:
	return Acervo.ficha_heroi(tipo).custo


## Quem pode aparecer num andar, pelas turmas que cabem nele. Para carregar antes.
func tipos_do_andar(i: int) -> Array:
	var lista := []
	for t in _temas:
		if t.desde <= mini(int(i * 2.0 + 2.34), 7):
			for x: String in Array(t.tipos) + Array(t.obrigatorios):
				if x not in lista:
					lista.append(x)
	return lista


func _montar_grupos(t: DadosTema, verba: int, n: int, onde: int) -> Array:
	var tipos := Array(t.tipos).filter(func(x: String) -> bool: return Acervo.ficha_heroi(x).desde <= onde)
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
				return _custo(x) <= resta and (x in ["guerreiro", "ladino", "arqueira", "turista"] or g.count(x) == 0))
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


func setor(id: StringName) -> DadosSetor:
	return _setores.get(id)


func nomes_dos_setores() -> String:
	var n := setores.map(func(s: StringName) -> String: return _setores[s].nome)
	return "%s, %s e %s" % n


## A família da arma do turno, para as melhorias.
func familia() -> String:
	return String(Perfil.dados_martelo(martelo).familia)


# --- melhorias e crachá

## Quem mexer em "melhorias" ou "niveis" por fora precisa chamar isto.
func refazer_valores() -> void:
	_valores.clear()
	for id in melhorias:
		_valores[id] = valor_no_nivel(_catalogo[id], int(niveis.get(id, 1)))


func tem(id: StringName) -> bool:
	return _valores.has(id)


## Valor da melhoria no nível atual, ou o padrão se o zelador não a tiver.
func valor(id: StringName, padrao: float) -> float:
	return _valores.get(id, padrao)


func valor_no_nivel(d: DadosMelhoria, n: int) -> float:
	return d.valores[clampi(n, 1, d.valores.size()) - 1] if not d.valores.is_empty() else d.valor


func usados(espaco: StringName) -> int:
	return melhorias.filter(func(m: StringName) -> bool: return _catalogo[m].espaco == espaco).size()


## A melhoria que sairia para esta entrar, ou null. Só os espaços principais trocam.
func substitui(d: DadosMelhoria) -> DadosMelhoria:
	if tem(d.id) or d.espaco not in PRINCIPAIS:
		return null
	for m in melhorias:
		if _catalogo[m].espaco == d.espaco:
			return _catalogo[m]
	return null


## Nível em que ela fica se for escolhida agora. Trocar não perde o nível do espaço.
func nivel_se_pegar(d: DadosMelhoria) -> int:
	var n := nivel_da_oferta
	if tem(d.id):
		n = int(niveis.get(d.id, 1)) + nivel_da_oferta
	elif substitui(d):
		n = maxi(n, int(niveis.get(substitui(d).id, 1)))
	return mini(n, d.nivel_maximo())


## O texto com os gestos da arma e o número do nível.
func descrever(d: DadosMelhoria, n := 1) -> String:
	var g: Dictionary = GESTOS[familia()]
	var v := valor_no_nivel(d, n)
	return d.descricao.format({golpe = g.golpe, volta = g.volta, v = str(int(v)) if is_equal_approx(v, roundf(v)) else ("%.2f" % v).rstrip("0").replace(".", ",")})


func nome_do_espaco(espaco: StringName) -> String:
	match espaco:
		&"golpe": return GESTOS[familia()].nome_golpe
		&"volta": return GESTOS[familia()].nome_volta
		&"esquiva": return "Esquiva"
		&"pecas": return "Peças"
		&"bolso": return "Bolso"
		&"oficina": return "Oficina"
		&"dupla": return "Combinação"
	return ""


## Pode aparecer numa oferta agora?
func _cabe(d: DadosMelhoria) -> bool:
	if not Perfil.liberado("melhoria:" + d.id) or not (d.armas.is_empty() or familia() in d.armas):
		return false
	if tem(d.id):
		return int(niveis.get(d.id, 1)) < d.nivel_maximo()
	if d.setor and d.setor not in setores:
		return false
	return d.espaco in PRINCIPAIS or usados(d.espaco) < ESPACOS[d.espaco]


## Tem as metades desta combinação? "mais" conta como se já estivesse no crachá.
func _completa(d: DadosMelhoria, mais: DadosMelhoria = null) -> bool:
	var tenho: Array[DadosMelhoria] = []
	for m in melhorias:
		tenho.append(_catalogo[m])
	if mais:
		tenho.erase(substitui(mais))
		tenho.append(mais)
	for r in d.requer:
		if not tenho.any(func(m: DadosMelhoria) -> bool: return m.id == StringName(r)):
			return false
	for s in d.setores:
		if not tenho.any(func(m: DadosMelhoria) -> bool: return m.setor == StringName(s) and m.espaco in PRINCIPAIS):
			return false
	return true


## "fonte" é um setor, "oficina", "inicio" (uma de cada setor de plantão) ou vazio, que vale tudo.
func sortear_melhorias(n := 3, fonte := &"") -> Array[DadosMelhoria]:
	var livres: Array[DadosMelhoria] = []
	var pesos := {}
	var duplas: Array[DadosMelhoria] = []
	for id in _catalogo:
		var d := _catalogo[id]
		if not _cabe(d):
			continue
		if d.espaco == &"dupla":
			if _completa(d) and (fonte == &"" or String(fonte) in d.setores or (fonte == &"oficina" and not d.requer.is_empty())):
				duplas.append(d)
			continue
		if fonte == &"oficina" and d.espaco != &"oficina":
			continue
		if fonte == &"inicio" and d.espaco not in [&"golpe", &"volta"]:
			continue
		if fonte in _setores and d.setor != fonte and not (d.setor == &"" and d.espaco == &"bolso"):
			continue
		if fonte == &"" and d.espaco == &"oficina":
			continue
		var peso_ := 1.0
		if d.espaco in PRINCIPAIS:
			peso_ = 1.6 if tem(d.id) else (0.6 if substitui(d) else 2.4)
		elif d.setor == &"" and d.espaco == &"bolso":
			peso_ = 0.35
		livres.append(d)
		pesos[d] = pow(randf(), 1.0 / peso_)
	livres.sort_custom(func(a: DadosMelhoria, b: DadosMelhoria) -> bool: return pesos[a] > pesos[b])
	if fonte == &"inicio":
		var um: Array[DadosMelhoria] = []
		for s in setores:
			for d in livres:
				if d.setor == s:
					um.append(d)
					break
		return um.slice(0, n)
	duplas.shuffle()
	var lista := livres.slice(0, n)
	# Combinação liberada quase sempre aparece: é o prêmio de quem planejou.
	if not duplas.is_empty() and (lista.is_empty() or randf() < 0.65):
		if lista.size() == n:
			lista.pop_back()
		lista.append(duplas[0])
	# Setor quase esgotado: completa com o que houver nos outros.
	if lista.size() < n and fonte in _setores:
		for d in sortear_melhorias(n):
			if d not in lista and lista.size() < n:
				lista.append(d)
	return lista


## Combinação que esta melhoria abriria com as que o zelador já tem.
func abriria(id: StringName) -> DadosMelhoria:
	if tem(id) or usados(&"dupla") >= ESPACOS[&"dupla"]:
		return null
	for outra in _catalogo:
		var d := _catalogo[outra]
		if d.espaco == &"dupla" and _cabe(d) and not _completa(d) and _completa(d, _catalogo[id]):
			return d
	return null


## Põe no crachá: sobe de nível a que ele já tem ou troca a que ocupa o lugar.
func ganhar(id: StringName) -> void:
	var d := _catalogo[id]
	var n := nivel_se_pegar(d)
	var sai := substitui(d)
	if not tem(id):
		melhorias.append(id)
		if id == &"marmita":
			vida_maxima += 1
			vida = mini(vida_maxima, vida + 2)
	niveis[id] = n
	refazer_valores()
	if sai:
		perder(sai.id)


func perder(id: StringName) -> void:
	melhorias.erase(id)
	niveis.erase(id)
	refazer_valores()
	# Sem uma das metades, a combinação cai junto.
	for m in melhorias.duplicate():
		if _catalogo[m].espaco == &"dupla" and not _completa(_catalogo[m]):
			melhorias.erase(m)
	refazer_valores()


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
			gorjetas = gorjetas, compras = compras, reformas = reformas, sala = sala, andar = andar, passo = passo, salas_vencidas = salas_vencidas, plantas_vistas = plantas_vistas, calmas_do_andar = calmas_do_andar, condicao_extra = condicao_extra, convidados = convidados, ocorrencias_vistas = ocorrencias_vistas,
			vida = vida, vida_maxima = vida_maxima, melhorias = melhorias, niveis = niveis, setores = setores, capacete_gasto = capacete_gasto, pecas = pecas,
			rancorosos = rancorosos, expulsos = expulsos, por_armadilha = por_armadilha, melhor_combo = melhor_combo, tempo = tempo,
		}))


func apagar_salvo() -> void:
	if salvar_ligado and FileAccess.file_exists(ARQUIVO):
		DirAccess.remove_absolute(ARQUIVO)


## Onde o turno salvo parou, por extenso, ou vazio se não houver.
func lugar_salvo() -> String:
	var d := _ler()
	return "%s, sala %d" % [_andares[int(d.andar)].nome, int(d.passo) + 1] if d else ""


func andar_salvo() -> int:
	return int(_ler().get("andar", 0))


func carregar() -> bool:
	var d := _ler()
	if not d:
		return false
	novo()
	andar = int(d.andar)
	passo = int(d.passo)
	sala = d.sala
	salas_vencidas = int(d.salas_vencidas)
	plantas_vistas = d.plantas_vistas
	calmas_do_andar = d.calmas_do_andar
	vida = int(d.vida)
	vida_maxima = int(d.vida_maxima)
	for id: String in d.melhorias:
		if _catalogo.has(id):
			melhorias.append(StringName(id))
	for id: String in d.niveis:
		niveis[StringName(id)] = int(d.niveis[id])
	refazer_valores()
	setores.clear()
	for id: String in d.setores:
		setores.append(StringName(id))
	capacete_gasto = int(d.capacete_gasto)
	pecas = d.pecas
	gorjetas = int(d.gorjetas)
	compras = d.compras
	for t: String in d.reformas:
		reformas.append(StringName(t))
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
	if d is Dictionary and d.has_all(["gorjetas", "compras", "reformas", "sala", "andar", "passo", "salas_vencidas", "plantas_vistas", "calmas_do_andar", "condicao_extra", "convidados", "ocorrencias_vistas", "vida", "vida_maxima", "melhorias", "niveis", "setores", "capacete_gasto", "pecas", "rancorosos", "expulsos", "por_armadilha", "melhor_combo", "tempo"]) and int(d.andar) < total_andares() and _plantas.has(d.sala.get("planta", "")):
		return d
	return {}
