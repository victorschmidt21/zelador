extends Node2D
## Desenho do martelo fora da mão.

var _luz := Luz.criar(Color("ff9a3a"), 1.0, 320.0)

@onready var m: Martelo = get_parent()


func _ready() -> void:
	# Continua desenhando na capa e na preparação, com o resto parado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_luz)
	Traco.destacar(self)


func _process(_dt: float) -> void:
	visible = not m.na_mao()
	_luz.forca = 0.75 if m.estado == Martelo.Estado.CHAO else 1.25
	_luz.color = Color("ffd24a") if m.estado == Martelo.Estado.VOLTA else Color("ff9a3a")
	queue_redraw()


func _draw() -> void:
	Traco.sombra(self, Vector2(0, 14), 18)
	draw_texture_rect(Traco.mancha(), Rect2(-44, -44, 88, 88), false, Color(1.0, 0.6, 0.2, 0.35))
	if m.estado == Martelo.Estado.CHAO:
		draw_arc(Vector2(0, 4), 30 + sin(Time.get_ticks_msec() * 0.006) * 4, 0, TAU, 32, Traco.AMARELO, 3, true)
	Traco.martelo(self, Transform2D(m.giro, Vector2.ONE * m.raio() / m.dados.raio, 0.0, Vector2.ZERO), Color.WHITE, m.dados.arte)
