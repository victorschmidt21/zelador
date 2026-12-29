class_name Pregadora
extends Arma
## Pistola de pregos: longe e perto. De longe, crava pregos, que quase não
## doem. O segundo botão é a marretada, curta: enterra todos os pregos de quem
## estiver na frente, joga longe e devolve os pregos ao pente. Quem só atira
## fica sem prego; quem só chega perto não tem o que enterrar.

var no_pente := 12
var coice := 0.0
var recarregando := 0.0

var _segurando := false
var _pedido := 0.0
var _proximo := 0.0
var _espera := 0.0
var _marreta := 0.0
var _angulo := 0.0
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
	return ceili(d.pente * Turno.valor(&"p_pente", 1.0))


func na_mao() -> bool:
	return not _segurando and _marreta <= 0.0


func freio() -> float:
	return d.freio if _segurando or recarregando > 0.0 else 1.0


func recolher() -> void:
	if not is_node_ready():
		return
	for p in get_tree().get_nodes_in_group(&"pregos"):
		p.remove_from_group(&"pregos")
		p.queue_free()
	no_pente = pente()
	recarregando = 0.0
	_segurando = false
	combo = 0


func apertar() -> void:
	_segurando = true
	_pedido = 0.12


func soltar() -> void:
	_segurando = false


## A marretada.
func segundo() -> void:
	if _espera > 0.0 or dono.vida <= 0:
		return
	_espera = d.espera
	_marreta = 0.2
	_angulo = dono.angulo
	var frente := Vector2.from_angle(_angulo)
	Som.tocar(&"golpe")
	if Turno.tem(&"p_ima"):
		_puxar_pregados()
	var voltaram := 0
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if not _pega(h.global_position, h.raio) or not Sala.atual.mapa.visao(dono.global_position, h.global_position):
			continue
		var n := mini(h.pregos, d.maximo_de_pregos)
		h.pregos = 0
		voltaram += n
		var dir := dono.global_position.direction_to(h.global_position).lerp(frente, 0.5).normalized()
		if n >= d.pregos_para_pregar:
			h.pregar(d.tempo_pregado * Turno.valor(&"p_quadro", 1.0))
			Som.tocar(&"explosao")
			Efeitos.anel(h.global_position, 40.0 + n * 9.0, Traco.LARANJA, 0.3)
		ferir(h, dir, d.dano_volta + d.dano_por_prego * n, d.arremesso + d.arremesso_por_prego * n, &"volta")
		# Cheio de prego, ele vira bola e derruba quem estiver atrás.
		if n >= d.pregos_para_pregar and h.vida > 0.0 and h.dados.leveza >= 0.35:
			h.virar_bola(dir * (d.arremesso + d.arremesso_por_prego * n) * 1.15, d.dano_do_atropelo * bonus(h, &"volta"))
	for q: Projetil in get_tree().get_nodes_in_group(&"projeteis"):
		if not q.rebatido and _pega(q.global_position, 16.0):
			q.rebater(frente)
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		var r: float = (x as Peca).dados.raio if x is Peca else (x as Objeto).raio
		if _pega(x.global_position, r * 0.5):
			if x is Peca:
				(x as Peca).golpeada(frente)
			else:
				(x as Objeto).golpe(frente)
	# Bater joga o Zé para trás: devolve a distância para atirar de novo.
	dono.empurrar(-frente * d.recuo)
	if voltaram > 0:
		no_pente = mini(pente(), no_pente + ceili(voltaram / float(d.leque * d.vale)))
		recarregando = 0.0
		Som.tocar(&"pegar", 0.05, 1.3)
	Efeitos.impacto(0.02, 7)


func _pega(p: Vector2, r: float) -> bool:
	var ate := p - dono.global_position
	return ate.length() < d.alcance + r and (ate.length() < r + 30.0 or absf(Vector2.from_angle(_angulo).angle_to(ate)) <= deg_to_rad(d.abertura))


## Oficina, Ímã industrial: quem tem prego vem para perto antes da pancada.
func _puxar_pregados() -> void:
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		var ate := dono.global_position - h.global_position
		if h.pregos > 0 and h.dados.leveza > 0.3 and ate.length() < Turno.valor(&"p_ima", 0.0) and ate.length() > 110.0:
			h.global_position = Sala.atual.mapa.prender(dono.global_position + Vector2.from_angle(_angulo).rotated(randf_range(-0.5, 0.5)) * 95.0)
			Efeitos.raio(h.global_position + ate * -1.0, h.global_position)


