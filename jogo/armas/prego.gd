class_name Prego
extends Node2D
## Um prego da Pregadora: voa, crava em herói ou parede e volta com o ímã.

enum Estado { VOA, CRAVADO, VOLTA }

var arma: Pregadora
var velocidade := Vector2.ZERO
var forca := 1.0
## Prego a mais do Coice: some ao voltar, sem encher o pente.
var extra := false
var estado := Estado.VOA

var _heroi: Heroi = null
var _onde := Vector2.ZERO
var _atingidos: Array[Heroi] = []
var _tocadas: Array = []
var _rapidez := 0.0
var _ricochetes := 0
var _t := 0.0


## Quantos pregos estão fora do pente.
static func de_fora(arvore: SceneTree) -> int:
	return arvore.get_node_count_in_group(&"pregos")


func _ready() -> void:
	add_to_group(&"pregos")
	z_index = 4
	Traco.destacar(self)
	rotation = velocidade.angle()


func _physics_process(dt: float) -> void:
	_t += dt
	match estado:
		Estado.VOA: _voar(dt)
		Estado.CRAVADO:
			if is_instance_valid(_heroi) and _heroi.vida > 0.0:
				global_position = _heroi.global_position + _onde + Vector2(0, -_heroi.altura)
			elif _heroi != null:
				# O herói saiu: o prego cai no chão, esperando o ímã.
				_heroi = null
		Estado.VOLTA: _voltar(dt)
	queue_redraw()


func _voar(dt: float) -> void:
	# Dois passos por quadro: rápido demais para um só.
	for i in 2:
		position += velocidade * dt * 0.5
		if Sala.atual.mapa.solido(position):
			position -= velocidade * dt * 0.5
			_cravar(null)
			Efeitos.faiscas(position, 3, Color("ffd9a0"), 130.0)
			return
		if _procurar(arma.d.dano * forca):
			return
	Efeitos.rastro(global_position, Color(Traco.AMARELO, 0.35), 5.0)
	if _t > 1.6:
		_cravar(null)


func _procurar(dano: float) -> bool:
	for h: Heroi in get_tree().get_nodes_in_group(&"herois"):
		if h in _atingidos or global_position.distance_to(h.global_position + Vector2(0, -6)) > h.raio + 9.0:
			continue
		_atingidos.append(h)
		var dir := velocidade.normalized()
		if estado == Estado.VOA and h.bloqueia(dir):
			velocidade = -velocidade * 0.3
			_cravar(null)
			return true
		arma.ferir(h, dir, dano, arma.d.empurrao)
		if estado == Estado.VOA and not (Turno.tem(&"p_fura") and _atingidos.size() < 2):
			_cravar(h)
			return true
	for x: Node2D in get_tree().get_nodes_in_group(&"pecas") + get_tree().get_nodes_in_group(&"objetos"):
		if x in _tocadas:
			continue
		var r: float = (x as Peca).dados.raio if x is Peca else (x as Objeto).raio
		if global_position.distance_to(x.global_position) > r + 6.0:
			continue
		_tocadas.append(x)
		if x is Pilar and estado == Estado.VOA and not (x as Peca).desarmada and _ricochetes < 3:
			var alvo := Heroi.mais_perto(get_tree(), x.global_position, (x as Peca).alcance())
			if alvo:
				_ricochetes += 1
				(x as Peca).balanco = 0.2
				velocidade = global_position.direction_to(alvo.global_position) * velocidade.length()
				rotation = velocidade.angle()
				forca *= (x as Peca).multiplicador()
				_atingidos.clear()
				Som.tocar(&"ricochete")
		elif x is Peca:
			(x as Peca).golpeada(velocidade.normalized())
		else:
			(x as Objeto).golpe(velocidade.normalized())
	return false


func _cravar(h: Heroi) -> void:
	estado = Estado.CRAVADO
	_heroi = h
	if h:
		_onde = (global_position - h.global_position).limit_length(h.raio * 0.8) + Vector2(0, -6)


func voltar() -> void:
	if estado == Estado.VOLTA:
		return
	_atingidos.clear()
	_tocadas.clear()
	if is_instance_valid(_heroi) and _heroi.vida > 0.0:
		var h := _heroi
		_atingidos.append(h)
		var dir := h.global_position.direction_to(arma.dono.global_position)
		arma.ferir(h, dir, (arma.d.dano_volta + arma.d.arrancar) * forca * Turno.valor(&"p_ima", 1.0), 90.0 + (130.0 if Turno.tem(&"p_ima") else 0.0))
	if Turno.tem(&"p_brasa"):
		Sala.atual.fogo.acender(global_position, 26.0, Turno.valor(&"p_brasa", 0.0))
	_heroi = null
	estado = Estado.VOLTA
	_rapidez = 300.0


func _voltar(dt: float) -> void:
	_rapidez = minf(1700.0, _rapidez + 3600.0 * dt)
	var ate := arma.dono.global_position + Vector2(0, -6) - global_position
	velocidade = ate.normalized() * _rapidez
	rotation = velocidade.angle()
	global_position = global_position.move_toward(arma.dono.global_position + Vector2(0, -6), _rapidez * dt)
	Efeitos.rastro(global_position, Color("8fb8ff", 0.45), 6.0)
	_procurar(arma.d.dano_volta * forca * Turno.valor(&"p_ima", 1.0))
	if ate.length() < 26.0:
		remove_from_group(&"pregos")
		arma.pegou(self)
		queue_free()


func _draw() -> void:
	var c := Color("ffb14a") if forca > 1.05 else Color("dfe7f0")
	draw_line(Vector2(-13, 0), Vector2(11, 0), Traco.TINTA, 7, true)
	draw_line(Vector2(-11, 0), Vector2(8, 0), c, 3.2, true)
	draw_line(Vector2(-12, -5), Vector2(-12, 5), Traco.TINTA, 6, true)
	draw_line(Vector2(-12, -4), Vector2(-12, 4), c, 2.6, true)
	if estado == Estado.CRAVADO and _heroi == null:
		draw_arc(Vector2.ZERO, 13.0, 0, TAU, 20, Color(Traco.AMARELO, 0.45), 2, true)
