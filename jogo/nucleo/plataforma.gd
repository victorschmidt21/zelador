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

var _rotulo: Label = null
var _quadros := 0
var _tempo := 0.0
var _pior := 0.0
var _antes := 0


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
	if not switch or Sala.atual == null or Sala.atual.camera.zoom.x < 0.99 or Sala.atual.estado == Sala.Estado.CAPA:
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
		var f := FileAccess.open(MEDICAO, FileAccess.WRITE)
		if f:
			f.store_line("aparelho: %s, %s, tela %s" % [OS.get_model_name(), OS.get_processor_name(), get_window().size])
	if _rotulo:
		_rotulo.visible = medidor
	_antes = Time.get_ticks_usec()
	set_process(medidor)


## O medidor mostra e guarda uma linha a cada 2 segundos. É o arquivo que diz,
## de volta no PC, o que pesou no console.
func _process(_dt: float) -> void:
	var agora := Time.get_ticks_usec()
	var quadro := (agora - _antes) / 1000.0
	_antes = agora
	_quadros += 1
	_tempo += quadro
	_pior = maxf(_pior, quadro)
	if _tempo < 2000.0:
		return
	var onde := "menu"
	if Sala.atual and Sala.atual.estado in [Sala.Estado.LUTA, Sala.Estado.EXPLORAR]:
		onde = "%s sala %d" % [Turno.dados_andar().nome, Turno.passo + 1]
	var linha := "%s | %.0f qps, pior %.0f ms | jogo %.1f ms, física %.1f ms | %d desenhos | %d heróis | %.0f MB" % [onde, _quadros * 1000.0 / _tempo, _pior, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), get_tree().get_node_count_in_group(&"herois"), OS.get_static_memory_usage() / 1048576.0]
	_rotulo.text = linha
	var f := FileAccess.open(MEDICAO, FileAccess.READ_WRITE)
	if f:
		f.seek_end()
		f.store_line(linha)
	_quadros = 0
	_tempo = 0.0
	_pior = 0.0
	_antes = Time.get_ticks_usec()
