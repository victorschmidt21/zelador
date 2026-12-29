class_name Moeda
extends Node2D
## Gorjeta que salta do herói e voa até o zelador. O valor já foi contado:
## aqui é só o prazer de ver chegar.

var dono: Node2D
## Melhoria Troco na cara: passa por este herói antes.
var alvo: Heroi = null
## Em vez de gorjeta, um coração.
var coracao := false
var _arte_coracao: Texture2D = Acervo.imagem("res://arte/ui/coracao.png")

var _v := Vector2.from_angle(randf() * TAU) * randf_range(90, 230)
var _t := 0.0


func _ready() -> void:
	add_to_group(&"ecos")
	material = Traco.sem_luz()
	z_index = 6


func _physics_process(dt: float) -> void:
	_t += dt
	if _t < 0.35:
		position += _v * dt
		_v *= exp(-5.0 * dt)
	else:
		var destino: Node2D = alvo if is_instance_valid(alvo) and alvo.vida > 0.0 else dono
		position = position.move_toward(destino.position, dt * (200.0 + (_t - 0.35) * 1900.0))
		if position.distance_to(destino.position) < 14.0:
			if destino == alvo:
				alvo = null
				_t = 0.35
				(destino as Heroi).machucar(Turno.valor(&"bolada", 0.0), Vector2.ZERO, true)
				return
			if coracao:
				(dono as Zelador).curar(1)
			Som.tocar(&"compra" if coracao else &"moeda")
			queue_free()
	queue_redraw()


func _draw() -> void:
	if coracao:
		draw_texture_rect(_arte_coracao, Rect2(-15, -15, 30, 30), false)
		return
	var giro := absf(cos(_t * 9.0 + _v.x)) * 0.8 + 0.2
	draw_set_transform(Vector2(0, -absf(sin(_t * 8.0)) * 6.0), 0, Vector2(giro, 1))
	Traco.bola(self, Vector2.ZERO, 8, Traco.AMARELO, 3)
