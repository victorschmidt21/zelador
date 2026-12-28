class_name Capa
extends Control
## A ilustração da capa, em camadas que se mexem de leve com o ponteiro.

@onready var fundo: Control = $Fundo
@onready var herois: Control = $Herois
@onready var zelador: Control = $Zelador
@onready var frente: Control = $Frente
@onready var letreiro: Control = $Letreiro
@onready var vapor: Node2D = $Zelador/Vapor

var _mira := Vector2.ZERO
var _base: Dictionary[Control, Vector2] = {}


func _ready() -> void:
	for c: Control in [fundo, herois, zelador, frente, letreiro]:
		_base[c] = c.position
	letreiro.pivot_offset = Vector2(letreiro.size.x / 2.0, 0)
	zelador.pivot_offset = Vector2(zelador.size.x * 0.48, zelador.size.y * 0.95)
	vapor.draw.connect(_desenhar_vapor)


func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	var t := Time.get_ticks_msec() / 1000.0
	var alvo := Vector2.ZERO
	if not Entrada.no_controle:
		alvo = ((get_global_mouse_position() - Vector2(600, 350)) / Vector2(600, 350)).limit_length(1.0)
	_mira = _mira.lerp(alvo, 1.0 - exp(-4.0 * dt))
	_mover(fundo, _mira * -4.0)
	_mover(herois, _mira * -6.0 + Vector2(0, absf(sin(t * 2.1)) * -4.0))
	_mover(zelador, _mira * -11.0)
	_mover(frente, _mira * -22.0)
	zelador.scale = Vector2(0.95, 0.95) * Vector2(1.0 - sin(t * 1.7) * 0.004, 1.0 + sin(t * 1.7) * 0.009)
	letreiro.rotation = sin(t * 0.9) * 0.012
	vapor.queue_redraw()


func _mover(c: Control, d: Vector2) -> void:
	c.position = _base[c] + d


func _desenhar_vapor() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in 3:
		var pts := PackedVector2Array()
		for k in 12:
			pts.append(Vector2((i - 1) * 15 + sin(t * 2.0 + k * 0.6 + i * 2.0) * (2.0 + k * 0.7), -k * 5.0 - fposmod(t * 9.0 + i * 5.0, 14.0)))
		vapor.draw_polyline(pts, Color(1, 0.96, 0.88, 0.5), 5.0, true)


## O letreiro cai no lugar quando a capa aparece.
func entrar() -> void:
	var y := _base[letreiro].y
	_base[letreiro].y = y - 330.0
	var tw := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float) -> void: _base[letreiro].y = v, y - 330.0, y, 0.9)
