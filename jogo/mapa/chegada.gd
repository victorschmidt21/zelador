class_name Chegada
extends Node2D
## Um herói vai cair do teto aqui: a sombra cresce, a corda desce, e ele chega.

const AVISO := 0.75

var tipo := &"guerreiro"
var nome := ""
var vip := false
var _t := 0.0


func _ready() -> void:
	add_to_group(&"chegadas")
	z_index = -1
	material = Traco.sem_luz()


func _physics_process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if _t >= AVISO:
		remove_from_group(&"chegadas")
		var h := Sala.atual.chamar_heroi(tipo, position, nome, vip)
		h.cair_do_teto()
		queue_free()


func _draw() -> void:
	var k := clampf(_t / AVISO, 0.0, 1.0)
	draw_texture_rect(Traco.mancha(), Rect2(Vector2(-60, -30) * k + Vector2(0, 14), Vector2(120, 60) * k), false, Color(0.05, 0.02, 0.09, 0.9))
	draw_arc(Vector2(0, 12), 30.0 - 6.0 * k, 0, TAU, 32, Color(Traco.LARANJA, 0.3 + 0.6 * k), 4, true)
	draw_line(Vector2(0, -900), Vector2(0, lerpf(-900.0, -10.0, ease(k, 0.4))), Color("a5703f"), 5, true)
