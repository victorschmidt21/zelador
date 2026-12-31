extends Node
## Autoload "Atualizador": procura versão nova no GitHub, baixa, confere e troca.
## Só trabalha no Switch, e só quando alguém aperta o botão em Opções.
##
## O .pck em uso nunca é tocado. A versão nova vai para data/versoes/ e o
## args.txt, ao lado do .nro, passa a apontar para ela. O motor lê esse arquivo
## a cada abertura. Sem ele, abre o .pck que está ao lado do .nro.

signal mudou

enum Estado { PARADO, PROCURANDO, EM_DIA, NOVA, BAIXANDO, CONFERINDO, PRONTO, ERRO }

const REPOSITORIO := "https://github.com/victorschmidt21/zelador/releases/"
const NOME := "o-zelador-%s.pck"
const COMENTARIO := "# usado pela atualizacao dentro do jogo\n"
const MEGA := 1048576
const FOLGA_NO_CARTAO := 50 * MEGA
const TAMANHO_MINIMO := MEGA
const TAMANHO_MAXIMO := 500 * MEGA
## Um pedaço por quadro. No console, 1 MB de uma vez passou de um quadro inteiro (27 ms).
const PEDACO := 262144
## O arquivo é grande e não tem prazo, mas parado assim a conexão caiu.
const SEM_NOTICIA := 20.0
const PARA_CONFIRMAR := 5.0
const ABERTURAS := 3
## O motor lê cada argumento até este tamanho e separa por espaço.
const CAMINHO_MAXIMO := 255

const SEM_INTERNET := "Sem internet. Confira o Wi-Fi do console."
const CAIU := "A conexão caiu. Nada mudou. Confira o Wi-Fi e tente de novo."
const CERTIFICADO := "Não deu para confirmar a conexão. Confira a data e a hora do console."
const NADA_PUBLICADO := "Ainda não há versão publicada."
const DEFEITO := "O arquivo chegou com defeito. Nada mudou. Tente de novo."
const OUTRO_MOTOR := "Esta versão precisa ser instalada pelo PC."
const RESPOSTA_RUIM := "O GitHub não respondeu direito. Tente de novo daqui a pouco."
const CARTAO := "Não deu para gravar no cartão. Nada mudou. Confira o espaço livre."
const NAO_TROCOU := "A versão nova baixou, mas o console não deixou trocar. Nada mudou. (%s, erro %d)"
const PASTA_RUIM := "A pasta do jogo não pode ter espaço no nome. Chame de o-zelador."
const PRONTO := "Versão nova instalada. Feche o jogo e abra de novo."

var estado := Estado.PARADO
var mensagem := ""
## O versao.json que passou na conferência.
var ficha := {}
var baixados := 0
## Para a capa contar que a versão nova foi desfeita.
var aviso := ""

## Quem fala com a internet: recebe endereço, arquivo de destino ("" devolve o
## corpo) e devolve [resultado do HTTPRequest, código, corpo]. Os testes trocam.
var rede: Callable = _pedir

var _pasta := ""
var _livro := REPOSITORIO + "latest/download/versao.json"
var _origem := REPOSITORIO + "download/"
var _em_uso := ""
var _rodando := 0.0
var _pedido: HTTPRequest = null
## Muda a cada busca, download ou cancelamento: quem ficou para trás desiste.
var _vez := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	if not Plataforma.switch:
		return
	var pasta := OS.get_executable_path().get_base_dir()
	if not OS.has_feature("switch"):
		# No PC só funciona com a pasta e o servidor do teste.
		pasta = OS.get_environment("ZELADOR_PASTA")
		if OS.has_environment("ZELADOR_LIVRO"):
			_livro = OS.get_environment("ZELADOR_LIVRO")
			_origem = OS.get_environment("ZELADOR_ORIGEM")
	if pasta:
		abrir(pasta)


## Uma abertura do jogo: vê de que arquivo ele veio e conta as tentativas.
func abrir(pasta: String) -> void:
	_pasta = pasta
	_rodando = 0.0
	estado = Estado.PARADO
	aviso = ""
	_em_uso = _apontado(_ler_apontador())
	var d := _ler_diario()
	if d.get("nova", "") != "" and not d.get("confirmada", false):
		if _em_uso != _caminho(d.nova):
			# Alguém instalou por cabo ou apagou o args.txt: vale o que está lá.
			_apagar(_diario())
		else:
			d.tentativas = int(d.get("tentativas", 0)) + 1
			if d.tentativas >= ABERTURAS:
				_desfazer(d)
			else:
				_gravar_diario(d)
	set_process(true)


func instalada() -> String:
	return ProjectSettings.get_setting("application/config/version")


func disponivel() -> bool:
	return Plataforma.switch and _pasta != ""


