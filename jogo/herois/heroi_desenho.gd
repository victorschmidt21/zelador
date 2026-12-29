@abstract
class_name HeroiDesenho
extends Node2D
## Desenho dos heróis a partir das partes pintadas em arte/personagens/.
## Cada tipo só ajusta a pose, o braço e os avisos.

## Ângulos de descanso do braço e da arma.
@export var braco_base := 0.35
@export var arma_base := 0.0

var boneco: Boneco
var tinta := Color.WHITE
## Inclinação extra do golpe: negativa recua, positiva avança.
var pose := 0.0
var arma_giro := 0.0
var braco_giro := 0.0
## Arma erguida: vai para trás da cabeça e não segue a mira.
var erguida := false

var tempo := 0.0
var _avisos := Node2D.new()
var _nasceu := 0

@onready var h: Heroi = get_parent()


func _ready() -> void:
	boneco = Boneco.new(h.tipo)
	# Continua desenhando na capa e na preparação, com o resto parado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Ameaças ficam num nó sem iluminação, sempre bem visíveis.
	_avisos.material = Traco.sem_luz()
	_avisos.z_index = -1
	_avisos.draw.connect(func() -> void: _aviso(_avisos))
	add_child(_avisos)
	Traco.destacar(self)
	_nasceu = Time.get_ticks_msec()


## Prepara a pose deste quadro: inclina, gira a arma.
func _posar() -> void:
	pass


## Braço da frente e arma, no espaço do tronco. "mira" é o ângulo do olhar,
## já espelhado: 0 é para a frente, positivo é para baixo.
func _arma(tronco: Transform2D, mira: float) -> void:
	boneco.braco(self, tronco, mira * 0.5 + braco_base + braco_giro, &"arma", mira * 0.8 + arma_base + arma_giro, Vector2.ZERO, tinta)


## Avisos no chão, desenhados antes do corpo.
func _aviso(_c: CanvasItem) -> void:
	pass


## Extras por cima, como o feixe de cura.
func _extra() -> void:
	pass


func _process(dt: float) -> void:
	boneco.mover(dt, h.passo, clampf(h.velocity.x * signf(cos(h.frente)) / 150.0, -1.0, 1.4))
	if not Plataforma.vale_desenhar(global_position):
		return
	queue_redraw()
	_avisos.queue_redraw()