func _physics_process(dt: float) -> void:
	global_position = dono.global_position
	esfriar_combo(dt)
	_proximo -= dt
	_pedido -= dt
	_espera -= dt
	_marreta -= dt
	coice = maxf(0.0, coice - dt * 7.0)
	_avisos.queue_redraw()
	if recarregando > 0.0:
		recarregando -= dt
		if recarregando <= 0.0:
			no_pente = pente()
			Som.tocar(&"pegar", 0.0)
		return
	if no_pente <= 0:
		recarregando = d.recarga
		Som.tocar(&"foco")
		return
	if (_segurando or _pedido > 0.0) and _proximo <= 0.0 and _marreta <= 0.0 and dono.vida > 0 and dono.esquivando <= 0.0:
		_atirar()


func _atirar() -> void:
	_pedido = 0.0
	_proximo = d.cadencia
	no_pente -= 1
	coice = 1.0
	var n := d.leque
	var forca := 1.0
	if no_pente == 0 and Turno.tem(&"p_coice"):
		n += int(Turno.valor(&"p_coice", 5.0)) - 1
		forca = 1.8
		dono.empurrar(-Vector2.from_angle(dono.angulo) * 420.0)
		Efeitos.impacto(0.03, 9)
		Som.tocar(&"explosao")
	for i in n:
		_soltar_prego(dono.angulo + (i - (n - 1) / 2.0) * 0.13 + deg_to_rad(randf_range(-d.espalha, d.espalha)), forca)
	Som.tocar(&"prego", 0.05, 0.7 if d.jeito == &"rebite" else 1.0)
	var boca := dono.global_position + Vector2(0, -8) + Vector2.from_angle(dono.angulo) * 48.0
	Efeitos.faiscas(boca, 3, Traco.AMARELO, 140.0)
	Efeitos.impacto(0.0, 5 if d.jeito == &"rebite" else 2)


func _soltar_prego(a: float, forca: float) -> void:
	var p := Prego.new()
	p.arma = self
	p.velocidade = Vector2.from_angle(a) * d.rapidez
	p.forca = forca
	p.position = dono.global_position + Vector2(0, -8) + Vector2.from_angle(a) * 34.0
	if Sala.atual.mapa.solido(p.position):
		p.position = dono.global_position
	get_parent().add_child(p)


func pose() -> float:
	return 0.3 if _marreta > 0.0 else -coice * 0.1


func segurar(c: CanvasItem, boneco: Boneco, tronco: Transform2D, mira: float, tinta: Color) -> void:
	if _marreta > 0.0:
		# Segura pelo cano e bate com a coronha.
		var k := ease(1.0 - _marreta / 0.2, 0.4)
		var a := mira + lerpf(-1.5, 0.9, k)
		boneco.braco(c, tronco, a, d.arte, a + 0.5, Vector2.ZERO, tinta, 1.15)
	else:
		boneco.braco(c, tronco, mira * 0.9 - coice * 0.25, d.arte, mira - coice * 0.45, Vector2(-coice * 5.0, 0), tinta)


func _desenhar() -> void:
	if dono.vida <= 0:
		return
	var frente := Vector2.from_angle(dono.angulo)
	if _marreta > 0.0:
		var k := _marreta / 0.2
		_avisos.draw_set_transform(Vector2(0, -6), _angulo + PI / 2, Vector2.ONE * (d.alcance / 150.0) * (1.35 - k * 0.35))
		_avisos.draw_texture_rect(Rodo.RASTRO, Rect2(-150, -196, 300, 300), false, Color(1.0, 0.72, 0.3, k))
		_avisos.draw_set_transform(Vector2.ZERO)
	# Quem está ao alcance da marretada e tem prego: a hora é essa.
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h.pregos >= d.pregos_para_pregar and h.global_position.distance_to(dono.global_position) < d.alcance + h.raio:
			_avisos.draw_arc(h.global_position - dono.global_position, h.raio + 16.0, 0, TAU, 32, Traco.LARANJA, 5, true)
	# O pente aos pés do Zé, um risco por tiro.
	var n := pente()
	if recarregando > 0.0:
		_avisos.draw_line(Vector2(-34, 38), Vector2(34, 38), Traco.TINTA, 9)
		_avisos.draw_line(Vector2(-32, 38), Vector2(-32 + 64.0 * (1.0 - recarregando / d.recarga), 38), Traco.PLACA, 5)
	else:
		var passo := minf(8.0, 110.0 / n)
		for i in n:
			var x := (i - (n - 1) / 2.0) * passo
			_avisos.draw_line(Vector2(x, 32), Vector2(x, 42), Traco.TINTA, passo * 0.75)
			_avisos.draw_line(Vector2(x, 33), Vector2(x, 41), Traco.AMARELO if i < no_pente else Color(1, 1, 1, 0.22), passo * 0.4)
	_avisos.draw_dashed_line(frente * 60, frente * 210, Color(Traco.PLACA, 0.28), 3, 10)
