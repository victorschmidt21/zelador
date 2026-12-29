class_name Premio
extends Node2D
## O que a sala rendeu, flutuando no meio dela. É só encostar.

var id := &"melhoria"
var _t := 0.0


func _ready() -> void:
	add_to_group(&"premios")
	add_child(Luz.criar(Color("ffd98a"), 1.1, 360.0, 0.05))
	Efeitos.anel(position, 90.0, Traco.AMARELO, 0.45)
	Efeitos.faiscas(position, 18, Traco.AMARELO, 260.0)
	Som.tocar(&"melhoria", 0.0)


func _physics_process(dt: float) -> void:
	_t += dt
	queue_redraw()
	var z := Sala.atual.zelador
	if _t > 0.5 and Sala.atual.estado == Sala.Estado.EXPLORAR and z.global_position.distance_to(global_position) < 48.0:
		remove_from_group(&"premios")
		Sala.atual.pegar_premio(id)
		queue_free()


func _draw() -> void:
	var y := -20.0 + sin(_t * 3.0) * 6.0
	var e := ease(clampf(_t / 0.35, 0.0, 1.0), 0.3)
	Traco.sombra(self, Vector2(0, 20), 26)
	draw_texture_rect(Traco.mancha(), Rect2(-80, y - 80, 160, 160), false, Color(1, 0.85, 0.4, 0.4))
	for i in 6:
		var a := _t * 0.8 + i * TAU / 6.0
		draw_line(Vector2(0, y) + Vector2.from_angle(a) * 36, Vector2(0, y) + Vector2.from_angle(a) * 48, Color(1, 0.88, 0.5, 0.8), 4, true)
	draw_circle(Vector2(0, y), 33 * e, Traco.TINTA, true, -1, true)
	draw_circle(Vector2(0, y), 29 * e, Color("fff4da"), true, -1, true)
	draw_texture_rect(load("res://arte/ui/icone_bonus_%s.png" % id), Rect2(Vector2(-23, y - 23) * e, Vector2(46, 46) * e) if e >= 1.0 else Rect2(-23 * e, y - 23 * e, 46 * e, 46 * e), false)