## A versão nova provou que abre quando roda alguns segundos, na capa ou depois
## dela. Só então a anterior pode sair do cartão.
func _process(dt: float) -> void:
	if Sala.atual == null:
		return
	_rodando += minf(dt, 0.1)
	if _rodando < PARA_CONFIRMAR or estado in [Estado.BAIXANDO, Estado.CONFERINDO]:
		return
	set_process(false)
	var d := _ler_diario()
	if d.get("nova", "") != "" and not d.get("confirmada", false) and _em_uso == _caminho(d.nova) and aviso == "":
		d.confirmada = true
		_gravar_diario(d)
	_limpar()


# --- procurar

func procurar() -> void:
	if not disponivel() or estado in [Estado.PROCURANDO, Estado.BAIXANDO, Estado.CONFERINDO]:
		return
	var d := _ler_diario()
	if d.get("nova", "") != "" and not d.get("confirmada", false) and _em_uso != _caminho(d.nova):
		_mudar(Estado.PRONTO, PRONTO)
		return
	_vez += 1
	var vez := _vez
	ficha = {}
	_mudar(Estado.PROCURANDO, "Procurando...")
	var r: Array = await rede.call(_livro, "")
	if vez != _vez:
		return
	var problema := _problema(r, SEM_INTERNET)
	if problema:
		_mudar(Estado.ERRO, problema)
		return
	var lida := ler_ficha((r[2] as PackedByteArray).get_string_from_utf8())
	if lida.is_empty():
		_mudar(Estado.ERRO, RESPOSTA_RUIM)
	elif not mais_nova(lida.versao, instalada()):
		_mudar(Estado.EM_DIA, "Você já tem a versão mais nova.")
	elif lida.motor != FileAccess.get_file_as_string(_pasta.path_join("motor.txt")).strip_edges().to_lower():
		_mudar(Estado.ERRO, OUTRO_MOTOR)
	elif not _caminho_vale(_caminho(lida.versao)):
		_mudar(Estado.ERRO, PASTA_RUIM)
	else:
		ficha = lida
		var antes := "Esta versão já falhou uma vez neste console.\n" if d.get("desfeita", "") == lida.versao else ""
		_mudar(Estado.NOVA, "%sVersão %s, %d MB.\n%s" % [antes, lida.versao, ceili(float(lida.tamanho) / MEGA), lida.novidades])


## 0.10.0 é mais nova que 0.9.0.
func mais_nova(a: String, b: String) -> bool:
	var x := a.split(".")
	var y := b.split(".")
	for i in 3:
		var p := int(x[i]) if i < x.size() else 0
		var q := int(y[i]) if i < y.size() else 0
		if p != q:
			return p > q
	return false


