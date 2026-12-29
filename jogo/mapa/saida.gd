class_name Saida
extends Node2D
## Porta de saída. Fechada durante a luta; aberta, mostra o que há do outro
## lado e leva para lá quando o Zé entra.


## {tipo, premio, risco...} ou vazio se a porta não leva a lugar nenhum.
var destino: Dictionary = {}
var aberta := false
var perto := false

# Carregadas no uso, e não com preload, para o primeiro import não falhar.
var _quadro: Texture2D = Acervo.imagem("res://arte/andares/porta_quadro.png")
var _folha_e: Texture2D = Acervo.imagem("res://arte/sala/porta_esq.png")
var _folha_d: Texture2D = Acervo.imagem("res://arte/sala/porta_dir.png")
var _k := 0.0
var _placa := Node2D.new()
var _ficha := Node2D.new()
var _k_desenhado := -1.0
var _luz := Luz.criar(Color("ffb45a"), 0.0, 460.0, 0.05)
var _tempo := 0.0
## Guardado: textura carregada dentro do _draw() some antes de aparecer.
var _icone: Texture2D


func _ready() -> void:
	add_to_group(&"saidas")
	z_index = -9
	# Recebe a luz do chão e a dos personagens: não some com as tochas pintadas.
	light_mask = 3
	_placa.z_index = 40
	_placa.material = Traco.sem_luz()
	_placa.draw.connect(_desenhar_placa)
	add_child(_placa)
	_ficha.z_index = 40
	_ficha.material = Traco.sem_luz()
	_ficha.draw.connect(_desenhar_ficha)
	add_child(_ficha)
	_luz.position = Vector2(0, 10)
	add_child(_luz)


func abrir(d: Dictionary) -> void:
	destino = d
	_icone = Acervo.imagem(icone())
	aberta = true
	Som.tocar(&"porta")
	queue_redraw()
	_placa.queue_redraw()
	create_tween().tween_property(self, "_k", 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(dt: float) -> void:
	if _k != _k_desenhado:
		_k_desenhado = _k
		_luz.forca = 0.55 * clampf(_k, 0.0, 1.0)
		queue_redraw()
	# Fechada, não há mais nada a fazer.
	if not aberta:
		_chegar(false)
		return
	_tempo += dt
	# A placa flutua mudando de lugar: o desenho dela é sempre o mesmo.
	_placa.position.y = sin(_tempo * 2.4 + position.x) * 3.0
	if Sala.atual.estado != Sala.Estado.EXPLORAR:
		_chegar(false)
		return
	var z := Sala.atual.zelador.global_position
	_chegar(z.distance_to(global_position + Vector2(0, 60)) < 130.0)
	if perto:
		# A ficha fica no pé da tela, longe do Zé e da porta.
		_ficha.position = Sala.atual.camera.position + Vector2(0, 336) - global_position
	if absf(z.x - global_position.x) < 46.0 and z.y < global_position.y + 34.0:
		aberta = false
		Sala.atual.entrar_na_porta(self)


func _chegar(esta: bool) -> void:
	if esta == perto:
		return
	perto = esta
	_placa.queue_redraw()
	_ficha.queue_redraw()


func _draw() -> void:
	draw_texture_rect(_quadro, Rect2(-80, -100, 160, 104), false)
	var abre := lerpf(0.5, 0.07, clampf(_k, 0.0, 1.0))
	draw_set_transform(Vector2(-62, -89), 0, Vector2(abre, 0.5))
	draw_texture(_folha_e, Vector2.ZERO)
	draw_set_transform(Vector2(62, -89), 0, Vector2(abre, 0.5))
	draw_texture(_folha_d, Vector2(-124, 0))
	draw_set_transform(Vector2.ZERO)
	if not aberta and _k < 0.1:
		# Fechada na luta: uma tranca que não deixa dúvida.
		Traco.caixa(self, Rect2(-50, -52, 100, 12), 3, Color("7a8494"), 3)


func _desenhar_placa() -> void:
	if not aberta or destino.is_empty():
		return
	# Dentro do arco, onde o olho já vai.
	var y := -50.0
	var e := 1.2 if perto else 1.0
	var risco: bool = destino.get("risco", "") != ""
	var cor := Traco.VERMELHO if risco or destino.tipo == "chefe" else Color("63a08e") if destino.tipo != "luta" else Traco.LARANJA
	Formas.disco(_placa, Vector2(0, y), 34.0 * e, Traco.TINTA)
	Formas.disco(_placa, Vector2(0, y), 30.0 * e, cor)
	# O miolo tem a cor do setor: dá para ler a porta de longe.
	var miolo := Color("fff4da")
	if destino.get("setor", ""):
		miolo = miolo.lerp(Turno.setor(StringName(destino.setor)).cor, 0.45)
	Formas.disco(_placa, Vector2(0, y), 25.0 * e, miolo)
	var t := 21.0 * e
	_placa.draw_texture_rect(_icone, Rect2(-t, y - t, t * 2, t * 2), false)
	if destino.get("premio", "") == "dupla":
		Traco.bola(_placa, Vector2(-25, y - 23), 12, Traco.AMARELO, 3)
		_placa.draw_string(Sala.atual.fonte_corpo, Vector2(-34, y - 17.5), "2×", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Traco.TINTA)
	if risco:
		Traco.bola(_placa, Vector2(25, y - 23), 12, Traco.VERMELHO, 3)
		_placa.draw_string(Sala.atual.fonte_corpo, Vector2(20.5, y - 16.5), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Traco.PLACA)


func _desenhar_ficha() -> void:
	if not perto or destino.is_empty():
		return
	var f := Sala.atual.fonte_corpo
	var linhas := Turno.descrever_porta(destino)
	var largura := 0.0
	for l in linhas:
		largura = maxf(largura, f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x)
	largura = minf(largura + 34.0, 760.0)
	var alto := linhas.size() * 23.0 + 14.0
	var x := -largura / 2.0
	Traco.caixa(_ficha, Rect2(x, -alto, largura, alto), 8, Color("f3ead4"), 4)
	for i in linhas.size():
		_ficha.draw_string(f, Vector2(x + 16, 24 - alto + i * 23), linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 18 if i == 0 else 16, Traco.TINTA if i == 0 or not linhas[i].begins_with("Risco") else Color("b3202e"))


func icone() -> String:
	match destino.tipo:
		"chefe": return "res://arte/ui/heroi_%s.png" % destino.chefe
		"copa": return "res://arte/ui/icone_sala_copa.png"
		"enfermaria": return "res://arte/ui/icone_sala_enfermaria.png"
		"almoxarifado": return "res://arte/ui/icone_bonus_peca.png"
		"ocorrencia": return "res://arte/ui/icone_sala_ocorrencia.png"
		"escada": return "res://arte/ui/icone_sala_escada.png"
	if destino.get("setor", ""):
		return "res://arte/ui/icone_setor_%s.png" % destino.setor
	return "res://arte/ui/icone_bonus_%s.png" % destino.premio
