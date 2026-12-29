extends Node
## Autoload "Plataforma": tudo o que muda no Nintendo Switch passa por aqui.
## No PC nada muda. Para ver a versão do Switch no PC, ligue a variável de
## ambiente ZELADOR_SWITCH (é o que o switch-no-pc.bat faz).

const OPCOES := "user://opcoes.cfg"
const MEDICAO := "user://medicao.txt"
## O processador do console não dá conta de 120 passos por segundo.
const PASSOS_NO_SWITCH := 60

## Autoload vem antes de tudo, então isto já vale para o resto do jogo.
var switch := OS.has_feature("switch") or OS.has_environment("ZELADOR_SWITCH")
## Desenha em 1200 × 700 e estica. Ajuda na TV, onde a tela tem mais que o dobro de pontos.
var tela_leve := false
var medidor := false
## Em teste: a luz das tochas no chão pintada junto com ele.
var tochas_pintadas := false

var _rotulo: Label = null
var _quadros := 0
var _tempo := 0.0
var _pior := 0.0
var _antes := 0
var _desenhos := 0
var _tela := ""
## [de, para, pior quadro, quadros que faltam olhar]
var _troca: Array = []
var _pior_foco := 0.0
var _depois_do_foco := 0
var _linhas: PackedStringArray = []

## Tempos do quadro, em microssegundos: física, script e desenho.
var _marco := 0
var _fisica := 0
var _script := 0
var _desenho := 0
var _somas := [0, 0, 0, 0.0, 0.0]
var _picos := [0, 0, 0]
var _placa_respondeu := false
var _lentos := 0
## O que demorou neste quadro, para explicar os lentos.
var _neste_quadro: PackedStringArray = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	if not switch:
		return
	Engine.physics_ticks_per_second = PASSOS_NO_SWITCH
	# Se um quadro atrasar, o jogo fica lento por um instante em vez de travar.
	Engine.max_physics_steps_per_frame = 3
	# Toque viraria clique, e clique é golpe.
	Input.emulate_mouse_from_touch = false
	_trocar_a_e_b()
	var cfg := ConfigFile.new()
	if cfg.load(OPCOES) == OK:
		tela_leve = cfg.get_value("switch", "tela_leve", false)
		medidor = cfg.get_value("switch", "medidor", false)
		tochas_pintadas = cfg.get_value("switch", "tochas_pintadas", false)
	_aplicar.call_deferred()


## O port entrega os botões pela posição, como num controle de Xbox. No console,
## porém, quem confirma é o A, à direita, e quem cancela é o B, embaixo.
func _trocar_a_e_b() -> void:
	for acao: StringName in [&"ui_accept", &"ui_cancel", &"pegar_peca", &"cancelar_peca"]:
		for e in InputMap.action_get_events(acao):
			var b := e as InputEventJoypadButton
			if b == null or b.button_index > JOY_BUTTON_B:
				continue
			var novo := b.duplicate() as InputEventJoypadButton
			novo.button_index = JOY_BUTTON_B if b.button_index == JOY_BUTTON_A else JOY_BUTTON_A
			InputMap.action_erase_event(acao, b)
			InputMap.action_add_event(acao, novo)


## Verdadeiro de tantos em tantos segundos, seja qual for a física da vez.
func a_cada(segundos: float) -> bool:
	return Engine.get_physics_frames() % maxi(1, roundi(segundos * Engine.physics_ticks_per_second)) == 0


## No Switch, o que está fora da câmera não gasta tempo se redesenhando.
func vale_desenhar(p: Vector2) -> bool:
	if not switch or Sala.atual == null:
		return true
	if not Sala.atual.visible:
		return false
	if Sala.atual.camera.zoom.x < 0.99:
		return true
	var d := (p - Sala.atual.camera.position).abs()
	return d.x < 760.0 and d.y < 520.0


func mudar(nome: StringName, valor: bool) -> void:
	set(nome, valor)
	var cfg := ConfigFile.new()
	cfg.load(OPCOES)
	cfg.set_value("switch", nome, valor)
	cfg.save(OPCOES)
	_aplicar()
	if nome == &"tochas_pintadas" and Sala.atual:
		Sala.atual.reacender()


