class_name Pregadora
extends Arma
## Pistola de pregos. Segure para atirar até esvaziar o pente. O segundo botão
## liga o ímã: os pregos, cravados em heróis ou paredes, voltam todos de uma
## vez para o Zé. É assim que ela recarrega e onde está o dano.

var no_pente := 8
var coice := 0.0

var _segurando := false
var _pedido := 0.0
var _proximo := 0.0
var _ima := 0.0
var _seco := 0.0
var _avisos := Node2D.new()

@onready var d: DadosPregadora = dados


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	_avisos.material = Traco.sem_luz()
	_avisos.z_index = 6
	_avisos.draw.connect(_desenhar)
	add_child(_avisos)
	recolher()


func pente() -> int:
	return d.pente + int(Turno.valor(&"p_pente", 0.0))


func na_mao() -> bool:
	return not _segurando and Prego.de_fora(get_tree()) == 0


func recolher() -> void:
	if not is_node_ready():
		return
	for p in get_tree().get_nodes_in_group(&"pregos"):
		p.remove_from_group(&"pregos")
		p.queue_free()
	no_pente = pente()
	_segurando = false
	combo = 0


func apertar() -> void:
	_segurando = true
	_pedido = 0.12


func soltar() -> void:
	_segurando = false


func segundo() -> void:
	if _ima > 0.0:
		return
	var fora := get_tree().get_nodes_in_group(&"pregos")
	if fora.is_empty() and no_pente >= pente():
		Som.tocar(&"foco")
		return
	_ima = d.recarga_do_ima
	for p: Prego in fora:
		p.voltar()
	Som.tocar(&"ima")
	Efeitos.anel(dono.global_position, 120.0, Color("8fb8ff"), 0.3)
	# O ímã também desvia flechas de metal, luz e papelada. Não pergunte como.
	for q: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		if not q.rebatido and q.global_position.distance_to(dono.global_position) < 125.0:
			q.rebater(dono.global_position.direction_to(q.global_position))


func _physics_process(dt: float) -> void:
	global_position = dono.global_position
	esfriar_combo(dt)
	_proximo -= dt
	_pedido -= dt
	_ima -= dt
	_seco -= dt
	coice = maxf(0.0, coice - dt * 7.0)
	_avisos.queue_redraw()
	if (_segurando or _pedido > 0.0) and _proximo <= 0.0 and dono.vida > 0 and dono.esquivando <= 0.0:
		if no_pente > 0:
			_atirar()
		elif _seco <= 0.0:
			_seco = 0.4
			Som.tocar(&"foco")
			if Prego.de_fora(get_tree()) == 0:
				no_pente = pente()
			else:
				Efeitos.texto(dono.global_position + Vector2(0, -70), "Chame os pregos!", Traco.PLACA, 18)


func _atirar() -> void:
	_pedido = 0.0
	_proximo = d.cadencia
	no_pente -= 1
	coice = 1.0
	var a := dono.angulo + deg_to_rad(randf_range(-d.espalha, d.espalha))
	if no_pente == 0 and Turno.tem(&"p_coice"):
		var n := int(Turno.valor(&"p_coice", 5.0))
		for i in n:
			_soltar_prego(dono.angulo + (i - (n - 1) / 2.0) * 0.13, 1.8, i != n / 2)
		dono.empurrar(-Vector2.from_angle(dono.angulo) * 420.0)
		Efeitos.impacto(0.03, 9)
		Som.tocar(&"explosao")
	else:
		_soltar_prego(a)
	Som.tocar(&"prego")
	var boca := dono.global_position + Vector2(0, -8) + Vector2.from_angle(a) * 48.0
	Efeitos.faiscas(boca, 3, Traco.AMARELO, 140.0)
	Efeitos.impacto(0.0, 2)


func _soltar_prego(a: float, forca := 1.0, extra := false) -> void:
	var p := Prego.new()
	p.arma = self
	p.velocidade = Vector2.from_angle(a) * d.rapidez
	p.forca = forca
	p.extra = extra
	p.position = dono.global_position + Vector2(0, -8) + Vector2.from_angle(a) * 34.0
	if Sala.atual.mapa.solido(p.position):
		p.position = dono.global_position
	get_parent().add_child(p)


## Um prego chegou à mão.
func pegou(p: Prego) -> void:
	if not p.extra:
		no_pente = mini(pente(), no_pente + 1)
	Som.tocar(&"pegar", 0.1, 1.3)


func pose() -> float:
	return -coice * 0.1


func segurar(c: CanvasItem, boneco: Boneco, tronco: Transform2D, mira: float, tinta: Color) -> void:
	boneco.braco(c, tronco, mira * 0.9 - coice * 0.25, &"pregadora", mira - coice * 0.45, Vector2(-coice * 5.0, 0), tinta)


func _desenhar() -> void:
	if dono.vida <= 0:
		return
	# O pente fica desenhado aos pés do Zé, um risco por prego.
	var n := pente()
	for i in n:
		var x := (i - (n - 1) / 2.0) * 8.0
		_avisos.draw_line(Vector2(x, 32), Vector2(x, 42), Traco.TINTA, 6)
		_avisos.draw_line(Vector2(x, 33), Vector2(x, 41), Traco.AMARELO if i < no_pente else Color(1, 1, 1, 0.22), 3)
	var frente := Vector2.from_angle(dono.angulo)
	_avisos.draw_dashed_line(frente * 60, frente * 210, Color(Traco.PLACA, 0.28), 3, 10)
