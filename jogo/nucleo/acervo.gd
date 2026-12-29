extends Node
## Autoload "Acervo": lê cada arquivo do jogo uma vez e segura para sempre.
## O cache da Godot só vale enquanto alguém guarda o recurso; sem isto, cada
## herói que chega e cada porta que abre voltaria ao cartão.
## Regra: nada de load() durante a luta. Peça aqui, e ponha na lista da carga.

const PECAS := ["pilar", "caldeirao", "sino", "estatua", "portal", "ralo", "mola"]
## Quadros de folga entre um arquivo e outro, para a capa não engasgar.
const FOLGA := 2

## Quantos arquivos foram lidos na hora, fazendo alguém esperar. Os testes contam.
var leituras := 0

var _guardados: Dictionary[String, Resource] = {}
var _fila: PackedStringArray = []
var _lendo := ""
var _descanso := 0
var _tudo_na_fila := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func pegar(caminho: String) -> Resource:
	var r: Resource = _guardados.get(caminho)
	if r:
		return r
	var t := Plataforma.agora()
	if caminho == _lendo:
		r = ResourceLoader.load_threaded_get(caminho)
		_lendo = ""
	else:
		r = load(caminho)
	leituras += 1
	_guardados[caminho] = r
	Plataforma.etapa("ler " + caminho.get_file(), t)
	return r


func imagem(caminho: String) -> Texture2D:
	return pegar(caminho)


func cena(caminho: String) -> PackedScene:
	return pegar(caminho)


func ficha_heroi(tipo: String) -> DadosHeroi:
	return pegar("res://dados/herois/%s.tres" % tipo)


func ficha_peca(tipo: String) -> DadosPeca:
	return pegar("res://dados/pecas/%s.tres" % tipo)


# --- carga em segundo plano

## Põe na fila o que falta. Com "primeiro", passa à frente do resto.
func pedir(lista: PackedStringArray, primeiro := false) -> void:
	var novos := PackedStringArray()
	for c in lista:
		if not _guardados.has(c) and c != _lendo and c not in novos:
			novos.append(c)
	if primeiro:
		var resto := _fila
		_fila = novos
		for c in resto:
			if c not in novos:
				_fila.append(c)
	else:
		for c in novos:
			if c not in _fila:
				_fila.append(c)
	set_process(true)


func tem_tudo(lista: PackedStringArray) -> bool:
	for c in lista:
		if not _guardados.has(c):
			return false
	return true


## Ainda está na fila ou sendo lido? Arquivo que falhou não segura ninguém.
func falta_ler(lista: PackedStringArray) -> bool:
	for c in lista:
		if c == _lendo or (not _guardados.has(c) and c in _fila):
			return true
	return false


## O que uma porta leva a precisar: o andar e quem espera do outro lado.
func da_sala(destino: Dictionary) -> PackedStringArray:
	if destino.tipo == "escada":
		return do_andar(Turno.andar + 1)
	var lista := MapaDesenho.imagens(Turno.dados_andar().arte)
	for g: String in destino.get("grupos", []):
		for tipo in g.split(" ", false):
			lista.append_array(_do_heroi(tipo))
	return lista


## Chamado quando a capa aparece: primeiro o que o turno usa logo, depois o resto.
func preparar_o_jogo() -> void:
	if _tudo_na_fila:
		return
	_tudo_na_fila = true
	pedir(da_primeira_sala())
	for i in Turno.total_andares():
		pedir(do_andar(i))
	pedir(_icones())
	_descanso = 30


func da_primeira_sala() -> PackedStringArray:
	var lista := PackedStringArray(["res://arte/personagens/zelador.tres", "res://arte/personagens/pecas.tres", "res://arte/personagens/objetos.tres", "res://arte/andares/porta_quadro.png", "res://arte/sala/porta_esq.png", "res://arte/sala/porta_dir.png", "res://arte/ui/coracao.png"])
	for p: String in PECAS:
		lista.append(Sala.PASTA_PECAS % p)
		lista.append("res://dados/pecas/%s.tres" % p)
	lista.append_array(MapaDesenho.imagens(Turno.dados_andar(0).arte))
	for tipo: String in ["turista", "ladino", "guerreiro"]:
		lista.append_array(_do_heroi(tipo))
	return lista


## Arte, chefe e turmas de um andar.
func do_andar(i: int) -> PackedStringArray:
	var a := Turno.dados_andar(i)
	var lista := MapaDesenho.imagens(a.arte)
	lista.append_array(_do_heroi(String(a.chefe)))
	for tipo in Turno.tipos_do_andar(i):
		lista.append_array(_do_heroi(tipo))
	return lista


func _do_heroi(tipo: String) -> PackedStringArray:
	return ["res://arte/personagens/%s.tres" % tipo, "res://dados/herois/%s.tres" % tipo, Sala.PASTA_HEROIS % [tipo, tipo], "res://arte/ui/heroi_%s.png" % tipo]


## Portas, prêmios e etiquetas mostram qualquer um destes.
func _icones() -> PackedStringArray:
	var lista := PackedStringArray()
	for n in ResourceLoader.list_directory("res://arte/ui/"):
		if n.begins_with("icone_") and n.ends_with(".png"):
			lista.append("res://arte/ui/" + n)
	for n: String in ["vitoria", "derrota", "feito"]:
		lista.append(Musica.PASTA % n)
	return lista


## Lutando, a fila espera: ler do cartão disputa com o jogo.
func _pode_ler() -> bool:
	var s := Sala.atual
	if s == null:
		return false
	return s.passando or not (s.estado == Sala.Estado.LUTA or (s.estado == Sala.Estado.EXPLORAR and s.luta_pendente))


func _process(_dt: float) -> void:
	if _lendo:
		var e := ResourceLoader.load_threaded_get_status(_lendo)
		if e == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		if e == ResourceLoader.THREAD_LOAD_LOADED:
			_guardados[_lendo] = ResourceLoader.load_threaded_get(_lendo)
		_lendo = ""
		_descanso = 0 if Sala.atual and Sala.atual.passando else FOLGA
		return
	if _descanso > 0:
		_descanso -= 1
		return
	while not _fila.is_empty() and _guardados.has(_fila[0]):
		_fila.remove_at(0)
	if _fila.is_empty():
		set_process(false)
		return
	if not _pode_ler():
		return
	_lendo = _fila[0]
	_fila.remove_at(0)
	if ResourceLoader.load_threaded_request(_lendo) != OK:
		_lendo = ""
