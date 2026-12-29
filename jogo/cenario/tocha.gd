class_name Tocha
extends Node2D
## Tocha de parede: chama desenhada, luz tremulante e fagulhas.

const FORCA := 0.95
const ALCANCE := 620.0
const SUPORTE: Texture2D = preload("res://arte/sala/tocha.png")

## Na capa não há iluminação 2D: a chama leva um clarão pintado.
@export var com_luz := true
@export var escala_chama := 1.0
@export var cor := Color("ff9d5c")

var luz: Luz = null

var _chama := Node2D.new()
var _fase := randf() * 50.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if com_luz:
		add_to_group(&"tochas")
		light_mask = 3
		luz = Luz.criar(cor, FORCA, ALCANCE, 0.12)
		luz.position = Vector2(0, 20)
		add_child(luz)
	else:
		_chama.material = Traco.sem_luz()
		_chama.draw.connect(desenhar_chama.bind(_chama))
		add_child(_chama)
	var f := CPUParticles2D.new()
	f.amount = 7
	f.lifetime = 1.3
	f.position = Vector2(0, -22)
	f.direction = Vector2.UP
	f.spread = 25.0
	f.gravity = Vector2(0, -30)
	f.initial_velocity_min = 12.0
	f.initial_velocity_max = 34.0
	f.scale_amount_min = 1.2
	f.scale_amount_max = 2.6
	f.color = Color("ffb45a")
	f.material = Traco.sem_luz()
	var some := Curve.new()
	some.add_point(Vector2(0, 1))
	some.add_point(Vector2(1, 0))
	f.scale_amount_curve = some
	add_child(f)


## Na capa ela se redesenha sozinha. Na sala, quem desenha todas é a Chamas.
func _process(_dt: float) -> void:
	if com_luz:
		set_process(false)
	elif is_visible_in_tree():
		_chama.queue_redraw()


func _draw() -> void:
	draw_texture_rect(SUPORTE, Rect2(-15, -13, 30, 42), false)


## Halo e chama, em "c", com a tocha em "p".
func desenhar_chama(c: CanvasItem, p := Vector2.ZERO) -> void:
	var t := Time.get_ticks_msec() / 1000.0 + _fase
	var r := 34.0 + sin(t * 9.0) * 2.5
	Formas.brilho(c, Rect2(p.x - r * 1.7, p.y - 24 - r * 1.7, r * 3.4, r * 3.4), Color(1.0, 0.62, 0.25, 0.42))
	Formas.chama(c, p + Vector2(0, -8), t, escala_chama)


## Clarão quente na parede e no chão em volta.
func desenhar_calor(c: CanvasItem, p: Vector2) -> void:
	var k := 1.0 + 0.1 * sin(Time.get_ticks_msec() * 0.009 + _fase)
	Formas.brilho(c, Rect2(p + Vector2(-250, -120), Vector2(500, 430)), Color(cor.r, cor.g * 0.68, cor.b * 0.4, 0.17 * k))


## Chama de desenho em três cores. Serve também para o fogo no chão.
static func chama(c: CanvasItem, base: Vector2, alto: float, largo: float, t: float, contorno := true) -> void:
	var camadas: Array = [[1.0, Color("ff6a1a")], [0.68, Color("ffb02e")], [0.36, Color("fff0a8")]]
	if contorno:
		camadas.push_front([1.2, Color(Traco.TINTA, 0.85)])
	for camada: Array in camadas:
		var k: float = camada[0]
		var a := alto * k * (1.0 + 0.12 * sin(t * 11.0 + k * 3.0))
		var w := largo * k
		var ponta := sin(t * 6.0 + k) * w * 0.45
		c.draw_colored_polygon(contorno_da_chama(base + Vector2(0, (k - 1.0) * -2.0), a, w, ponta), camada[1])


static func contorno_da_chama(pe: Vector2, a: float, w: float, ponta: float) -> PackedVector2Array:
	return PackedVector2Array([
		pe + Vector2(-w * 0.62, 0), pe + Vector2(-w, -a * 0.26), pe + Vector2(-w * 0.72, -a * 0.52), pe + Vector2(-w * 0.3 + ponta * 0.5, -a * 0.76),
		pe + Vector2(ponta, -a), pe + Vector2(w * 0.4 + ponta * 0.4, -a * 0.7), pe + Vector2(w * 0.82, -a * 0.46), pe + Vector2(w, -a * 0.22), pe + Vector2(w * 0.6, 0), pe + Vector2(0, a * 0.07),
	])