func _aplicar() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if tela_leve else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	if medidor and _rotulo == null:
		var camada := CanvasLayer.new()
		camada.layer = 120
		_rotulo = Label.new()
		_rotulo.position = Vector2(10, 660)
		_rotulo.add_theme_font_size_override(&"font_size", 17)
		_rotulo.add_theme_constant_override(&"outline_size", 8)
		_rotulo.add_theme_color_override(&"font_outline_color", Color.BLACK)
		camada.add_child(_rotulo)
		add_child(camada)
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
		get_tree().physics_frame.connect(func() -> void:
			if _marco == 0:
				_marco = Time.get_ticks_usec())
		get_tree().process_frame.connect(func() -> void:
			var t := Time.get_ticks_usec()
			_fisica = t - _marco if _marco else 0
			_marco = t)
		RenderingServer.frame_pre_draw.connect(func() -> void:
			var t := Time.get_ticks_usec()
			_script = t - _marco if _marco else 0
			_marco = t)
		RenderingServer.frame_post_draw.connect(func() -> void:
			_desenho = Time.get_ticks_usec() - _marco if _marco else 0
			_marco = 0)
		get_viewport().gui_focus_changed.connect(func(_c: Control) -> void: _depois_do_foco = 3)
		# Várias aberturas seguidas ficam no mesmo arquivo; muito grande, recomeça.
		var continua := FileAccess.file_exists(MEDICAO)
		var f := FileAccess.open(MEDICAO, FileAccess.READ_WRITE if continua else FileAccess.WRITE)
		if f and f.get_length() > 400000:
			f = FileAccess.open(MEDICAO, FileAccess.WRITE)
		if f:
			f.seek_end()
			f.store_line("=== versão %s, %s" % [ProjectSettings.get_setting("application/config/version"), Time.get_datetime_string_from_system(false, true)])
			f.store_line("aparelho: %s, %s, tela %s" % [OS.get_model_name(), OS.get_processor_name(), get_window().size])
	if _rotulo:
		_rotulo.visible = medidor
	_antes = Time.get_ticks_usec()
	if not medidor:
		gravar_medicao()
	set_process(medidor)


