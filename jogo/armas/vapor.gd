class_name Vapor
extends Node2D
## Nuvem do Esfregão a vapor: fica no lugar e queima aos poucos quem está dentro.

const INTERVALO := 0.4

var dados: DadosRodo
var _t := 0.0
var _pulso := 0.0


func _ready() -> void:
	add_to_group(&"ecos")
	material = Traco.sem_luz()
	# Por baixo de todo mundo: a nuvem não pode esconder um golpe chegando.
	z_index = -1
	Som.tocar(&"bolha", 0.05, 0.7)


func _physics_process(dt: float) -> void:
	_t += dt
	_pulso -= dt
	if _pulso <= 0.0:
		_pulso = INTERVALO
		for h in Reacao.perto(get_tree(), global_position, dados.vapor_raio - 10.0):
			h.machucar(dados.vapor_dano, Vector2.ZERO, true)
	queue_redraw()
	if _t > dados.vapor_tempo:
		queue_free()


func _draw() -> void:
	var some := clampf((dados.vapor_tempo - _t) * 1.6, 0.0, 1.0) * clampf(_t * 6.0, 0.0, 1.0)
	draw_arc(Vector2.ZERO, dados.vapor_raio, 0, TAU, 48, Color(1, 1, 1, 0.35 * some), 3, true)
	for i in 9:
		var a := TAU * i / 9.0 + _t * (0.5 if i % 2 else -0.4)
		var r := dados.vapor_raio * (0.25 + 0.5 * absf(sin(i * 1.9)))
		var s := 86.0 + 14.0 * sin(_t * 3.0 + i)
		draw_texture_rect(Traco.mancha(), Rect2(Vector2.from_angle(a) * r - Vector2(s, s), Vector2(s, s) * 2.0), false, Color(0.93, 0.96, 1.0, 0.2 * some))