## O versao.json vem de fora: ou está inteiro e certo, ou não serve.
func ler_ficha(texto: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(texto) != OK or not json.data is Dictionary:
		return {}
	var f: Dictionary = json.data
	for campo: String in ["versao", "motor", "sha256", "pck", "novidades"]:
		if not f.get(campo) is String:
			return {}
	if not (f.get("tamanho") is float or f.get("tamanho") is int):
		return {}
	var tamanho := float(f.tamanho)
	if tamanho != floorf(tamanho) or tamanho < TAMANHO_MINIMO or tamanho > TAMANHO_MAXIMO:
		return {}
	if not _combina("^[0-9]{1,4}\\.[0-9]{1,4}\\.[0-9]{1,4}$", f.versao):
		return {}
	for campo: String in ["motor", "sha256"]:
		if not _combina("^[0-9a-fA-F]{64}$", f[campo]):
			return {}
	# Da mesma versão que a ficha anuncia, e de nenhum outro lugar.
	if f.pck != "%sv%s/o-zelador.pck" % [_origem, f.versao]:
		return {}
	return {versao = f.versao, motor = f.motor.to_lower(), sha256 = f.sha256.to_lower(), tamanho = int(tamanho), pck = f.pck, novidades = (f.novidades as String).strip_escapes().strip_edges().left(280)}


func _combina(regra: String, texto: String) -> bool:
	return RegEx.create_from_string(regra).search(texto) != null


# --- baixar

func baixar() -> void:
	if estado != Estado.NOVA:
		return
	_vez += 1
	var vez := _vez
	var alvo := _caminho(ficha.versao)
	var parte := alvo + ".parte"
	baixados = 0
	_mudar(Estado.BAIXANDO, "")
	DirAccess.make_dir_recursive_absolute(alvo.get_base_dir())
	var pasta := DirAccess.open(alvo.get_base_dir())
	if pasta == null:
		_mudar(Estado.ERRO, CARTAO)
		return
	# Zero quer dizer que o aparelho não soube responder.
	var livre := pasta.get_space_left()
	var precisa: int = ficha.tamanho + FOLGA_NO_CARTAO
	if livre > 0 and livre < precisa:
		_mudar(Estado.ERRO, "Falta espaço no cartão. Libere %d MB e tente de novo." % ceili(float(precisa - livre) / MEGA))
		return
	_apagar(parte)
	var r: Array = await rede.call(ficha.pck, parte)
	if vez != _vez:
		return
	var problema := _problema(r, CAIU)
	if problema:
		_falhar(problema, parte)
		return
	_mudar(Estado.CONFERINDO, "Conferindo o arquivo...")
	var certo: bool = await _conferir(parte, vez)
	if vez != _vez:
		return
	if not certo:
		_falhar(DEFEITO, parte)
		return
	# O nome já existe quando uma versão desfeita é baixada de novo.
	_apagar(alvo)
	var erro := await _renomear(parte, alvo)
	if vez != _vez:
		return
	if erro != OK:
		_falhar(NAO_TROCOU % ["guardar", erro], parte)
		return
	if _trocar(ficha.versao):
		_mudar(Estado.PRONTO, PRONTO)
	else:
		_falhar(NAO_TROCOU % ["apontar", 0], alvo)


## O cartão às vezes demora a soltar um arquivo recém-fechado: tenta por meio segundo.
func _renomear(de: String, para: String) -> int:
	var erro := DirAccess.rename_absolute(de, para)
	for i in 10:
		if erro == OK:
			break
		await get_tree().create_timer(0.05).timeout
		erro = DirAccess.rename_absolute(de, para)
	return erro


## B, em qualquer momento antes de a troca terminar.
func cancelar() -> void:
	var baixava := estado in [Estado.BAIXANDO, Estado.CONFERINDO]
	_vez += 1
	if _pedido:
		_pedido.cancel_request()
		_pedido.queue_free()
		_pedido = null
	if baixava:
		_apagar(_caminho(ficha.versao) + ".parte")
	if estado != Estado.PRONTO:
		estado = Estado.PARADO


func _falhar(problema: String, arquivo: String) -> void:
	_apagar(arquivo)
	_mudar(Estado.ERRO, problema)


func _conferir(arquivo: String, vez: int) -> bool:
	var f := FileAccess.open(arquivo, FileAccess.READ)
	if f == null or f.get_length() != ficha.tamanho:
		return false
	var conta := HashingContext.new()
	conta.start(HashingContext.HASH_SHA256)
	while f.get_position() < f.get_length():
		conta.update(f.get_buffer(PEDACO))
		await get_tree().process_frame
		if vez != _vez:
			f.close()
			return false
	# Fechar à mão: depois de um await, a variável ainda segura o arquivo quando
	# quem chamou continua, e o Switch não renomeia arquivo aberto.
	f.close()
	return conta.finish().hex_encode() == ficha.sha256


func _pedir(endereco: String, destino: String) -> Array:
	var r := HTTPRequest.new()
	_pedido = r
	# Sem thread, de propósito: com ela, se o Wi-Fi some calado, cancelar trava o
	# jogo inteiro à espera de dados que não vêm (reproduzido em 29/12/2026).
	r.use_threads = false
	r.download_file = destino
	if destino == "":
		r.timeout = 10.0
		r.body_size_limit = 65536
	else:
		r.body_size_limit = ficha.tamanho
		r.download_chunk_size = 262144
	add_child(r)
	var fim := []
	r.request_completed.connect(func(res: int, codigo: int, _c: PackedStringArray, corpo: PackedByteArray) -> void: fim.assign([res, codigo, corpo]))
	if r.request(endereco) != OK:
		fim = [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray()]
	var vez := _vez
	var parado := 0.0
	var mostrar := 0.0
	while fim.is_empty():
		await get_tree().process_frame
		if vez != _vez:
			# Quem cancelou já desfez o pedido.
			return [HTTPRequest.RESULT_REQUEST_FAILED, 0, PackedByteArray()]
		# Com teto: o tempo dormindo ou no HOME não conta como espera.
		var dt := minf(get_process_delta_time(), 0.25)
		var agora := r.get_downloaded_bytes()
		parado = 0.0 if agora != baixados else parado + dt
		baixados = agora
		mostrar += dt
		if destino and mostrar >= 0.2:
			mostrar = 0.0
			mudou.emit()
		if destino and parado > SEM_NOTICIA:
			r.cancel_request()
			fim = [HTTPRequest.RESULT_TIMEOUT, 0, PackedByteArray()]
	r.queue_free()
	_pedido = null
	return fim


## Em português, ou vazio se deu certo.
func _problema(r: Array, sem_rede: String) -> String:
	match r[0]:
		HTTPRequest.RESULT_SUCCESS:
			if r[1] == 200:
				return ""
			return NADA_PUBLICADO if r[1] == 404 else RESPOSTA_RUIM
		HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR:
			return CERTIFICADO
		HTTPRequest.RESULT_DOWNLOAD_FILE_CANT_OPEN, HTTPRequest.RESULT_DOWNLOAD_FILE_WRITE_ERROR:
			return CARTAO
		HTTPRequest.RESULT_BODY_SIZE_LIMIT_EXCEEDED:
			return DEFEITO
		HTTPRequest.RESULT_REDIRECT_LIMIT_REACHED, HTTPRequest.RESULT_BODY_DECOMPRESS_FAILED:
			return RESPOSTA_RUIM
	return sem_rede


func _mudar(novo: Estado, texto: String) -> void:
	estado = novo
	mensagem = texto
	mudou.emit()


# --- trocar e voltar atrás

func _trocar(versao: String) -> bool:
	var anterior := _ler_apontador()
	# O diário vai antes: se a luz cair no meio, a próxima abertura entende.
	if not _gravar_diario({nova = versao, anterior = anterior, tentativas = 0, confirmada = false}):
		return false
	if _apontar(COMENTARIO + "--main-pack %s\n" % _caminho(versao)):
		return true
	_apagar(_diario())
	return false


func _desfazer(d: Dictionary) -> void:
	var anterior: String = d.get("anterior", "")
	var volta := _apontado(anterior)
	if volta and not FileAccess.file_exists(volta):
		anterior = COMENTARIO
	if not _apontar(anterior if anterior else COMENTARIO):
		return
	_gravar_diario({desfeita = d.nova})
	aviso = "A versão %s não abriu direito. A anterior voltou. Feche o jogo e abra de novo." % d.nova


## No cartão não dá para renomear por cima: escreve ao lado, apaga e renomeia.
## Sem args.txt o jogo ainda abre, pelo .pck que está ao lado do .nro.
func _apontar(conteudo: String) -> bool:
	var certo := _pasta.path_join("args.txt")
	var antes := _ler_apontador()
	if not _escrever(certo + ".novo", conteudo):
		_apagar(certo + ".novo")
		return false
	_apagar(certo)
	if DirAccess.rename_absolute(certo + ".novo", certo) == OK:
		return true
	_apagar(certo + ".novo")
	if antes:
		_escrever(certo, antes)
	return false


func _ler_apontador() -> String:
	var f := _pasta.path_join("args.txt")
	return FileAccess.get_file_as_string(f) if FileAccess.file_exists(f) else ""


## O .pck que um args.txt manda abrir. Lido como o motor lê; vazio é o de sempre.
func _apontado(conteudo: String) -> String:
	var achou := false
	for linha: String in conteudo.split("\n"):
		for pedaco: String in linha.replace("\r", " ").replace("\t", " ").split(" ", false):
			if pedaco.begins_with("#"):
				break
			if achou:
				return pedaco
			achou = pedaco == "--main-pack"
	return ""


func _caminho(versao: String) -> String:
	return _pasta.path_join("data/versoes").path_join(NOME % versao)


func _caminho_vale(c: String) -> bool:
	return c.length() <= CAMINHO_MAXIMO and not _combina("\\s", c)


## Tira do cartão versões que ninguém mais usa. Só mexe em arquivo com o nosso nome.
func _limpar() -> void:
	var fica := [_em_uso, _apontado(_ler_apontador())]
	var d := _ler_diario()
	if d.get("nova", "") != "" and not d.get("confirmada", false):
		fica.append_array([_caminho(d.nova), _apontado(d.get("anterior", ""))])
	var pasta := _pasta.path_join("data/versoes")
	if DirAccess.dir_exists_absolute(pasta):
		for n in DirAccess.get_files_at(pasta):
			if _combina("^o-zelador-[0-9.]+\\.pck(\\.parte)?$", n) and pasta.path_join(n) not in fica:
				_apagar(pasta.path_join(n))
	_apagar(_pasta.path_join("args.txt.novo"))


func _diario() -> String:
	return _pasta.path_join("data/atualizacao.json")


func _ler_diario() -> Dictionary:
	if not FileAccess.file_exists(_diario()):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(_diario())) != OK or not json.data is Dictionary:
		return {}
	var d: Dictionary = json.data
	for campo: String in ["nova", "anterior", "desfeita"]:
		if d.has(campo) and not d[campo] is String:
			return {}
	return d


func _gravar_diario(d: Dictionary) -> bool:
	return _escrever(_diario(), JSON.stringify(d))


## Grava e lê de volta: no cartão, "gravou" nem sempre quer dizer que gravou.
func _escrever(arquivo: String, conteudo: String) -> bool:
	var f := FileAccess.open(arquivo, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(conteudo)
	f.close()
	return FileAccess.get_file_as_string(arquivo) == conteudo


func _apagar(arquivo: String) -> void:
	if FileAccess.file_exists(arquivo):
		DirAccess.remove_absolute(arquivo)
