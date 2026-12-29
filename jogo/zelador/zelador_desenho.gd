extends Node2D
## Desenho do Zé, a partir das partes pintadas em arte/personagens/.

const VASSOURADA: Texture2D = preload("res://arte/particulas/slash_04.png")

var boneco: Boneco

var _avisos := Node2D.new()

@onready var z: Zelador = get_parent()


func _ready() -> void:
	boneco = Boneco.new(&"zelador")
	# Continua desenhando na capa e na preparação, com o resto parado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_avisos.material = Traco.sem_luz()
	_avisos.z_index = -1
	_avisos.draw.connect(_desenhar_avisos)
	add_child(_avisos)
	Traco.destacar(self)
	add_child(Luz.criar(Color("ffe2b8"), 0.85, 460.0, 0.0, true))


func _process(dt: float) -> void:
	boneco.mover(dt, z.passo, clampf(z.velocity.x * signf(cos(z.angulo)) / 245.0, -1.0, 1.0))
	queue_redraw()
	_avisos.queue_redraw()


func _draw() -> void:
	var tempo := Time.get_ticks_msec() / 1000.0
	var alfa := 0.45 if z.invencivel > 0.0 and z.esquivando <= 0.0 and int(tempo * 18) % 2 else 1.0
	modulate.a = alfa
	var lado := -1.0 if cos(z.angulo) < 0.0 else 1.0
	var k := clampf(z.carga / z.arma.dados.tempo_carga, 0.0, 1.0)
	Traco.sombra(self, Vector2(0, 22), 22)
	var mira := Vector2(cos(z.angulo) * lado, sin(z.angulo)).angle()
	var varrida := (0.5 - z.varrendo / 0.18) * 2.4 if z.varrendo > 0.0 else 0.0
	var pose := -k * 0.26 + (0.3 if z.esquivando > 0.0 else 0.0) + varrida * 0.1
	var tinta := Color(2.4, 2.0, 2.0) if z.invencivel > z.dados.invencivel_apos_dano - 0.12 and z.esquivando <= 0.0 else Color.WHITE
	var caiu := z.vida <= 0 and Sala.atual.estado != Sala.Estado.CAPA
	var raiz := Transform2D(0.0, Vector2(lado, 1.0) * (Vector2(1.16, 0.86) if z.esquivando > 0.0 else Vector2.ONE), 0.0, Vector2(0, 3.0 if z.esquivando > 0.0 else 0.0))
	if caiu:
		raiz = Transform2D(-PI / 2 * lado, Vector2(lado, 1), 0.0, Vector2(0, 14))
	var ferido := caiu or (z.invencivel > 0.25 and z.esquivando <= 0.0)
	if z.arma != z.martelo and z.vida > 0 and z.varrendo <= 0.0:
		pose += z.arma.pose()
		var pega := func(t: Transform2D) -> void: z.arma.segurar(self, boneco, t, mira, tinta)
		if z.arma.erguida():
			boneco.corpo(self, raiz, z.passo, pose, ferido, tinta, pega)
		else:
			pega.call(boneco.corpo(self, raiz, z.passo, pose, ferido, tinta))
	elif z.arma == z.martelo and z.martelo.na_mao():
		# Descansa à frente do corpo; carregando, vai para trás da cabeça.
		var tremor := sin(tempo * 46.0) * 0.03 if k >= 1.0 else 0.0
		var braco := lerpf(mira * 0.45 + 0.8, -2.0, ease(k, 0.5)) + tremor
		var martelo := lerpf(mira * 0.45 + 1.1, -0.85, ease(k, 0.5)) + tremor
		var segura := func(t: Transform2D) -> void:
			boneco.braco(self, t, braco, z.martelo.dados.arte, martelo, Vector2(0, 9 + 12 * k), tinta, z.martelo.raio() / z.martelo.dados.raio)
		if k > 0.15:
			boneco.corpo(self, raiz, z.passo, pose, ferido, tinta, segura)
		else:
			segura.call(boneco.corpo(self, raiz, z.passo, pose, ferido, tinta))
	else:
		var tronco := boneco.corpo(self, raiz, z.passo, pose, ferido, tinta)
		var giro := mira - pose + varrida if z.varrendo > 0.0 else mira * 0.5 + 0.3
		boneco.braco(self, tronco, giro, &"vassoura", giro - (0.0 if z.varrendo > 0.0 else 0.75), Vector2.ZERO, tinta)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _desenhar_avisos() -> void:
	var frente := Vector2.from_angle(z.angulo)
	var k := clampf(z.carga / z.arma.dados.tempo_carga, 0.0, 1.0)
	if z.varrendo > 0.0:
		var a := clampf(z.varrendo / 0.18, 0.0, 1.0)
		_avisos.draw_set_transform(Vector2.ZERO, z.angulo + PI / 2 + (0.5 - a) * 0.9)
		_avisos.draw_texture_rect(VASSOURADA, Rect2(-125, -168, 250, 250), false, Color(1.0, 0.93, 0.7, a))
		_avisos.draw_set_transform(Vector2.ZERO)
	if z.carga > 0.06:
		var cor := Traco.LARANJA if k >= 1.0 else Color(Traco.PLACA, 0.8)
		_avisos.draw_dashed_line(frente * 42, frente * (70 + k * 190), Color(Traco.TINTA, 0.6), 8 + k * 4, 12, true, true)
		_avisos.draw_dashed_line(frente * 42, frente * (70 + k * 190), cor, 4 + k * 4, 12, true, true)
		_avisos.draw_texture_rect(Traco.mancha(), Rect2(-46, -46, 92, 92), false, Color(1.0, 0.55, 0.15, k * 0.55))