func _draw() -> void:
	tempo = Time.get_ticks_msec() / 1000.0
	var e := h.raio / 20.0
	var lado := -1.0 if cos(h.frente) < 0.0 else 1.0
	Traco.sombra(self, Vector2(0, 22 * e), 20 * e)

	var pe := Transform2D(0, Vector2(0, -h.altura))
	# Estica na direção da pancada e volta, como borracha.
	var susto := clampf(h.piscando / 0.12, 0.0, 1.0)
	var estica := Vector2(1.0 + susto * 0.22, 1.0 - susto * 0.18)
	var chegada := clampf((Time.get_ticks_msec() - _nasceu) / 220.0, 0.0, 1.0)
	estica *= 0.6 + 0.4 * ease(chegada, 0.3)
	var tonto := sin(tempo * 14) * 0.12 if h.atordoado > 0.0 else 0.0
	var dor := h.piscando > 0.0 or h.atordoado > 0.0
	# Pancada: o personagem inteiro clareia por um instante.
	tinta = (Color(2.6, 2.4, 2.4) if Opcoes.claroes else Color(1.25, 1.2, 1.2)) if h.piscando > 0.0 else (Color(0.62, 0.95, 1.55) if h.gelado() else Color.WHITE)
	pose = 0.0
	arma_giro = 0.0
	braco_giro = 0.0
	erguida = false
	_posar()
	# Os pés ficam em y = 22 seja qual for o tamanho ou o esticão.
	var raiz := pe * Transform2D(0.0, Vector2(0, 22)) * Transform2D(tonto, estica, 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(e * lado, e), 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(0, -22))
	var mira := Vector2(cos(h.frente) * lado, sin(h.frente)).angle()
	if h.atordoado > 0.0:
		mira += 0.9
		erguida = false
	if erguida:
		boneco.corpo(self, raiz, h.passo, pose, dor, tinta, _arma.bind(0.0))
	else:
		_arma(boneco.corpo(self, raiz, h.passo, pose, dor, tinta), mira)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var topo := (boneco.d.topo() + 22.0) * e - 22.0 + h.altura
	_extra()
	if h.atordoado > 0.0:
		for i in 3:
			var a := tempo * 5 + i * TAU / 3
			Traco.bola(self, Vector2(cos(a) * 22 * e, 2 - topo + sin(a) * 6), 4, Traco.AMARELO, 2)
	if h.bolha:
		var r := 45.0 * e + sin(tempo * 4) * 1.5
		draw_circle(Vector2(0, -16 * e), r, Color(0.75, 0.93, 1.0, 0.22))
		draw_arc(Vector2(0, -16 * e), r, 0, TAU, 40, Color("d8f3ff"), 3, true)
		draw_arc(Vector2(0, -16 * e), r * 0.76, PI * 1.05, PI * 1.4, 10, Color(1, 1, 1, 0.8), 4, true)
	if h.animado():
		for i in 2:
			var k := fposmod(tempo * 1.6 + i * 0.5, 1.0)
			draw_line(Vector2(-14 + i * 28, 14 - k * 22), Vector2(-14 + i * 28, 4 - k * 22), Color(0.55, 1.0, 0.8, 1.0 - k), 3)
	for i in mini(h.pregos, h.pregos_em.size()):
		var a: float = h.pregos_em[i]
		var de := Vector2(cos(a), sin(a) * 0.8) * -h.raio * 0.75 + Vector2(0, -8 * e)
		var fora := de - Vector2.from_angle(a) * 13.0
		draw_line(de, fora, Traco.TINTA, 6, true)
		draw_line(de, fora, Color("dfe7f0"), 2.6, true)
		draw_circle(fora, 4.0, Traco.TINTA, true, -1, true)
		draw_circle(fora, 2.4, Color("dfe7f0"), true, -1, true)
	if h.rachado():
		# Rachadura: riscos escuros no corpo.
		for r: Array in [[Vector2(-9, -20), Vector2(-3, -11), Vector2(-7, -3), Vector2(1, 6)], [Vector2(-3, -11), Vector2(7, -14)]]:
			var pts := PackedVector2Array()
			for q: Vector2 in r:
				pts.append(q * e)
			draw_polyline(pts, Traco.TINTA, 5)
			draw_polyline(pts, Color("ffd9a8"), 1.6)
	if h.ensaboado():
		for i in 3:
			var k := fposmod(tempo * 0.9 + i * 0.33, 1.0)
			var b := Vector2(-14 + i * 14, 8 - k * 34) * e
			draw_circle(b, 5.0 * (1.0 - k * 0.4), Color(0.85, 0.97, 1.0, 0.6 * (1.0 - k)))
			draw_arc(b, 5.0 * (1.0 - k * 0.4), 0, TAU, 14, Color(1, 1, 1, 0.9 * (1.0 - k)), 1.5, true)
	if h.em_chamas():
		for i in 4:
			var k := fposmod(tempo * 1.7 + i * 0.25, 1.0)
			var b := Vector2(-15 + i * 10 + sin(tempo * 9 + i) * 3, 12 - k * 40) * e
			draw_circle(b, 7.0 * (1.0 - k) * e, Color(1.0, 0.45 + 0.35 * k, 0.12, 0.85 * (1.0 - k)))
	if h.vip:
		var y := 4.0 - topo
		Traco.poligono(self, [Vector2(-13, y), Vector2(-15, y - 16), Vector2(-6, y - 8), Vector2(0, y - 20), Vector2(6, y - 8), Vector2(15, y - 16), Vector2(13, y)], Traco.AMARELO, 3)
	if not h.dados.chefe and (h.vida < h.vida_maxima or h.rancoroso):
		draw_rect(Rect2(-20, -topo - 8, 40, 8), Traco.TINTA)
		draw_rect(Rect2(-18, -topo - 6, 36 * clampf(h.vida / h.vida_maxima, 0, 1), 4), Traco.VERMELHO if h.rancoroso else Color("8dff9d"))
	if h.rancoroso:
		var f := ThemeDB.fallback_font if Sala.atual == null else Sala.atual.fonte_corpo
		draw_string_outline(f, Vector2(-100, -topo - 14), h.nome + " voltou", HORIZONTAL_ALIGNMENT_CENTER, 200, 15, 6, Traco.TINTA)
		draw_string(f, Vector2(-100, -topo - 14), h.nome + " voltou", HORIZONTAL_ALIGNMENT_CENTER, 200, 15, Color("ffb3a0"))


## Do herói até a parede, na direção da frente. Para as linhas de mira.
func _ate_a_parede() -> Vector2:
	var dir := Vector2.from_angle(h.frente)
	return Sala.atual.mapa.ate_a_parede(h.global_position, dir) - h.global_position
