class_name Boneco
extends RefCounted
## Dá vida a um DadosBoneco: andar, respirar, piscar, inclinar e arrastar a capa.
## Quem desenha chama mover() uma vez por quadro e depois corpo().

## As pernas ficam no chão; o resto do corpo flutua um pouco acima delas.
const SUSPENSAO := -3.0

static var _guardados: Dictionary[StringName, DadosBoneco] = {}

var d: DadosBoneco
## 0 parado, 1 andando.
var andando := 0.0
## Inclinação do corpo, para a frente quando positiva.
var inclina := 0.0

var _fase := randf() * 10.0
var _ultimo_passo := 0.0
var _capa := 0.0
var _pisca := randf_range(1.0, 4.0)


func _init(tipo: StringName) -> void:
	if not _guardados.has(tipo):
		_guardados[tipo] = Acervo.pegar("res://arte/personagens/%s.tres" % tipo)
	d = _guardados[tipo]


## Carrega todos de uma vez, para a entrada de um herói novo não engasgar.
static func preparar_todos() -> void:
	for tipo: String in ["zelador"] + Turno.NOMES.keys():
		Boneco.new(StringName(tipo))


## "avanco" é a velocidade na direção para onde o personagem olha, de -1 a 1.
func mover(dt: float, passo: float, avanco: float) -> void:
	var anda := 1.0 if absf(passo - _ultimo_passo) > 0.0001 else 0.0
	_ultimo_passo = passo
	andando = move_toward(andando, anda, dt * 7.0)
	inclina = lerpf(inclina, avanco * 0.13, minf(1.0, dt * 9.0))
	_capa = lerpf(_capa, clampf(avanco, -0.4, 1.2) * 0.42, minf(1.0, dt * 5.0))
	_pisca -= dt
	if _pisca < -0.12:
		_pisca = randf_range(1.6, 4.5)


## Desenha tudo menos o braço da frente. Devolve a transformação do tronco,
## onde o braço e a arma se prendem. "pose" inclina o corpo para um golpe.
## "atras_da_cabeca" desenha o braço erguido sem cobrir o rosto.
func corpo(c: CanvasItem, raiz: Transform2D, passo: float, pose := 0.0, dor := false, cor := Color.WHITE, atras_da_cabeca := Callable()) -> Transform2D:
	var t := Time.get_ticks_msec() / 1000.0 + _fase
	var s := sin(passo)
	var a := andando
	var ar := sin(t * 2.7) * (1.0 - a * 0.6)
	var salto := Vector2(0, SUSPENSAO - absf(s) * 2.6 * a)
	var tronco := raiz * Transform2D(inclina + pose, Vector2(-pose * 6.0, 14) + salto) * Transform2D(0.0, Vector2(0, -14))
	if d.tem(&"capa"):
		d.parte(c, &"capa", tronco * d.junta(&"capa", _capa + sin(t * 2.2) * 0.05 + sin(t * 7.0) * 0.07 * a), cor)
	if d.tem(&"aljava"):
		d.parte(c, &"aljava", tronco * d.junta(&"aljava", s * 0.04 * a), cor)
	d.parte(c, &"braco_t", tronco * d.junta(&"braco_t", -s * 0.55 * a + ar * 0.04), cor)
	d.parte(c, &"perna_t", raiz * d.junta(&"perna_t", -s * 0.5 * a, Vector2(-s * 2.0, -maxf(0.0, -cos(passo)) * 4.0) * a), cor)
	d.parte(c, &"perna_f", raiz * d.junta(&"perna_f", s * 0.5 * a, Vector2(s * 2.0, -maxf(0.0, cos(passo)) * 4.0) * a), cor)
	d.parte(c, &"tronco", tronco * d.junta(&"tronco", s * 0.025 * a, Vector2.ZERO, Vector2(1.0 - ar * 0.008, 1.0 + ar * 0.018)), cor)
	if atras_da_cabeca.is_valid():
		atras_da_cabeca.call(tronco)
	# A cabeça chega um pouco atrasada: é isso que dá peso.
	var cabeca := tronco * d.junta(&"cabeca", -(inclina + pose) * 0.65 + sin(passo - 0.7) * 0.05 * a + ar * 0.012, Vector2(0, -ar * 0.5 + absf(sin(passo - 0.6)) * 1.1 * a))
	d.parte(c, &"cabeca", cabeca, cor)
	if d.tem(&"letra"):
		# A letra do boné não pode sair espelhada quando ele vira.
		d.parte(c, &"letra", cabeca * d.junta(&"letra", 0.0, Vector2.ZERO, Vector2(signf(raiz.determinant()), 1)), cor)
	d.parte(c, &"olhos_dor" if dor else (&"olhos_fecha" if _pisca < 0.0 else &"olhos"), cabeca, cor)
	return tronco


## Braço e arma. "giro_braco" e "giro_arma" são ângulos no espaço do tronco;
## "pega" é o ponto da arma que fica na mão.
func braco(c: CanvasItem, tronco: Transform2D, giro_braco: float, arma: StringName, giro_arma: float, pega := Vector2.ZERO, cor := Color.WHITE, tamanho := 1.0) -> void:
	var mao := d.ombro + Vector2.from_angle(giro_braco) * 15.0
	if arma:
		d.parte(c, arma, tronco * Transform2D(giro_arma, Vector2.ONE * tamanho, 0.0, mao) * Transform2D(0.0, -pega), cor)
	d.parte(c, &"braco", tronco * Transform2D(giro_braco, d.ombro), cor)