## O medidor mostra uma linha a cada 2 segundos e guarda na memória. Só grava no
## cartão ao trocar de tela, ao pausar e ao fechar: gravar trava, e atrapalharia
## a própria medida.
func _process(_dt: float) -> void:
	var tique := Time.get_ticks_usec()
	var quadro := (tique - _antes) / 1000.0
	_antes = tique
	_explicar(quadro)
	var onde := _onde()
	if onde != _tela:
		# O quadro que acabou traz o custo da troca, que o começo dela já pagou.
		_fechar_linha()
		_troca = [_tela, onde, quadro, 4]
		_tela = onde
		return
	if not _troca.is_empty():
		_troca[2] = maxf(_troca[2], quadro)
		_troca[3] -= 1
		if _troca[3] == 0:
			_anotar("troca de %s para %s: pior quadro %.0f ms" % [_troca[0], _troca[1], _troca[2]])
			_troca = []
			if not _lutando():
				gravar_medicao()
		return
	if _depois_do_foco > 0:
		_depois_do_foco -= 1
		_pior_foco = maxf(_pior_foco, quadro)
	_quadros += 1
	_tempo += quadro
	_pior = maxf(_pior, quadro)
	for i in 3:
		var v: int = [_fisica, _script, _desenho][i]
		_somas[i] += v
		_picos[i] = maxi(_picos[i], v)
	var tela := get_viewport().get_viewport_rid()
	_somas[3] += RenderingServer.viewport_get_measured_render_time_cpu(tela)
	_somas[4] += RenderingServer.viewport_get_measured_render_time_gpu(tela)
	_desenhos = maxi(_desenhos, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	if _tempo >= 2000.0:
		_fechar_linha()


func _onde() -> String:
	if Sala.atual == null:
		return "abertura"
	var e := String(Sala.Estado.keys()[Sala.atual.estado]).to_lower()
	if get_tree().paused:
		e += " em pausa"
	if tochas_pintadas:
		e += " (tochas pintadas)"
	if Sala.atual.estado in [Sala.Estado.LUTA, Sala.Estado.EXPLORAR]:
		return "%s, %s sala %d" % [e, Turno.dados_andar().nome, Turno.passo + 1]
	return e


func _fechar_linha() -> void:
	if _quadros > 0:
		var foco := " | pior após mover o foco %.0f ms" % _pior_foco if _pior_foco > 0.0 else ""
		var linha := "%s | %.0f qps, média %.1f ms, pior %.0f ms, %d acima de 33%s | %d desenhos | %d heróis | física %s, script %s, desenho com espera da tela %s | preparo do desenho %.1f ms, placa %s | %d faíscas, %d fogos, %d tiros, %d luzes | %.0f MB" % [_tela, _quadros * 1000.0 / _tempo, _tempo / _quadros, _pior, _lentos, foco, _desenhos, get_tree().get_node_count_in_group(&"herois"), _parte(0), _parte(1), _parte(2), _somas[3] / _quadros, _placa(), Efeitos.quantas_faiscas(), Sala.atual.fogo.quantos() if Sala.atual else 0, get_tree().get_node_count_in_group(&"projeteis"), _luzes(), OS.get_static_memory_usage() / 1048576.0]
		_rotulo.text = linha.get_slice(" | preparo", 0)
		_anotar(linha)
	_quadros = 0
	_tempo = 0.0
	_pior = 0.0
	_pior_foco = 0.0
	_desenhos = 0
	_somas = [0, 0, 0, 0.0, 0.0]
	_picos = [0, 0, 0]
	_lentos = 0


## Média e pior de física (0), script (1) ou desenho (2).
func _parte(i: int) -> String:
	return "%.1f/%.1f ms" % [_somas[i] / 1000.0 / _quadros, _picos[i] / 1000.0]


func _placa() -> String:
	_placa_respondeu = _placa_respondeu or _somas[4] > 0.0
	return "%.1f ms" % (_somas[4] / _quadros) if _placa_respondeu else "não informa"


func _luzes() -> int:
	var n := 0
	for l: Luz in get_tree().get_nodes_in_group(&"luzes"):
		n += int(l.enabled and l.is_visible_in_tree() and l.get_viewport() == get_viewport())
	return n


func _lutando() -> bool:
	return Sala.atual != null and Sala.atual.estado == Sala.Estado.LUTA and not get_tree().paused


## Hora de agora, para medir uma etapa. Zero com o medidor desligado.
func agora() -> int:
	return Time.get_ticks_usec() if medidor else 0


## Anota quanto uma etapa demorou, desde a hora que agora() deu.
func etapa(nome: String, desde: int) -> void:
	if desde == 0:
		return
	var ms := (Time.get_ticks_usec() - desde) / 1000.0
	if ms >= 0.5:
		_neste_quadro.append("%s %.1f ms" % [nome, ms])


## Quadro lento leva a lista do que aconteceu nele. Etapa pesada fica anotada
## mesmo sem quadro lento.
func _explicar(quadro: float) -> void:
	var lento := quadro > 33.0
	_lentos += int(lento)
	# Numa sala toda lenta, três exemplos por linha bastam.
	if (lento and _lentos <= 3) or not _neste_quadro.is_empty():
		_anotar("  quadro de %.0f ms em %s (física %.1f, script %.1f, desenho %.1f): %s" % [quadro, _onde(), _fisica / 1000.0, _script / 1000.0, _desenho / 1000.0, "; ".join(_neste_quadro) if _neste_quadro else "nada anotado, com %d heróis e %d faíscas" % [get_tree().get_node_count_in_group(&"herois"), Efeitos.quantas_faiscas()]])
		_neste_quadro.clear()


func _anotar(linha: String) -> void:
	_linhas.append(linha)
	# Uma hora na mesma tela não pode encher a memória. Na luta, espera ela acabar.
	if _linhas.size() > 600 and not _lutando():
		gravar_medicao()


func gravar_medicao() -> void:
	if _linhas.is_empty():
		return
	var f := FileAccess.open(MEDICAO, FileAccess.READ_WRITE)
	if f:
		f.seek_end()
		f.store_line("\n".join(_linhas))
	_linhas.clear()
	_antes = Time.get_ticks_usec()


func _notification(o_que: int) -> void:
	if medidor and o_que in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_EXIT_TREE]:
		_fechar_linha()
		gravar_medicao()
	elif o_que in [NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_APPLICATION_FOCUS_IN]:
		# O tempo dormindo não é um quadro lento.
		_antes = Time.get_ticks_usec()
